# Fase 1: montaje

## Versiones utilizadas

Hipervisor: VMware Workstation 26.0.0 (build 25388281) sobre Windows 11 Home.

Imágenes descargadas el 31/12/2026. El SHA256 calculado en el PC coincide con el publicado en la web oficial de cada una.

| Imagen | Origen | SHA256 |
|---|---|---|
| OPNsense-26.7-dvd-amd64.iso.bz2 | pkg.opnsense.org | `95cafedda6d5b22ce832e249dc2309110fbee19f813ad78cf28bb3d387186bfb` |
| ubuntu-26.04.1-desktop-amd64.iso | releases.ubuntu.com | `601e30fbf5d97759367c632e2c33630665039b7e2158fd068403da3ccf1bda1f` |
| ubuntu-26.04.1-live-server-amd64.iso | releases.ubuntu.com | `cc8a95cde20f6ced61a322420de00f10cc3c90ced545daa46cb9c1a117f1d927` |

## Máquinas virtuales

| Máquina | RAM | Disco | Red |
|---|---|---|---|
| opnsense | 4 GB | 20 GB | 3 tarjetas: WAN, LAN y DMZ |
| cliente-lan (Ubuntu Desktop) | 6 GB | 25 GB | LAN |
| servidor-dmz (Ubuntu Server) | 2 GB | 15 GB | DMZ |

- WAN en modo puente (bridged).
- LAN y DMZ en dos redes internas distintas, sin el DHCP del hipervisor.
- Si la red de casa ya usa alguna red 10.10.x.0/24, cambiar las del laboratorio.

## OPNsense

1. **Antes de arrancar, desconectar la tarjeta WAN en VMware.** OPNsense viene de fábrica con la IP 192.168.1.1, que puede ser la del router de casa ([error 1](errores.md)).
2. Descargar la imagen `dvd` de opnsense.org e instalar entrando como usuario `installer`.
3. En la consola, opción 1: asignar WAN, LAN y OPT1. Comparar las MAC, porque el orden puede no coincidir con el de VMware ([error 2](errores.md)).
4. Opción 2: poner a la LAN la IP 10.10.10.1/24.
5. Conectar la tarjeta WAN en VMware.
6. Desde cliente-lan, abrir https://10.10.10.1 y cambiar la contraseña de root.
7. Activar OPT1, llamarla DMZ y darle la IP 10.10.20.1/24.
8. En la interfaz WAN, desmarcar "Block private networks". Hace falta porque aquí la WAN es la red de casa, que es privada. En una WAN con IP pública se deja marcado.

### Asignación real de las tarjetas

OPNsense no numeró las tarjetas en el orden de VMware: la segunda (LAN) salió como `vmx2` y la tercera (DMZ) como `vmx1`. Se asignaron comparando las MAC.

| Interfaz | Tarjeta | MAC | IP |
|---|---|---|---|
| WAN | vmx0 | 00:50:56:10:00:01 | por DHCP, del router de casa |
| LAN | vmx2 | 00:50:56:10:10:01 | 10.10.10.1/24 |
| DMZ (antes OPT1) | vmx1 | 00:50:56:10:20:01 | 10.10.20.1/24 |

Recién instalado, OPNsense puso la LAN en la primera tarjeta, que es la del puente, con la IP 192.168.1.1. Es la misma que la del router de casa, así que la tarjeta WAN se dejó desconectada en VMware hasta terminar la asignación.

### Ajustes en la web

Hechos el 31/12/2026 desde cliente-lan:

- OPT1 pasó a llamarse DMZ.
- En la WAN se desmarcó "Block private networks". Después de aplicarlo, la WAN mantiene su IP por DHCP y cliente-lan sigue saliendo a Internet (3 de 3 pings a 1.1.1.1). "Block bogon networks" sigue marcado.
- Se creó un usuario administrador propio, en el grupo `admins`, para no usar siempre `root`. Probado: entra en la web y ve los menús de administración.

## Netplan

cliente-lan (`ens160` es la interfaz de este montaje; comprobarla antes con `ip a`):

```yaml
network:
  version: 2
  ethernets:
    ens160:
      dhcp4: false
      addresses: [10.10.10.10/24]
      routes:
        - to: default
          via: 10.10.10.1
      nameservers:
        addresses: [10.10.10.1]
```

En servidor-dmz es igual, con 10.10.20.10/24 y 10.10.20.1 como gateway y DNS.

Cómo se hizo: la interfaz es `ens160` en las dos. En servidor-dmz la IP se puso en el instalador. En cliente-lan, con NetworkManager, que es quien lleva la red en Ubuntu Desktop:

```bash
nmcli con mod netplan-ens160 ipv4.method manual ipv4.addresses 10.10.10.10/24 ipv4.gateway 10.10.10.1 ipv4.dns 10.10.10.1
nmcli con up netplan-ens160
```

## Comprobación

Probado el 31/12/2026:

- [x] `ping -c3 10.10.10.1` responde desde cliente-lan: 3 de 3, 0,47 ms de media
- [x] cliente-lan navega por Internet: 3 de 3 pings a 1.1.1.1 y https://ubuntu.com abre en Firefox
- [x] servidor-dmz todavía no sale a Internet: una interfaz nueva bloquea todo hasta que tenga reglas. 0 de 3 pings a 1.1.1.1 y `curl` agota el tiempo (código 28), aunque sí ve la MAC del firewall en 10.10.20.1

Al abrir https://10.10.10.1 el navegador avisa de que el certificado es autofirmado. Antes de aceptarlo se comprobó que su huella SHA256 es la misma que muestra la consola de OPNsense.

## Evidencias

- [Interfaces en la consola de OPNsense](evidencias/fase-1/opnsense-interfaces.png), antes de conectar la WAN
- [Ping de cliente-lan al firewall](evidencias/fase-1/cliente-lan-ping-firewall.png)
- [cliente-lan con salida a Internet](evidencias/fase-1/cliente-lan-internet.png)
- [servidor-dmz sin salida a Internet](evidencias/fase-1/servidor-dmz-sin-internet.png)
