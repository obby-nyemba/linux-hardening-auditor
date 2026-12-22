#!/usr/bin/env bash
# lib/history.sh: the "time machine", compares problems with the last run

time_machine() {
    local dir file id msg
    local -A old=() new=()
    if [[ $IS_ROOT -eq 1 ]]; then dir=/var/lib/hardening-auditor
    else dir="${XDG_STATE_HOME:-$HOME/.local/state}/hardening-auditor"; fi
    # separate history for runs that see different things
    file="$dir/last-root$IS_ROOT-net$NETWORK.tsv"
    ( umask 077; mkdir -p "$dir" ) || { skip "Cannot create $dir"; return; }

    section "Since last run"
    for msg in "${PROBLEMS[@]}"; do new[${msg%%$'\t'*}]="${msg#*$'\t'}"; done

    if [[ -f $file ]]; then
        echo "Last run: $(date -r "$file")"
        while IFS=$'\t' read -r id msg; do [[ -n $id ]] && old[$id]="$msg"; done < "$file"
        local changes=0
        for id in "${!new[@]}"; do
            [[ -n ${old[$id]+x} ]] || { echo "NEW   ${new[$id]}"; changes=1; }
        done
        for id in "${!old[@]}"; do
            [[ -n ${new[$id]+x} ]] || { echo "GONE  ${old[$id]} (fixed, accepted or not checked)"; changes=1; }
        done
        [[ $changes -eq 1 ]] || echo "No changes"
    else
        echo "First run, nothing to compare yet"
    fi
    ( umask 077; if [[ ${#PROBLEMS[@]} -gt 0 ]]; then printf '%s\n' "${PROBLEMS[@]}"; fi > "$file" )
}
