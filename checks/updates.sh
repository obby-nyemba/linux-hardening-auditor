#!/usr/bin/env bash
# checks/updates.sh: pending package updates (never refreshes system package lists)

check_updates() {
    section "Pending Updates"
    local out rc count fix
    case "$PKG_MANAGER" in
        pacman)
            fix="sudo pacman -Syu"
            command -v checkupdates >/dev/null 2>&1 || { skip "Install pacman-contrib to check for updates"; return; }
            out=$(checkupdates 2>/dev/null); rc=$?
            [[ $rc -eq 0 || $rc -eq 2 ]] || { skip "checkupdates failed (offline?)"; return; }
            count=$(grep -c . <<< "$out") ;;
        apt)
            fix="sudo apt update && sudo apt upgrade"
            out=$(apt list --upgradable 2>/dev/null) || { skip "apt failed"; return; }
            count=$(grep -c 'upgradable from' <<< "$out") ;;
        dnf)
            fix="sudo dnf upgrade"
            out=$(dnf check-update --quiet 2>/dev/null); rc=$?
            [[ $rc -eq 0 || $rc -eq 100 ]] || { skip "dnf check-update failed (offline?)"; return; }
            count=$(awk '/^Obsoleting/{exit} NF==3' <<< "$out" | grep -c .) ;;
        apk)
            fix="sudo apk update && sudo apk upgrade"
            out=$(apk version -l '<' 2>/dev/null) || { skip "apk failed"; return; }
            count=$(grep -c ' < ' <<< "$out") ;;
        *)  skip "No supported package manager (pacman, apt, dnf, apk)"; return ;;
    esac

    [[ "$PKG_MANAGER" == apt || "$PKG_MANAGER" == apk ]] && echo "  Note: based on your last package list refresh."
    if [[ $count -eq 0 ]]; then pass "No pending updates ($PKG_MANAGER)"
    elif [[ $count -le 10 ]]; then warn "$count update(s) available" "$fix" updates
    else fail "$count updates available" "$fix" updates; fi
}
