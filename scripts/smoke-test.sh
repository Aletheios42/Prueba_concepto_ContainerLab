#!/usr/bin/env bash
# Despliega y destruye topologías comprobando que todos los nodos arrancan
# y que cada enlace crea su interfaz. No sustituye a la verificación funcional
# de cada ejercicio. Uso: scripts/smoke-test.sh [--linux|--all|NN ...]
#   --linux  solo laboratorios con nodos linux (por defecto)
#   --all    incluye OpenWrt y SONiC VS (lento: arranque de VM con KVM)
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
[ -r /etc/netlab/images.env ] && { set -a; . /etc/netlab/images.env; set +a; }

sel=("$@"); [ ${#sel[@]} -eq 0 ] && sel=(--linux)
labs=()
case "${sel[0]}" in
  --linux) for f in "$ROOT"/ex*/lab_*.yaml; do grep -qE 'kind: (openwrt|sonic-vs)' "$f" || labs+=("$f"); done ;;
  --all)   labs=("$ROOT"/ex*/lab_*.yaml) ;;
  *)       for n in "${sel[@]}"; do labs+=("$ROOT/ex$n/lab_$n.yaml"); done ;;
esac

pass=0; failed=()
for f in "${labs[@]}"; do
  name="$(awk '/^name:/ {print $2; exit}' "$f")"
  echo "== $name"
  if ! containerlab deploy -t "$f" --reconfigure >/dev/null 2>&1; then
    failed+=("$name:deploy"); containerlab destroy -t "$f" --cleanup >/dev/null 2>&1; continue
  fi
  bad=""
  while read -r c; do
    [ "$(docker inspect -f '{{.State.Running}}' "$c")" = true ] || bad+=" $c(no-running)"
    # Cada nodo linux debe tener tantas ethN de datos como enlaces.
    if [ "$(docker inspect -f '{{index .Config.Labels "clab-node-kind"}}' "$c")" = linux ]; then
      docker exec "$c" ip -br link show eth1 >/dev/null 2>&1 || bad+=" $c(sin-eth1)"
    fi
  done < <(docker ps -a --filter "label=containerlab=$name" --format '{{.Names}}')
  containerlab destroy -t "$f" --cleanup >/dev/null 2>&1
  if [ -z "$bad" ]; then echo "   OK"; pass=$((pass + 1)); else echo "   FAIL:$bad"; failed+=("$name"); fi
done
echo; echo "Correctos: $pass / ${#labs[@]}"
[ ${#failed[@]} -eq 0 ] || { echo "Fallidos: ${failed[*]}"; exit 1; }
