#!/usr/bin/env bash
# Paquetes base, ampliación del disco, módulos y sysctl.
source "${PROVISION_DIR:-/vagrant/provision}/lib.sh"

# --- Ampliar raíz al tamaño del disco (solo VM; SKIP_DISK_GROW=1 en anfitrión real) ---
if [ "${SKIP_DISK_GROW:-0}" != 1 ]; then
  have growpart || { apt-get update -qq; apt-get install -y -qq cloud-guest-utils lvm2; }
  root_src="$(findmnt -n -o SOURCE /)"
  fstype="$(findmnt -n -o FSTYPE /)"
  grow_part() {  # $1 = /dev/sda1, /dev/vda2, /dev/nvme0n1p3 ...
    if [[ "$1" =~ ^(/dev/(vd[a-z]+|sd[a-z]+|nvme[0-9]+n[0-9]+))p?([0-9]+)$ ]]; then
      growpart "${BASH_REMATCH[1]}" "${BASH_REMATCH[3]}" >/dev/null 2>&1 || true
    fi
  }
  if [[ "$root_src" == /dev/mapper/* || "$root_src" == /dev/dm-* ]]; then
    while read -r pv; do
      [ -n "$pv" ] || continue
      grow_part "$pv"; pvresize "$pv" >/dev/null 2>&1 || true
    done < <(pvs --noheadings -o pv_name 2>/dev/null | tr -d ' ')
    lvextend -r -l +100%FREE "$root_src" >/dev/null 2>&1 || true
  else
    grow_part "$root_src"
    case "$fstype" in
      ext2|ext3|ext4) resize2fs "$root_src" >/dev/null 2>&1 || true ;;
      xfs)            xfs_growfs / >/dev/null 2>&1 || true ;;
      btrfs)          btrfs filesystem resize max / >/dev/null 2>&1 || true ;;
    esac
  fi
  log "Raíz: $(df -h --output=size,avail / | tail -n1)"
fi

# --- Paquetes ---
log "Instalando paquetes base"
retry apt-get update -qq
apt-get install -y -qq --no-install-recommends \
  ca-certificates curl wget gnupg git make python3 python3-pip python3-yaml jq \
  iproute2 iputils-ping iputils-tracepath arping traceroute tcpdump ethtool \
  bridge-utils nftables iptables conntrack iperf3 netcat-openbsd socat \
  dnsutils isc-dhcp-client mtr-tiny nmap tshark lsof psmisc procps less vim-tiny \
  bash-completion sudo cloud-guest-utils lvm2 qemu-utils \
  gzip tar coreutils

# --- Módulos del kernel necesarios para los laboratorios ---
mkdir -p /etc/modules-load.d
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
sysctl --system >/dev/null 2>&1 || log "sysctl no aplicable (contenedor)"

# --- Usuario vagrant: KVM ---
getent group kvm >/dev/null && usermod -aG kvm "$TARGET_USER"
log "OK"
