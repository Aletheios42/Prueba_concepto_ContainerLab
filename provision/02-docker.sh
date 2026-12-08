#!/usr/bin/env bash
# Docker Engine desde el repositorio oficial de Docker para Debian.
source "${PROVISION_DIR:-/vagrant/provision}/lib.sh"

if ! have docker || ! dpkg -s docker-ce >/dev/null 2>&1; then
  log "Instalando Docker Engine"
  install -m 0755 -d /etc/apt/keyrings
  if [ ! -s /etc/apt/keyrings/docker.asc ]; then
    retry curl -fsSL https://download.docker.com/linux/${DOCKER_ID:-debian}/gpg -o /etc/apt/keyrings/docker.asc
    chmod a+r /etc/apt/keyrings/docker.asc
  fi
  codename="$(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")"
  cat > /etc/apt/sources.list.d/docker.sources <<REPO
Types: deb
URIs: https://download.docker.com/linux/${DOCKER_ID:-debian}
Suites: ${codename}
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
REPO
  retry apt-get update -qq
  apt-get install -y -qq docker-ce docker-ce-cli containerd.io \
    docker-buildx-plugin docker-compose-plugin
else
  log "Docker ya instalado"
fi

if [ -d /run/systemd/system ]; then systemctl enable --now docker; fi
usermod -aG docker "$TARGET_USER"

# Esperar al daemon.
for _ in $(seq 1 30); do docker info >/dev/null 2>&1 && break; sleep 1; done
docker info >/dev/null 2>&1 || die "El daemon de Docker no responde"
log "OK: $(docker --version)"
