# Fase 5: averías

Hacer una instantánea de las máquinas, provocar una avería, diagnosticarla con logs y capturas de tráfico, y arreglarla. Cada una se documenta con la [plantilla](../incidencias/plantilla.md).

| Nº | Avería que provocar | Dónde mirar |
|---|---|---|
| 1 | Poner a servidor-dmz un gateway de otra subred | `ip route`, `ping`, Netplan |
| 2 | Subir la regla "permitir any" de la DMZ por encima de los bloqueos | orden de reglas, `test-reglas.sh dmz` |
| 3 | Redirigir el NAT a 10.10.20.11 | captura en WAN y en DMZ |
| 4 | Cambiar la clave pública del móvil en el servidor | Status de WireGuard, sin handshake |
| 5 | Borrar la regla de DNS de la DMZ | `ping 1.1.1.1` frente a `resolvectl query opnsense.org` |

## Herramientas

- Firewall > Log Files > Live View
- Interfaces > Diagnostics > Packet Capture
- `sudo tcpdump -ni ens160 port 80`
- `ip route get 10.10.10.10`

## Comprobación

- [ ] Al menos 3 incidencias documentadas en `incidencias/`
