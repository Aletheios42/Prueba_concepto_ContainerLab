# Ejercicio 14. Rutas estáticas entre routers OpenWrt

## 1. Título y objetivo

Investigar: **rutas estáticas entre routers openwrt**.

Escenario inicial: Las LAN tienen direccionamiento preparado, pero los dos routers OpenWrt parten sin configurar. Deben intercambiar tráfico entre LANs mediante rutas estáticas y necesitan rutas de ida y retorno.

## 2. Teoría

Una ruta estática define un prefijo de destino y un siguiente salto. Cada router necesita conocer la red remota y disponer de ruta de retorno.

## 3. Pistas

- En OpenWrt: `ip route`, `uci show network` y `ip route get <destino>`.
- Comprueba la conectividad con el siguiente salto antes de añadir la ruta.
- Guarda la configuración persistente con `uci commit network` cuando corresponda.
