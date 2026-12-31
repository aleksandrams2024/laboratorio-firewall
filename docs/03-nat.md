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

## Por qué se hace así

- **Puerto 8080 fuera y 80 dentro:** el puerto que se ve desde fuera no tiene que ser el del servidor. La redirección cambia la dirección y el puerto de destino.
- **Regla asociada:** la redirección solo traduce, no da permiso. Sin una regla que lo permita, la WAN bloquea la conexión. Se eligió "Register rule" para que OPNsense la cree junto con la redirección.
- **Solo un puerto hacia un servidor:** desde la WAN se llega a la web de la DMZ y a nada más. Si alguien toma ese servidor, las reglas de la fase 2 le impiden pasar a la LAN.

## Comprobación

Probado el 31/12/2026 desde el PC Windows donde corren las máquinas, que está en la red de la WAN:

- [x] `curl -I http://IP_WAN:8080` devuelve la cabecera de Nginx. Antes de aplicar la redirección, la misma prueba agotaba el tiempo de espera
- [x] La conexión se ve en Live View: primero la redirección (`rdr`), después el permiso de la regla "Web de la DMZ por el 8080"
- [ ] Repetir la prueba desde otro equipo de casa
- [ ] Explicar con mis palabras la diferencia entre NAT de salida y redirección de puerto

No hizo falta tocar "Disable reply-to".

Salida de curl:

```
HTTP/1.1 200 OK
Server: nginx/1.28.3 (Ubuntu)
Content-Type: text/html
Content-Length: 615
```

## Evidencias

- [Regla de NAT](evidencias/fase-3/regla-nat.png)
- [Registro con la redirección](evidencias/fase-3/registro-nat.png), recortado para no mostrar direcciones públicas
