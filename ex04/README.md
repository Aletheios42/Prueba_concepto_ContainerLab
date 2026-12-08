# Ejercicio 04. Gateway predeterminado incorrecto

## 1. Título y objetivo

Investigar: **gateway predeterminado incorrecto**.

Escenario inicial: h1 utiliza una puerta de enlace que no pertenece al segmento de `eth1`. El destino remoto de prueba es `198.51.100.2`.

## 2. Teoría

La puerta de enlace debe ser alcanzable directamente desde una interfaz del host. Para enviarle tráfico, el host resuelve su dirección MAC mediante ARP.

## 3. Pistas

- `ip route` y `ip route get <destino>` en h1.
- `ip neigh` permite comprobar si h1 resuelve la MAC del gateway.
