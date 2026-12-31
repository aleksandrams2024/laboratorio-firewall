# Fase 4: VPN WireGuard

Objetivo: entrar desde el móvil a la web de la DMZ, sin acceso a la LAN. El móvil se conecta por la wifi de casa.

## Servidor (VPN > WireGuard)

1. Crear una instancia: puerto 51820, dirección de túnel 10.10.30.1/24, claves generadas.
2. Crear el peer del móvil con Allowed IPs 10.10.30.2/32 y asociarlo a la instancia.
3. Activar WireGuard y aplicar.

## Móvil (aplicación WireGuard)

```ini
[Interface]
PrivateKey = CLAVE_PRIVADA_DEL_MOVIL
Address = 10.10.30.2/32

[Peer]
PublicKey = CLAVE_PUBLICA_DEL_SERVIDOR
Endpoint = IP_WAN:51820
AllowedIPs = 10.10.20.0/24, 10.10.10.0/24
PersistentKeepalive = 25
```

Después de guardarla, encender el interruptor del túnel y comprobar que "Última comunicación" muestra unos segundos ([error 5](errores.md)).

La LAN está en AllowedIPs a propósito: el tráfico llega al firewall y es la regla quien lo bloquea.

## Reglas

| Interfaz | Acción | Origen | Destino | Puerto |
|---|---|---|---|---|
| WAN | Permitir | any | WAN address | UDP 51820 |
| WireGuard (Group) | Permitir | 10.10.30.0/24 | 10.10.20.10 | TCP 80 |
| WireGuard (Group) | Bloquear + log | any | any | todos |

## Por qué se hace así

- **UDP 51820 abierto en la WAN:** es la única entrada de la VPN. WireGuard no contesta a quien no tenga una clave autorizada.
- **Permitir solo la web de la DMZ:** quien entra por la VPN recibe el acceso que necesita y nada más.
- **Bloquear el resto con registro:** estar dentro de la VPN no da acceso a la LAN, y los intentos quedan apuntados.
- **Solo dos redes en AllowedIPs:** el móvil manda por el túnel el tráfico del laboratorio. El resto de su Internet sigue su camino normal.

## Cómo se configuró

La instancia se creó en VPN > WireGuard > Instances. El móvil se añadió con Peer generator, que muestra un código QR para escanearlo con la aplicación. Las reglas se importaron desde un CSV, como en la fase 2.

El QR contiene la clave privada del móvil: no se guarda ni se publica.

## Comprobación

Probado el 31/12/2026 con el móvil en la wifi de casa:

- [x] VPN > WireGuard > Status muestra un handshake reciente (46 segundos)
- [x] El móvil abre http://10.10.20.10. Nginx registra la visita desde 10.10.30.2 con código 200
- [x] El móvil no llega a 10.10.10.10 y el bloqueo sale en el log con la regla "Bloquear el resto de la VPN"

## Problema encontrado

Al principio la página se quedaba cargando. En OPNsense, el peer aparecía sin handshake y con 0 bytes recibidos, así que el móvil no estaba llegando al firewall. El túnel no estaba activado en la aplicación; al encenderlo, conectó.

## Evidencias

- [Reglas de la VPN](evidencias/fase-4/reglas-vpn.png)
- [Túnel activado en el móvil](evidencias/fase-4/movil-tunel.png) y [su estado](evidencias/fase-4/movil-estado.png), con las claves y la IP tapadas
- [Estado en OPNsense](evidencias/fase-4/opnsense-estado.png)
- [La web de la DMZ en el móvil](evidencias/fase-4/movil-web-dmz.png) y [la visita en Nginx](evidencias/fase-4/nginx-acceso-vpn.png)
- [La LAN no carga en el móvil](evidencias/fase-4/movil-lan-bloqueada.png) y [el bloqueo en el registro](evidencias/fase-4/registro-bloqueo-lan.png)
