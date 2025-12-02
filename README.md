#   NGINX Webserver Setup and Monitoring using AWS EC2

## 📌 Project Overview
This project sets up an Ubuntu EC2 instance running Nginx and includes a custom monitoring script that checks:
- Webserver (nginx) status 
- Disk usage 
- CPU load average 

The script runs every 5 minutes using cron and logs results to `/var/log/webserver-monitor.log`.
If Nginx goes down, the script automatically restarts it.

This project demonstrates Linux admin, systemctl, cron, monitoring, and troubleshooting skills.

---------------------

## 🏗️ Architecture
- AWS EC2 (Ubuntu 22.04)
- Nginx webserver
- Custom Bash monitoring script
- Cron job for periodic checks
- Log file for monitoring output

------------------------

## 🚀 Steps to Deploy

### **1. Launch Ubuntu EC2 Instance**
- OS: Ubuntu 22.04 LTS 
- Open ports: 
  - Port 22 (SSH) – Your IP 
  - Port 80 (HTTP) – 0.0.0.0/0 
- SSH into the instance:
```bash
ssh -i mykey.pem ubuntu@<EC2_PUBLIC_IP>

#install nginx
sudo apt update
sudo apt install -y nginx
sudo systemctl enable --now nginx

#add web content
sudo nano /var/www/html/index.html
<h1>EC2 Linux Webserver Project</h1>
<p>Nginx running on Ubuntu EC2.</p>

#create monitoring script
sudo nano /usr/local/bin/webserver-monitor.sh

#!/bin/bash
LOG="/var/log/webserver-monitor.log"
DATE=$(date '+%Y-%m-%d %H:%M:%S')

systemctl is-active --quiet nginx
STATUS=$?

DISK=$(df -h / | awk 'NR==2{print $5}')
LOAD=$(uptime | awk -F'load average:' '{print $2}' | cut -d',' -f1)

echo "[$DATE] nginx=$STATUS disk=$DISK load=$LOAD" >> "$LOG"

if [ $STATUS -ne 0 ]; then
  systemctl restart nginx
  echo "[$DATE] nginx restarted" >> "$LOG"
fi

#make it executable
sudo chmod +x /usr/local/bin/webserver-monitor.sh

#create cronjob
crontab -e

*/5 * * * * /usr/local/bin/webserver-monitor.sh

#create log file
sudo touch /var/log/webserver-monitor.log
sudo chmod 666 /var/log/webserver-monitor.log

#after 5minutes you can read the log using the command
cat /var/log/webserver-monitor.log
