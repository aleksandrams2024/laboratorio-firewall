# Incidencia 01: la web publicada no responde

> Avería de práctica provocada y resuelta en este laboratorio el 31/12/2026.

## Resumen

La web de servidor-dmz dejó de abrirse desde la red de casa. La redirección de puerto apuntaba a una IP donde no hay ningún equipo.

## Configuraciones y versiones utilizadas

OPNsense 26.7, con las reglas de [docs/02-reglas.md](../docs/02-reglas.md) y el NAT de [docs/03-nat.md](../docs/03-nat.md). servidor-dmz con Ubuntu Server 26.04.1 y Nginx.

## Pasos para reproducir

1. En Firewall > NAT > Destination NAT, cambiar "Redirect Target IP" de 10.10.20.10 a 10.10.20.11.
2. Guardar y aplicar.
3. Desde otro equipo de casa: `curl -I http://IP_WAN:8080`

## Comportamiento actual

`curl` agota el tiempo de espera (código 28).

## Comportamiento deseado

`HTTP/1.1 200 OK`

## Diagnóstico

1. **¿Llega al firewall y la bloquea una regla?** No la bloquea. En Live View la conexión sale redirigida (`rdr`) y permitida (`pass`). El destino es 10.10.20.11, cuando antes era 10.10.20.10. [Registro](../docs/evidencias/fase-5/01-registro-nat.png)
2. **¿Responde ese destino?** No. En la consola de OPNsense, `tcpdump -ni vmx1 host 10.10.20.11` muestra al firewall preguntando quién tiene esa IP, sin respuesta. `arp -an` la deja como `incomplete`. [Captura](../docs/evidencias/fase-5/01-arp-sin-respuesta.png)
3. **¿Está caído el servidor?** No. 10.10.20.10 sí aparece en la tabla ARP con su MAC.

## Causa y solución

La IP de destino de la redirección estaba mal. Se volvió a poner 10.10.20.10 y se aplicó. Después, `curl` devolvió `HTTP/1.1 200 OK`.
