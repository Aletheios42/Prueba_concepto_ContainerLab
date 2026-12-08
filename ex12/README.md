# Ejercicio 12. Diagnóstico de resolución DNS

## 1. Título y objetivo

Investigar: **diagnóstico de resolución dns**.

Escenario inicial: El cliente alcanza el servidor DNS, pero la resolución falla por configuración.

## 2. Teoría

DNS traduce nombres a registros. Distingue la conectividad IP, el transporte UDP/TCP 53 y la respuesta del servidor.

## 3. Pistas

- `dig @<servidor> <nombre> A` consulta directamente al servidor.
- `tcpdump -ni eth1 'port 53'` permite observar consultas y respuestas.
- En `dns`, instala y configura un servicio DNS de laboratorio, por ejemplo `dnsmasq` o `bind9`.
