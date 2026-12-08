# Ejercicio 10. Trunk entre dos SONiC con una VLAN ausente

## 1. Título y objetivo

Investigar: **trunk entre dos sonic con una vlan ausente**.

Escenario inicial: Una VLAN está permitida en un extremo del trunk, pero falta en el otro. h1 debe comunicarse con h2.

## 2. Teoría

Un trunk transporta un conjunto de VLANs entre switches. La VLAN debe existir y estar permitida en ambos extremos del enlace.

## 3. Pistas

- En ambos switches: `show vlan brief`, `show vlan config` y `show interfaces status`.
- `show mac` permite comprobar el aprendizaje de MAC por VLAN.
- Compara la configuración de los dos extremos del trunk.
