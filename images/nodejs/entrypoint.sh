#!/bin/bash
set -e
cd /home/container
export INTERNAL_IP="$(ip route get 1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1);exit}}')"
echo "Node.js Version: $(node -v)"
echo "npm Version: $(npm -v)"
MODIFIED_STARTUP=$(printf '%s' "$STARTUP" | sed -e 's/{{/${/g' -e 's/}}/}/g')
echo ":/home/container$ ${MODIFIED_STARTUP}"
exec bash -c "$MODIFIED_STARTUP"
