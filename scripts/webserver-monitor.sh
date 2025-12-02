#!/bin/bash
LOG="/var/log/webserver-monitor.log"
DATE=$(date '+%Y-%m-%d %H:%M:%S')

# Check service
systemctl is-active --quiet nginx
STATUS=$?

# Disk usage
DISK=$(df -h / | awk 'NR==2{print $5}')

# Load average
LOAD=$(uptime | awk -F'load average:' '{print $2}' | cut -d',' -f1)

echo "[$DATE] nginx=$STATUS disk=$DISK load=$LOAD" >> "$LOG"

# Auto restart if down
if [ $STATUS -ne 0 ]; then
  systemctl restart nginx
  echo "[$DATE] nginx restarted" >> "$LOG"
fi

