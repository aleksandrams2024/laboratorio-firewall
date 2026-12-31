# Incidencia 03: servidor-dmz tiene Internet, pero no resuelve nombres

> Avería de práctica provocada y resuelta en este laboratorio el 31/12/2026.

## Resumen

servidor-dmz llegaba a Internet por IP, pero no por nombre. Faltaba la regla que le deja consultar el DNS del firewall.

## Configuraciones y versiones utilizadas

OPNsense 26.7, con las reglas de [docs/02-reglas.md](../docs/02-reglas.md) y el NAT de [docs/03-nat.md](../docs/03-nat.md). servidor-dmz con Ubuntu Server 26.04.1 y Nginx.

## Pasos para reproducir

1. En Firewall > Rules, desactivar "DNS de la DMZ al firewall". Se desactivó en lugar de borrarla; el efecto es el mismo.
2. Aplicar.
3. En servidor-dmz: `ping -c2 1.1.1.1` y `resolvectl query --cache=no opnsense.org`

## Comportamiento actual

El ping responde 2 de 2, pero la consulta termina en `resolve call failed: Connection timed out`.

## Comportamiento deseado

La consulta devuelve las IP de opnsense.org.

## Diagnóstico

1. **¿Hay salida a Internet?** Sí, 1.1.1.1 responde. El fallo es solo de nombres. [Prueba](../docs/evidencias/fase-5/03-ip-si-nombre-no.png)
2. **¿Llegan las consultas al firewall?** Sí, y las bloquea. En Live View, 10.10.20.10 hacia 10.10.20.1:53 sale como `block`, con la regla "DMZ no administra el firewall". [Registro](../docs/evidencias/fase-5/03-registro-dns-bloqueado.png)
3. **¿Por qué esa regla?** Bloquea todo lo que va al propio firewall. La excepción del puerto 53, que va justo encima, estaba desactivada.

`test-reglas.sh dmz` daba 0 fallos con esta avería, porque prueba IP y no nombres. Conviene hacer también la consulta DNS.

## Causa y solución

Se volvió a activar "DNS de la DMZ al firewall" y se aplicó. La consulta [devolvió las IP](../docs/evidencias/fase-5/03-dns-arreglado.png) y el script siguió en 0 fallos.
