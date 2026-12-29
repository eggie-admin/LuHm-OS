#!/usr/bin/env bash
# deploy-oracle.sh — stage a VRAM-net node config for an Oracle Cloud VM.
#
# Usage: deploy-oracle.sh <node-name> <target-label> [--go]
#
#   <node-name>    per-node hostname, e.g. vram-master, vram-worker-1
#   <target-label> free-form label for the intended OCI target
#                  (compartment / instance name — informational only)
#
# DRY-RUN by default: echoes exactly what it would do and changes
# nothing. With --go it renders the per-node cloud-init config into
# build/<node-name>/ and validates it. It NEVER logs in to Oracle,
# NEVER creates a VM, and NEVER touches the canon netplan — the only
# human gate in this whole build is the OCI console API-key paste,
# which happens outside this script (standing law).
#
# Idempotent: re-running produces the same staged files.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
SRC="${ROOT_DIR}/cloud-init/user-data"

NODE_NAME="${1:-}"
TARGET_LABEL="${2:-}"
GO=0
for arg in "$@"; do
  [[ "${arg}" == "--go" ]] && GO=1
done

if [[ -z "${NODE_NAME}" || -z "${TARGET_LABEL}" ]]; then
  echo "usage: $0 <node-name> <target-label> [--go]" >&2
  exit 2
fi

OUT_DIR="${ROOT_DIR}/build/${NODE_NAME}"
OUT_FILE="${OUT_DIR}/user-data"

echo "[oracle] node=${NODE_NAME} target=${TARGET_LABEL}"
echo "[oracle] source config: ${SRC}"
echo "[oracle] staged output: ${OUT_FILE}"

if [[ "${GO}" -ne 1 ]]; then
  echo "[oracle] DRY-RUN — would render cloud-init user-data with hostname '${NODE_NAME}'"
  echo "[oracle] DRY-RUN — would validate the rendered YAML (python3 yaml.safe_load)"
  echo "[oracle] DRY-RUN — would STOP at the OCI gate: no login, no VM creation from this script"
  echo "[oracle] re-run with --go to stage the rendered config locally"
  exit 0
fi

mkdir -p "${OUT_DIR}"
# Deterministic render -> idempotent.
sed "s/__HOSTNAME__/${NODE_NAME}/g" "${SRC}" > "${OUT_FILE}.tmp"
mv "${OUT_FILE}.tmp" "${OUT_FILE}"
python3 -c "import yaml,sys; yaml.safe_load(open(sys.argv[1]))" "${OUT_FILE}"
echo "[oracle] rendered + validated: ${OUT_FILE}"
echo "[oracle] next step is OUTSIDE this script: OCI console API-key paste (the one human gate),"
echo "[oracle] then instance creation using this user-data. This script performs neither."
