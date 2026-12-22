#!/usr/bin/env bash
# install.sh: schedule a daily audit. Usage: sudo ./install.sh [HH:MM]
set -euo pipefail
time="${1:-18:00}"
[[ $(id -u) -eq 0 && -n ${SUDO_USER:-} ]] || { echo "Run with sudo from your normal account"; exit 1; }
[[ $time =~ ^([01][0-9]|2[0-3]):[0-5][0-9]$ ]] || { echo "Time must be HH:MM"; exit 1; }
[[ -d /run/systemd/system ]] || { echo "This installer needs systemd"; exit 1; }

src="$(cd "$(dirname "$0")" && pwd)"
dest=/usr/local/lib/hardening-auditor
mkdir -p "$dest"
cp -r "$src"/{audit.sh,notify.sh,lib,checks} "$dest/"
chown -R root:root "$dest"
chmod -R go-w "$dest"
chmod 755 "$dest/audit.sh" "$dest/notify.sh"

cat > /etc/systemd/system/hardening-audit.service <<UNIT
[Unit]
Description=Linux Hardening Auditor

[Service]
Type=oneshot
Environment=NOTIFY_USER=$SUDO_USER
ExecStart=$dest/notify.sh
UNIT

cat > /etc/systemd/system/hardening-audit.timer <<UNIT
[Unit]
Description=Daily hardening audit

[Timer]
OnCalendar=*-*-* $time
Persistent=true

[Install]
WantedBy=timers.target
UNIT

systemctl daemon-reload
systemctl enable hardening-audit.timer
systemctl restart hardening-audit.timer
echo "Scheduled daily at $time"
