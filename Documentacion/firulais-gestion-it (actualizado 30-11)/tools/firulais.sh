#!/usr/bin/env bash
# Lanzador de escritorio: prende la base de datos y la API (si no están andando) y abre la app.
# Uso: tools/firulais.sh [abrir|detener]
# El acceso "FIRULAIS" del menú de aplicaciones llama a este script.
set -uo pipefail
ROOT=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
URL=http://127.0.0.1:8000
LOG=$ROOT/.dev/api.log
PIDFILE=$ROOT/.dev/api.pid
cd "$ROOT" || exit 1
mkdir -p .dev

avisar() { notify-send -a FIRULAIS -i "$ROOT/backend/public/favicon.svg" "FIRULAIS" "$1" 2>/dev/null || echo "$1"; }
api_anda() { curl -s -o /dev/null -m 2 "$URL/api/auth/me"; }

abrir() {
  if ! tools/dev-db.sh start >>"$LOG" 2>&1; then
    avisar "No arrancó la base de datos. Detalle en .dev/mysql.err"
    exit 1
  fi

  if ! api_anda; then
    if ss -ltn | grep -q '127.0.0.1:8000 '; then
      avisar "El puerto 8000 está ocupado por otro programa."
      exit 1
    fi
    DB_HOST=127.0.0.1 DB_PORT=3307 DB_USER=firulais DB_PASS=firulais \
      setsid nohup php -d extension=pdo_mysql -d opcache.revalidate_freq=0 \
      -S 127.0.0.1:8000 -t backend/public >>"$LOG" 2>&1 </dev/null &
    echo $! >"$PIDFILE"
    for _ in $(seq 150); do api_anda && break; sleep 0.2; done
    if ! api_anda; then
      avisar "No arrancó la API. Detalle en .dev/api.log"
      exit 1
    fi
  fi

  xdg-open "$URL" >/dev/null 2>&1 &
}

detener() {
  [ -f "$PIDFILE" ] && kill "$(cat "$PIDFILE")" 2>/dev/null
  rm -f "$PIDFILE"
  # por si la API la había prendido `npm run api` u otra terminal
  pkill -u "$USER" -f 'php .*-S 127\.0\.0\.1:8000 -t backend/public' 2>/dev/null
  tools/dev-db.sh stop >/dev/null 2>&1
  avisar "Base de datos y API detenidas."
}

case "${1:-abrir}" in
  abrir) abrir ;;
  detener) detener ;;
  *) echo "uso: $0 [abrir|detener]"; exit 1 ;;
esac
