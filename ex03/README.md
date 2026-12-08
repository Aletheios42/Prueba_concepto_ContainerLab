# Ejercicio 03. Dos routers y ruta de retorno ausente

## 1. Título y objetivo

Investigar: **dos routers y ruta de retorno ausente**.

Escenario inicial: La ruta de retorno desde r2 no está presente. h1 debe alcanzar h2 y recibir respuesta.

## 2. Teoría

La comunicación requiere una ruta de ida y otra de vuelta. Que el paquete llegue al destino no garantiza que la respuesta encuentre el camino de regreso.

## 3. Pistas

- `ip route` y `ip route get <destino>` en ambos routers.
- `tcpdump -ni ethN icmp` en cada enlace para seguir la ida y la vuelta.
