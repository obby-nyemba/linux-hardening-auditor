#!/usr/bin/env bash
# lib/report.sh: output, score, accept list

GREEN='\033[0;32m'; YELLOW='\033[0;33m'; RED='\033[0;31m'; BOLD='\033[1m'; NC='\033[0m'
TOTAL_CHECKS=0
PASSED_CHECKS=0
FAILS=(); WARNS=(); PROBLEMS=()
declare -A ACCEPTED=()

load_accept() {
    local file="$1" id reason
    [[ -f $file ]] || return 0
    # as root, only trust a root-owned file that others cannot write
    if [[ $(id -u) -eq 0 ]]; then
        if [[ $(stat -c %u "$file") -ne 0 ]] || (( 8#$(stat -c %a "$file") & 8#022 )); then
            echo "Ignoring $file: it must be owned by root and not writable by others" >&2
            return 0
        fi
    fi
    while read -r id reason || [[ -n $id ]]; do
        [[ -z $id || $id == \#* ]] && continue
        reason="${reason#\#}"
        ACCEPTED[$id]="${reason# }"
    done < "$file"
}

slug() { tr -cs 'a-z0-9' '-' <<< "${1,,}" | sed 's/^-//; s/-$//'; }

pass() {
    echo -e "${GREEN}PASS${NC}  $1"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1)); PASSED_CHECKS=$((PASSED_CHECKS + 1))
}

_problem() {
    local level="$1" msg="$2" fix="${3:-}" id="${4:-}" color=$YELLOW
    [[ -n $id ]] || id=$(slug "$msg")
    if [[ -n ${ACCEPTED[$id]+x} ]]; then
        echo "ACCEPTED  $msg (${ACCEPTED[$id]:-no reason given})"
        return
    fi
    [[ $level == FAIL ]] && color=$RED
    echo -e "${color}${level}${NC}  $msg  [id: $id]"
    [[ -n $fix ]] && echo -e "      ${BOLD}Fix:${NC} $fix"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
    PROBLEMS+=("$id"$'\t'"$msg")
    if [[ $level == FAIL ]]; then FAILS+=("$msg -> $fix"); else WARNS+=("$msg -> $fix"); fi
}
warn() { _problem WARN "$@"; }
fail() { _problem FAIL "$@"; }
skip() { echo "SKIP  $1"; }
section() { echo; echo -e "${BOLD}== $1 ==${NC}"; }

print_top_three() {
    local all=("${FAILS[@]}" "${WARNS[@]}") i
    [[ ${#all[@]} -gt 0 ]] || return 0
    section "Fix these first"
    for i in "${!all[@]}"; do
        [[ $i -lt 3 ]] && echo "$((i + 1)). ${all[$i]}"
    done
}

print_summary() {
    echo
    echo -e "${BOLD}Score: ${PASSED_CHECKS}/${TOTAL_CHECKS} checks passed${NC}"
}
