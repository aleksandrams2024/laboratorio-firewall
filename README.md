# Laboratorio de firewall con OPNsense

Laboratorio propio para aprender a administrar un firewall: segmentación de redes, reglas, NAT, VPN y resolución de averías.

**Estado:** en curso. Marco cada fase cuando la he probado y he subido las evidencias.

## Topología

```
        Red de casa / Internet
                 |
              WAN (DHCP)
          +-------------+
          |  OPNsense   |---- VPN WireGuard 10.10.30.0/24
          +-------------+
     LAN .1 |         | .1 DMZ
  10.10.10.0/24    10.10.20.0/24
            |         |
     cliente-lan   servidor-dmz
     10.10.10.10   10.10.20.10
```

## Avance

- [x] Fase 1: [montaje de las máquinas y las redes](docs/01-montaje.md)
- [x] Fase 2: [reglas entre LAN, DMZ e Internet](docs/02-reglas.md)
- [x] Fase 3: [publicar un servicio con NAT](docs/03-nat.md)
- [x] Fase 4: [VPN WireGuard desde el móvil](docs/04-vpn.md)
- [x] Fase 5: [averías provocadas y resueltas](docs/05-averias.md)
- [x] Extra: [equivalencias con Palo Alto](docs/06-palo-alto.md)
- [x] Extra: [IDS/IPS con Suricata: detectar y bloquear intrusiones](incidencias/06-ids-ips-con-suricata.md)

## Si algo falla

Los [errores encontrados](docs/errores.md) explican el síntoma, la causa y la solución de cada fallo de este montaje.

## Comprobar las reglas

```bash
bash scripts/test-reglas.sh lan   # desde cliente-lan
bash scripts/test-reglas.sh dmz   # desde servidor-dmz
```

El script intenta cada conexión y compara el resultado con lo que debería permitir o bloquear el firewall.

## Tecnologías

OPNsense, Ubuntu Server, Netplan, Nginx, WireGuard, Suricata (IDS/IPS) y Bash.

## Qué he aprendido

He aprendido a separar una red en LAN y DMZ y a permitir solo el tráfico necesario. El orden de las reglas importa: una regla amplia colocada antes de tiempo anula los bloqueos. También he publicado un servicio con NAT, he limitado el acceso por VPN y he visto la diferencia entre detectar un ataque y bloquearlo con Suricata. Para buscar fallos, primero miro los registros del firewall y después sigo el camino del tráfico.
