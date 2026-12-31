#!/usr/bin/env bash
# Comprueba que el firewall permite y bloquea lo previsto en docs/02-reglas.md
# Uso: bash test-reglas.sh lan|dmz

CLIENTE=${CLIENTE:-10.10.10.10}
SERVIDOR=${SERVIDOR:-10.10.20.10}
FW_DMZ=${FW_DMZ:-10.10.20.1}
INTERNET=${INTERNET:-1.1.1.1}
fallos=0

probar() { # descripcion host puerto esperado(abierto|bloqueado)
  local real=bloqueado
  timeout 3 bash -c "exec 3<>/dev/tcp/$2/$3" 2>/dev/null && real=abierto
  if [ "$real" = "$4" ]; then
    echo "OK    $1 ($2:$3) $real"
  else
    echo "FALLO $1 ($2:$3) esperado $4, obtenido $real"
    fallos=$((fallos + 1))
  fi
}

case "$1" in
  lan)
    probar "LAN a web de la DMZ" "$SERVIDOR" 80 abierto
    probar "LAN a SSH de la DMZ" "$SERVIDOR" 22 abierto
    probar "LAN a puerto no permitido" "$SERVIDOR" 9000 bloqueado
    probar "LAN a Internet" "$INTERNET" 443 abierto
    ;;
  dmz)
    probar "DMZ a SSH de la LAN" "$CLIENTE" 22 bloqueado
    probar "DMZ a la web del firewall" "$FW_DMZ" 443 bloqueado
    probar "DMZ a Internet" "$INTERNET" 443 abierto
    ;;
  *)
    echo "Uso: $0 lan|dmz"
    exit 2
    ;;
esac

echo "Fallos: $fallos"
[ "$fallos" -eq 0 ]
