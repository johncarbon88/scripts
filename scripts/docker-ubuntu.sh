#!/usr/bin/env bash
set -euo pipefail

log() {
  printf '[%s] %s\n' "$(date -Is)" "$*"
}

if [ -f /etc/os-release ]; then
  . /etc/os-release
else
  echo "Cannot find /etc/os-release" >&2
  exit 1
fi

if [ "${ID:-}" != "ubuntu" ]; then
  echo "This script is intended for Ubuntu, found: ${ID:-unknown}" >&2
  exit 1
fi

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
  SUDO="sudo"
fi

export DEBIAN_FRONTEND=noninteractive

log "Installing Docker apt prerequisites"
$SUDO apt update
$SUDO apt install -y ca-certificates curl

log "Adding Docker apt keyring"
$SUDO install -m 0755 -d /etc/apt/keyrings
$SUDO curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
$SUDO chmod a+r /etc/apt/keyrings/docker.asc

log "Adding Docker apt repository"
$SUDO tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

log "Installing Docker packages"
$SUDO apt update
$SUDO apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

log "Enabling Docker service"
$SUDO systemctl enable --now docker

if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
  log "Adding ${SUDO_USER} to docker group"
  $SUDO usermod -aG docker "$SUDO_USER"
fi

log "Verifying Docker installation"
$SUDO docker version
$SUDO docker compose version

log "Docker installation completed"