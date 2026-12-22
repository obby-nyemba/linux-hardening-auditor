#!/usr/bin/env bash
# checks/firewall.sh: is a firewall active?

check_firewall() {
    section "Firewall"
    case "$FIREWALL" in
        ufw)
            if grep -qi '^ENABLED=yes' /etc/ufw/ufw.conf 2>/dev/null; then pass "ufw is enabled"
            else fail "ufw is installed but not enabled" "sudo ufw enable"; fi ;;
        firewall-cmd)
            if firewall-cmd --state >/dev/null 2>&1; then pass "firewalld is running"
            elif [[ $IS_ROOT -eq 1 ]]; then fail "firewalld is not running" "Start the firewalld service"
            else skip "Could not read firewalld state, run with sudo"; fi ;;
        nft|iptables)
            [[ $IS_ROOT -eq 1 ]] || { skip "Run with sudo to read $FIREWALL rules"; return; }
            local rules
            if [[ $FIREWALL == nft ]]; then
                rules=$(nft list ruleset 2>/dev/null | grep -c 'hook input')
            else
                rules=$(iptables -S INPUT 2>/dev/null | grep -cE '^-A|^-P INPUT (DROP|REJECT)')
            fi
            if [[ $rules -gt 0 ]]; then pass "$FIREWALL has incoming rules (review them)"
            else fail "No incoming firewall rules found" "Set up ufw, firewalld or nftables"; fi ;;
        *)  fail "No firewall tool found" "Install ufw with your package manager" ;;
    esac
}
