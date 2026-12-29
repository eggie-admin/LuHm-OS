# Worker models — VRAM tiers

Source: VRAM-net research report §4b (official project README/model-card floors;
"practical" figures are ComfyUI GGUF/FP8 + CPU-offload community figures, ±).

Standardise each worker on **one model matched to its VRAM tier**. A worker
advertises its model to the master queue; jobs are routed by model, not split.

| Model | Official single-GPU floor | Practical on a modest GPU | Typical short clip | Tier |
|---|---|---|---|---|
| **Wan 2.1 T2V-1.3B** | **8.19 GB** (with offload + T5 on CPU) | Runs on 8 GB cards @480p | ~4 min for 5 s 480p on a 4090 (README example) | 8 GB |
| **LTX-Video (0.9.x, 2B)** | No single floor in README; diffusers example **~10 GB** | 2B @480–720p on 8 GB with distilled/quantised forks | The speed outlier: 5 s @768×512 in ~2 s on H100; fast on consumer cards too | 8–10 GB |
| **Wan 2.2 TI2V-5B** (T2V+I2V, 720p24) | **≥24 GB** (RTX 4090 class, offload flags on) | ~8 GB in ComfyUI with native offloading; GGUF Q4 ~6–9 GB @720p | 5 s 720p clip < 9 min on a 4090; slower offloaded | 24 GB (native) / 8–16 GB (offloaded) |

Also in the research, for later tiers:

| Model | Floor | Note |
|---|---|---|
| CogVideoX-2B / 5B | from 4 GB / 5 GB with *all* optimisations (CPU offload, VAE slicing/tiling) | 5B ~12 GB normally in ComfyUI |
| HunyuanVideo-1.5 (8.3B) | ≥14 GB with model offloading | Step-distilled 480p I2V ~75 s on a 4090 |
| Wan 2.2 A14B, HunyuanVideo (13B), LTX-2 | 80 GB / 60 GB / 32 GB+ official | **Not** modest-GPU models without heavy quantisation pain — out of scope for this net |

## Dispatch rule — whole jobs only

**One job runs on one node, start to finish. A job is never split across
nodes.** A diffusion video job is a single sequential sampling process living
in one GPU's VRAM; there is no practical frame- or step-splitting across small
LAN nodes (multi-GPU paths like FSDP/Ulysses assume fast interconnect inside
one machine). Parallelism in this net = **N whole jobs on N workers at once**,
dispatched by the master queue (see `../dispatch/queue-design.md`).

Consequences baked into the kit:

- One job in flight per worker (queue size 1 per GPU).
- Worker heartbeat/timeout must exceed the worst-case generation time
  (minutes — see the clip times above).
- Encode to MP4 **on the worker** (its CPU is idle at the tail of a job), so
  the master only ever moves finished MP4s.

AMD note: the ComfyUI/Horde video stacks are CUDA-first; AMD is "not currently
well supported" per the research. Workers are NVIDIA/CUDA nodes.
