# Incidencia 02: la DMZ llega a la LAN y al firewall

> Avería de práctica provocada y resuelta en este laboratorio el 31/12/2026.

## Resumen

servidor-dmz podía conectarse a cliente-lan y a la web de administración del firewall. Los bloqueos seguían activados, pero estaban por debajo de una regla que lo permite todo.

## Configuraciones y versiones utilizadas

OPNsense 26.7, con las reglas de [docs/02-reglas.md](../docs/02-reglas.md) y el NAT de [docs/03-nat.md](../docs/03-nat.md). servidor-dmz con Ubuntu Server 26.04.1 y Nginx.

## Pasos para reproducir

1. En Firewall > Rules, marcar "DMZ a Internet" y moverla delante de "DMZ no administra el firewall".
2. Aplicar.
3. En servidor-dmz: `bash test-reglas.sh dmz`

## Comportamiento actual

```
FALLO DMZ a SSH de la LAN (10.10.10.10:22) esperado bloqueado, obtenido abierto
FALLO DMZ a la web del firewall (10.10.20.1:443) esperado bloqueado, obtenido abierto
OK    DMZ a Internet (1.1.1.1:443) abierto
Fallos: 2
```

## Comportamiento deseado

Los dos primeros destinos bloqueados, e Internet abierto: 0 fallos.

## Diagnóstico

1. **¿Qué falla?** Solo lo que debía estar bloqueado. Internet sigue funcionando, así que no es un problema de red. [Prueba](../docs/evidencias/fase-5/02-test-con-fallos.png)
2. **¿Se han borrado o desactivado los bloqueos?** No, siguen en la lista y activados.
3. **¿En qué orden están?** "DMZ a Internet", que permite cualquier destino, está por encima de los dos bloqueos. [Reglas](../docs/evidencias/fase-5/02-reglas-mal-ordenadas.png)

## Causa y solución

OPNsense aplica la primera regla que coincide, porque tienen "Quick" marcado. "Cualquier destino" incluye la LAN y el propio firewall, así que los bloqueos no llegaban a usarse. Se devolvió "DMZ a Internet" al final de las reglas de la DMZ y se aplicó. La prueba volvió a dar [0 fallos](../docs/evidencias/fase-5/02-test-arreglado.png).

Es la avería más peligrosa de las tres: nada deja de funcionar, así que nadie se queja. Solo se detecta probando los bloqueos.
