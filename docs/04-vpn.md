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

La LAN está en AllowedIPs a propósito: el tráfico llega al firewall y es la regla quien lo bloquea.

## Reglas

| Interfaz | Acción | Origen | Destino | Puerto |
|---|---|---|---|---|
| WAN | Permitir | any | WAN address | UDP 51820 |
| WireGuard (Group) | Permitir | 10.10.30.0/24 | 10.10.20.10 | TCP 80 |
| WireGuard (Group) | Bloquear + log | any | any | todos |

## Comprobación

- [ ] VPN > WireGuard > Status muestra un handshake reciente
- [ ] El móvil abre http://10.10.20.10
- [ ] El móvil no llega a 10.10.10.10 y el bloqueo sale en el log

## Evidencias

_Capturas del estado y del log. Tapar claves e IP públicas._
