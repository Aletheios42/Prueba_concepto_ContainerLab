# Laboratorios de redes con Containerlab

19 ejercicios independientes (`ex01`–`ex19`). Cada directorio contiene su topología `lab_NN.yaml` y su guía `README.md`. El repositorio incluye una VM Vagrant/libvirt que instala todo lo necesario.

## CLI `./netlab`

Una sola interfaz para los tres entornos (VM con Vagrant, Codespaces o instalación nativa con sudo):

```bash
./netlab install          # crea la VM (Vagrant) o provisiona la máquina local/Codespaces
./netlab check            # comprueba el entorno
./netlab list             # ejercicios y tipos de nodo
./netlab deploy 08        # despliega ex08 (también destroy, redeploy, inspect)
./netlab sh 08 router     # shell en un nodo
./netlab destroy-labs     # elimina laboratorios, conserva VM e imágenes
./netlab destroy-all      # limpieza total (alias: ./netlab fclean)
./netlab ssh | halt       # gestión de la VM cuando está seleccionada
```

El modo se detecta solo (`./netlab env`): Codespaces tiene prioridad; si ya existe una VM Vagrant de este repositorio, se usa esa VM; si no, se usa Containerlab y Docker locales, o Vagrant si no hay instalación local. Dentro de la VM, los comandos se ejecutan localmente. `NETLAB_MODE=vm|native` queda disponible como opción avanzada para forzar el modo.

`destroy-all` elimina los laboratorios del entorno seleccionado y, si existe, destruye también la VM Vagrant y su disco (incluidas las imágenes). Dentro de la VM no se puede borrar el disco anfitrión: allí usa `./netlab destroy-labs` y ejecuta `./netlab destroy-all` desde el anfitrión. `destroy-vm` elimina solo la VM.

### Autocompletado de Containerlab

El provisionamiento instala automáticamente los completions oficiales de Containerlab para Bash. En una instalación ya existente, carga el completion en la sesión actual con:

```bash
source <(containerlab completion bash)
```

Para habilitarlo en sesiones Bash posteriores en Debian/Ubuntu:

```bash
containerlab completion bash | sudo tee /etc/bash_completion.d/containerlab >/dev/null
```

## Scripts

| Comando | Función |
|---|---|
| `scripts/install-native.sh` | Instala todo en un Debian/Ubuntu con sudo (sin VM) |
| `scripts/vagrant.sh up\|ssh\|halt\|provision\|destroy -f` | Gestiona la VM (VirtualBox en 42) |
| `scripts/check-environment.sh` | Comprueba Docker, Containerlab, imágenes y KVM (código ≠ 0 si falta algo) |
| `scripts/smoke-test.sh [--linux\|--all\|NN ...]` | Despliega y destruye laboratorios comprobando sus nodos |

## 1. Requisitos del anfitrión

| Recurso | Mínimo |
|---|---|
| SO | Linux x86-64 con KVM (`/dev/kvm`) |
| CPU | Intel VT-x o AMD-V; 8 hilos recomendados |
| RAM | 16 GB libres para la VM (ajustable con `VM_MEMORY_MB`) |
| Disco | 60 GB libres para la VM (`VM_DISK_GB`) |
| Red | Acceso a Docker Hub/ghcr.io, GitHub, download.docker.com, downloads.openwrt.org y sonic-build.azurewebsites.net |
| Software | Vagrant ≥ 2.4, libvirt/QEMU, plugin `vagrant-libvirt` |

Virtualización anidada: OpenWrt se ejecuta como VM QEMU dentro del contenedor, que está dentro de la VM Vagrant (L0 anfitrión → L1 VM → L2 OpenWrt). Requiere que el anfitrión tenga habilitado `nested`:

```bash
cat /sys/module/kvm_intel/parameters/nested    # o kvm_amd; debe dar Y o 1
echo 'options kvm_intel nested=1' | sudo tee /etc/modprobe.d/kvm-nested.conf   # kvm_amd en AMD
sudo modprobe -r kvm_intel && sudo modprobe kvm_intel
```

Limitaciones: no funciona en anfitriones que no exponen VT-x/AMD-V (VM en la nube sin anidamiento, WSL2 sin KVM, Apple Silicon) y el rendimiento de L2 es inferior al nativo. Los laboratorios solo con nodos Linux no necesitan KVM.

## 2. Instalación de Vagrant y Libvirt (Debian/Ubuntu)

