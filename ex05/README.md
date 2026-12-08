# Ejercicio 05. Máscara de red incorrecta

## 1. Título y objetivo

Investigar: **máscara de red incorrecta**.

Escenario inicial: La longitud de prefijo de h1 hace que clasifique erróneamente el destino como vecino on-link.

## 2. Teoría

El prefijo determina qué destinos se consideran directamente conectados. Para un destino on-link, el host intenta resolver su MAC mediante ARP en lugar de enviar el paquete al gateway.

## 3. Pistas

- `ip -br addr` para revisar la longitud de prefijo.
- `ip route get <destino>` muestra si el kernel usa una ruta directa o un gateway.
- `ip neigh` permite observar los intentos de resolución ARP.
