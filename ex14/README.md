# Ejercicio 14. Rutas estáticas entre routers OpenWrt

## 1. Título y objetivo

Investigar: **rutas estáticas entre routers openwrt**.

Escenario inicial: Dos routers OpenWrt deben intercambiar tráfico entre LANs mediante rutas estáticas.

## 2. Teoría

Una ruta estática define un prefijo de destino y un siguiente salto. Cada router necesita conocer la red remota y disponer de ruta de retorno.

## 3. Pistas

- En OpenWrt: `ip route`, `uci show network` y `ip route get <destino>`.
- Comprueba la conectividad con el siguiente salto antes de añadir la ruta.
- Guarda la configuración persistente con `uci commit network` cuando corresponda.
