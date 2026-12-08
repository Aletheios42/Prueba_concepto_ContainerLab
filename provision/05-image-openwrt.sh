#!/usr/bin/env bash
# OpenWrt para Containerlab (kind: openwrt): imagen vrnetlab construida
# localmente a partir de la imagen oficial x86-64 de openwrt.org.
source "${PROVISION_DIR:-/vagrant/provision}/lib.sh"

if image_exists "$OPENWRT_IMAGE_TAG"; then
  log "$OPENWRT_IMAGE_TAG ya existe"
  exit 0
fi

[ -c /dev/kvm ] || log "AVISO: /dev/kvm ausente; la imagen se construye pero el nodo no arrancará"

src="$BUILD_DIR/vrnetlab"
if [ ! -d "$src/.git" ]; then
  retry git clone --quiet "$VRNETLAB_REPO" "$src"
fi
git -C "$src" fetch --quiet origin "$VRNETLAB_COMMIT" 2>/dev/null || git -C "$src" fetch --quiet origin
git -C "$src" checkout --quiet --force "$VRNETLAB_COMMIT"

work="$src/openwrt"
img="openwrt-${OPENWRT_VERSION}-x86-64-generic-ext4-combined.img"
if [ ! -f "$work/$img" ]; then
  log "Descargando $OPENWRT_IMG_URL"
  retry curl -fsSL -o "$BUILD_DIR/$img.gz" "$OPENWRT_IMG_URL"
  # openwrt.org añade relleno tras el flujo gzip: gunzip devuelve 2 (aviso).
  rc=0; gunzip -c "$BUILD_DIR/$img.gz" > "$BUILD_DIR/$img" || rc=$?
  [ "$rc" -le 2 ] || die "gunzip falló ($rc)"
  got="$(md5sum "$BUILD_DIR/$img" | awk '{print $1}')"
  [ "$got" = "$OPENWRT_IMG_MD5" ] || die "MD5 de $img: $got (esperado $OPENWRT_IMG_MD5)"
  mv "$BUILD_DIR/$img" "$work/$img"
fi

log "Construyendo $OPENWRT_IMAGE_TAG (vrnetlab @ ${VRNETLAB_COMMIT:0:12})"
# `docker-image` evita el `download.py` de vrnetlab (que baja todas las versiones).
make -C "$work" docker-image
image_exists "$OPENWRT_IMAGE_TAG" || die "vrnetlab no produjo $OPENWRT_IMAGE_TAG"
log "OK"
