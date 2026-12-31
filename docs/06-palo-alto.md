# Extra: equivalencias con Palo Alto

Comparación teórica. No he administrado equipos Palo Alto; este laboratorio está hecho con OPNsense.

| En este laboratorio | En Palo Alto | Diferencia principal |
|---|---|---|
| Interfaces LAN, DMZ y WAN | Zonas de seguridad | Las políticas se escriben entre zona de origen y de destino |
| Reglas por interfaz | Security Policies | Además de puertos, identifican la aplicación (App-ID) |
| Redirección de puerto | NAT de destino | La política de NAT y la de seguridad van por separado |
| WireGuard | GlobalProtect | Usa portal y gateway, y se integra con la autenticación de usuarios |
| Live View | Monitor > Logs > Traffic | Muestra también la aplicación detectada |

## Siguiente paso

- [ ] Estudiar la documentación oficial de Palo Alto Networks
- [ ] Rehacer la tabla de reglas de la fase 2 en formato de zonas
