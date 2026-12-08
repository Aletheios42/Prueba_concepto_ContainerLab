#!/usr/bin/env bash
# Funciones comunes. Los scripts se ejecutan desde /tmp (Vagrant), por eso se usa PROVISION_DIR.
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive

# shellcheck source=config.env
source "${PROVISION_DIR:-/vagrant/provision}/config.env"

log()  { printf '\033[1;34m[%s]\033[0m %s\n' "$(basename "$0")" "$*"; }
die()  { printf '\033[1;31m[%s] ERROR:\033[0m %s\n' "$(basename "$0")" "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }
image_exists() { docker image inspect "$1" >/dev/null 2>&1; }

# Reintenta un comando (red inestable durante el provisionamiento).
retry() {
  local n=0 max=5 delay=5
  until "$@"; do
    n=$((n + 1))
    [ "$n" -ge "$max" ] && return 1
    log "Reintento $n/$max: $*"
    sleep "$delay"
  done
}

[ "$(id -u)" -eq 0 ] || die "Ejecutar como root."
mkdir -p "$BUILD_DIR"
