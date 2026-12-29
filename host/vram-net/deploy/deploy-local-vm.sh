#!/usr/bin/env bash
# deploy-local-vm.sh — stage a VRAM-net node config for a local VM.
#
# Usage: deploy-local-vm.sh <node-name> <target-host> [--go]
#
#   <node-name>   per-node hostname, e.g. vram-master, vram-worker-1
#   <target-host> host that will run the VM (informational in this
#                 step — nothing is contacted)
#
# DRY-RUN by default: echoes exactly what it would do and changes
# nothing. With --go it renders the per-node autoinstall user-data +
# meta-data into build/<node-name>/ and validates the YAML. It does
# NOT create or start any VM in this build step, and NEVER touches
# the canon netplan.
#
# Idempotent: re-running produces the same staged files.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
SRC_DATA="${ROOT_DIR}/autoinstall/user-data"
SRC_META="${ROOT_DIR}/autoinstall/meta-data"

NODE_NAME="${1:-}"
TARGET_HOST="${2:-}"
GO=0
for arg in "$@"; do
  [[ "${arg}" == "--go" ]] && GO=1
done

if [[ -z "${NODE_NAME}" || -z "${TARGET_HOST}" ]]; then
  echo "usage: $0 <node-name> <target-host> [--go]" >&2
  exit 2
fi

OUT_DIR="${ROOT_DIR}/build/${NODE_NAME}"

echo "[local-vm] node=${NODE_NAME} host=${TARGET_HOST}"
echo "[local-vm] sources: ${SRC_DATA}, ${SRC_META}"
echo "[local-vm] staged output dir: ${OUT_DIR}"

if [[ "${GO}" -ne 1 ]]; then
  echo "[local-vm] DRY-RUN — would render autoinstall user-data + meta-data with hostname '${NODE_NAME}'"
  echo "[local-vm] DRY-RUN — would validate the rendered YAML (python3 yaml.safe_load)"
  echo "[local-vm] DRY-RUN — would print (not run) the ISO/virt-install step for host '${TARGET_HOST}'"
  echo "[local-vm] re-run with --go to stage the rendered config locally"
  exit 0
fi

mkdir -p "${OUT_DIR}"
# Deterministic renders -> idempotent.
sed "s/__HOSTNAME__/${NODE_NAME}/g" "${SRC_DATA}" > "${OUT_DIR}/user-data.tmp"
mv "${OUT_DIR}/user-data.tmp" "${OUT_DIR}/user-data"
sed "s/__HOSTNAME__/${NODE_NAME}/g" "${SRC_META}" > "${OUT_DIR}/meta-data.tmp"
mv "${OUT_DIR}/meta-data.tmp" "${OUT_DIR}/meta-data"
python3 -c "import yaml,sys; yaml.safe_load(open(sys.argv[1])); yaml.safe_load(open(sys.argv[2]))" \
  "${OUT_DIR}/user-data" "${OUT_DIR}/meta-data"
echo "[local-vm] rendered + validated: ${OUT_DIR}/user-data, ${OUT_DIR}/meta-data"
echo "[local-vm] next step (manual, later build step): build an autoinstall ISO from this"
echo "[local-vm] directory and boot it on '${TARGET_HOST}'. Not performed by this script."