```bash
sudo apt install -y qemu-kvm libvirt-daemon-system libvirt-dev ruby-dev build-essential
sudo usermod -aG libvirt,kvm "$USER"        # cerrar y abrir sesión
# Vagrant: https://developer.hashicorp.com/vagrant/install
vagrant plugin install vagrant-libvirt
```

## 3. Inicio de la VM

En Linux con sudo no se usa VM: `scripts/install-native.sh`. Para 42 (VirtualBox) hay un envoltorio de Vagrant:

```bash
scripts/vagrant.sh up
scripts/vagrant.sh ssh
scripts/vagrant.sh destroy -f
```

| Perfil | Detección | Proveedor | VM |
|---|---|---|---|
| `codespaces` | `$CODESPACES` | sin Vagrant (devcontainer) | — |
| `42` | existe `~/goinfre` | VirtualBox, datos en goinfre | 2 vCPU, 4 GB, 30 GB |
| `native` | resto | sin VM: `scripts/install-native.sh` instala Docker, Containerlab e imágenes en el propio equipo (Debian/Ubuntu, sudo) | — |

Forzar perfil: `NETLAB_PROFILE=42 scripts/vagrant.sh up`.

La primera ejecución instala Docker y Containerlab, construye `netlab-debian13:local` y `vrnetlab/openwrt_openwrt:24.10.0`, y descarga e importa SONiC VS (varias decenas de minutos). Finaliza ejecutando `scripts/check-environment.sh`. `vagrant provision` repite el proceso de forma idempotente.

Variables opcionales del anfitrión: `VM_CPUS`, `VM_MEMORY_MB`, `VM_DISK_GB`, `SYNC_TYPE` (`virtiofs`, `rsync`, `9p`, `nfs`), `SONIC_BRANCH`, `SONIC_BUILD_ID`, `SONIC_VS_URL`, `SONIC_VS_SHA256`, `CLAB_VERSION`.

### Imágenes

