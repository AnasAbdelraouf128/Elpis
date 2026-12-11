#!/usr/bin/env bash

GANTT_PREFIX="${GANTT_PREFIX-P}"

_gantt_name() {
    if [[ $1 == IDLE ]]; then printf 'IDLE'; else printf '%s%s' "$GANTT_PREFIX" "$1"; fi
}

_gantt_rep() {
    local n=$1 ch=$2 out=""
    while (( n-- > 0 )); do out+="$ch"; done
    printf '%s' "$out"
}

# Result goes to GANTT_L[] GANTT_S[] GANTT_E[].
_gantt_build() {
    GANTT_L=(); GANTT_S=(); GANTT_E=()
    local k last
    for (( k = 0; k < ${#SCHED_LABEL[@]}; k++ )); do
        last=$(( ${#GANTT_L[@]} - 1 ))
        if (( last >= 0 )) \
           && [[ ${GANTT_L[last]} == "${SCHED_LABEL[k]}" ]] \
           && (( GANTT_E[last] == SCHED_START[k] )); then
            GANTT_E[last]=${SCHED_END[k]}
        else
            GANTT_L+=("${SCHED_LABEL[k]}")
            GANTT_S+=("${SCHED_START[k]}")
            GANTT_E+=("${SCHED_END[k]}")
        fi
    done
}

print_sequence() {
    _gantt_build
    local k out="" first=1
    for (( k = 0; k < ${#GANTT_L[@]}; k++ )); do
        [[ ${GANTT_L[k]} == IDLE ]] && continue      # idle time is not a served process
        if (( first )); then first=0; else out+=" -> "; fi
        out+="$(_gantt_name "${GANTT_L[k]}")"
    done
    if (( first )); then out="(no process was served)"; fi
    printf 'Sequence of served processes: %s\n' "$out"
}

print_gantt() {
    _gantt_build
    local total=${#GANTT_L[@]}
    if (( total == 0 )); then
        printf 'Gantt Chart: (nothing to show)\n'
        return 0
    fi

    local term=${COLUMNS:-80}
    (( term < 30 )) && term=30

    printf 'Gantt Chart:\n'

    local border="" cells="" times="" line_len=0 chunk_items=0
    local k name w need pad_l pad_r last_end

    _gantt_flush() {
        printf '%s+\n%s|\n%s%s\n\n' "$border" "$cells" "$times" "$last_end"
        border=""; cells=""; times=""; line_len=0; chunk_items=0
    }

    for (( k = 0; k < total; k++ )); do
        name=$(_gantt_name "${GANTT_L[k]}")
        w=$(( ${#name} + 2 ))
        (( w < ${#GANTT_S[k]} + 1 )) && w=$(( ${#GANTT_S[k]} + 1 ))
        (( w < ${#GANTT_E[k]} + 1 )) && w=$(( ${#GANTT_E[k]} + 1 ))

        need=$(( line_len + w + 1 + 1 + ${#GANTT_E[k]} ))
        if (( chunk_items > 0 && need > term )); then
            _gantt_flush
        fi

        pad_l=$(( (w - ${#name}) / 2 ))
        pad_r=$(( w - ${#name} - pad_l ))

        border+="+$(_gantt_rep "$w" '-')"
        cells+="|$(_gantt_rep "$pad_l" ' ')${name}$(_gantt_rep "$pad_r" ' ')"
        times+="$(printf '%-*s' "$(( w + 1 ))" "${GANTT_S[k]}")"
        last_end=${GANTT_E[k]}
        line_len=$(( line_len + w + 1 ))
        chunk_items=$(( chunk_items + 1 ))
    done
    _gantt_flush
}

# Run directly (bash gantt.sh) to see a demo with sample data.
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    SCHED_LABEL=(IDLE 1 3 2 1); SCHED_START=(0 2 6 9 12); SCHED_END=(2 6 9 12 14)
    print_sequence
    echo
    print_gantt
fi