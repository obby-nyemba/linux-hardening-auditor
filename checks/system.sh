#!/usr/bin/env bash
# checks/system.sh: kernel settings, old services, disk encryption

_sysctl_min() {
    local key="$1" min="$2" val
    val=$(cat "/proc/sys/${key//.//}" 2>/dev/null) || { skip "$key is not readable"; return; }
    if [[ $val -ge $min ]]; then pass "$key = $val"
    else warn "$key = $val (recommended: $min)" "sudo sysctl -w $key=$min (add to /etc/sysctl.d/ to keep it)" "sysctl-$key"; fi
}

_sysctl_zero() {
    local key="$1" val
    val=$(cat "/proc/sys/${key//.//}" 2>/dev/null) || { skip "$key is not readable"; return; }
    if [[ $val -eq 0 ]]; then pass "$key = 0"
    else warn "$key = $val (recommended: 0)" "sudo sysctl -w $key=0" "sysctl-$key"; fi
}

check_system() {
    section "Kernel Settings"
    _sysctl_min kernel.randomize_va_space 2
    _sysctl_min kernel.kptr_restrict 1
    _sysctl_min kernel.dmesg_restrict 1
    _sysctl_min fs.protected_symlinks 1
    _sysctl_min net.ipv4.tcp_syncookies 1
    _sysctl_min kernel.unprivileged_bpf_disabled 1
    _sysctl_zero net.ipv4.conf.all.accept_redirects
    _sysctl_zero net.ipv4.conf.all.accept_source_route

    section "Services"
    if [[ $INIT != systemd ]]; then
        skip "Service check needs systemd"
    else
        local s found=""
        for s in telnet.socket rsh.socket rlogin.socket tftp.service vsftpd.service; do
            systemctl is-active --quiet "$s" && found+="$s "
        done
        if [[ -n $found ]]; then warn "Old or plain-text services running: $found" "sudo systemctl disable --now NAME"
        else pass "No old plain-text services running"; fi
    fi

    section "Disk Encryption"
    local types
    types=$(lsblk -rno TYPE 2>/dev/null)
    if [[ -z $types ]]; then skip "Could not list disks"
    elif grep -qx crypt <<< "$types"; then pass "An encrypted volume is in use"
    else warn "No encrypted volume detected" "Consider LUKS (usually set up at install time)"; fi
}
