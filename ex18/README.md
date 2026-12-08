# Ejercicio 18. Diagnóstico integral de una red

## 1. Título y objetivo

Investigar: **diagnóstico integral de una red**.

Escenario inicial: Una red multi-segmento combina switching, routing, servicios y filtrado. Localiza el punto de fallo.

## 2. Teoría

La conectividad extremo a extremo depende de la correcta interacción de capa 2, direccionamiento, routing, servicios y políticas.

## 3. Pistas

- Sigue el paquete salto a salto con `tcpdump -ni <interfaz>`.
- En SONiC: `show interfaces status`, `show vlan brief` y `show mac`.
- En Linux/OpenWrt: `ip -br addr`, `ip route`, `ip neigh` y `nft list ruleset`.
