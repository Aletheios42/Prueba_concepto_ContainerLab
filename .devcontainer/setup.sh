#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROVISION_DIR="$ROOT/provision"

log() {
    printf '\n[netlab-codespaces] %s\n' "$*"
}

die() {
    printf '[netlab-codespaces] ERROR: %s\n' "$*" >&2
    exit 1
}

[[ "$(id -u)" -eq 0 ]] || die "Ejecuta este script con sudo."
[[ "$(uname -m)" == "x86_64" ]] || die "Se requiere arquitectura x86_64."

export REPO_DIR="$ROOT"
export PROVISION_DIR
export SKIP_DISK_GROW=1
export DOCKER_ID=debian
export TARGET_USER="${SUDO_USER:-${_REMOTE_USER:-vscode}}"
export NETLAB_PROFILE=codespaces

[[ -d "$PROVISION_DIR" ]] || die "No existe $PROVISION_DIR"

run_provision() {
    local script="$1"
    log "Ejecutando $script"
    bash "$PROVISION_DIR/$script.sh"
}

log "Comprobando Docker Engine de Codespaces"

command -v docker >/dev/null 2>&1 ||
    die "Docker CLI no está instalado."

docker info >/dev/null 2>&1 ||
    die "El daemon Docker no responde. Comprueba Docker Outside of Docker."

log "Docker disponible: $(docker --version)"

run_provision 01-base
run_provision 02-docker
run_provision 03-containerlab
run_provision 04-image-debian
run_provision 07-environment

log "Comprobando Containerlab"
containerlab version

log "Comprobando imagen Debian"
docker image inspect netlab-debian13:local >/dev/null

log "Instalación básica terminada."
log "Ejecuta: ./netlab check"
log "Prueba:  ./netlab deploy 01"
