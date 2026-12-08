# Ejercicio 19. VXLAN entre dos segmentos Ethernet

## 1. Título y objetivo

Investigar: **vxlan entre dos segmentos ethernet**.

Escenario inicial: Dos VTEPs Linux extienden un segmento L2 sobre una red IP underlay, pero están configurados con VNI distintos.

## 2. Teoría

VXLAN encapsula tramas Ethernet en UDP sobre una red IP. Los VTEPs encapsulan y desencapsulan el tráfico asociado a un identificador VNI.

## 3. Pistas

- `ip -d link show` permite inspeccionar los dispositivos VXLAN y sus parámetros.
- `ip route get <IP-VTEP-remoto>` comprueba la ruta underlay.
- `tcpdump -ni <interfaz-underlay> udp port 4789` observa el tráfico VXLAN.
