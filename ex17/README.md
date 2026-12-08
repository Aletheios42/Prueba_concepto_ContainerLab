# Ejercicio 17. Vecindad OSPF con FRRouting

## 1. Título y objetivo

Investigar: **vecindad ospf con frrouting**.

Escenario inicial: Dos routers FRR no forman adyacencia OSPF por un parámetro de área o enlace.

## 2. Teoría

OSPF forma vecindades mediante paquetes Hello. Parámetros incompatibles, como área, temporizadores o tipo de red, pueden impedir la adyacencia.

## 3. Pistas

- En cada router: `vtysh -c 'show ip ospf neighbor'`.
- `vtysh -c 'show ip ospf interface'` y `vtysh -c 'show ip route ospf'`.
- `tcpdump -ni ethN proto 89` captura los paquetes OSPF.
