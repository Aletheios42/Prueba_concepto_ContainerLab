#!/usr/bin/env bash
# Instalación directa en un Linux Debian/Ubuntu con sudo (sin VM ni Vagrant).
# Uso: scripts/install-native.sh   (pide sudo; instala Docker, Containerlab e imágenes)
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[ "$(id -u)" -eq 0 ] && { echo "Ejecuta como usuario normal con sudo, no como root." >&2; exit 1; }
[ "$(uname -m)" = x86_64 ] || { echo "Solo x86-64." >&2; exit 1; }
. /etc/os-release
case "${ID:-}" in debian|ubuntu) ;; *) echo "Solo Debian/Ubuntu (detectado: ${ID:-?})." >&2; exit 1 ;; esac
[ "$ID" = debian ] && DOCKER_ID=debian || DOCKER_ID=ubuntu

sudo env REPO_DIR="$ROOT" TARGET_USER="$USER" PROVISION_DIR="$ROOT/provision" \
  SKIP_DISK_GROW=1 DOCKER_ID="$DOCKER_ID" bash -c '
  for s in 01-base 02-docker 03-containerlab 04-image-debian 05-image-openwrt 06-image-sonic 07-environment; do
    bash "$PROVISION_DIR/$s.sh"
  done'
echo "Cierra y abre la sesión (grupos docker/clab_admins/kvm) y ejecuta: scripts/check-environment.sh"
