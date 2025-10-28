#!/bin/sh
set -e

TEMPLATE=/etc/nginx/nginx.conf.template
OUTPUT=/etc/nginx/nginx.conf

# Map logical names to Docker service hostnames and ports
: "${BLUE_UPSTREAM:=app_blue:3000}"
: "${GREEN_UPSTREAM:=app_green:3000}"
: "${ACTIVE_POOL:=blue}"

# Build server definitions depending on ACTIVE_POOL
if [ "$ACTIVE_POOL" = "blue" ]; then
  # primary: blue, backup: green
  PRIMARY_SERVER="$BLUE_UPSTREAM"
  BACKUP_SERVER="$GREEN_UPSTREAM"
else
  PRIMARY_SERVER="$GREEN_UPSTREAM"
  BACKUP_SERVER="$BLUE_UPSTREAM"
fi

# Replace placeholders in the template with concrete values
# We'll replace things like ${ACTIVE_POOL}_upstream_primary with actual host:port
# Create temporary file with server lines
sed \
  -e "s|\${ACTIVE_POOL}_upstream_primary|$PRIMARY_SERVER|g" \
  -e "s|\${ACTIVE_POOL}_upstream_backup|$BACKUP_SERVER|g" \
  "$TEMPLATE" > "$OUTPUT"

# Launch nginx in the foreground (so container doesn't exit)
nginx -g "daemon off;" &
NGINX_PID=$!

# Watch for SIGHUP to reload config (so you can change .env and restart container)
trap 'echo "Reloading nginx..."; nginx -s reload' HUP

wait $NGINX_PID
