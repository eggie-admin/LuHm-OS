# The queue rule — read before wiring anything

**GPU/video generation jobs dispatch through a job queue. NEVER
through the HTTP balancer.** (Research §1 + §4c.)

## Why

A generation job is long (minutes), stateful, and pinned to one
GPU's VRAM for its whole life. An HTTP load balancer owns short,
stateless request/response traffic: it would time out, retry, or
re-route a job mid-flight and corrupt the dispatch. Whole jobs are
dispatched; one job lives on one worker; parallelism comes from
N jobs on N workers at once.

## How jobs flow

1. A job arrives at the **master**, which puts it on the central
   queue (Redis + Celery/RQ, or a Horde-style DB queue) with an
   idempotent job ID and its seed recorded for retries.
2. Each **worker** pulls ONE job at a time (queue size 1 per GPU)
   and POSTs the workflow JSON to its **local** ComfyUI:
   `POST /prompt` → `prompt_id`.
3. The worker polls `GET /history/{prompt_id}` (or the `/ws`
   socket) until the job finishes. Worker heartbeat/timeout must
   exceed worst-case generation time — another reason no HTTP
   balancer may own this path.
4. The worker FFmpeg-encodes the result to a faststart MP4 on the
   spot (`-c:v libx264 -pix_fmt yuv420p -movflags +faststart`),
   then uploads the finished file to the master / object storage.
   The master only ever moves finished MP4s.
5. ComfyUI stays bound to localhost/LAN only — it has **no
   authentication**. Never expose it through the balancer.

## What the balancer (haproxy.cfg) IS for

- Short HTTP services: job submission + status endpoints.
- **MP4 pull endpoints**: downloads/streaming of finished files
  from the workers' HTTP service.

Queue = dispatch. Balancer = short HTTP + finished-file pulls.
Never swap them.

## Professor's ruling (Dec 29, 2026) — HAProxy is OPTIONAL

Geoffrey's stack already carries PowerDNS, and PowerDNS can do the name-layer
version of this job: LUA records with `ifurlup` health checks return only the
addresses of workers that answer, rotated — DNS-level failover without adding
a new package to love. BIND9 covers the same DNS layer (he hates it; not used).

What DNS balancing cannot do, by design: it hands out addresses, it does not
proxy traffic — clients connect straight to the worker (worker IPs exposed,
no single front-door address), resolver caches keep sending traffic to a dead
worker until TTL expiry, and it has no connection awareness (no leastconn).

In THIS design that costs nothing: generation jobs balance through the queue
above, and public MP4 pulls ride Cloudflare/R2. So the HAProxy template in
this folder is a spare part — kept, unused, purgeable at the blink of an eye,
per the teardown doctrine. PowerDNS is the balancer of record at the name
layer; HAProxy deploys only if a single masked front door is ever wanted.

## Addendum (same sitting) — placement

HAProxy is kept as the LOCAL proxy / IP-masking layer. Geoffrey's posture:
the local network is trusted (few machines, local security is not the worry);
anything reachable from the internet lives in a walled garden, and the proxy
sits at that garden's gate. Internet-facing first, local ceremony last.