| Variable | Valor | Origen |
|---|---|---|
| `DEBIAN_IMAGE` | `netlab-debian13:local` | `images/debian13/Dockerfile` |
| `OPENWRT_IMAGE` | `vrnetlab/openwrt_openwrt:24.10.0` | [srl-labs/vrnetlab](https://github.com/srl-labs/vrnetlab) (commit fijado) + imagen oficial de openwrt.org, MD5 verificado |
| `SONIC_VS_IMAGE` | `docker-sonic-vs:<rama>` (por defecto `202511`) | artefacto `target/docker-sonic-vs.gz` del pipeline oficial de SONiC |

SONiC: `kind: sonic-vs` requiere la imagen de **contenedor** `docker-sonic-vs`, no el disco de VM `sonic-vs.img.gz` (ese es para `kind: sonic-vm`). El build se elige con `SONIC_BRANCH` y, para fijarlo exactamente, `SONIC_BUILD_ID` (ver *Build History* en <https://sonic-build.azurewebsites.net/ui/sonic/pipelines>, plataforma `vs`). Si el artefacto ya no está disponible, descarga `docker-sonic-vs.gz` y colócalo en `artifacts/`; tiene prioridad sobre la descarga. Opcionalmente verifica con `SONIC_VS_SHA256`.

## 4. Acceso por SSH

```bash
vagrant ssh
cd /vagrant
scripts/check-environment.sh
echo "$DEBIAN_IMAGE $OPENWRT_IMAGE $SONIC_VS_IMAGE"
```

## 5. Ejecución y destrucción de laboratorios

Desde `/vagrant`, sustituyendo `NN`:

```bash
containerlab deploy  -t exNN/lab_NN.yaml
containerlab destroy -t exNN/lab_NN.yaml --cleanup
```

Comprobación rápida de nodos Linux: `scripts/smoke-test.sh` (`--all` incluye OpenWrt y SONiC; `05 08` selecciona ejercicios).

## 6. Comandos esenciales de Containerlab

```bash
containerlab inspect -t exNN/lab_NN.yaml
containerlab inspect --all
containerlab graph   -t exNN/lab_NN.yaml
containerlab redeploy -t exNN/lab_NN.yaml
docker exec -it clab-labNN-<nodo> bash       # nodos Linux
docker exec -it clab-labNN-<nodo> vtysh      # SONiC / FRR
docker logs -f clab-labNN-<nodo>
```

En OpenWrt: `ssh root@clab-labNN-<nodo>` (contraseña `labroot`) o `docker exec -it clab-labNN-<nodo> telnet localhost 5000`. En OpenWrt `eth0` es gestión, `eth1` WAN y `eth2` LAN; el arranque con KVM tarda 1–3 min. En SONiC `eth1` → `Ethernet0`, `eth2` → `Ethernet4`.

## 7. Comandos habituales de Linux Networking

```bash
ip -br link; ip -br addr; ip route; ip neigh
ip addr add 10.0.0.1/24 dev eth1; ip link set eth1 up
ip route get 10.0.0.2
ip link add br0 type bridge; ip link set eth1 master br0
bridge link; bridge fdb show; bridge vlan show
ip link add link eth1 name eth1.10 type vlan id 10
ip netns add ns1; ip link add v1 type veth peer name v2; ip link set v2 netns ns1
sysctl -w net.ipv4.ip_forward=1
nft list ruleset; iptables -S; conntrack -L
```

## 8. Comandos de diagnóstico

```bash
ping -c 4 10.0.0.2
traceroute -n 10.0.0.2
arping -I eth1 10.0.0.2
tcpdump -ni eth1 'arp or icmp'
ss -lntup
ethtool eth1
dig @10.0.0.53 lab.test A
dhclient -v eth1
```

NOS:

```bash
# OpenWrt
ubus call system board; uci show network; uci show firewall; uci commit network
# SONiC
show version; show interfaces status; show vlan brief; show mac
# FRRouting
vtysh -c 'show ip ospf neighbor'; vtysh -c 'show ip route'
```

Método: interfaces y enlace → VLAN/bridge/MAC → direcciones y ARP → ruta de ida y de retorno → captura en ambos extremos → firewall y servicios. Cambia una variable cada vez.

## 9. Apagado y eliminación de la VM

```bash
./netlab destroy-labs   # solo contenedores/laboratorios; conserva la VM
./netlab halt            # apaga la VM y conserva sus datos
./netlab up              # inicia o prepara el entorno detectado
./netlab destroy-all     # elimina laboratorios y VM/datos de este proyecto
```

`destroy-all` no elimina las cajas ni la caché global de Vagrant, que pueden ser compartidas por otros proyectos.

## Notas

- Las rutas relativas de `binds` en los YAML se resuelven respecto al directorio de cada topología (`../images/debian13`).
- Los cambios hechos dentro de un nodo se pierden al destruir el laboratorio.

## Documentación

[Containerlab](https://containerlab.dev/) · [vrnetlab OpenWrt](https://github.com/srl-labs/vrnetlab/tree/master/openwrt) · [kind sonic-vs](https://containerlab.dev/manual/kinds/sonic-vs/) · [OpenWrt UCI](https://openwrt.org/docs/guide-user/base-system/uci) · [SONiC](https://sonic-net.github.io/SONiC/) · [FRRouting](https://docs.frrouting.org/)

## Anfitrión sin sudo

Con libvirt y `/dev/kvm` accesibles al usuario (grupo `kvm`), usa libvirt de usuario:

```bash
LIBVIRT_SESSION=1 vagrant up
```

La carpeta se sincroniza con `rsync`: tras editar en el anfitrión, `vagrant rsync`.

## GitHub Codespaces

Sin Vagrant: *Code → Codespaces → New with options*, máquina de 8 núcleos. Codespaces usa Docker-in-Docker dentro del devcontainer: Containerlab necesita acceder a los namespaces de red que crea Docker, algo que no funciona con el socket Docker externo. El `devcontainer` ejecuta `provision/` y deja lista la imagen Debian para los laboratorios Linux; OpenWrt y SONiC no se instalan en este perfil.

Después de cambiar el feature de Docker, reconstruye el Codespace (*Command Palette → Dev Containers: Rebuild Container*). Al terminar, desde la raíz ejecuta `./netlab check` y `./netlab deploy 01` (o `containerlab deploy -t ex01/lab_01.clab.yaml`). Para OpenWrt hace falta KVM anidado, que Codespaces puede no exponer.

## Anfitrión sin sudo con VirtualBox (p. ej. 42)

Guarda cajas y discos en el espacio grande (no en el home):

```bash
export VAGRANT_HOME=~/goinfre/vagrant.d
mkdir -p ~/goinfre/VMs && VBoxManage setproperty machinefolder ~/goinfre/VMs
VM_CPUS=4 VM_MEMORY_MB=8192 VM_DISK_GB=30 vagrant up --provider=virtualbox
```

Caja por defecto `bento/debian-13` (cambiable con `VM_BOX_VBOX`). El KVM anidado depende de que VirtualBox lo permita en esa máquina; si `check-environment.sh` falla en KVM, los laboratorios Linux y SONiC siguen funcionando y solo OpenWrt no.
