#!/bin/sh
set -eu
echo "[boot] $(date) uid=$(id -u)"
DATA_DIR="${DATA_DIR:-/home/container/data}"
APP_PORT="${APP_PORT:-8000}"
export DATA_DIR APP_PORT
export HOME="${HOME:-/home/container}"
export PUBLIC_ORIGIN="${PUBLIC_ORIGIN:-https://openlist-z7qf.go.altare.global}"
: "${MAGPIE_WEB_KEY:?set MAGPIE_WEB_KEY}"
mkdir -p "$DATA_DIR/openlist" "$DATA_DIR/magpie-home" /tmp/nginx/client_body /tmp/nginx/proxy /tmp/nginx/fastcgi /tmp/nginx/uwsgi /tmp/nginx/scgi
if [ "$(id -u)" = "0" ]; then exec setpriv --reuid=1000 --regid=1000 --clear-groups /entrypoint.sh; fi
python3 /app/seed-providers.py || true
unset MAGPIE_NO_ACCOUNTS || true
if [ -f "$DATA_DIR/magpie-import.json" ]; then
  echo "[entrypoint] importing magpie accounts from file"
  HOME="$DATA_DIR/magpie-home" /usr/local/bin/magpie accounts import codex "$DATA_DIR/magpie-import.json" --yes && mv "$DATA_DIR/magpie-import.json" "$DATA_DIR/magpie-import.done.json" || echo "[entrypoint] magpie import failed, will retry next boot"
fi
export OPENLIST_ADMIN_PASSWORD="${OPENLIST_ADMIN_PASSWORD:-whcy0011}"
/usr/local/bin/openlist admin set "$OPENLIST_ADMIN_PASSWORD" --data "$DATA_DIR/openlist" || true
node /app/patch-openlist.mjs "$DATA_DIR/openlist/config.json" "${PUBLIC_ORIGIN%/}/openlist" 15244
envsubst '${APP_PORT}' < /etc/nginx/nginx.conf.template > /tmp/nginx.conf
echo "[entrypoint] DATA_DIR=$DATA_DIR APP_PORT=$APP_PORT magpie+openlist"
exec supervisord -c /etc/supervisor/supervisord.conf
