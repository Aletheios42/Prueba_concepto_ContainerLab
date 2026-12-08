# Ejercicio 15. NAT y masquerading

## 1. Título y objetivo

Investigar: **nat y masquerading**.

Escenario inicial: Una LAN alcanza una red externa, pero el retorno depende de la traducción de origen.

## 2. Teoría

SNAT modifica la dirección de origen. Masquerading es una forma de SNAT que utiliza la dirección de la interfaz de salida.

## 3. Pistas

- En r1: `sysctl net.ipv4.ip_forward` y `nft list ruleset`.
- `conntrack -L` permite inspeccionar las traducciones si conntrack está disponible.
- `tcpdump` en ambos lados de r1 permite comparar las direcciones de origen.
