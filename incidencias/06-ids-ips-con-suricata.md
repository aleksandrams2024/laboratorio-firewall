# Incidencia 06: detectar y bloquear intrusiones con Suricata

> Prueba de seguridad realizada en este laboratorio el 01/01/2027. Todo el tráfico fue dentro del laboratorio (de cliente-lan hacia servidor-dmz, a través del firewall), nunca contra el router de casa, la Wi-Fi, Internet ni equipos ajenos.

## Resumen

En la [incidencia 05](05-intentos-de-intrusion.md) el firewall frenaba la fuerza bruta por SSH con un límite de conexiones, pero no *avisaba* de que estaba pasando: no había forma de ver un escaneo o un ataque en marcha. Aquí se añade un **IDS/IPS** (Suricata) al firewall para que, además de permitir o bloquear por puerto, **reconozca patrones de ataque** (escaneos, sondeos a bases de datos, escaneos SSH), deje un aviso de cada uno y pueda **cortarlos**.

- **IDS** (detección): mira el tráfico y levanta una alerta, pero lo deja pasar.
- **IPS** (prevención): lo mismo, pero además **descarta** el paquete y corta el ataque.

Se probaron las dos cosas: primero la detección, y luego el bloqueo.

## Configuraciones y versiones utilizadas

- OPNsense 26.7, con el plugin de Suricata (Services > Intrusion Detection).
- Reglas: conjunto **ET Open / emerging-scan** (escaneos de puertos y sondeos a servicios), descargadas desde el propio panel.
- Modo **IPS en línea** con `netmap`, activado sobre las interfaces **LAN** y **WAN**.
- Atacante: cliente-lan (10.10.10.10), ya metido en la LAN. Objetivo: servidor-dmz (10.10.20.10), con Nginx (80) y OpenSSH (22).

## El ajuste clave: qué es "mi red" (HOME_NET)

Suricata divide el mundo en `HOME_NET` (lo que protejo) y `EXTERNAL_NET` (lo de fuera). Muchas reglas de escaneo solo saltan cuando el ataque viene **de fuera hacia dentro**.

Por defecto, `HOME_NET` incluye **todas** las redes privadas (10.x, 172.16.x, 192.168.x). En este laboratorio eso significaba que cliente-lan *y* servidor-dmz eran "mi red" a la vez, así que un ataque de uno a otro se veía como tráfico interno y las reglas de escaneo no saltaban.

La solución fue dejar `HOME_NET` **solo con la DMZ** (`10.10.20.0/24`). Así servidor-dmz es "lo que protejo" y cliente-lan queda como "lo de fuera", y un escaneo de la LAN a la DMZ se reconoce como lo que es.

> Es un ajuste propio de este laboratorio, para poder ensayar los ataques desde dentro. En una red real, `HOME_NET` sería toda la red interna.

## Prueba A — Detección (IDS)

**Qué se hizo.** Desde cliente-lan, un escaneo de puertos de servicios típicos contra servidor-dmz, y una ráfaga de conexiones SSH al puerto 22.

**Resultado.** Suricata levantó las alertas esperadas, todas con origen 10.10.10.10 (cliente-lan) y destino 10.10.20.10 (servidor-dmz), vistas en la interfaz LAN (`vmx2`): escaneo SSH, y sondeos a MySQL (3306), PostgreSQL (5432), MSSQL (1433), etc. En el registro `eve.json` cada una aparece como `event_type: "alert"` con `action: "allowed"` (se detecta, pero se deja pasar).

**Conclusión.** El firewall ahora no solo corta por puerto: *reconoce el patrón* del ataque y deja un aviso con quién, contra quién y qué intentaba. Eso es lo que no había en la incidencia 05.

## Prueba B — Bloqueo (IPS)

**Qué se hizo.** Se cambió la acción de tres reglas de **alertar** a **descartar** (drop): el escaneo SSH y los sondeos a MySQL y PostgreSQL. En OPNsense se hace en Services > Intrusion Detection > Rules: se busca la regla, se pone su acción en *Drop* y se aplica. Las reglas quedan así en el archivo que carga Suricata:

```
drop tcp $EXTERNAL_NET any -> $HOME_NET 22   (ET SCAN Potential SSH Scan; sid:2001219)
drop tcp $EXTERNAL_NET any -> $HOME_NET 3306 (ET SCAN Suspicious inbound to mySQL; sid:2010937)
drop tcp $EXTERNAL_NET any -> $HOME_NET 5432 (ET SCAN Suspicious inbound to PostgreSQL; sid:2010939)
```

- [Las tres reglas en modo drop](../docs/evidencias/fase-6/suricata-reglas-en-drop.png)

**Resultado.** Al repetir el ataque desde cliente-lan, Suricata cortó los intentos. Contando en el registro `eve.json` los eventos `action:"blocked"` antes y después del ataque:

| | Antes | Después |
|---|---|---|
| Intentos **bloqueados** (`blocked`) | 13 | **26** (+13) |
| Intentos permitidos (`allowed`) | 7 | 7 (ninguno nuevo) |

Todos los intentos nuevos salieron bloqueados. Cada bloqueo queda en el registro como `event_type: "drop"` con `"reason":"rules"`. Por ejemplo, el escaneo SSH:

```json
"in_iface":"vmx2","event_type":"drop","src_ip":"10.10.10.10","dest_ip":"10.10.20.10","dest_port":22,
"drop":{"reason":"rules"},
"alert":{"action":"blocked","signature_id":2001219,"signature":"ET SCAN Potential SSH Scan"}
```

- [El ataque desde cliente-lan](../docs/evidencias/fase-6/suricata-ataque-desde-cliente.png)
- [Bloqueos en el registro, antes y después](../docs/evidencias/fase-6/suricata-bloqueos-antes-despues.png)
- [Detección (permitido) frente a bloqueo (cortado)](../docs/evidencias/fase-6/suricata-deteccion-vs-bloqueo.png)

**Conclusión.** Las reglas puestas en *drop* cortan el ataque (SSH, MySQL, PostgreSQL); las que se dejan en *alert* (como el sondeo a MSSQL 1433) solo lo detectan y lo dejan pasar. Se ve la diferencia IDS/IPS en el mismo registro.

## Lo que hay que saber

- **IDS no corta, IPS sí.** En *alert* el ataque se registra pero pasa; en *drop* Suricata descarta el paquete (`reason: rules`).
- **El modo en línea (`netmap`) hace que el tráfico pase por Suricata.** Al reiniciarlo, la consola de OPNsense muestra una ráfaga de mensajes `iflib_netmap_config`; es normal y se calma solo.
- **El escaneo SSH se corta por umbral.** La regla salta a las 5 conexiones en 120 s (`threshold`), así que un uso normal de SSH no la dispara; el ataque sí.
- **Las reglas hay que mantenerlas al día.** El conjunto ET Open se actualiza desde el panel (Download).

## Relación con la incidencia 05

| | Incidencia 05 (firewall) | Esta incidencia (Suricata) |
|---|---|---|
| Escaneo de puertos | se descarta por regla | se **detecta** como escaneo; MySQL/PostgreSQL se **bloquean** |
| Fuerza bruta SSH | límite de 5 conexiones/30s | se **detecta** y se **bloquea** (drop) como SSH scan |
| Aviso de que está pasando | no había | alerta con origen, destino y tipo, en `eve.json` |
