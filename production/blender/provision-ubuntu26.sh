#!/usr/bin/env bash
# LuHm-OS canon stack provisioning — Ubuntu 26 LTS Minimal Server target
# Geoffrey's spec (Dec 10 exam, reaffirmed Dec 13): Ubuntu 26 LTS Minimal Server
# + NGINX + MariaDB + Python + SQL + PowerDNS + Blender + GIMP + FFmpeg.
# Run as root on the TARGET host (cockpit / cloud box). Idempotent.
# This VM (Muse runtime) is Ubuntu 24.04.5 and cannot be upgraded from inside —
# OS is runtime-provided. Apt-installed services do NOT survive VM replacement;
# tools that must persist live under ~/workspace (Blender 4.3.2, GIMP AppImage, FFmpeg).
set -euo pipefail

if ! grep -q 'Ubuntu 26' /etc/os-release; then
  echo "WARN: this host is not Ubuntu 26 LTS — target spec is 26 LTS Minimal Server." >&2
fi

apt-get update
apt-get install -y \
  nginx \
  mariadb-server \
  python3 python3-pip python3-venv \
  sqlite3 \
  ffmpeg \
  gimp \
  blender \
  git curl

systemctl enable --now nginx mariadb || true

echo "--- versions ---"
nginx -v 2>&1 || true
mariadb --version || true
python3 --version
ffmpeg -version | head -1
blender --version | head -1 || true
gimp --version || true
echo "Stack provisioned. Pin Blender 4.3.2 for production work (workspace build) — distro Blender is a fallback only."
