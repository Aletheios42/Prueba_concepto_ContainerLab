# Ejercicio 12. Diagnóstico de resolución DNS

## 1. Título y objetivo

Investigar: **diagnóstico de resolución dns**.

Escenario inicial: El cliente alcanza el servidor DNS, pero la resolución falla por configuración.

El servidor responde para `lab.test`, pero tiene una dirección A incorrecta. La imagen Debian necesita incluir `dnsmasq`; si ya estaba construida, reconstruye `netlab-debian13:local` desde la raíz con `docker build -t netlab-debian13:local images/debian13`.

## 2. Teoría

DNS traduce nombres a registros. Distingue la conectividad IP, el transporte UDP/TCP 53 y la respuesta del servidor.

## 3. Pistas

- `dig @192.168.53.53 lab.test A` consulta directamente al servidor.
- `tcpdump -ni eth1 'port 53'` permite observar consultas y respuestas.
- En `dns`, instala y configura un servicio DNS de laboratorio, por ejemplo `dnsmasq` o `bind9`.
