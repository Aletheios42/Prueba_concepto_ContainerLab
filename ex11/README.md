# Ejercicio 11. Inter-VLAN routing con SONiC y OpenWrt

## 1. Título y objetivo

Investigar: **inter-vlan routing con sonic y openwrt**.

Escenario inicial: Dos VLANs L2 necesitan comunicarse mediante routing L3 en OpenWrt.

## 2. Teoría

Cada VLAN constituye un dominio L2 independiente. El routing entre ellas requiere una interfaz L3/gateway para cada VLAN y forwarding habilitado.

## 3. Pistas

- En SONiC: `show vlan brief`, `show vlan config` y `show interfaces status`.
- En OpenWrt: `ip addr`, `ip route`, `uci show network` y `uci show firewall`.
- Comprueba el tagging en el enlace entre SONiC y OpenWrt.
