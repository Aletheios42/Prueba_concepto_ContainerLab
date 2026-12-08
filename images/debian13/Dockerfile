FROM debian:13-slim

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    bash bash-completion ca-certificates curl wget iproute2 iputils-ping \
    traceroute iputils-tracepath arping tcpdump ethtool bridge-utils \
    dnsutils bind9-dnsutils dnsmasq isc-dhcp-client iperf3 netcat-openbsd \
    socat nftables iptables conntrack procps psmisc lsof less vim-tiny \
    jq python3 python3-pip frr frr-pythontools \
    && rm -rf /var/lib/apt/lists/*

# Containerlab links data interfaces as eth1, eth2, ...; keep the
# container alive for interactive experiments.
CMD ["sleep", "infinity"]
