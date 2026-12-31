# Extra: equivalencias con Palo Alto

Este laboratorio está hecho con OPNsense, que es gratuito. Palo Alto es un firewall de pago muy usado en empresas. Las ideas son las mismas; cambian los nombres y algunas herramientas. Esta tabla sirve para traducir lo que montamos aquí a cómo se haría en un Palo Alto (PAN-OS).

> Nota: es una comparación sobre el papel, a partir de la documentación de Palo Alto. No he configurado un Palo Alto real en este laboratorio.

## Resumen rápido

| En este laboratorio (OPNsense) | En Palo Alto (PAN-OS) |
|---|---|
| Interfaces LAN / DMZ / WAN | Interfaces asignadas a **zonas** (trust / dmz / untrust) |
| Reglas en Firewall > Rules | **Security policy** (reglas de seguridad por zonas) |
| Bloqueo implícito al final | Regla por defecto *interzone-deny* (bloquea lo que no se permite) |
| Publicar la web con NAT | **NAT policy** (destination NAT) + regla de seguridad |
| VPN WireGuard | **GlobalProtect** (acceso remoto) o IPSec (sede a sede) |
| Límite de conexiones (incidencia 04) | **DoS Protection** y **Zone Protection** |
| Límite de intentos SSH (incidencia 05) | **DoS Protection** clasificado + perfil de **Vulnerability Protection** |
| Live View, pfctl, tcpdump | **Monitor > Logs**, *Test Policy Match*, *Packet Capture* |

## Fase 1 — Interfaces y zonas

En OPNsense cada interfaz (LAN, DMZ, WAN) lleva sus reglas. En Palo Alto, cada interfaz se mete en una **zona de seguridad** y las reglas se escriben entre zonas, no entre interfaces. Lo normal es llamarlas `trust` (la LAN), `dmz` y `untrust` (Internet). Así, si mañana añades otra interfaz a la zona, hereda las reglas de esa zona.

## Fase 2 — Reglas entre zonas

Nuestras reglas "LAN a la web de la DMZ", "DMZ no llega a la LAN", etc. son, en Palo Alto, reglas de la **Security policy**: cada una dice zona de origen, zona de destino, servicio o aplicación, y acción (permitir o denegar).

Dos diferencias:

- **Bloqueo por defecto.** En los dos, lo que no se permite se bloquea. En Palo Alto esa regla final se llama *interzone-default* y conviene activarle el registro para ver los intentos, igual que nosotros pusimos "log" en los bloqueos.
- **App-ID.** Palo Alto no mira solo el puerto, sino la **aplicación** (identifica que por el 80 va HTTP de verdad, no otra cosa colada por ese puerto). OPNsense, en estas reglas, filtra por puerto. Es la gran ventaja de un firewall de nueva generación.

## Fase 3 — Publicar la web (NAT)

En OPNsense hicimos un *port forward* (del 8080 de fuera al 80 del servidor) y una regla que lo permite. En Palo Alto son dos cosas separadas, igual que aquí:

1. Una regla de **NAT policy** de tipo *destination NAT* que traduce la IP pública y el puerto 8080 al servidor interno en el 80 (esto es justo el ejemplo que pone la propia documentación de Palo Alto).
2. Una regla de **Security policy** que permita el tráfico de `untrust` a `dmz` hacia ese servicio.

Un detalle que confunde a todos: la regla de seguridad se escribe con la **IP original** (la de antes del NAT) pero con la **zona de destino ya traducida** (la DMZ). En OPNsense esto lo resolvió el "reply-to" que tuvimos que desactivar (ver [errores](errores.md)).

## Fase 4 — VPN

Aquí está la mayor diferencia. Palo Alto **no usa WireGuard**. Para acceso remoto de un usuario (como nuestro móvil) se usa **GlobalProtect**: hay un *portal* y un *gateway*, y el móvil o el portátil se conecta con una app. La autenticación no es solo una clave, sino **certificado del equipo más usuario y contraseña**, y casi siempre un segundo factor (MFA). Para unir dos sedes se usa un túnel **IPSec**.

La idea de fondo es la misma que vimos: solo entra quien se autentica, y una vez dentro se le aplican reglas para que llegue únicamente a lo permitido.

## Incidencia 04 — Saturación y límite de conexiones

El `max-src-states` que pusimos (máximo de conexiones por equipo) tiene dos primos en Palo Alto:

- **Zone Protection:** protege una zona entera y limita las conexiones nuevas por segundo que entran, pero sin distinguir por IP. Sería la primera barrera.
- **DoS Protection:** más fino. Un perfil **clasificado** aplica el límite a **cada IP** por separado, con un umbral de conexiones por segundo y una **duración de bloqueo**. Su pestaña *Resources Protection* limita además las sesiones simultáneas de un equipo, que es lo más parecido a nuestro `max-src-states`.

## Incidencia 05 — Fuerza bruta por SSH

Nuestro refuerzo (5 intentos cada 30 s por equipo y, al pasarse, bloqueo del origen) se hace en Palo Alto de dos formas, que se pueden combinar:

- **DoS Protection clasificado** con la acción de bloquear la IP (*block-ip*) durante un tiempo cuando supera el ritmo. Es casi idéntico a lo que montamos con `overload <virusprot>`.
- **Vulnerability Protection:** un perfil con **firmas de fuerza bruta**. Palo Alto trae firmas que saltan cuando ven muchos intentos en poco tiempo; la documentación recomienda ponerles la acción *block-ip*. Esto es una capa por firma que OPNsense, de serie, no tiene.

## Diagnóstico y registros

Lo que hicimos con Live View, `pfctl` y `tcpdump` se corresponde con:

- **Monitor > Traffic / Threat logs:** ver qué pasa y qué regla actúa.
- **Test > Security Policy Match:** preguntarle al firewall qué regla aplicaría a un tráfico concreto, sin tener que provocarlo. Muy útil para las averías de orden de reglas (nuestra incidencia 02).
- **Packet Capture:** la captura de paquetes, igual que nuestro `tcpdump`.

## Conclusión

OPNsense y Palo Alto resuelven los mismos problemas: separar redes en zonas, permitir solo lo necesario, publicar servicios con NAT, dar acceso remoto seguro y frenar escaneos y fuerza bruta. Palo Alto añade el filtrado por aplicación (App-ID) y las protecciones por firma, a cambio de ser de pago. Entender el laboratorio en OPNsense sirve para entender el Palo Alto: cambia el nombre de los botones, no la idea.

## Fuentes

- [Destination NAT (PAN-OS)](https://docs.paloaltonetworks.com/pan-os/11-1/pan-os-networking-admin/nat/source-nat-and-destination-nat/destination-nat)
- [DoS Protection Profiles and Policy Rules (PAN-OS)](https://docs.paloaltonetworks.com/ngfw/administration/zone-protection-and-dos-protection/zone-defense/dos-protection-profiles-and-policy-rules)
- [Customize the Action for a Brute Force Signature (PAN-OS)](https://docs.paloaltonetworks.com/pan-os/10-2/pan-os-admin/threat-prevention/customize-the-action-and-trigger-conditions-for-a-brute-force-signature)
