#!/usr/bin/env bash
# SONiC VS para Containerlab (kind: sonic-vs).
# Artefacto necesario: target/docker-sonic-vs.gz (imagen de CONTENEDOR).
# NO es sonic-vs.img.gz (disco de máquina virtual, para kind: sonic-vm).
source "${PROVISION_DIR:-/vagrant/provision}/lib.sh"

if image_exists "$SONIC_VS_IMAGE_TAG"; then
  log "$SONIC_VS_IMAGE_TAG ya existe"
  exit 0
fi

tarball=""
if [ -s "$SONIC_VS_LOCAL_FILE" ]; then
  tarball="$SONIC_VS_LOCAL_FILE"
  log "Usando artefacto local $tarball"
else
  if [ -z "$SONIC_VS_URL" ]; then
    SONIC_VS_URL="https://sonic-build.azurewebsites.net/api/sonic/artifacts?branchName=${SONIC_BRANCH}&platform=vs&target=target%2Fdocker-sonic-vs.gz"
    [ -n "$SONIC_BUILD_ID" ] && SONIC_VS_URL+="&buildId=${SONIC_BUILD_ID}"
  fi
  tarball="$BUILD_DIR/docker-sonic-vs.gz"
  log "Descargando docker-sonic-vs.gz (rama $SONIC_BRANCH, build ${SONIC_BUILD_ID:-último correcto})"
  retry curl -fL --retry 3 -o "$tarball.part" "$SONIC_VS_URL" \
    || die "Descarga fallida. Descarga manualmente target/docker-sonic-vs.gz y colócalo en artifacts/ (ver README)."
  mv "$tarball.part" "$tarball"
fi

if [ -n "$SONIC_VS_SHA256" ]; then
  echo "$SONIC_VS_SHA256  $tarball" | sha256sum -c - || die "SHA-256 de $tarball incorrecto"
fi
log "SHA-256: $(sha256sum "$tarball" | awk '{print $1}')"

# Validación: debe ser una imagen de contenedor, no un disco de VM.
gzip -t "$tarball" 2>/dev/null || die "$tarball no es un gzip válido"
tar -tzf "$tarball" manifest.json >/dev/null 2>&1 \
  || die "$tarball no es una imagen Docker (¿es sonic-vs.img.gz, el disco de VM?)"

out="$(docker load -i "$tarball")"
echo "$out"
loaded="$(printf '%s\n' "$out" | sed -n 's/^Loaded image: //p' | tail -n1)"
[ -n "$loaded" ] || die "docker load no informó de ninguna imagen"
docker tag "$loaded" "$SONIC_VS_IMAGE_TAG"
# Etiqueta que espera la definición por defecto de netlab/clab (opcional).
docker tag "$loaded" docker-sonic-vs:latest 2>/dev/null || true

image_exists "$SONIC_VS_IMAGE_TAG" || die "Imagen $SONIC_VS_IMAGE_TAG ausente"
log "Versión SONiC:"
docker run --rm --entrypoint cat "$SONIC_VS_IMAGE_TAG" /etc/sonic/sonic_version.yml 2>/dev/null | sed 's/^/    /' || true
rm -f "$BUILD_DIR/docker-sonic-vs.gz"
log "OK"
