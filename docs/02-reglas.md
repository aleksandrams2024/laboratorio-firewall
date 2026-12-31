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

## Por qué está cada regla

**LAN**

1. **Web de la DMZ:** es el servicio que se quiere ofrecer. Se abre solo el puerto 80 y solo hacia ese servidor. Tiene un límite de 300 conexiones por equipo, añadido tras la [incidencia 04](../incidencias/04-saturacion-del-servidor.md).
2. **SSH solo desde cliente-lan:** es la forma de administrar el servidor. Limitarlo a una máquina reduce quién puede intentarlo.
3. **Bloquear el resto hacia la DMZ:** sin esta regla, la siguiente dejaría pasar todo, porque `any` también incluye la DMZ. Guarda registro para ver los intentos.
4. **LAN a Internet:** navegación normal. Va la última porque es la más amplia.

**DMZ**

1. **DNS al firewall:** el servidor necesita resolver nombres para actualizarse. Va antes del bloqueo al firewall, que si no lo cortaría.
2. **Bloquear el resto hacia el firewall:** si alguien toma el servidor, no debe poder abrir la web de administración de OPNsense.
3. **Bloquear hacia la LAN:** es el objetivo de la fase.
4. **DMZ a Internet:** para las actualizaciones. En un entorno real se limitaría a los destinos y puertos necesarios.

Las respuestas no necesitan regla propia: OPNsense recuerda las conexiones permitidas y deja volver su tráfico.

## Cómo se crearon

Las reglas se escribieron en un archivo CSV y se cargaron con el botón de importar de Firewall > Rules. La regla que OPNsense trae para la LAN se conservó como regla 4 y la de IPv6 se desactivó.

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

Probado el 31/12/2026:

- [x] `bash scripts/test-reglas.sh lan` sin fallos: web y SSH abiertos, puerto 9000 bloqueado, Internet abierto
- [x] `bash scripts/test-reglas.sh dmz` sin fallos: SSH de la LAN y web del firewall bloqueados, Internet abierto
- [x] Los bloqueos aparecen en Firewall > Log Files > Live View, cada uno con el nombre de su regla

Antes de las pruebas se comprobó con `ss -tln` que los puertos 22, 80 y 9000 de servidor-dmz y el 22 de cliente-lan estaban escuchando.

## Evidencias

- [Reglas de la LAN y la DMZ](evidencias/fase-2/reglas-lan-dmz.png)
- [Prueba desde la LAN](evidencias/fase-2/test-lan.png)
- [Prueba desde la DMZ](evidencias/fase-2/test-dmz.png)
- [Registro con los bloqueos](evidencias/fase-2/registro-bloqueos.png), recortado para no mostrar direcciones públicas
