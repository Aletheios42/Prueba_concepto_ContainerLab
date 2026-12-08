#!/usr/bin/env bash
# Imagen Debian 13 del curso, construida con el Dockerfile del repositorio.
source "${PROVISION_DIR:-/vagrant/provision}/lib.sh"

ctx="$REPO_DIR/images/debian13"
[ -f "$ctx/Dockerfile" ] || die "No existe $ctx/Dockerfile"

# La caché de capas hace la repetición barata y propaga cambios del Dockerfile.
log "Construyendo $DEBIAN_IMAGE_TAG"
retry docker build -t "$DEBIAN_IMAGE_TAG" "$ctx"
image_exists "$DEBIAN_IMAGE_TAG" || die "Imagen $DEBIAN_IMAGE_TAG ausente"
log "OK"
