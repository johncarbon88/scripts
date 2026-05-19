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

NVM_VERSION="v0.40.4"
NODE_VERSION="${NODE_VERSION:-lts/*}"

log "Installing nvm prerequisites"
$SUDO apt-get update
$SUDO apt-get install -y curl git ca-certificates

log "Installing nvm ${NVM_VERSION}"
curl -o- "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh" | bash

export NVM_DIR="$HOME/.nvm"

# shellcheck disable=SC1091
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"

log "Installing Node.js ${NODE_VERSION}"
nvm install "$NODE_VERSION"
nvm alias default "$NODE_VERSION"
nvm use default

log "Enabling pnpm through corepack"
corepack enable

log "Verifying Node.js installation"
node --version
npm --version
corepack --version

log "nvm and Node.js installation completed"