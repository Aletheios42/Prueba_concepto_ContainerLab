# Ejercicio 08. Bridging y routing con OpenWrt

## 1. Título y objetivo

Investigar: **bridging y routing con openwrt**.

Escenario inicial: Compara dos dominios L2 y el encaminamiento entre ellos mediante OpenWrt.

## 2. Teoría

Un bridge extiende un dominio de capa 2. El routing conecta redes IP distintas y requiere direcciones, rutas y forwarding.

## 3. Pistas

- En OpenWrt: `ip addr`, `ip route` y `uci show network`.
- `bridge link` y `bridge fdb show` permiten inspeccionar el bridging.
- Comprueba por separado la conectividad dentro de cada segmento y entre segmentos.
