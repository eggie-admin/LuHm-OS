#!/usr/bin/env bash
# LuHm-OS canon stack provisioning — Ubuntu 26 LTS Minimal Server target
# Geoffrey's spec (Dec 10 exam, reaffirmed Dec 13): Ubuntu 26 LTS Minimal Server
# + NGINX + MariaDB + Python + SQL + PowerDNS + Blender + GIMP + FFmpeg.
#
# Run as root on the TARGET host (cockpit / cloud GPU box). Re-runnable.
# Fail-closed law: a wrong OS or a missing pinned Blender is a hard stop,
# never a silent substitution — unknown does not become green.
#
# Pinned Blender 4.3.2 is installed from a staged tarball, NOT the distro
# package. Stage one of these before running (e.g. from Drive / the bench):
#   /srv/luhm-installers/blender-4.3.2-linux-x64.tar.xz
#   /srv/luhm-installers/blender43.tar.xz
# or set BLENDER_TARBALL=/path/to/tarball.
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "ERROR: run as root on the target host." >&2
  exit 1
fi

# shellcheck disable=SC1091
. /etc/os-release
if [[ ${ID:-} != "ubuntu" || ${VERSION_ID:-} != "26.04" ]]; then
  echo "ERROR: target spec is Ubuntu 26.04 LTS Minimal Server; this host is ${PRETTY_NAME:-unknown}." >&2
  echo "Do not provision the canon stack onto a different OS and call it green." >&2
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y \
  nginx \
  mariadb-server \
  pdns-server pdns-backend-sqlite3 \
  python3 python3-pip python3-venv \
  sqlite3 \
  ffmpeg \
  gimp \
  git curl ca-certificates xz-utils

# --- Pinned Blender 4.3.2 ---
BLENDER_TARBALL=${BLENDER_TARBALL:-}
if [[ -z ${BLENDER_TARBALL} ]]; then
  for candidate in \
    /srv/luhm-installers/blender-4.3.2-linux-x64.tar.xz \
    /srv/luhm-installers/blender43.tar.xz; do
    if [[ -f ${candidate} ]]; then
      BLENDER_TARBALL=${candidate}
      break
    fi
  done
fi
if [[ -z ${BLENDER_TARBALL} || ! -f ${BLENDER_TARBALL} ]]; then
  echo "ERROR: pinned Blender 4.3.2 tarball not staged." >&2
  echo "Stage blender-4.3.2-linux-x64.tar.xz under /srv/luhm-installers/ or set BLENDER_TARBALL." >&2
  exit 1
fi
rm -rf /opt/blender-4.3.2-linux-x64
tar -xJf "${BLENDER_TARBALL}" -C /opt
ln -sfn /opt/blender-4.3.2-linux-x64/blender /usr/local/bin/blender

systemctl enable --now nginx mariadb pdns

echo "--- versions (the green proof) ---"
nginx -v
mariadb --version
pdns_server --version 2>/dev/null | head -1 || true
python3 --version
sqlite3 --version | awk '{print "SQLite " $1}'
ffmpeg -version | head -1
gimp --version
blender --version | head -1
if [[ $(blender --version | head -1) != "Blender 4.3.2" ]]; then
  echo "ERROR: Blender pin failed — expected 4.3.2." >&2
  exit 1
fi
curl -fsS http://127.0.0.1/ >/dev/null && echo "NGINX localhost: OK"
echo "Canon stack provisioned on Ubuntu 26.04 LTS: NGINX + MariaDB + PowerDNS + Python/SQL + FFmpeg + GIMP + Blender 4.3.2 (pinned)."
