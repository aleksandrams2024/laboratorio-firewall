# Fase 3: NAT

Objetivo: ver la web de servidor-dmz desde la red de casa usando la IP WAN del firewall.

## Redirección de puerto

En la sección de NAT (Port Forward o Destination NAT, según la versión):

| Campo | Valor |
|---|---|
| Interfaz | WAN |
| Protocolo | TCP |
| Destino | WAN address, puerto 8080 |
| Redirigir a | 10.10.20.10, puerto 80 |
| Regla de filtrado | crear la asociada |

Si la regla asociada no se crea sola, añadir en WAN: permitir TCP hacia 10.10.20.10 puerto 80. El NAT se aplica antes que el filtrado, por eso la regla usa la IP interna.

## Detalle de este laboratorio

El equipo de prueba está en la misma red que la WAN. Si la conexión entra pero la respuesta no vuelve, activar "Disable reply-to" en Firewall > Settings > Advanced.

No abrir puertos en el router de casa: no hace falta y expondría el laboratorio a Internet.

## Comprobación

- [ ] Desde otro equipo de casa: `curl -I http://IP_WAN:8080` devuelve la cabecera de Nginx
- [ ] La conexión se ve en Live View
- [ ] Explicar con mis palabras la diferencia entre NAT de salida y redirección de puerto

## Evidencias

_Captura de la regla, salida de curl y explicación._
