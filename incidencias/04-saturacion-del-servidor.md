# Incidencia 04: un solo equipo satura la web

> Prueba de carga realizada en este laboratorio el 31/12/2026. El tráfico fue solo de cliente-lan a servidor-dmz, durante 10 segundos por nivel.

## Resumen

Un equipo de la LAN podía ocupar casi todas las conexiones de la web de servidor-dmz. A partir de 1000 conexiones a la vez, parte de sus peticiones fallaban. La web no llegó a caerse para otro equipo. Se puso en OPNsense un límite de 300 conexiones por equipo.

## Configuraciones y versiones utilizadas

OPNsense 26.7, con las reglas de [docs/02-reglas.md](../docs/02-reglas.md). servidor-dmz con Ubuntu Server 26.04.1, 2 procesadores y Nginx con su configuración por defecto. ApacheBench 2.3, del paquete `apache2-utils` de Ubuntu.

## Pasos para reproducir

Solo en un laboratorio propio: lanzar esto contra un equipo ajeno puede ser delito.

1. En cliente-lan: `sudo apt install -y apache2-utils`
2. `bash scripts/saturacion.sh`
3. Mientras tanto, en servidor-dmz, contar las conexiones: `ss -Htn state established sport = :80 | wc -l`

## Comportamiento actual

| Conexiones a la vez | Peticiones completadas | Fallidas | Peticiones por segundo | El 95 % tarda menos de | La más lenta |
|---|---|---|---|---|---|
| 10 | 210108 | 0 | 21011 | 1 ms | 3 ms |
| 100 | 246463 | 0 | 24639 | 7 ms | 17 ms |
| 500 | 236459 | 0 | 23642 | 29 ms | 68 ms |
| 1000 | 179252 | 1341 | 17884 | 65 ms | 208 ms |
| 2000 | 119264 | 80653 | 11807 | 291 ms | 2,3 s |
| 4000 | 106737 | 92648 | 10622 | 591 ms | 7,7 s |

[Captura](../docs/evidencias/fase-5/04-carga-sin-limite.png)

Durante la prueba, el PC anfitrión pidió la web dos veces por segundo a través del NAT. Siempre recibió un 200, en 42 ms como mucho.

## Comportamiento deseado

Que un solo equipo no pueda ocupar todas las conexiones del servidor.

## Diagnóstico

1. **¿Cuándo empieza a fallar?** Entre 500 y 1000 conexiones a la vez.
2. **¿Cuántas acepta el servidor?** Al pedir 2000, solo había unas [1400 abiertas](../docs/evidencias/fase-5/04-conexiones-sin-limite.png).
3. **¿De dónde sale ese tope?** Nginx tiene `worker_connections 768` y 2 procesos: 1536 como máximo. Lo más probable es que, cerca de ese número, cierre conexiones para aceptar otras. Su registro de errores no lo muestra, así que no está confirmado.

## Causa y solución

La regla "LAN a web de la DMZ" no limitaba cuántas conexiones podía abrir cada equipo. Se le puso `max-src-states` a 300, por debajo del punto en el que empezaba a fallar. Se cargó con el importador CSV de Firewall > Rules; el campo pertenece a las opciones avanzadas de la regla.

| Al pedir 2000 conexiones | Sin límite | Con límite |
|---|---|---|
| Conexiones abiertas en servidor-dmz | unas 1400 | [300 como máximo](../docs/evidencias/fase-5/04-conexiones-con-limite-y-dmz.png) |
| Equipo que satura | sigue, con muchos fallos | se queda esperando y `ab` se detiene |
| Otro equipo, por el NAT | 200 | 200 |

En el firewall, `pfctl -sS` muestra a cliente-lan parado en 300, y el contador `src-limit` suma los intentos rechazados. [Captura](../docs/evidencias/fase-5/04-limite-en-el-firewall.png)

### Lo que hay que saber de este límite

- **El equipo frenado tarda en volver a entrar.** Las conexiones ya cerradas siguen contando un rato: cliente-lan recuperó la web [a los 85 segundos](../docs/evidencias/fase-5/04-recuperacion-y-lan.png).
- **También salta con menos conexiones a la vez si se renuevan muy deprisa.** Al repetir la serie, con 100 ya se llegó al límite.
- **Solo protege desde la LAN.** Las entradas por el NAT y por la VPN no tienen límite.
- **No sirve contra un ataque desde muchos equipos**, porque cuenta por cada origen.

Al terminar, `test-reglas.sh` dio 0 fallos en la LAN y en la DMZ, el DNS respondía y la web publicada devolvía 200.
