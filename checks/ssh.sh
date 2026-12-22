#!/usr/bin/env bash
# checks/ssh.sh: weak sshd settings

check_ssh() {
    section "SSH Configuration"
    local cfg="/etc/ssh/sshd_config" effective=""
    [[ -f $cfg ]] || { skip "No sshd_config, SSH server not installed"; return; }

    # sshd -T gives the real settings, including included files
    [[ $IS_ROOT -eq 1 ]] && effective=$(sshd -T 2>/dev/null)
    if [[ -z $effective ]]; then
        skip "Run with sudo to read the effective SSH settings"
        return
    fi
    setting() { awk -v k="$1" '$1==k {print $2; exit}' <<< "$effective"; }

    if [[ $(setting permitrootlogin) == no ]]; then pass "Root SSH login is disabled"
    else warn "Root SSH login is not fully disabled" "Set 'PermitRootLogin no' in $cfg"; fi

    if [[ $(setting passwordauthentication) == no ]]; then pass "SSH password login is disabled"
    else warn "SSH password login is enabled" "Set up keys first, then 'PasswordAuthentication no'"; fi

    if [[ $(setting permitemptypasswords) == yes ]]; then fail "SSH permits empty passwords" "Set 'PermitEmptyPasswords no'"
    else pass "SSH refuses empty passwords"; fi
}
