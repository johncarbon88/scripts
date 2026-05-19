#!/usr/bin/env bash
set -euo pipefail

log() {
  printf '[%s] %s\n' "$(date -Is)" "$*"
}

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
  SUDO="sudo"
fi

export DEBIAN_FRONTEND=noninteractive

log "Checking OS"
if [ ! -f /etc/os-release ]; then
  echo "Cannot find /etc/os-release" >&2
  exit 1
fi

. /etc/os-release

if [ "${ID:-}" != "ubuntu" ] && [ "${ID:-}" != "debian" ]; then
  echo "This script is intended for Ubuntu/Debian, found: ${ID:-unknown}" >&2
  exit 1
fi

log "Installing Cloudflare package keyring"
$SUDO mkdir -p --mode=0755 /usr/share/keyrings
curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | $SUDO tee /usr/share/keyrings/cloudflare-main.gpg >/dev/null

log "Adding cloudflared apt repository"
echo "deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared any main" | $SUDO tee /etc/apt/sources.list.d/cloudflared.list

log "Installing cloudflared"
$SUDO apt-get update
$SUDO apt-get install -y cloudflared

log "Verifying cloudflared installation"
cloudflared --version

log "cloudflared installation completed"