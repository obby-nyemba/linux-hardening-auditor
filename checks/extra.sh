#!/usr/bin/env bash
# checks/extra.sh: SUID files, SSH keys, home folders, docker group, arch-audit

_owned() {
    local f="$1" p
    for p in "$f" "${f#/usr}"; do
        case "$PKG_MANAGER" in
            pacman) pacman -Qo "$p" ;;
            apt) dpkg -S "$p" ;;
            dnf) rpm -qf "$p" ;;
            apk) apk info --who-owns "$p" ;;
        esac >/dev/null 2>&1 && return 0
    done
    return 1
}

check_suid() {
    section "SUID Files"
    [[ $PKG_MANAGER != none ]] || { skip "Needs a supported package manager"; return; }
    local f found=0
    while IFS= read -r f; do
        _owned "$f" || { warn "SUID file not owned by any package: $f" "Check it, then: sudo chmod u-s '$f'"; found=1; }
    done < <(find / /home /tmp /var -xdev -type f -perm -4000 2>/dev/null | sort -u)
    [[ $found -eq 1 ]] || pass "All SUID files found belong to packages"
}

_homes() {
    if [[ $IS_ROOT -eq 1 ]]; then awk -F: '($3==0 || ($3>=1000 && $3<65534)) {print $6}' /etc/passwd | sort -u
    else echo "$HOME"; fi
}

check_homes() {
    section "SSH Keys and Home Folders"
    local h f mode bad=0
    while IFS= read -r h; do
        [[ -d $h && $h != / ]] || continue
        mode=$(stat -c %a "$h")
        if (( 8#$mode & 8#007 )); then warn "Other users can access $h ($mode)" "chmod 750 '$h'"; bad=1; fi
        for f in "$h"/.ssh/*; do
            [[ -f $f ]] && head -n 1 "$f" 2>/dev/null | grep -q 'PRIVATE KEY' || continue
            mode=$(stat -c %a "$f")
            if (( 8#$mode & 8#077 )); then fail "Private key is exposed: $f ($mode)" "chmod 600 '$f'"; bad=1; fi
        done
    done < <(_homes)
    [[ $bad -eq 1 ]] || pass "Home folders and private keys are protected"
}

check_docker() {
    section "Docker Group"
    local members
    members=$(awk -F: '$1=="docker" {print $4}' /etc/group)
    if [[ -n $members ]]; then warn "docker group gives root-level access to: $members" "sudo gpasswd -d USER docker" docker-group
    else pass "No extra members in the docker group"; fi
}

check_vulns() {
    [[ $PKG_MANAGER == pacman ]] || return 0
    section "Known Vulnerabilities"
    command -v arch-audit >/dev/null 2>&1 || { skip "Install arch-audit to check for known vulnerabilities"; return; }
    local out
    out=$(arch-audit 2>/dev/null) || { skip "arch-audit failed (offline?)"; return; }
    if [[ -z $out ]]; then pass "arch-audit reports nothing"
    else
        echo "$out"
        warn "arch-audit lists $(grep -c . <<< "$out") affected package(s)" "sudo pacman -Syu (some may have no fix yet)" vulnerable-packages
    fi
}
