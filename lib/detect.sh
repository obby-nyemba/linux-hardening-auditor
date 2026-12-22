#!/usr/bin/env bash
# lib/detect.sh: work out which tools this system has

PATH="$PATH:/usr/local/sbin:/usr/sbin:/sbin"

first_found() {
    local cmd
    for cmd in "$@"; do
        if command -v "$cmd" >/dev/null 2>&1; then
            echo "$cmd"
            return 0
        fi
    done
    echo "none"
}

PKG_MANAGER="$(first_found pacman apt dnf apk)"
FIREWALL="$(first_found ufw firewall-cmd nft iptables)"
if [[ -d /run/systemd/system ]]; then INIT="systemd"; else INIT="other"; fi
IS_ROOT=0
[[ "$(id -u)" -eq 0 ]] && IS_ROOT=1
