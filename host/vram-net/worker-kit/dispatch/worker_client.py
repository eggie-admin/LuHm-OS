#!/usr/bin/env python3
"""worker_client.py — VRAM-net worker-side dispatch client.

Pulls ONE whole video job at a time from the master queue, runs it on the
local ComfyUI instance, bakes the result to a web-ready MP4 with FFmpeg, and
reports completion back to the master.

Flow (research report §4c — the Horde topology with stock parts):

    poll master queue ──► POST workflow ──► poll /history/{id} ──► FFmpeg bake
         ▲                    /prompt                                    │
         └──────────── report done (MP4 in output folder) ◄─────────────┘

Jobs are WHOLE-JOB ONLY: one job runs start-to-finish on this node. A job is
never split across nodes (a diffusion sampling run lives in one GPU's VRAM).
Parallelism = N workers each running one job (see ../comfyui/MODELS.md).

Configuration is via environment variables only — no secrets in code:

    MASTER_QUEUE_URL   Base URL of the master queue API.
                       Placeholder default: http://master.invalid:9000
    WORKER_ID          Name this worker advertises.   Default: hostname.
    WORKER_MODEL       Model this worker serves (routes jobs by VRAM tier).
                       Default: wan2.1-1.3b
    COMFYUI_URL        Local ComfyUI base URL.        Default: http://127.0.0.1:8188
    COMFYUI_OUTPUT_DIR ComfyUI's output/ directory (where finished frames and
                       files land).                   Default: /opt/comfyui/output
    OUTPUT_DIR         Where baked MP4s are dropped for pickup.
                       Default: ./out  (master pulls from here / rsync / R2)
    QUEUE_POLL_SECONDS Idle poll interval.            Default: 10
    HISTORY_POLL_SECONDS ComfyUI history poll interval. Default: 5
    JOB_TIMEOUT_SECONDS  Give up on a job after this long. Must exceed the
                       worst-case generation time (minutes, per MODELS.md).
                       Default: 3600

Stdlib only (urllib) — no packages to install on a fresh node.
Skeleton quality: the queue API paths below (/jobs/next, /jobs/{id}/complete,
/jobs/{id}/fail) are the contract proposed in queue-design.md; align them with
whatever the master implements.
"""

import json
import os
import shutil
import socket
import subprocess
import sys
import time
import urllib.error
import urllib.request
import uuid

# --------------------------------------------------------------------------
# Config
# --------------------------------------------------------------------------

MASTER_QUEUE_URL = os.environ.get("MASTER_QUEUE_URL", "http://master.invalid:9000")
WORKER_ID = os.environ.get("WORKER_ID", socket.gethostname())
WORKER_MODEL = os.environ.get("WORKER_MODEL", "wan2.1-1.3b")
COMFYUI_URL = os.environ.get("COMFYUI_URL", "http://127.0.0.1:8188")
COMFYUI_OUTPUT_DIR = os.environ.get("COMFYUI_OUTPUT_DIR", "/opt/comfyui/output")
OUTPUT_DIR = os.environ.get("OUTPUT_DIR", os.path.join(os.getcwd(), "out"))
QUEUE_POLL_SECONDS = int(os.environ.get("QUEUE_POLL_SECONDS", "10"))
HISTORY_POLL_SECONDS = int(os.environ.get("HISTORY_POLL_SECONDS", "5"))
JOB_TIMEOUT_SECONDS = int(os.environ.get("JOB_TIMEOUT_SECONDS", "3600"))

# FFmpeg bake flags — research report §4c: H.264 + yuv420p for compatibility,
# +faststart moves the moov atom to the front so playback starts before the
# download finishes (this is what makes an MP4 "pull quickly").
FFMPEG_VIDEO_FLAGS = ["-c:v", "libx264", "-crf", "20", "-preset", "medium",
                      "-pix_fmt", "yuv420p", "-movflags", "+faststart"]


# --------------------------------------------------------------------------
# Tiny HTTP helpers (stdlib urllib)
# --------------------------------------------------------------------------

def http_json(method, url, payload=None, timeout=30):
    """HTTP request returning parsed JSON (or None on 204). Raises on error."""
    data = None
    headers = {"Content-Type": "application/json"}
    if payload is not None:
        data = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        body = resp.read()
        if resp.status == 204 or not body:
            return None
        return json.loads(body.decode("utf-8"))


# --------------------------------------------------------------------------
# Master queue
# --------------------------------------------------------------------------

def claim_job():
    """Ask the master for the next job for this worker. None if queue empty.

    Expected job shape (queue-design.md):
        {"job_id": "...", "workflow": {<ComfyUI API-format prompt JSON>},
         "fps": 24, "audio": "optional/path/or/null"}
    The master marks the job 'dispatched' to this worker when it answers.
    """
    url = (f"{MASTER_QUEUE_URL}/jobs/next"
           f"?worker={WORKER_ID}&model={WORKER_MODEL}")
    try:
        return http_json("GET", url)
    except urllib.error.HTTPError as e:
        if e.code == 204:  # nothing queued for us
            return None
        raise


def report_complete(job_id, mp4_path):
    """Tell the master the job is done and where the MP4 is."""
    http_json("POST", f"{MASTER_QUEUE_URL}/jobs/{job_id}/complete", {
        "worker": WORKER_ID,
        "mp4": os.path.basename(mp4_path),
        "path": mp4_path,
    })


