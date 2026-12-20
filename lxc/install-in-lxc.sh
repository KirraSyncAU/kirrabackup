#!/bin/bash
# Install KirraBackup inside a Debian/Ubuntu LXC container.
# Run as root inside the container, from the kirrabackup folder:
#   bash lxc/install-in-lxc.sh
set -euo pipefail

apt-get update
apt-get install -y python3 rclone openssh-client

id kirra >/dev/null 2>&1 || useradd -m -s /usr/sbin/nologin kirra
mkdir -p /opt/kirrabackup
cp -r app.py config.example.json assets /opt/kirrabackup/
[ -f config.json ] && cp config.json /opt/kirrabackup/
[ -f /opt/kirrabackup/config.json ] || cp config.example.json /opt/kirrabackup/config.json
mkdir -p /home/kirra/.ssh
chown -R kirra:kirra /opt/kirrabackup /home/kirra/.ssh
chmod 700 /home/kirra/.ssh

cat > /etc/systemd/system/kirrabackup.service <<'UNIT'
[Unit]
Description=KirraBackup dashboard
After=network-online.target

[Service]
User=kirra
WorkingDirectory=/opt/kirrabackup
ExecStart=/usr/bin/python3 /opt/kirrabackup/app.py --port 8766
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable --now kirrabackup.service
echo "KirraBackup: http://$(hostname -I | awk '{print $1}'):8766/"
echo "Edit /opt/kirrabackup/config.json, add an SSH key for user kirra"
echo "(/home/kirra/.ssh/id_ed25519), then: systemctl restart kirrabackup"
