# Fase 5: averías

Hacer una instantánea de las máquinas, mejor con ellas apagadas ([error 7](errores.md)), provocar una avería, diagnosticarla con logs y capturas de tráfico, y arreglarla. Cada una se documenta con la [plantilla](../incidencias/plantilla.md).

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

- [x] Al menos 3 incidencias documentadas en `incidencias/`:
  - Avería 3 de la tabla: [la web publicada no responde](../incidencias/01-nat-a-ip-inexistente.md)
  - Avería 2: [la DMZ llega a la LAN y al firewall](../incidencias/02-reglas-mal-ordenadas.md)
  - Avería 5: [servidor-dmz no resuelve nombres](../incidencias/03-dmz-sin-dns.md)
  - Prueba añadida: [un solo equipo satura la web](../incidencias/04-saturacion-del-servidor.md)
  - Prueba añadida: [intentos de intrusión: escaneo, VPN y SSH](../incidencias/05-intentos-de-intrusion.md)
  - Prueba añadida: [detectar y bloquear intrusiones con Suricata (IDS/IPS)](../incidencias/06-ids-ips-con-suricata.md)
- [x] Todo funciona después de arreglarlas: `test-reglas.sh` da 0 fallos en la [LAN](evidencias/fase-5/comprobacion-final-lan.png) y en la [DMZ](evidencias/fase-5/03-dns-arreglado.png), y la web publicada responde 200

Las averías 1 y 4 no se han hecho. Las demás se provocaron y resolvieron en este laboratorio el 31/12/2026.
