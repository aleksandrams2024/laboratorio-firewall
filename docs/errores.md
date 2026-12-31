# Errores encontrados y cómo resolverlos

Fallos reales de este montaje. Los pasos de cada fase ya están corregidos para evitarlos.

## 1. OPNsense arranca con la misma IP que el router de casa

- **Síntoma:** recién instalado, OPNsense pone la LAN en la primera tarjeta con la IP 192.168.1.1. Esa tarjeta era la del puente a la red de casa, donde el router ya usa esa IP.
- **Causa:** es la configuración de fábrica, y asigna las tarjetas sin saber cuál es cada una.
- **Solución:** arrancar con la tarjeta WAN desconectada en VMware, asignar las interfaces, poner a la LAN 10.10.10.1/24 y conectar la WAN después.

## 2. Las tarjetas de red salen en otro orden

- **Síntoma:** la segunda tarjeta de VMware aparece en OPNsense como `vmx2` y la tercera como `vmx1`.
- **Causa:** OPNsense no las numera en el orden de VMware.
- **Solución:** comparar las MAC de VMware con las que muestra la consola de OPNsense antes de asignar.

## 3. La interfaz de Ubuntu no se llama como en el ejemplo

- **Síntoma:** los ejemplos usan `ens33`, pero en las dos Ubuntu la interfaz era `ens160`.
- **Causa:** el nombre depende de la tarjeta virtual.
- **Solución:** mirarlo con `ip a` y cambiarlo en los comandos.

## 4. Se cierra el servicio de VMware que controla las máquinas

- **Síntoma:** dejan de funcionar las órdenes de `vmcli` y el servicio `VMAuthdService` aparece detenido. Las máquinas siguen encendidas.
- **Causa probable:** ocurrió al lanzar dos `vmcli` a la vez. No se ha repetido la prueba para confirmarlo.
- **Solución:** en PowerShell como administrador, `Start-Service VMAuthdService`. Después, lanzar las órdenes de una en una.

## 5. La VPN no conecta y la web se queda cargando

- **Síntoma:** el móvil no abre http://10.10.20.10. En VPN > WireGuard > Status, el peer sale sin handshake y con 0 bytes recibidos.
- **Causa:** el túnel no estaba activado en la aplicación del móvil.
- **Solución:** encender el interruptor del túnel y comprobar que "Última comunicación" muestra unos segundos.

## 6. La redirección de puerto funciona desde el PC, pero no desde el móvil

- **Síntoma:** el móvil muestra `ERR_CONNECTION_RESET` al abrir http://IP_WAN:8080. En el registro de OPNsense la conexión está permitida y Nginx responde con código 200.
- **Causa:** la respuesta no vuelve bien. Por defecto, OPNsense envía las respuestas de la WAN al router (`reply-to`), aunque el móvil esté en esa misma red.
- **Solución:** marcar "Disable reply-to" en Firewall > Settings > Advanced y guardar.

## 7. Una máquina se queda colgada después de una instantánea

- **Síntoma:** servidor-dmz seguía respondiendo a la web y al ping, pero sus órdenes no terminaban ni con Ctrl+C. Su disco virtual no registraba cambios desde la instantánea.
- **Causa probable:** el disco se quedó bloqueado al hacer la instantánea con la máquina encendida. A las otras dos no les pasó, y no se ha repetido para confirmarlo.
- **Solución:** reiniciar la máquina desde VMware. Para evitarlo, apagar las máquinas antes de hacer la instantánea.

## Cómo buscar un fallo de conexión

1. ¿Llega al firewall? Mirar Firewall > Log Files > Live View y filtrar por la IP de origen.
2. ¿La bloquea una regla? La columna Label dice cuál.
3. ¿Llega al servidor? Mirar `/var/log/nginx/access.log`.
4. Si llega y el servidor contesta, revisar el camino de vuelta.
