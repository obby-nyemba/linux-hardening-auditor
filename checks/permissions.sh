#!/usr/bin/env bash
# checks/permissions.sh: sensitive file permissions

check_permissions() {
    section "File Permissions"
    local f mode bad
    for f in /etc/passwd /etc/group; do
        mode=$(stat -c %a "$f" 2>/dev/null) || continue
        if (( 8#$mode & 8#022 )); then fail "$f is writable by others ($mode)" "sudo chmod 644 $f"
        else pass "$f permissions are safe ($mode)"; fi
    done
    mode=$(stat -c %a /etc/shadow 2>/dev/null)
    if [[ -n $mode ]]; then
        if (( 8#$mode & 8#027 )); then fail "/etc/shadow is too open ($mode)" "sudo chmod 600 /etc/shadow"
        else pass "/etc/shadow permissions are safe ($mode)"; fi
    fi
    bad=$(find /etc -xdev -type f -perm -0002 2>/dev/null | head -n 5)
    if [[ -n $bad ]]; then fail "World-writable files in /etc: $(tr '\n' ' ' <<< "$bad")" "sudo chmod o-w FILE"
    else pass "No world-writable files found in /etc"; fi
}
