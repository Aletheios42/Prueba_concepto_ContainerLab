# Ejercicio 09. VLAN incorrecta en SONiC

## 1. Título y objetivo

Investigar: **vlan incorrecta en sonic**.

Escenario inicial: h1 y h2 están conectados al switch SONiC, pero sus puertos pertenecen a VLANs incompatibles.

## 2. Teoría

Una VLAN define un dominio de broadcast de capa 2. Los puertos access asignan tráfico sin etiqueta a una VLAN; los trunk transportan VLANs etiquetadas o permitidas.

## 3. Pistas

- En SONiC: `show interfaces status`, `show vlan brief` y `show vlan config`.
- `show mac` permite comprobar dónde aprende el switch las direcciones MAC.
- Confirma el mapeo entre `ethN` del enlace y el puerto SONiC con `show interfaces status`.
