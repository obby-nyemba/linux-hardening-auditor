#!/usr/bin/env bash
# checks/accounts.sh: risky accounts and sudo rules

check_accounts() {
    section "Accounts"
    local extra empty
    extra=$(awk -F: '$3==0 && $1!="root" {print $1}' /etc/passwd | tr '\n' ' ')
    if [[ -n $extra ]]; then fail "Extra UID 0 accounts: $extra" "Remove them or change their UID"
    else pass "Only root has UID 0"; fi

    [[ $IS_ROOT -eq 1 ]] || { skip "Run with sudo to check passwords and sudo rules"; return; }

    empty=$(awk -F: '$2=="" {print $1}' /etc/shadow | tr '\n' ' ')
    if [[ -n $empty ]]; then fail "Accounts with empty passwords: $empty" "sudo passwd -l USER"
    else pass "No empty passwords"; fi

    if [[ ! -f /etc/sudoers ]]; then skip "sudo is not installed"
    elif grep -rEqs '^[^#]*NOPASSWD' /etc/sudoers /etc/sudoers.d; then warn "Some sudo rules need no password" "Review with: sudo visudo"
    else pass "No NOPASSWD sudo rules"; fi
}
