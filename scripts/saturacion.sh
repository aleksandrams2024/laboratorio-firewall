#!/usr/bin/env bash
# Prueba de carga contra servidor-dmz. Usar solo en el laboratorio propio.
# Tope por nivel: 10 segundos o 300000 peticiones.
AB=${AB:-ab}
ulimit -n 8192
echo "conexiones completadas fallidas pet/s p95_ms max_ms"
for c in ${*:-10 100 500 1000 2000 4000}; do
  $AB -q -r -k -s 5 -t 10 -n 300000 -c $c http://10.10.20.10/ 2>&1 | awk -v c=$c '
    /Complete requests/ {n=$3} /Failed requests/ {f=$3} /Requests per/ {r=$4}
    / 95%/ {p=$2} /100%/ {m=$2} /apr_/ {e=$0}
    END {print c, n, f, r, p, m, e}'
  sleep 5
done
