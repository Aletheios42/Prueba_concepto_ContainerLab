# -*- mode: ruby -*-
# vi: set ft=ruby :
#
# Entorno autocontenido para los laboratorios de Containerlab.
# Proveedor: libvirt/KVM (vagrant-libvirt). Guest: Debian 13 "trixie" x86-64.
#
# Variables de entorno opcionales del anfitrión (se leen en `vagrant up`):
#   VM_CPUS, VM_MEMORY_MB, VM_DISK_GB   recursos de la VM
#   LIBVIRT_SESSION=1                   libvirt sin root (qemu:///session; sync por defecto: rsync)
#   SYNC_TYPE                           virtiofs (defecto) | rsync | 9p | nfs
#   SONIC_BRANCH, SONIC_BUILD_ID        selección del build de SONiC VS
#   SONIC_VS_URL                        URL alternativa de docker-sonic-vs.gz
#   SONIC_VS_SHA256                     suma SHA-256 esperada del artefacto
#   CLAB_VERSION                        versión de Containerlab (sin "v")

Vagrant.require_version ">= 2.4.0"

cpus      = Integer(ENV.fetch("VM_CPUS", "8"))
memory_mb = Integer(ENV.fetch("VM_MEMORY_MB", "16384"))
disk_gb   = Integer(ENV.fetch("VM_DISK_GB", "60"))
session   = ENV["LIBVIRT_SESSION"] == "1"   # libvirt de usuario (qemu:///session), sin root
sync_type = ENV.fetch("SYNC_TYPE", session ? "rsync" : "virtiofs")

# Variables reenviadas al provisionamiento solo si el usuario las define.
passthrough = %w[SONIC_BRANCH SONIC_BUILD_ID SONIC_VS_URL SONIC_VS_SHA256 CLAB_VERSION]
provision_env = ENV.to_h.select { |k, v| passthrough.include?(k) && !v.empty? }

Vagrant.configure("2") do |config|
  config.vm.box = "debian/trixie64"
  config.vm.hostname = "netlab"
  config.vm.boot_timeout = 600

  config.ssh.forward_agent = false

  # Repositorio en /vagrant.
  if sync_type == "virtiofs"
    config.vm.synced_folder ".", "/vagrant", type: "virtiofs"
  elsif sync_type == "rsync"
    config.vm.synced_folder ".", "/vagrant", type: "rsync",
      rsync__exclude: [".git/", ".vagrant/", "artifacts/*.gz"]
  else
    config.vm.synced_folder ".", "/vagrant", type: sync_type
  end

  config.vm.provider :libvirt do |lv|
    lv.driver = "kvm"
    if session
      lv.uri = "qemu:///session"
      lv.qemu_use_session = true
    end
    lv.cpus = cpus
    lv.memory = memory_mb
    lv.machine_virtual_size = disk_gb          # GB; el sistema de ficheros se amplía en provision/01
    lv.cpu_mode = "host-passthrough"           # expone vmx/svm al guest
    lv.nested = true
    lv.disk_bus = "virtio"
    lv.nic_model_type = "virtio"
    lv.graphics_type = "none"
    lv.video_type = "none"
    lv.memorybacking :access, mode: "shared"   # requerido por virtiofs
  end

  # VirtualBox (sin root): `vagrant up --provider=virtualbox`.
  # debian/trixie64 no publica caja para VirtualBox; se usa VM_BOX_VBOX.
  config.vm.provider :virtualbox do |vb, override|
    override.vm.box = ENV.fetch("VM_BOX_VBOX", "bento/debian-13")
    override.vm.synced_folder ".", "/vagrant", type: "virtualbox"
    override.vm.disk :disk, size: "#{disk_gb}GB", primary: true
    vb.cpus = cpus
    vb.memory = memory_mb
    vb.customize ["modifyvm", :id, "--nested-hw-virt", "on"]  # KVM anidado para OpenWrt
    vb.customize ["modifyvm", :id, "--vram", "16"]
  end

  # Los scripts son idempotentes: `vagrant provision` puede repetirse.
  scripts = %w[
    01-base.sh
    02-docker.sh
    03-containerlab.sh
    04-image-debian.sh
    05-image-openwrt.sh
    06-image-sonic.sh
    07-environment.sh
  ]
  scripts.each do |s|
    config.vm.provision "shell", name: s, path: "provision/#{s}",
      privileged: true, env: provision_env
  end

  config.vm.provision "shell", name: "check-environment", privileged: false,
    inline: "sudo -iu vagrant bash /vagrant/scripts/check-environment.sh"
end
