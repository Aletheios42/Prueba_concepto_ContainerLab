#!/usr/bin/env bash
# Containerlab: .deb de GitHub Releases con verificación SHA-256.
source "${PROVISION_DIR:-/vagrant/provision}/lib.sh"

installed="$(dpkg-query -W -f='${Version}' containerlab 2>/dev/null || true)"
if [ "$installed" = "$CLAB_VERSION" ]; then
  log "Containerlab $installed ya instalado"
else
  base="https://github.com/srl-labs/containerlab/releases/download/v${CLAB_VERSION}"
  deb="containerlab_${CLAB_VERSION}_linux_amd64.deb"
  cd "$BUILD_DIR" || exit 1
  retry curl -fsSL -o "$deb" "$base/$deb"
  retry curl -fsSL -o clab-checksums.txt "$base/checksums.txt"
  expected="$(awk -v f="$deb" '$2 == f {print $1}' clab-checksums.txt)"
  [ -n "$expected" ] || die "Sin checksum para $deb"
  echo "$expected  $deb" | sha256sum -c - || die "Checksum de $deb incorrecto"
  apt-get install -y -qq "./$deb"
fi

# Grupo clab_admins (lo crea el paquete; se garantiza por idempotencia).
getent group clab_admins >/dev/null || groupadd clab_admins
usermod -aG clab_admins "$TARGET_USER"

containerlab version | sed 's/^/    /'
# Confirmar que reconoce los kinds usados por los ejercicios.
install -d -m 0755 /etc/bash_completion.d
containerlab completion bash > /etc/bash_completion.d/containerlab
chmod 0644 /etc/bash_completion.d/containerlab
log "Completions de Bash instaladas para Containerlab"
log "OK"
