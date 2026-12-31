#!/bin/bash
WEBHOOK_URL="https://discord.com/api/webhooks/..."
THRESHOLD=17
USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')
HOSTNAME=$(hostname)
if [ "$USAGE" -gt "$THRESHOLD" ]; then
    MESSAGE="WARNING: Disk usage di $HOSTNAME sudah ${USAGE}%"
    curl -H "Content-Type: application/json" \
         -X POST \
         -d "{\"content\": \"$MESSAGE\"}" \
         "$WEBHOOK_URL"
else
    echo "AMAN: Disk usage di $HOSTNAME masih ${USAGE}%"
fi
