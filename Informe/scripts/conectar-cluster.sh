#!/bin/bash
# conectar-cluster: pasa la app FIRULAIS de SRV-WEB a la VIP del clúster de BD (punto 10).
# Instalado en SRV-WEB como /usr/local/sbin/conectar-cluster.
#
# Uso:   sudo conectar-cluster [VIP]                      (VIP por defecto: 192.168.20.25)
# Con el árbitro garbd en SRV-WEB (si el clúster lo usa):
#        sudo ARBITRO=si NODOS="192.168.20.17 192.168.20.22" GRUPO=FIRULAIS_DB conectar-cluster
# Volver a la base propia (SRV-DB):  sudo volver-a-srv-db
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "Correr con sudo: sudo conectar-cluster"; exit 1; }

VIP=${1:-192.168.20.25}
CONF=/etc/nginx/sites-available/firulais
COPIA=/root/firulais.nginx.antes-cluster
ok()    { echo "   OK     $*"; }
aviso() { echo "   AVISO  $*"; }
mal()   { echo "   ERROR  $*"; exit 1; }

echo "1) ¿Responde la base en la VIP $VIP:3306?"
if timeout 3 bash -c "</dev/tcp/$VIP/3306" 2>/dev/null; then
  ok "puerto 3306 abierto"
else
  mal "la VIP no responde. ¿Está prendido el clúster y las PCs están en la misma red? Probar: ping $VIP"
fi

echo "2) ¿Entra el usuario de la app por la VIP?"
PASS=$(sed -nE 's/^\s*fastcgi_param\s+DB_PASS\s+(.*);\s*$/\1/p' "$CONF" | head -1)
[ -n "$PASS" ] || mal "no encontré DB_PASS en $CONF"
if NODO=$(MYSQL_PWD="$PASS" mariadb -h "$VIP" -u firulais firulais -N \
            -e "SELECT CONCAT(@@hostname, ' (', COUNT(*), ' equipos)') FROM equipos" 2>&1); then
  ok "atendió el nodo $NODO"
else
  mal "no pude entrar: $NODO
          En un nodo del clúster hay que correr usuarios-firulais-cluster.sql (y cargar el respaldo de la base)."
fi

echo "3) NGINX: DB_HOST -> $VIP"
[ -f "$COPIA" ] || cp -a "$CONF" "$COPIA"
sed -i -E "s/^(\s*fastcgi_param\s+DB_HOST\s+)[0-9.]+;/\1$VIP;/" "$CONF"
grep -qE "server_name[^;]*[[:space:]]$VIP[;[:space:]]" "$CONF" || sed -i -E "s/^(\s*server_name\s+[^;]*);/\1 $VIP;/" "$CONF"
if ! nginx -t; then
  cp -a "$COPIA" "$CONF"
  mal "nginx -t falló: dejé la configuración como estaba"
fi
systemctl reload nginx
grep -nE "DB_HOST|server_name" "$CONF" | sed 's/^/          /'
ok "NGINX recargado (copia de la configuración anterior en $COPIA)"

echo "4) Árbitro garbd"
if [ "${ARBITRO:-no}" = si ]; then
  NODOS=${NODOS:-"192.168.20.17 192.168.20.22"}
  GRUPO=${GRUPO:-FIRULAIS_DB}
  command -v garbd >/dev/null || mal "garbd no está instalado (sudo apt install galera-arbitrator-4)"
  LISTA=$(for n in $NODOS; do printf '%s:4567 ' "$n"; done)
  [ -f /etc/default/garb.orig ] || cp -a /etc/default/garb /etc/default/garb.orig
  cat > /etc/default/garb <<EOF
# Árbitro de Galera para el clúster de BD de FIRULAIS (escrito por conectar-cluster)
GALERA_NODES="${LISTA% }"
GALERA_GROUP="$GRUPO"
EOF
  ufw allow proto tcp from 192.168.20.0/24 to any port 4567 comment 'Galera arbitro (garbd)' >/dev/null
  systemctl enable --now garb >/dev/null 2>&1 || true
  sleep 5
  if systemctl is-active --quiet garb; then ok "garbd activo (nodos: ${LISTA% }, grupo $GRUPO)"
  else aviso "garbd no quedó activo: sudo journalctl -u garb -n 20"; fi
else
  echo "          (sin árbitro: si el clúster usa garbd en SRV-WEB, correr con ARBITRO=si)"
fi

echo "5) Prueba de la app por HTTP"
CODE=$(curl -s -o /dev/null -w '%{http_code}' -H 'Host: 192.168.20.18' -H 'Content-Type: application/json' \
         -d '{"email":"verificacion@firulais.com.ar","password":"x"}' http://127.0.0.1/api/auth/login || true)
if [ "$CODE" = 401 ]; then
  ok "la API consulta la base por la VIP (401 = el usuario de prueba no existe, es lo esperado)"
else
  aviso "la API respondió $CODE (se esperaba 401): mirar sudo tail /var/log/nginx/error.log"
fi
echo
echo "Listo: la app usa el clúster en $VIP. Para volver atrás: sudo volver-a-srv-db"
