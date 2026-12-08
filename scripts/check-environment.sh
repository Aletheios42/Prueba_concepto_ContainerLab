#!/usr/bin/env bash
# Comprueba los requisitos del entorno.
# Uso: scripts/check-environment.sh
set -u

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE=/etc/netlab/images.env

[ -r "$ENV_FILE" ] && {
    set -a
    . "$ENV_FILE"
    set +a
} 2>/dev/null

DEBIAN_IMAGE="${DEBIAN_IMAGE:-netlab-debian13:local}"
OPENWRT_IMAGE="${OPENWRT_IMAGE:-vrnetlab/openwrt_openwrt:24.10.0}"

CODESPACES_MODE=0
if [ -n "${CODESPACES:-}" ] ||
   [ "${NETLAB_PROFILE:-}" = "codespaces" ]; then
    CODESPACES_MODE=1
fi

CHECK_ALL_IMAGES="${NETLAB_CHECK_ALL_IMAGES:-0}"
REQUIRE_KVM="${NETLAB_REQUIRE_KVM:-0}"

fail=0

ok() {
    printf '  [ OK ] %s\n' "$*"
}

bad() {
    printf '  [FAIL] %s\n' "$*"
    fail=$((fail + 1))
}

check() {
    local description="$1"
    shift

    if "$@" >/dev/null 2>&1; then
        ok "$description"
    else
        bad "$description"
    fi
}

echo "Perfil"

if [ "$CODESPACES_MODE" -eq 1 ]; then
    ok "Codespaces"
else
    ok "Entorno nativo/Vagrant"
fi

echo
echo "Docker"

if command -v docker >/dev/null 2>&1; then
    ok "docker instalado ($(docker --version 2>/dev/null))"
    check "daemon operativo (docker info)" docker info
    check "docker accesible por el usuario actual" docker ps
else
    bad "docker no instalado"
fi

echo
echo "Containerlab"

if command -v containerlab >/dev/null 2>&1; then
    ok "containerlab instalado ($(containerlab version 2>/dev/null | awk '/version:/ {print $2; exit}'))"
else
    bad "containerlab no instalado"
fi

echo
echo "Imágenes"

check "DEBIAN_IMAGE=$DEBIAN_IMAGE" \
    docker image inspect "$DEBIAN_IMAGE"

if [ "$CODESPACES_MODE" -eq 1 ] &&
   [ "$CHECK_ALL_IMAGES" != "1" ]; then

    echo "  [SKIP] OpenWrt: no obligatorio en Codespaces"
    echo "  [SKIP] SONiC: no obligatorio en Codespaces"

else
    if [ -z "${SONIC_VS_IMAGE:-}" ]; then
        bad "SONIC_VS_IMAGE sin definir"
    else
        check "SONIC_VS_IMAGE=$SONIC_VS_IMAGE" \
            docker image inspect "$SONIC_VS_IMAGE"
    fi

    check "OPENWRT_IMAGE=$OPENWRT_IMAGE" \
        docker image inspect "$OPENWRT_IMAGE"
fi

echo
echo "KVM / virtualización anidada"

if [ "$CODESPACES_MODE" -eq 1 ] &&
   [ "$REQUIRE_KVM" != "1" ]; then

    echo "  [SKIP] KVM: no obligatorio para los laboratorios Linux"
    echo "  Para exigirlo: NETLAB_REQUIRE_KVM=1"

else
    if [ -c /dev/kvm ]; then
        ok "/dev/kvm presente"

        if [ -r /dev/kvm ] && [ -w /dev/kvm ]; then
            ok "/dev/kvm accesible"
        else
            bad "/dev/kvm sin permisos para $(id -un)"
        fi
    else
        bad "/dev/kvm ausente"
    fi

    if grep -qE '\b(vmx|svm)\b' /proc/cpuinfo; then
        ok "la CPU virtual expone vmx/svm"
    else
        bad "la CPU virtual no expone vmx/svm"
    fi

    nested=""
    for p in \
        /sys/module/kvm_intel/parameters/nested \
        /sys/module/kvm_amd/parameters/nested
    do
        [ -r "$p" ] && nested="$(cat "$p")"
    done

    case "$nested" in
        Y|y|1)
            ok "módulo KVM con nested activo"
            ;;
        *)
            bad "módulo KVM sin nested activo o no cargado"
            ;;
    esac

    if python3 -I - <<'PY' >/dev/null 2>&1
import fcntl
import os

fd = os.open("/dev/kvm", os.O_RDWR)
assert fcntl.ioctl(fd, 0xAE00) == 12
vm_fd = fcntl.ioctl(fd, 0xAE01, 0)
os.close(vm_fd)
os.close(fd)
PY
    then
        ok "KVM funcional: KVM_CREATE_VM correcto"
    else
        bad "KVM no funcional: KVM_CREATE_VM falló"
    fi
fi

echo
echo "Repositorio"

for f in \
  ex01/lab_01.clab.yaml \
  ex19/lab_19.clab.yaml \
  images/debian13/Dockerfile
do
  check "$f accesible" test -r "$REPO_ROOT/$f"
done

n="$(find "$REPO_ROOT" \
  -mindepth 2 -maxdepth 2 \
  -type f -name 'lab_*.clab.yaml' 2>/dev/null | wc -l)"

if [ "$n" -eq 19 ]; then
  ok "19 topologías .clab.yaml encontradas"
else
  bad "topologías .clab.yaml encontradas: $n (esperadas 19)"
fi

echo

if [ "$fail" -eq 0 ]; then
    echo "Entorno correcto."
else
    echo "$fail comprobación(es) fallida(s)."
fi

exit "$((fail > 0))"
