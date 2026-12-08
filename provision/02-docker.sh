#!/usr/bin/env bash
# Docker Engine nativo o Docker externo proporcionado por Codespaces.
source "${PROVISION_DIR:-/vagrant/provision}/lib.sh"

# Codespaces: Docker Outside of Docker proporciona el socket y el daemon.
if [ "${NETLAB_PROFILE:-}" = "codespaces" ] ||
   [ -n "${CODESPACES:-}" ]; then

    have docker || die "Docker CLI no está instalado"

    docker info >/dev/null 2>&1 ||
        die "El daemon Docker externo no responde"

    # El grupo puede no existir en algunas imágenes base.
    if ! getent group docker >/dev/null; then
        groupadd docker
    fi

    if [ -n "${TARGET_USER:-}" ] &&
       [ "$TARGET_USER" != "root" ] &&
       id "$TARGET_USER" >/dev/null 2>&1; then
        usermod -aG docker "$TARGET_USER"
    fi

    log "Usando daemon Docker externo"
    log "OK: $(docker --version)"
    exit 0
fi

# Instalación tradicional: Vagrant, Debian/Ubuntu nativo.
if ! have docker || ! dpkg -s docker-ce >/dev/null 2>&1; then
    log "Instalando Docker Engine"

    install -m 0755 -d /etc/apt/keyrings

    if [ ! -s /etc/apt/keyrings/docker.asc ]; then
        retry curl -fsSL \
            "https://download.docker.com/linux/${DOCKER_ID:-debian}/gpg" \
            -o /etc/apt/keyrings/docker.asc
        chmod a+r /etc/apt/keyrings/docker.asc
    fi

    codename="$(
        . /etc/os-release
        echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}"
    )"

    cat > /etc/apt/sources.list.d/docker.sources <<REPO
Types: deb
URIs: https://download.docker.com/linux/${DOCKER_ID:-debian}
Suites: ${codename}
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
REPO

    retry apt-get update -qq

    apt-get install -y -qq \
        docker-ce \
        docker-ce-cli \
        containerd.io \
        docker-buildx-plugin \
        docker-compose-plugin
else
    log "Docker ya instalado"
fi

if [ -d /run/systemd/system ]; then
    systemctl enable --now docker
fi

getent group docker >/dev/null || groupadd docker
usermod -aG docker "$TARGET_USER"

for _ in $(seq 1 30); do
    docker info >/dev/null 2>&1 && break
    sleep 1
done

docker info >/dev/null 2>&1 ||
    die "El daemon de Docker no responde"

log "OK: $(docker --version)"
