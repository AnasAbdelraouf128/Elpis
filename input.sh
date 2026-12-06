#!/usr/bin/env bash
PIDS=(); AT=(); BT=(); PRIO=()
MIN_PRIORITY=0
MAX_PRIORITY=10

reset_processes() { PIDS=(); AT=(); BT=(); PRIO=(); }

is_int() { [[ $1 =~ ^[0-9]+$ ]]; }
is_pos() { [[ $1 =~ ^[0-9]+$ ]] && (( $1 > 0 )); }

pid_exists() {
    local p
    for p in "${PIDS[@]}"; do
        [[ $p == "$1" ]] && return 0
    done
    return 1
}

read_processes() {
    reset_processes
    local n i pid at bt pr

    while :; do
        printf 'Enter number of processes: '
        read -r n || return 1
        is_pos "$n" && break
        printf 'Invalid: number of processes must be a positive integer.\n' >&2
    done

    for (( i = 0; i < n; i++ )); do
        printf '\nProcess %d of %d\n' "$((i+1))" "$n"

        while :; do
            printf '  PID: '
            read -r pid || return 1
            if ! is_int "$pid"; then
                printf '  Invalid PID: must be a non-negative integer.\n' >&2
            elif pid_exists "$pid"; then
                printf '  Duplicate PID %s: PIDs must be unique.\n' "$pid" >&2
            else
                break
            fi
        done

        while :; do
            printf '  Arrival time (AT): '
            read -r at || return 1
            is_int "$at" && break
            printf '  Invalid arrival time: must be a non-negative integer.\n' >&2
        done

        while :; do
            printf '  Burst time (BT): '
            read -r bt || return 1
            is_pos "$bt" && break
            printf '  Invalid burst time: must be greater than 0.\n' >&2
        done

        while :; do
            printf '  Priority (%d-%d): ' "$MIN_PRIORITY" "$MAX_PRIORITY"
            read -r pr || return 1
            if is_int "$pr" && (( pr >= MIN_PRIORITY && pr <= MAX_PRIORITY )); then
                break
            fi
            printf '  Invalid priority: must be an integer between %d and %d.\n' \
                "$MIN_PRIORITY" "$MAX_PRIORITY" >&2
        done

        PIDS+=("$pid"); AT+=("$at"); BT+=("$bt"); PRIO+=("$pr")
    done
}

dump_processes() {
    local i
    for (( i = 0; i < ${#PIDS[@]}; i++ )); do
        printf '%s %s %s %s\n' "${PIDS[i]}" "${AT[i]}" "${BT[i]}" "${PRIO[i]}"
    done
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    read_processes || exit 1
    printf '\nPID AT BT PRIO\n'
    dump_processes
fi
