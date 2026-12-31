# Incidencia 05: intentos de intrusión y cómo responde el firewall

> Prueba de seguridad realizada en este laboratorio el 31/12/2026. Todo el tráfico fue dentro del laboratorio (del PC o de cliente-lan hacia el firewall o servidor-dmz), nunca contra el router de casa, la Wi-Fi, Internet ni equipos ajenos.

## Resumen

Tres pruebas de entrada desde fuera y desde dentro del laboratorio: un escaneo de puertos, un intento de usar la VPN sin la clave y un ataque de contraseñas por SSH. Las dos primeras ya estaban bien cubiertas. En la tercera faltaba un límite de intentos, que se añadió.

## Configuraciones y versiones utilizadas

OPNsense 26.7 con las reglas de [docs/02-reglas.md](../docs/02-reglas.md). servidor-dmz con Ubuntu Server 26.04.1 (Nginx y OpenSSH). El PC de casa (192.168.1.141) hace de atacante externo en la red de casa; cliente-lan (10.10.10.10) hace de atacante ya metido en la LAN.

## Prueba A — Escaneo de puertos desde fuera

**Qué se hizo.** Desde el PC, escaneo de los puertos de la IP del firewall (192.168.1.142), como haría alguien de la red de casa.

**Resultado.** Solo responde el **8080** (la web publicada por el NAT). Todo lo demás (SSH, DNS, web de administración, 445, 3389…) sale cerrado. En el firewall se ve el escaneo llegar a la interfaz WAN y ser descartado, salvo el 8080.

- [Escaneo desde el PC](../docs/evidencias/fase-5/05-escaneo-desde-fuera.png)
- [El escaneo llegando a la WAN](../docs/evidencias/fase-5/05-escaneo-en-la-wan.png)

**Conclusión.** La superficie expuesta a Internet es mínima: un solo puerto, el que se quiere publicar. No hizo falta cambiar nada.

## Prueba B — Entrar por la VPN sin la clave

**Qué se hizo.** Desde el PC, tres intentos de inicio de conexión al puerto de la VPN (51820/udp) con datos al azar, sin la clave privada del móvil.

**Resultado.** **Cero respuestas.** WireGuard solo acepta al peer configurado (el móvil) y descarta en silencio todo lo demás, así que un atacante ni siquiera sabe si hay algo escuchando.

- [Intento de VPN](../docs/evidencias/fase-5/05-vpn-intento.png)
- [Único peer válido en el firewall](../docs/evidencias/fase-5/05-vpn-peer-valido.png) (claves tapadas)

**Conclusión.** La VPN autentica por clave, no por contraseña, así que no se puede probar a adivinarla. No hizo falta cambiar nada.

## Prueba C — Adivinar la contraseña por SSH

**Qué se hizo.** Desde cliente-lan (que es el único equipo al que se le permite SSH a servidor-dmz), un script probó 10 contraseñas comunes contra el usuario `lab`.

**Resultado del ataque.** Las 10 fueron rechazadas, pero **el servidor las aceptó todas a trámite**: en su registro aparecen los `Failed password for lab`, uno tras otro, sin ningún freno. Un atacante podría seguir probando sin parar.

- [Intentos desde cliente-lan](../docs/evidencias/fase-5/05-ssh-intentos-cliente.png)
- [Los fallos en el registro de servidor-dmz](../docs/evidencias/fase-5/05-ssh-fuerza-bruta.png)

### Diagnóstico

1. **¿Entró alguna?** No, todas rechazadas. La contraseña real no estaba en la lista.
2. **¿Había algún límite?** No. El servidor atendió los 10 intentos seguidos. Ese es el problema: nada impide seguir probando miles.

### Refuerzo y comprobación

Se añadió un límite en la regla de SSH del firewall: **5 conexiones nuevas cada 30 segundos por equipo**. Al pasarse, el firewall mete al origen en su tabla de bloqueo (`virusprot`) y le corta el paso. Se cargó con el importador CSV de Firewall > Rules, en las opciones avanzadas de la regla.

En `pfctl` la regla queda así: `max-src-conn-rate 5/30, overload <virusprot> flush global`.

| Al repetir el ataque | Antes | Después |
|---|---|---|
| Intentos que atiende el servidor | los 10 seguidos | 5, luego corta |
| El atacante (cliente-lan) | sigue probando | bloqueado, sus conexiones caducan |

Tras pasarse, cliente-lan apareció en la tabla de bloqueo del firewall.

- [El límite en la regla de pf](../docs/evidencias/fase-5/05-ssh-limite-en-pf.png)
- [El atacante metido en la tabla de bloqueo](../docs/evidencias/fase-5/05-ssh-origen-bloqueado.png)
- [El ataque ya frenado](../docs/evidencias/fase-5/05-ssh-intentos-con-limite.png)

### Lo que hay que saber de este límite

- **El equipo que se pasa queda bloqueado** hasta que caduca en la tabla o se le saca a mano. Un uso normal (una o dos conexiones SSH) no llega al límite.
- **Un paso más (opcional):** usar clave en vez de contraseña, o instalar `fail2ban` en el servidor, que banea tras varios fallos. No se hizo para no descargar nada ni cambiar cómo entras.

## Comprobación final

Tras sacar a cliente-lan de la tabla de bloqueo, `test-reglas.sh` dio 0 fallos en la LAN y en la DMZ, el DNS resolvía y la web publicada respondía 200.
