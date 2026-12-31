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

El equipo de prueba está en la misma red que la WAN. **Antes de probar, marcar "Disable reply-to" en Firewall > Settings > Advanced.** Sin ese ajuste, el móvil recibía `ERR_CONNECTION_RESET` ([error 6](errores.md)). En un firewall con varias salidas a Internet conviene dejarlo como viene.

No abrir puertos en el router de casa: no hace falta y expondría el laboratorio a Internet.

## Por qué se hace así

- **Puerto 8080 fuera y 80 dentro:** el puerto que se ve desde fuera no tiene que ser el del servidor. La redirección cambia la dirección y el puerto de destino.
- **Regla asociada:** la redirección solo traduce, no da permiso. Sin una regla que lo permita, la WAN bloquea la conexión. Se eligió "Register rule" para que OPNsense la cree junto con la redirección.
- **Solo un puerto hacia un servidor:** desde la WAN se llega a la web de la DMZ y a nada más. Si alguien toma ese servidor, las reglas de la fase 2 le impiden pasar a la LAN.

## Comprobación

Probado el 31/12/2026 desde el PC Windows donde corren las máquinas, que está en la red de la WAN:

- [x] `curl -I http://IP_WAN:8080` devuelve la cabecera de Nginx. Antes de aplicar la redirección, la misma prueba agotaba el tiempo de espera
- [x] La conexión se ve en Live View: primero la redirección (`rdr`), después el permiso de la regla "Web de la DMZ por el 8080"
- [x] Desde otro equipo de casa: el móvil, por wifi y sin VPN, abre la página de Nginx. Antes de marcar "Disable reply-to" daba `ERR_CONNECTION_RESET`
- [x] Explicar con mis palabras qué hace el NAT

Desde el PC funcionaba con y sin "Disable reply-to"; desde el móvil, solo con el ajuste marcado.

Salida de curl:

```
HTTP/1.1 200 OK
Server: nginx/1.28.3 (Ubuntu)
Content-Type: text/html
Content-Length: 615
```

## Qué hace el NAT, con mis palabras

> Es el filtro que lleva y reenvía peticiones al DMZ.

**Nota:** el NAT es la parte que reenvía: cambia la dirección y el puerto de destino para que la petición llegue a servidor-dmz. Quien filtra, es decir, quien decide si pasa o no, son las reglas del firewall. Esto es la redirección de puerto, de fuera hacia dentro. El NAT de salida hace lo contrario: permite que los equipos internos salgan a Internet con la IP de la WAN.

## Evidencias

- [Regla de NAT](evidencias/fase-3/regla-nat.png)
- [La web en el móvil a través del NAT](evidencias/fase-3/movil-web-nat.png), con parte de la IP tapada
- [Ajuste "Disable reply-to"](evidencias/fase-3/ajuste-reply-to.png)
- [Registro con la redirección](evidencias/fase-3/registro-nat.png), recortado para no mostrar direcciones públicas
