#!/usr/bin/env bash
# Envoltorio de Vagrant que elige el perfil según el entorno.
# Uso: scripts/vagrant.sh up | ssh | halt | provision | destroy -f ...
# Perfil forzado: NETLAB_PROFILE=42|native scripts/vagrant.sh up
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

profile="${NETLAB_PROFILE:-}"
if [ -z "$profile" ]; then
  if [ -n "${CODESPACES:-}" ]; then profile=codespaces
  elif [ -d "$HOME/goinfre" ]; then profile=42
  else profile=native; fi
fi

case "$profile" in
  codespaces)
    echo "Codespaces: no se usa Vagrant. El devcontainer ya provisiona el entorno (.devcontainer/setup.sh)."
    echo "Para repetirlo: sudo bash .devcontainer/setup.sh"
    exit 0 ;;
  42)
    # Sin sudo, home de 3 GB: todo en goinfre y VM pequeña.
    export VAGRANT_HOME="$HOME/goinfre/vagrant.d"
    export VAGRANT_DEFAULT_PROVIDER=virtualbox
    export VM_CPUS="${VM_CPUS:-2}" VM_MEMORY_MB="${VM_MEMORY_MB:-4096}" VM_DISK_GB="${VM_DISK_GB:-30}"
    mkdir -p "$HOME/goinfre/VMs" "$VAGRANT_HOME"
    VBoxManage setproperty machinefolder "$HOME/goinfre/VMs" ;;
  native)
    echo "Linux nativo: no necesita Vagrant. Ejecuta scripts/install-native.sh"
    exit 0 ;;
  *) echo "Perfil desconocido: $profile" >&2; exit 1 ;;
esac

echo "[perfil: $profile | proveedor: ${VAGRANT_DEFAULT_PROVIDER} | ${VM_CPUS} vCPU, ${VM_MEMORY_MB} MB, ${VM_DISK_GB} GB]" >&2
exec vagrant "$@"
