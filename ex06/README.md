# Ejercicio 06. Interfaces veth y network namespaces

## 1. Título y objetivo

Investigar: **interfaces veth y network namespaces**.

Escenario inicial: Construye dos namespaces y un par veth en el nodo `lab`; consigue conectividad entre ellos.

## 2. Teoría

Cada network namespace tiene sus propias interfaces, rutas y tabla de vecinos. Un par veth conecta dos interfaces Ethernet virtuales.

## 3. Pistas

- `ip netns list` y `ip -n <ns> addr` para inspeccionar namespaces e interfaces.
- `ip link add <a> type veth peer name <b>` crea el par veth.
- `ip link set <interfaz> netns <ns>` mueve una interfaz al namespace.
