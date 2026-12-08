# Ejercicio 08. Bridging y routing con OpenWrt

## 1. Título y objetivo

Investigar: **bridging y routing con openwrt**.

Escenario inicial: lan1 y lan2 tienen direccionamiento en subredes distintas, pero OpenWrt no proporciona conectividad entre ellas. Compara los dominios L2 y restaura el encaminamiento.

## 2. Teoría

Un bridge extiende un dominio de capa 2. El routing conecta redes IP distintas y requiere direcciones, rutas y forwarding.

## 3. Pistas

- En OpenWrt: `ip addr`, `ip route` y `uci show network`.
- `bridge link` y `bridge fdb show` permiten inspeccionar el bridging.
- Comprueba por separado la conectividad dentro de cada segmento y entre segmentos.
