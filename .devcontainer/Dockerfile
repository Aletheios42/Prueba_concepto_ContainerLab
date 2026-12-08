FROM mcr.microsoft.com/devcontainers/base:debian

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       ca-certificates \
       curl \
       wget \
       gnupg \
       git \
       make \
       python3 \
       python3-pip \
       python3-yaml \
       jq \
       iproute2 \
       iputils-ping \
       iputils-tracepath \
       arping \
       traceroute \
       tcpdump \
       ethtool \
       bridge-utils \
       nftables \
       iptables \
       conntrack \
       iperf3 \
       netcat-openbsd \
       socat \
       dnsutils \
       isc-dhcp-client \
       lsof \
       psmisc \
       procps \
       less \
       vim-tiny \
       bash-completion \
       gzip \
       tar \
    && rm -rf /var/lib/apt/lists/*
