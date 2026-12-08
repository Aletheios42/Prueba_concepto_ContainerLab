#!/usr/bin/env bash
# Comprueba los requisitos del entorno. Código de salida != 0 si falla alguno.
# Uso: scripts/check-environment.sh
set -u

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE=/etc/netlab/images.env
# Si las variables no están en la sesión (p. ej. sudo), se leen del fichero de provisión.
# shellcheck disable=SC1090
[ -r "$ENV_FILE" ] && { set -a; . "$ENV_FILE"; set +a; } 2>/dev/null
DEBIAN_IMAGE="${DEBIAN_IMAGE:-netlab-debian13:local}"
OPENWRT_IMAGE="${OPENWRT_IMAGE:-vrnetlab/openwrt_openwrt:24.10.0}"

fail=0
ok()   { printf '  [ OK ] %s\n' "$*"; }
bad()  { printf '  [FAIL] %s\n' "$*"; fail=$((fail + 1)); }
check() { local d="$1"; shift; if "$@" >/dev/null 2>&1; then ok "$d"; else bad "$d"; fi; }

echo "Docker"
if command -v docker >/dev/null 2>&1; then
  ok "docker instalado ($(docker --version 2>/dev/null))"
  check "daemon operativo (docker info)" docker info
  check "docker ejecutable sin sudo por el usuario actual" docker ps
else
  bad "docker no instalado"
fi

echo "Containerlab"
if command -v containerlab >/dev/null 2>&1; then
  ok "containerlab instalado ($(containerlab version 2>/dev/null | awk '/version:/ {print $2; exit}'))"
else
  bad "containerlab no instalado"
fi

echo "Imágenes"
if [ -z "${SONIC_VS_IMAGE:-}" ]; then
  bad "SONIC_VS_IMAGE sin definir (cierra y abre la sesión SSH)"
else
  check "SONIC_VS_IMAGE=$SONIC_VS_IMAGE" docker image inspect "$SONIC_VS_IMAGE"
fi
check "DEBIAN_IMAGE=$DEBIAN_IMAGE"  docker image inspect "$DEBIAN_IMAGE"
check "OPENWRT_IMAGE=$OPENWRT_IMAGE" docker image inspect "$OPENWRT_IMAGE"

echo "KVM / virtualización anidada"
if [ -c /dev/kvm ]; then
  ok "/dev/kvm presente"
  if [ -r /dev/kvm ] && [ -w /dev/kvm ]; then ok "/dev/kvm accesible (lectura/escritura)"; else bad "/dev/kvm sin permisos para $(id -un)"; fi
else
  bad "/dev/kvm ausente"
fi
if grep -qE '\b(vmx|svm)\b' /proc/cpuinfo; then
  ok "la CPU virtual expone vmx/svm"
else
  bad "la CPU virtual no expone vmx/svm (¿cpu_mode host-passthrough y nested en el anfitrión?)"
fi
nested=""
for p in /sys/module/kvm_intel/parameters/nested /sys/module/kvm_amd/parameters/nested; do
  [ -r "$p" ] && nested="$(cat "$p")"
done
case "$nested" in
  Y|y|1) ok "módulo kvm con nested activo" ;;
  *)     bad "módulo kvm sin nested activo o no cargado" ;;
esac
# Prueba funcional: ioctl KVM_GET_API_VERSION (=12) y KVM_CREATE_VM sobre /dev/kvm.
if python3 -I - <<'PY' >/dev/null 2>&1
import fcntl, os
fd = os.open("/dev/kvm", os.O_RDWR)
assert fcntl.ioctl(fd, 0xAE00) == 12   # KVM_GET_API_VERSION
os.close(fcntl.ioctl(fd, 0xAE01, 0))   # KVM_CREATE_VM -> fd de la VM
PY
then ok "KVM funcional: KVM_CREATE_VM correcto"; else bad "KVM no funcional: KVM_CREATE_VM falló"; fi

echo "Repositorio"
for f in ex01/lab_01.yaml ex19/lab_19.yaml images/debian13/Dockerfile; do
  check "$f accesible" test -r "$REPO_ROOT/$f"
done
n="$(find "$REPO_ROOT" -maxdepth 2 -name 'lab_*.yaml' 2>/dev/null | wc -l)"
if [ "$n" -eq 19 ]; then ok "19 topologías encontradas"; else bad "topologías encontradas: $n (esperadas 19)"; fi

echo
if [ "$fail" -eq 0 ]; then echo "Entorno correcto."; else echo "$fail comprobación(es) fallida(s)."; fi
exit $((fail > 0))