def report_fail(job_id, error):
    """Tell the master the job failed (master applies its retry rule)."""
    try:
        http_json("POST", f"{MASTER_QUEUE_URL}/jobs/{job_id}/fail", {
            "worker": WORKER_ID,
            "error": str(error)[:500],
        })
    except Exception:
        pass  # failing to report a failure must not kill the worker loop


# --------------------------------------------------------------------------
# ComfyUI
# --------------------------------------------------------------------------

def submit_workflow(workflow):
    """POST a workflow to ComfyUI /prompt; return the prompt_id."""
    client_id = str(uuid.uuid4())
    result = http_json("POST", f"{COMFYUI_URL}/prompt",
                       {"prompt": workflow, "client_id": client_id})
    return result["prompt_id"]


def wait_for_history(prompt_id, deadline):
    """Poll /history/{prompt_id} until the job completes; return its outputs.

    Returns the history entry's 'outputs' dict. Raises TimeoutError if the
    deadline passes, RuntimeError if ComfyUI reports an execution error.
    """
    while time.time() < deadline:
        history = http_json("GET", f"{COMFYUI_URL}/history/{prompt_id}")
        entry = history.get(prompt_id)
        if entry:
            status = entry.get("status", {})
            if status.get("status_str") == "error":
                raise RuntimeError(f"ComfyUI execution error: {status}")
            if status.get("completed"):
                return entry.get("outputs", {})
        time.sleep(HISTORY_POLL_SECONDS)
    raise TimeoutError(f"job {prompt_id} exceeded {JOB_TIMEOUT_SECONDS}s")


def collect_output_files(outputs):
    """Extract produced file paths from a ComfyUI history 'outputs' dict.

    Output nodes report files as {filename, subfolder, type} under keys like
    'images', 'gifs' or 'videos'. We resolve them against COMFYUI_OUTPUT_DIR.
    Returns (frame_files, video_files): frame files sorted (PNG sequence),
    video files (an intermediate MP4/WebM some nodes emit directly).
    """
    frames, videos = [], []
    for node_output in outputs.values():
        for key, bucket in (("images", frames), ("gifs", videos),
                            ("videos", videos)):
            for item in node_output.get(key, []):
                path = os.path.join(COMFYUI_OUTPUT_DIR,
                                    item.get("subfolder", ""),
                                    item["filename"])
                bucket.append(path)
    frames.sort()
    return frames, videos


# --------------------------------------------------------------------------
# FFmpeg bake
# --------------------------------------------------------------------------

def bake_mp4(job, frames, videos, out_path):
    """Bake ComfyUI output into a web-ready MP4 at out_path.

    Two input shapes (research §4c):
      * a PNG frame sequence -> image2 demuxer at the job's fps;
      * an intermediate video file (VHS/SaveWEBM etc.) -> re-encode with the
        same flags so every MP4 the net emits is uniform.
    """
    fps = str(job.get("fps", 24))
    if frames:
        first = frames[0]
        # frames are named like 00001.png — build the %05d pattern from it.
        stem, ext = os.path.splitext(first)
        digits = len(os.path.basename(stem))
        pattern = os.path.join(os.path.dirname(first),
                               f"%0{digits}d{ext}")
        cmd = ["ffmpeg", "-y", "-framerate", fps, "-i", pattern]
    elif videos:
        cmd = ["ffmpeg", "-y", "-i", videos[0]]
    else:
        raise RuntimeError("ComfyUI job produced no frames or video output")

    audio = job.get("audio")
    if audio:
        cmd += ["-i", audio, "-c:a", "aac", "-b:a", "128k", "-shortest"]
    cmd += FFMPEG_VIDEO_FLAGS + [out_path]
    subprocess.run(cmd, check=True, capture_output=True, text=True)


# --------------------------------------------------------------------------
# Main loop
# --------------------------------------------------------------------------

def run_one_job(job):
    """Run a single claimed job end to end. Raises on any failure."""
    job_id = job["job_id"]
    prompt_id = submit_workflow(job["workflow"])
    deadline = time.time() + JOB_TIMEOUT_SECONDS
    outputs = wait_for_history(prompt_id, deadline)
    frames, videos = collect_output_files(outputs)

    os.makedirs(OUTPUT_DIR, exist_ok=True)
    out_path = os.path.join(OUTPUT_DIR, f"{job_id}.mp4")
    bake_mp4(job, frames, videos, out_path)
    report_complete(job_id, out_path)
    print(f"[{WORKER_ID}] job {job_id} done -> {out_path}", flush=True)


def main():
    print(f"[{WORKER_ID}] worker up: model={WORKER_MODEL} "
          f"queue={MASTER_QUEUE_URL} comfyui={COMFYUI_URL}", flush=True)
    while True:
        try:
            job = claim_job()
        except Exception as e:  # master unreachable — back off, don't die
            print(f"[{WORKER_ID}] queue poll failed: {e}", file=sys.stderr)
            time.sleep(QUEUE_POLL_SECONDS * 3)
            continue
        if job is None:
            time.sleep(QUEUE_POLL_SECONDS)
            continue
        try:
            run_one_job(job)
        except Exception as e:
            print(f"[{WORKER_ID}] job {job.get('job_id')} failed: {e}",
                  file=sys.stderr)
            report_fail(job.get("job_id", "unknown"), e)


if __name__ == "__main__":
    main()
