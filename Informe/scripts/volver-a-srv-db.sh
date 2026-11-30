#!/bin/bash
# volver-a-srv-db: vuelve la app FIRULAIS de SRV-WEB a la base propia SRV-DB y apaga el árbitro garbd.
# Instalado en SRV-WEB como /usr/local/sbin/volver-a-srv-db.   Uso: sudo volver-a-srv-db [IP]  (por defecto .17)
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "Correr con sudo: sudo volver-a-srv-db"; exit 1; }

DB=${1:-192.168.20.17}
CONF=/etc/nginx/sites-available/firulais

sed -i -E "s/^(\s*fastcgi_param\s+DB_HOST\s+)[0-9.]+;/\1$DB;/" "$CONF"
nginx -t
systemctl reload nginx
grep -n "DB_HOST" "$CONF"

if systemctl is-enabled --quiet garb 2>/dev/null || systemctl is-active --quiet garb; then
  systemctl disable --now garb >/dev/null 2>&1 || true
  echo "árbitro (servicio garb) detenido y deshabilitado"
fi

echo
echo "La app vuelve a usar $DB. Prender SRV-DATABASE (tu SRV-DB)."
echo "OJO: si un nodo del clúster usa la misma IP $DB, apagarlo antes: dos equipos con la misma IP chocan."
if timeout 3 bash -c "</dev/tcp/$DB/3306" 2>/dev/null; then
  echo "La base en $DB ya responde en el puerto 3306."
else
  echo "La base en $DB todavía no responde (¿SRV-DATABASE apagada?)."
fi
