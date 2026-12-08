# Ejercicio 06. Interfaces veth y network namespaces

## 1. Título y objetivo

Investigar: **interfaces veth y network namespaces**.

Escenario inicial: En `lab` ya existen dos namespaces y un par veth, pero sus interfaces están sin direccionar y desactivadas. Completa la configuración para conseguir conectividad entre ellos.

## 2. Teoría

Cada network namespace tiene sus propias interfaces, rutas y tabla de vecinos. Un par veth conecta dos interfaces Ethernet virtuales.

## 3. Pistas

- `ip netns list` y `ip -n <ns> addr` para inspeccionar namespaces e interfaces.
- `ip link add <a> type veth peer name <b>` crea el par veth.
- `ip link set <interfaz> netns <ns>` mueve una interfaz al namespace.
