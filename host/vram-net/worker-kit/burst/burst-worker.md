# The burst-worker lane

Free GPU **sessions** — Kaggle Notebooks, and Colab where its terms allow
(see `BURST-PLATFORMS.md`) — used as *burst workers* for the VRAM-net: extra
render capacity that appears when a session starts, does one job, and
vanishes. The dedicated nodes (the Pi-class master, any always-on workers)
remain the net's spine; burst sessions are opportunistic overflow, in the
same spirit as the AI Horde overflow seat — capacity you use when it's
there and never depend on.

```
submitter ──► master queue ──► dedicated worker(s) ──► MP4 ──► pull store
                   │
                   └───────► burst session (this lane)
                             wake → clone kit → claim ONE job → render
                             → FFmpeg bake → report → die
```

## How a burst session runs

`burst_worker.ipynb` in this folder is the whole lifecycle:

1. **Wake** — a session starts on the platform (manually, or as a Kaggle
   Save & Run All batch run). It checks it actually got a GPU; if not, it
   stops before touching the queue.
2. **Clone** — the kit is cloned fresh from GitHub. No ISO, no image: the
   platforms run their own images, so the *code* travels, not a machine.
3. **Serve** — ComfyUI is cloned, pip-installed (`--user` only), and
   started headless on `127.0.0.1`, driven purely through its HTTP API.
4. **Claim one job** — the session imports the existing dispatch client
   (`../dispatch/worker_client.py`) and uses its `claim_job()` /
   `run_one_job()` / `report_fail()` directly. The client's `main()` loop
   is deliberately *not* used: a burst session does **one** job, never an
   idle poll loop.
5. **Bake and report** — `run_one_job` FFmpeg-bakes the MP4 with the net's
   standard flags and calls `/jobs/{id}/complete`, exactly like a
   dedicated worker.
6. **Die** — ComfyUI is terminated and the session ends. If the queue was
   empty, the session exits at step 4 without idling: idle sessions burn
   quota (Kaggle's weekly GPU budget) and invite idle timeouts (both
   platforms) while producing nothing.

## The queue contract is unchanged

A burst worker speaks the **same** contract as every other worker
(`../dispatch/queue-design.md`) — no burst-specific protocol:

- Same job record (`job_id`, `model`, `workflow`, `seed`, `fps`, `audio`,
  state machine `queued → dispatched → running → done/failed/dead`).
- Same three calls: `GET /jobs/next`, `POST /jobs/{id}/complete`,
  `POST /jobs/{id}/fail`.
- Same retry rule: max 3 attempts, same seed, heartbeat-timeout requeue.
  This matters *more* for burst workers, not less — a session can be
  killed mid-render by the platform at any time (idle rules, lifetime
  caps, quota), and the design already treats that as an ordinary orphaned
  job: the heartbeat goes stale, the master requeues, another worker
  reproduces the same render from the recorded seed. The job_id-keyed
  output filename makes a late duplicate harmless.
- Same dispatch law: jobs travel through the queue, **never** through the
  HTTP balancer, and one job is never split across nodes.

One reachability consequence: burst sessions sit behind platform NAT with
no inbound path, which fits the pull model perfectly (workers pull from
the master; the master never pushes). But the queue URL a burst session
uses must be the master's *externally reachable* endpoint — never a LAN
address — and the finished MP4 must either be fetchable by the master or
uploaded by the session before it dies (the notebook's Step 4 covers
both). Nothing about the contract changes; only the transport address
differs from a LAN worker's.

## Why sessions are workers and never masters

- **They are mortal.** 12-hour session caps, unpublished (Colab) or
  20/60-minute (Kaggle) idle timeouts, VMs deleted when idle. A master
  must outlive every job it has ever dispatched; a session can't outlive
  its own afternoon.
- **They hold nothing.** Session disks are scratch (Kaggle saves only
  `/kaggle/working`, and even that belongs to the notebook, not the net).
  The queue, the job history, and the MP4 archive must live somewhere
  that persists — the master and the pull store.
- **They are unreachable.** No inbound connections, no stable address.
  A master other workers pull from must be findable; a burst worker only
  needs to find the master, never the reverse.
- **They are rationed.** Kaggle's ~30 GPU-hours/week and Colab's dynamic
  unpublished limits are budgets to spend on *renders*, not on holding
  state open.

So the master stays on always-on iron, and sessions only ever rent out
their GPU by the job.

## Teardown doctrine

This lane is the teardown doctrine in its purest form: **the worker is
expected to die, and nothing of value dies with it.**

- All durable state lives outside the session: job state in the master
  queue, code on GitHub, finished MP4s in the pull store (or reported
  with their location before shutdown).
- A session is never repaired, resumed, or mourned. If it dies mid-job,
  the queue's timeout/retry machinery *is* the recovery plan.
- Setup is fully scripted in the notebook (clone → install → serve →
  claim), so a fresh session reaches a render in minutes with no manual
  steps and no configuration that exists only inside a dead VM.
- Geoffrey's standing rule applies verbatim: tear down, purge, rebuild at
  the blink of an eye — burst sessions just have the platform do the
  tearing down for free.

## What fits a free GPU (16 GB planning figure)

Per `../comfyui/MODELS.md`, with the free platforms' T4-class GPUs
(16 GB per card is the planning figure — see `BURST-PLATFORMS.md` for its
verification status):

| Model | Fits? | Why |
|---|---|---|
| **Wan 2.1 T2V-1.3B** (`wan2.1-1.3b`) | **Yes** | 8.19 GB official floor with offload — comfortable on 16 GB at 480p. The burst default. |
| **LTX-Video** (`ltx-video`) | **Yes** | ~10 GB practical; also the fastest model in the kit, which suits mortal sessions — more finished jobs per session before the platform reclaims it. |
| **Wan 2.2 TI2V-5B** (`wan2.2-5b`) | **No** | ≥24 GB native. ComfyUI offloading can squeeze it toward 8–16 GB, but a burst worker should never advertise it: slow, fragile, and a bad way to spend a rationed session. 5B jobs stay on dedicated 24 GB-class iron. |

A burst session therefore advertises exactly one of the two small tiers
(`WORKER_MODEL` in the notebook), and the queue's model routing keeps 5B
jobs away from it automatically. On Kaggle's T4 x2, the second GPU is
*not* used to split a job (whole-job rule) — at most it could serve a
second independent worker process; the template keeps it simple and uses
one, rather than doubling the failure modes of a disposable session.

## Platform fit, in one paragraph

Kaggle is the lane's natural home: published ~30 GPU-hours/week, 12-hour
sessions, and officially supported unattended batch runs (Save & Run All /
Kaggle API) — the notebook runs start-to-finish with nobody watching.
Colab's free tier, per its own FAQ, prohibits distributed computing
workers and web-UI bypass and offers no background execution; the same
notebook is a Colab template only for runtimes with a positive
compute-unit balance, where the FAQ lifts those named restrictions. Full
facts and citations: `BURST-PLATFORMS.md`.
