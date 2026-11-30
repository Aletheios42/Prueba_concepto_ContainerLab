# Labs rotos de containerlab (principiantes)

Despliegue: `sudo containerlab deploy -t labN.clab.yml`
Acceso a un nodo: `docker exec -it clab-labN-<nodo> sh`
(Alpine no trae sshd; si quieres SSH real, usa una imagen con sshd.)

## Lab 1: dos hosts, no hay ping
Objetivo: `h1` (192.168.1.1) debe hacer ping a `h2` (192.168.1.2).
Pista: conectate a `h2` y mira su IP con `ip addr show eth1`. Compara su subred con la de h1.

## Lab 2: host - router - host, no hay conectividad
Objetivo: `h1` (10.0.1.2) debe hacer ping a `h2` (10.0.2.2).
Pista: conectate a `r1` (`docker exec -it clab-lab2-r1 sh`). Las IPs estan bien: mira si el router reenvia paquetes (`sysctl net.ipv4.ip_forward`).

## Lab 3: dos routers, el ping de ida no vuelve
Objetivo: `h1` (10.0.1.2) debe hacer ping a `h2` (10.0.2.2).
Pista: usa `tcpdump -ni eth1` en `r2` y revisa `ip route` en `r1` y `r2`. Los paquetes llegan a h2, pero la respuesta se pierde en el camino de vuelta.

---
## SOLUCIONES (no mirar antes de intentarlo)

Lab 1 (en h2):
    ip addr flush dev eth1
    ip addr add 192.168.1.2/24 dev eth1

Lab 2 (en r1):
    sysctl -w net.ipv4.ip_forward=1

Lab 3 (en r2):
    ip route add 10.0.1.0/24 via 10.0.12.1
