# Ejercicio 02. Host-router-host con forwarding desactivado

## 1. Título y objetivo

Investigar: **host-router-host con forwarding desactivado**.

Escenario inicial: El router Linux tiene el reenvío IPv4 desactivado. h1 debe alcanzar h2 a través de r1.

## 2. Teoría

El kernel solo reenvía paquetes entre interfaces cuando `net.ipv4.ip_forward=1`. El forwarding es independiente de las direcciones y rutas configuradas.

## 3. Pistas

- `ip -br addr` y `ip route`: comprueba interfaces y rutas en los tres nodos.
- `sysctl net.ipv4.ip_forward`: consulta el estado del reenvío en r1.
- `tcpdump -ni eth1` y `tcpdump -ni eth2`: localiza dónde dejan de avanzar los paquetes.
