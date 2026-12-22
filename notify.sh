#!/usr/bin/env bash
# notify.sh: run the audit, notify NOTIFY_USER about new problems
dir="$(cd "$(dirname "$0")" && pwd)"
report=$("$dir/audit.sh")
echo "$report"

new=$(grep -c '^NEW ' <<< "$report")
if grep -q '^First run' <<< "$report"; then new=$(grep -c 'FAIL.*\[id:' <<< "$report"); fi
[[ $new -gt 0 ]] || exit 0

uid=$(id -u "${NOTIFY_USER:?}") || exit 1
runuser -u "$NOTIFY_USER" -- env DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$uid/bus" \
    notify-send "Hardening audit" "$new new problem(s). See: journalctl -u hardening-audit" || true
