# Ejercicio 16. Reglas de firewall

## 1. Título y objetivo

Investigar: **reglas de firewall**.

Escenario inicial: Una política de filtrado impide un flujo concreto aunque el routing sea correcto.

## 2. Teoría

El firewall decide qué paquetes se permiten o descartan. Distingue el filtrado de entrada, salida y forwarding.

## 3. Pistas

- En r1: `nft list ruleset` para inspeccionar las reglas.
- `tcpdump -ni ethN` en ambos enlaces permite localizar el descarte.
- `ip route get <destino>` confirma la ruta elegida antes de investigar el filtrado.
