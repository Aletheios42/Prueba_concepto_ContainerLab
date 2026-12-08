#!/usr/bin/env bash
# Paquetes base, ampliación del disco, módulos y sysctl.
source "${PROVISION_DIR:-/vagrant/provision}/lib.sh"

# --- Ampliar partición raíz y sistema de ficheros al tamaño del disco ---
root_src="$(findmnt -n -o SOURCE /)"
fstype="$(findmnt -n -o FSTYPE /)"
if [[ "$root_src" =~ ^/dev/(vd[a-z]+|sd[a-z]+|nvme[0-9]+n[0-9]+)p?([0-9]+)$ ]]; then
  disk="/dev/${BASH_REMATCH[1]}"; part="${BASH_REMATCH[2]}"
  have growpart || { apt-get update -qq; apt-get install -y -qq cloud-guest-utils; }
  growpart "$disk" "$part" >/dev/null 2>&1 && log "Partición $root_src ampliada" || true
  case "$fstype" in
    ext2|ext3|ext4) resize2fs "$root_src" >/dev/null 2>&1 || true ;;
    xfs)            xfs_growfs / >/dev/null 2>&1 || true ;;
    btrfs)          btrfs filesystem resize max / >/dev/null 2>&1 || true ;;
  esac
else
  log "Raíz en $root_src: sin ampliación automática"
fi

# --- Paquetes ---
log "Instalando paquetes base"
retry apt-get update -qq
apt-get install -y -qq --no-install-recommends \
  ca-certificates curl wget gnupg git make python3 python3-pip python3-yaml jq \
  iproute2 iputils-ping iputils-arping iputils-tracepath arping traceroute tcpdump ethtool \
  bridge-utils nftables iptables conntrack iperf3 netcat-openbsd socat \
  dnsutils isc-dhcp-client mtr-tiny nmap tshark lsof psmisc procps less vim-tiny \
  bash-completion sudo cloud-guest-utils qemu-utils \
  gzip tar coreutils

# --- Módulos del kernel necesarios para los laboratorios ---
cat > /etc/modules-load.d/netlab.conf <<'MOD'
bridge
8021q
vxlan
veth
tun
nf_conntrack
nf_tables
MOD
while read -r m; do modprobe "$m" 2>/dev/null || log "Módulo $m no disponible (¿integrado?)"; done \
  < /etc/modules-load.d/netlab.conf

# --- sysctl ---
cat > /etc/sysctl.d/99-netlab.conf <<'SYS'
fs.inotify.max_user_instances = 1024
fs.inotify.max_user_watches = 524288
net.ipv4.ip_forward = 1
SYS
sysctl --system >/dev/null

# --- Usuario vagrant: KVM ---
getent group kvm >/dev/null && usermod -aG kvm vagrant
log "OK"
