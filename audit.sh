#!/usr/bin/env bash
# audit.sh: Linux Hardening Auditor (read-only)
# Usage: ./audit.sh [--network]    (use sudo for the full set of checks)

set -uo pipefail
export LC_ALL=C

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

NETWORK=0
source "$SCRIPT_DIR/lib/explain.sh"
case "${1:-}" in
    "") ;;
    --network) NETWORK=1 ;;
    --explain) explain "${2:-}"; exit ;;
    *) echo "Usage: $0 [--network | --explain TOPIC]" >&2; exit 2 ;;
esac

source "$SCRIPT_DIR/lib/report.sh"
source "$SCRIPT_DIR/lib/detect.sh"
source "$SCRIPT_DIR/lib/history.sh"
for f in "$SCRIPT_DIR"/checks/*.sh; do source "$f"; done

if [[ $IS_ROOT -eq 1 ]]; then load_accept /etc/hardening-auditor/accept.conf
else load_accept "${XDG_CONFIG_HOME:-$HOME/.config}/hardening-auditor/accept.conf"; fi

echo -e "${BOLD}Linux Hardening Auditor${NC}"
echo "Host: $(uname -n)  |  Date: $(date)"
echo "Packages: $PKG_MANAGER  |  Firewall: $FIREWALL  |  Init: $INIT"

check_ssh
check_firewall
check_ports
check_updates
check_permissions
check_accounts
check_system
check_suid
check_homes
check_docker
check_vulns
[[ $NETWORK -eq 1 ]] && check_network

print_summary
time_machine
print_top_three
