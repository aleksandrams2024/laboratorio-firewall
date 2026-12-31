# Fase 2: reglas

Objetivo: que un servidor comprometido en la DMZ no pueda llegar a la LAN.

Las reglas se leen de arriba abajo y se aplica la primera que coincide. Se ponen en la interfaz por la que **entra** el tráfico.

## Interfaz LAN

| Orden | Acción | Origen | Destino | Puerto |
|---|---|---|---|---|
| 1 | Permitir | LAN net | 10.10.20.10 | TCP 80 |
| 2 | Permitir | 10.10.10.10 | 10.10.20.10 | TCP 22 |
| 3 | Bloquear + log | LAN net | DMZ net | todos |
| 4 | Permitir | LAN net | any | todos |

## Interfaz DMZ

| Orden | Acción | Origen | Destino | Puerto |
|---|---|---|---|---|
| 1 | Permitir | DMZ net | DMZ address | TCP/UDP 53 |
| 2 | Bloquear + log | DMZ net | This Firewall | todos |
| 3 | Bloquear + log | DMZ net | LAN net | todos |
| 4 | Permitir | DMZ net | any | todos |

Las reglas son para IPv4. Desactivar la regla IPv6 que viene por defecto en la LAN si no se usa.

## Preparar la prueba

En servidor-dmz:

```bash
sudo apt update && sudo apt install -y nginx openssh-server
python3 -m http.server 9000
```

En cliente-lan:

```bash
sudo apt update && sudo apt install -y openssh-server
```

El puerto 9000 y el SSH de cliente-lan están abiertos a propósito. Así, si la conexión falla, es por el firewall y no porque no haya nada escuchando.

## Comprobación

- [ ] `bash scripts/test-reglas.sh lan` sin fallos
- [ ] `bash scripts/test-reglas.sh dmz` sin fallos
- [ ] Los bloqueos aparecen en Firewall > Log Files > Live View

## Evidencias

_Capturas de las reglas, salida del script y log._
