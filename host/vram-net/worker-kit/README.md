# Worker kit — VRAM-net step 3

Everything a generation **worker node** needs: a headless ComfyUI, the model
tier table, and the dispatch client that pulls jobs from the master queue and
bakes MP4s. Built to the VRAM-net research report §4 (video) and §5 (serving):
`~/workspace/research_notes/vram-net-load-balanced-video-gen-20261229-2043/report.md`.

## Layout

```
worker-kit/
├── comfyui/
│   ├── run-comfyui.sh   Launch ComfyUI headless in API/server mode
│   │                    (configurable port; low-VRAM flag sets documented)
│   └── MODELS.md        Model ↔ VRAM tier table (Wan 2.1-1.3B ~8 GB,
│                        LTX-Video ~10 GB, Wan 2.2 TI2V-5B 24 GB class)
└── dispatch/
    ├── worker_client.py Pull job → POST /prompt → poll /history →
    │                    FFmpeg bake → MP4 in output folder → report done
    └── queue-design.md  Master-side queue: job states, retry rule, and why
                         GPU jobs never go through the HTTP balancer
```

## Data flow

```
                 ┌──────────────────────── master ────────────────────────┐
   submit ──────►│  job queue (DB table — queue-design.md)                │
                 │  HTTP edge (step-2 HAProxy): submissions, status, pulls│
                 └──────────────┬───────────────────────▲─────────────────┘
                     claim job  │                       │ report done
                 ┌──────────────▼───────────────────────┴─────────────────┐
                 │                     worker node                        │
                 │  worker_client.py                                      │
                 │    1. GET  /jobs/next?worker=…&model=…                 │
                 │    2. POST workflow ──► ComfyUI /prompt                │
                 │    3. poll GET /history/{prompt_id} until complete     │
                 │    4. FFmpeg bake: libx264 · yuv420p · +faststart      │
                 │    5. MP4 ──► OUTPUT_DIR/<job_id>.mp4                  │
                 │    6. POST /jobs/{id}/complete                       │
                 └──────────────┬───────────────────────────────────────┘
                                │ finished MP4 (the only thing that moves)
                                ▼
              quick pull: master-local HTTP ── or ──► Cloudflare R2 + CDN
              (report §5: R2 free tier, egress free, edge-cached;
               +faststart is what makes playback start instantly)
```

Rules that shape the flow (report §4c):

- **Whole jobs only.** One job runs start-to-finish on one node; a job is
  never split across nodes. Parallelism = N jobs on N workers.
- **One job in flight per worker.** Workers pull only when idle — slow
  workers throttle themselves.
- **Encode on the worker.** The master only ever moves finished MP4s.
- **GPU jobs never touch the HTTP balancer.** The balancer serves
  submissions and downloads; dispatch belongs to the queue
  (see `dispatch/queue-design.md`).

## Run a worker (once ComfyUI + models are on the node)

```bash
# 1. ComfyUI (terminal 1)
VRAM_MODE=low COMFYUI_DIR=/opt/comfyui ./comfyui/run-comfyui.sh

# 2. Dispatch client (terminal 2)
MASTER_QUEUE_URL=http://<master>:9000 \
WORKER_MODEL=wan2.1-1.3b \
COMFYUI_OUTPUT_DIR=/opt/comfyui/output \
OUTPUT_DIR=/srv/videos/out \
python3 dispatch/worker_client.py
```

All configuration is environment variables; `worker_client.py` is stdlib-only
Python — nothing to pip-install on a fresh node.

## Disposable-VM posture

**Nodes hold no sensitive data. Ever.** A worker is a GPU, a model cache, and
this kit — nothing else. Credentials live on the master/GitHub side, never on
a worker; the queue URL in the worker's environment is a placeholder-grade
config value, not a secret worth stealing.

Consequence, by design (Geoffrey's ruling, Dec 29): if a node is lost,
corrupted, or just suspect, **tear it down and rebuild it from Git** — clone
the repo, run the unattended provisioning (step 1), drop this kit on, done.
No backups of workers, no mourning. The only store that matters is GitHub,
and even that is re-creatable from the unattended install kit. Build fast,
low ceremony, purge-and-rebuild at the blink of an eye.
