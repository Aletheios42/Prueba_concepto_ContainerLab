# Ejercicio 13. Diagnóstico DHCP

## 1. Título y objetivo

Investigar: **diagnóstico dhcp**.

Escenario inicial: El cliente no obtiene una concesión debido a un problema en el intercambio DHCP.

El servidor `dnsmasq` anuncia un ámbito que no coincide con la red de `eth1`. La imagen Debian necesita incluir `dnsmasq`; si ya estaba construida, reconstruye `netlab-debian13:local` desde la raíz con `docker build -t netlab-debian13:local images/debian13`.

## 2. Teoría

DHCPv4 utiliza el intercambio Discover, Offer, Request y Acknowledge (DORA) para asignar la configuración al cliente.

## 3. Pistas

- En el cliente: `dhclient -v eth1` para observar la negociación.
- `tcpdump -ni eth1 'udp port 67 or 68'` captura el intercambio DHCP.
- Comprueba que el nodo `dhcp` ejecuta un servidor DHCP y que su ámbito corresponde al segmento.
