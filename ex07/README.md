# Ejercicio 07. Linux Bridge

## 1. Título y objetivo

Investigar: **linux bridge**.

Escenario inicial: Investiga el aprendizaje MAC y el forwarding L2 de un bridge Linux entre h1, h2 y h3.

## 2. Teoría

Un bridge Linux aprende las MAC de origen y construye una FDB que asocia direcciones MAC a puertos. Reenvía las tramas según esa tabla.

## 3. Pistas

- En `brhost`, crea `br0` y asocia los puertos correspondientes.
- `bridge link show`, `bridge fdb show` y `bridge vlan show` permiten inspeccionar el bridge.
- `tcpdump -eni <interfaz>` muestra las tramas Ethernet.
