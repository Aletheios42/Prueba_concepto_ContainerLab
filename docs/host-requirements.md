# Requisitos del anfitrión y virtualización anidada

## Capas

```
L0 anfitrión (KVM) → L1 VM Debian 13 (libvirt, host-passthrough, nested)
                       └─ Docker → contenedor vrnetlab → L2 QEMU/KVM (OpenWrt)
```

Solo OpenWrt usa L2. Los nodos `linux` y `sonic-vs` son contenedores en L1.

## Comprobaciones en el anfitrión

```bash
egrep -c '(vmx|svm)' /proc/cpuinfo                   # > 0
ls -l /dev/kvm
cat /sys/module/kvm_intel/parameters/nested          # kvm_amd en AMD: Y o 1
virsh -c qemu:///system list --all                   # libvirt accesible sin sudo
```

## Limitaciones

- Sin VT-x/AMD-V expuesto (nube sin anidamiento, WSL2 sin KVM, hipervisores que lo ocultan) OpenWrt no arrancará. Los laboratorios Linux y SONiC VS siguen funcionando.
- Apple Silicon/ARM: fuera de alcance (imagen x86-64).
- `virtiofs` exige libvirt ≥ 6.2 y QEMU ≥ 5.0; si falla, `SYNC_TYPE=rsync vagrant up` (sincronización unidireccional: tras editar en el anfitrión ejecuta `vagrant rsync`).
- Un nodo OpenWrt consume ≈ 128 MB + 1 vCPU. Con 16 GB y 8 vCPU hay margen para los ejercicios (máx. 2 OpenWrt y 2 SONiC simultáneos).
- Parámetros del KVM anidado del anfitrión Intel: `options kvm_intel nested=1` en `/etc/modprobe.d/`.
