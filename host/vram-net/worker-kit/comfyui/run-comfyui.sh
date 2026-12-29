#!/usr/bin/env bash
# run-comfyui.sh — launch a headless ComfyUI worker node in API/server mode.
#
# Part of the VRAM-net worker kit. The worker runs ONE ComfyUI instance bound
# to localhost (or the trusted LAN) only: ComfyUI has NO authentication, so it
# must never be exposed to the public internet (research report §4c).
#
# Dispatch is whole-job only: the dispatch client (../dispatch/worker_client.py)
# POSTs one workflow to /prompt, polls /history/{prompt_id}, then bakes the
# result to MP4 with FFmpeg. One job in flight per GPU — see MODELS.md.
#
# Configuration (environment variables):
#   COMFYUI_DIR    Path to the ComfyUI checkout.        Default: /opt/comfyui
#   COMFYUI_PORT   Port ComfyUI listens on.             Default: 8188
#   COMFYUI_LISTEN Address to bind. Keep 127.0.0.1 (or a private LAN IP).
#                                                       Default: 127.0.0.1
#   VRAM_MODE      normal | med | low — selects the VRAM flag set below.
#                                                       Default: normal
#   PYTHON_BIN     Python interpreter for ComfyUI.      Default: python3
#
# Low-VRAM flags (VRAM_MODE=med|low) — what they do:
#   --lowvram              Load the model in pieces and aggressively offload to
#                          system RAM. The big lever for 8 GB cards (Wan 2.1-1.3B,
#                          LTX-Video 2B). Costs speed.
#   --medvram              Middle setting (only meaningful on older ComfyUI;
#                          newer builds fold this into --lowvram behaviour).
#   --cpu-vae              Run VAE decode on CPU. Video VAE decode is a VRAM
#                          spike at the END of a job — this moves the spike off
#                          the GPU so a job that sampled fine doesn't OOM on decode.
#   --disable-smart-memory Force ComfyUI to unload models to RAM whenever
#                          possible instead of caching in VRAM. Slower between
#                          jobs, safer on small cards.
#   (Pair with FP8 / GGUF-quantised model files where available — quantisation
#   is a model-file choice, not a launch flag. See MODELS.md for per-model
#   practical VRAM figures with offload/quantisation applied.)

set -euo pipefail

COMFYUI_DIR="${COMFYUI_DIR:-/opt/comfyui}"
COMFYUI_PORT="${COMFYUI_PORT:-8188}"
COMFYUI_LISTEN="${COMFYUI_LISTEN:-127.0.0.1}"
VRAM_MODE="${VRAM_MODE:-normal}"
PYTHON_BIN="${PYTHON_BIN:-python3}"

FLAGS=(--listen "$COMFYUI_LISTEN" --port "$COMFYUI_PORT")

case "$VRAM_MODE" in
  normal)
    # Full VRAM available (24 GB class). No offload flags; fastest path.
    ;;
  med)
    FLAGS+=(--lowvram)
    ;;
  low)
    # 8 GB class cards: offload hard, decode VAE on CPU, don't cache in VRAM.
    FLAGS+=(--lowvram --cpu-vae --disable-smart-memory)
    ;;
  *)
    echo "run-comfyui.sh: unknown VRAM_MODE '$VRAM_MODE' (want normal|med|low)" >&2
    exit 2
    ;;
esac

if [[ ! -f "$COMFYUI_DIR/main.py" ]]; then
  echo "run-comfyui.sh: no ComfyUI checkout at $COMFYUI_DIR (set COMFYUI_DIR)" >&2
  exit 1
fi

cd "$COMFYUI_DIR"
echo "run-comfyui.sh: ComfyUI on http://$COMFYUI_LISTEN:$COMFYUI_PORT (VRAM_MODE=$VRAM_MODE)"
exec "$PYTHON_BIN" main.py "${FLAGS[@]}"
