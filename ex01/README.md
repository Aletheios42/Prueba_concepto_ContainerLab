# Ejercicio 01. Dos hosts y una dirección IP incorrecta

## 1. Título y objetivo

Investigar: **dos hosts y una dirección ip incorrecta**.

Escenario inicial: Un host tiene una dirección fuera del prefijo esperado.

Objetivo: h1 tiene que poder hacer ping con h2

## 2. Teoría

Direcciones IPv4 y prefijos; ARP solo resuelve vecinos on-link. La dirección errónea provoca que el destino no se considere vecino directo.

Los nodos Debian se ejecutan con la imagen local `netlab-debian13:local`. Los nodos OpenWrt y SONiC son sistemas de red reales; no se sustituyen por Debian.


## 7. Pistas

- `ip -br link` y `ip -br addr`: estado y direccionamiento.
- `ip route get <destino>`: decisión de routing del kernel.
- `ip neigh`: estado ARP/NDP.
- `tcpdump -ni <interfaz>`: observa paquetes en cada salto.
- `bridge fdb show` y `bridge vlan show`: aprendizaje L2 y VLAN.
- En OpenWrt: `ubus call system board`, `ip addr`, `ip route`, `uci show network`, `uci show firewall`.
- En SONiC: `show version`, `show interfaces status`, `show vlan brief`, `show vlan config`, `show mac`.

