
#!/usr/bin/env bash
# Despliega y destruye topologías comprobando que todos los nodos arrancan
# y que cada enlace crea su interfaz.
# Uso: scripts/smoke-test.sh [--linux|--all|NN ...]
set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

[ -r /etc/netlab/images.env ] && {
  set -a
  . /etc/netlab/images.env
  set +a
}

sel=("$@")
[ ${#sel[@]} -eq 0 ] && sel=(--linux)

labs=()

lab_num() {
  local n="${1#ex}"

  [[ "$n" =~ ^[0-9]{1,2}$ ]] || {
    echo "Número de ejercicio inválido: $1" >&2
    return 1
  }

  printf '%02d' "$((10#$n))"
}

case "${sel[0]}" in
  --linux)
    shopt -s nullglob
    for f in "$ROOT"/ex*/lab_*.clab.yaml; do
      grep -qE 'kind: (openwrt|sonic-vs)' "$f" ||
        labs+=("$f")
    done
    shopt -u nullglob
    ;;

  --all)
    shopt -s nullglob
    labs=("$ROOT"/ex*/lab_*.clab.yaml)
    shopt -u nullglob
    ;;

  *)
    for n in "${sel[@]}"; do
      nn="$(lab_num "$n")" || exit 1
      f="$ROOT/ex$nn/lab_$nn.clab.yaml"

      [ -f "$f" ] || {
        echo "No existe la topología: $f" >&2
        exit 1
      }

      labs+=("$f")
    done
    ;;
esac

pass=0
failed=()

for f in "${labs[@]}"; do
  name="$(awk '/^name:/ {print $2; exit}' "$f")"
  echo "== $name"

  if ! containerlab deploy -t "$f" --reconfigure >/dev/null 2>&1; then
    failed+=("$name:deploy")
    containerlab destroy -t "$f" --cleanup >/dev/null 2>&1
    continue
  fi

  bad=""

  while read -r c; do
    [ "$(docker inspect -f '{{.State.Running}}' "$c")" = true ] ||
      bad+=" $c(no-running)"

    if [ "$(docker inspect -f '{{index .Config.Labels "clab-node-kind"}}' "$c")" = linux ]; then
      docker exec "$c" ip -br link show eth1 >/dev/null 2>&1 ||
        bad+=" $c(sin-eth1)"
    fi
  done < <(
    docker ps -a \
      --filter "label=containerlab=$name" \
      --format '{{.Names}}'
  )

  containerlab destroy -t "$f" --cleanup >/dev/null 2>&1

  if [ -z "$bad" ]; then
    echo "   OK"
    pass=$((pass + 1))
  else
    echo "   FAIL:$bad"
    failed+=("$name")
  fi
done

echo
echo "Correctos: $pass / ${#labs[@]}"

[ ${#failed[@]} -eq 0 ] || {
  echo "Fallidos: ${failed[*]}"
  exit 1
}

