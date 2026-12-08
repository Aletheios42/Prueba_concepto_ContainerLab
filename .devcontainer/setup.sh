#!/usr/bin/env bash
# Provisionamiento para GitHub Codespaces / devcontainer (reutiliza provision/).
set -Eeuo pipefail
export REPO_DIR="$PWD" TARGET_USER="${SUDO_USER:-vscode}" PROVISION_DIR="$PWD/provision"
for s in 01-base 02-docker 03-containerlab 04-image-debian 05-image-openwrt 06-image-sonic 07-environment; do
  bash "$PROVISION_DIR/$s.sh"
done
# /dev/kvm llega con permisos de grupo ajeno al usuario del contenedor.
[ -c /dev/kvm ] && chmod 666 /dev/kvm
bash scripts/check-environment.sh || echo "Revisa los fallos anteriores."
