# Burst platforms — verified free-tier facts

What the two burst-worker platforms actually offer, checked against the
platforms' **own** pages on **2026-12-29**. Every fact below is marked
**VERIFIED** (stated on an official page, cited) or **UNVERIFIED** (widely
reported elsewhere but *not* stated on an official page we could open — do
not plan around it until confirmed).

> **Read the terms findings (§3) before running anything.** The Colab free
> tier's published restrictions cut directly against the burst-worker
> pattern; Kaggle's published docs do not. That asymmetry is the single
> most important fact in this file.

---

## 1. Google Colab — free tier

Source: Colab FAQ, https://research.google.com/colaboratory/faq.html
(opened 2026-12-29).

| Fact | Status |
|---|---|
| Colab is free of charge and provides access to GPUs and TPUs | **VERIFIED** — "Colab is a hosted Jupyter Notebook service … provides free of charge access to computing resources, including GPUs and TPUs." |
| Free-tier GPU model | **UNVERIFIED** — the FAQ refuses to name one: "The types of GPUs and TPUs that are available in Colab vary over time." The T4 is what free runtimes are commonly assigned (per third-party guides and Colab's own plan materials), but the FAQ itself does not promise it. |
| Free-tier GPU VRAM | **UNVERIFIED** — follows from the above. (A T4 carries 16 GB per NVIDIA's spec sheet; that is NVIDIA's document, not Google's, and the assignment itself is unconfirmed.) |
| Session length | **VERIFIED** — "In the version of Colab that is free of charge notebooks can run for at most 12 hours, depending on availability and your usage patterns." |
| Idle timeout | **VERIFIED that one exists; duration UNVERIFIED** — "Runtimes will time out if you are idle." Google: "idle timeout periods, maximum VM lifetime, GPU types available, and other factors vary over time. Colab does not publish these limits." The "90 minutes" figure repeated across the web is *not* a Google number. |
| Daily / weekly GPU quota | **UNVERIFIED** — no quota is published. Limits are "dynamic … and sometimes fluctuate"; resources are "not guaranteed and not unlimited." |
| VM persistence | **VERIFIED** — "Virtual machines are deleted when idle for a while, and have a maximum lifetime enforced by the Colab service." Nothing on the runtime survives the session. |
| Background execution | **VERIFIED — not a free-tier feature.** Background execution is listed among the benefits of *paid* Google AI plans ("additional capabilities such as background execution"). Free runtimes are for interactive compute: "Colab prioritizes interactive compute." |

## 2. Kaggle Notebooks — free tier

Sources: Kaggle Notebooks documentation,
https://www.kaggle.com/docs/notebooks (Technical Specifications section),
and Kaggle's GPU usage page, https://www.kaggle.com/docs/efficient-gpu-usage
(both opened 2026-12-29).

| Fact | Status |
|---|---|
| GPU options | **VERIFIED** — docs list two: **P100** (1× Nvidia Tesla P100, 4 CPU cores, 29 GB RAM) and **T4 x2** (2× Nvidia Tesla T4 GPUs, 4 CPU cores, 29 GB RAM). |
| GPU VRAM | **UNVERIFIED** — Kaggle's docs pages do not state per-GPU memory. (Third parties cite a Kaggle staff announcement that each T4 has 16 GB; not confirmed on the docs pages opened.) |
| P100 still offered? | **UNVERIFIED / docs may be stale** — the docs page opened 2026-12-29 still lists the P100. Third-party reports say Kaggle retired it on 2026-09-15 and P100 requests now land on T4 x2; the retirement announcement itself was not opened for this check. |
| Weekly GPU quota | **VERIFIED** — "You can use up to a quota limit per week of GPU. The quota resets weekly and is 30 hours or sometimes higher depending on demand and resources." (GPU usage page.) |
| Session length | **VERIFIED** — "12 hours execution time for CPU and GPU notebook sessions and 9 hours for TPU notebook sessions." A Save & Run All batch run must also finish inside that cap. |
| Idle timeout | **VERIFIED, but Kaggle's own pages disagree** — the Notebooks doc says an interactive session ends after **20 minutes** with no edit or execution; the GPU usage page says interactive sessions "remain active until they reach the 60 minute idle timeout limit." Plan against the shorter figure (20 min). |
| Saved disk | **VERIFIED** — 20 GB auto-saved at `/kaggle/working`; everything outside it is scratch and dies with the session. |
| Batch / unattended runs | **VERIFIED — officially supported.** "Save & Run All" creates a fresh session and runs the notebook top to bottom (the old "Commit" behaviour), and the GPU usage page explicitly recommends the Kaggle API "to avoid interactive sessions entirely" by pushing a new notebook version. |
| TPU quota (20 h/week) | **UNVERIFIED** — not stated on the pages opened; it is attributed elsewhere to Kaggle's TPU doc page, which was not opened for this check. |
| Phone verification for GPU access | **UNVERIFIED** — reported by third parties citing Kaggle staff; not stated on the docs pages opened. |

## 3. Terms that bear on the burst-worker pattern

### Colab — free tier restrictions (VERIFIED, FAQ, "Which activities are restricted in Colab?")

Disallowed on **all** managed runtimes, free or paid:

- file hosting, media serving, or other web service offerings not related to interactive compute with Colab
- connecting to remote proxies; mining cryptocurrency; password cracking; denial-of-service attacks
- using multiple accounts to work around access or resource usage restrictions
- creating deepfakes
- containerisation to circumvent anti-abuse policies

Disallowed on **free-of-charge runtimes without a positive compute-unit
balance**, terminable "at any time without warning":

- **remote control such as SSH shells, remote desktops**
- **bypassing the notebook UI to interact primarily via a web UI**
- chess training
- **running distributed computing workers**

And the FAQ's termination note, verbatim in substance: free-tier users
"commonly experience runtime terminations when attempting to bypass the
notebook UI and using a web UI on a Colab managed runtime for content
generation."

**What that means for this lane, stated plainly:** a burst worker is, by
definition, a distributed computing worker, and ComfyUI is normally driven
through a web UI — the two named free-tier prohibitions. Driving ComfyUI
purely through its HTTP API from notebook cells is still a distributed
worker pulling jobs from an external queue. On a *paid* Colab plan with a
positive compute-unit balance the FAQ says these specific restrictions are
removed; on the free tier they are published policy. This document records
the policy; whether and how the lane is used on Colab is Geoffrey's call,
not something this kit decides quietly.

### Kaggle — what the docs say (and don't)

- No equivalent prohibition on distributed workers, remote queues, or
  web UIs appears in the Kaggle docs pages opened for this check. GPU use
  "is subject to Kaggle's Terms of Use and other applicable policies"
  (per the Colab-link promotion terms in the Notebooks doc) — the general
  Terms themselves were not reviewed here, so this is **not** a clean bill
  of health, only the absence of a named ban in the docs.
- Unattended execution is a first-class feature (Save & Run All batch
  sessions; Kaggle API pushes), which is exactly the shape a burst worker
  needs: start, run one job to completion, end.
- The weekly 30-hour GPU quota is the real budget: at ~4–9 minutes per
  short clip (MODELS.md), one account's free week is on the order of a few
  hundred short clips, minus setup time per session. Burst capacity is
  *opportunistic overflow*, never a committed tier.

## 4. Bottom line for the lane

| | Colab free | Kaggle free |
|---|---|---|
| GPU | 1 GPU, model unpublished (T4 commonly assigned — UNVERIFIED) | T4 x2 (2 GPUs) per docs; P100 also listed |
| VRAM planning figure | 16 GB *if* T4 (UNVERIFIED) | 16 GB per T4 (UNVERIFIED from docs) |
| Session cap | 12 h | 12 h |
| Quota | unpublished, dynamic | ~30 GPU-hours/week, resets weekly |
| Unattended run | not a free feature; interactive-first | officially supported (Save & Run All / API) |
| Distributed-worker terms | **prohibited on free tier** | no named ban in docs opened |
| Fit for burst lane | **terms-blocked on free tier** (paid balance removes the named restrictions) | fits, within the weekly quota |

Either way, a burst session is a *worker*: it holds no state worth saving,
and everything in `burst-worker.md` is written so the session can die at
any moment without the net noticing.
