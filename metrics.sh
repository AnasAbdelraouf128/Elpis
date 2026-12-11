#!/bin/bash

calculate_metrics() {
    local n=${#PIDS[@]}
    local i total_tat=0 total_wt=0

    if (( n == 0 )); then
        echo "metrics.sh: error: no processes to calculate." >&2
        return 1
    fi

    TAT=()
    WT=()

    for (( i = 0; i < n; i++ )); do
        if [[ -z "${CT[i]}" ]]; then
            echo "metrics.sh: error: missing Completion Time for process ${PIDS[i]}." >&2
            return 1
        fi

        TAT[i]=$(( CT[i] - AT[i] ))
        WT[i]=$(( TAT[i] - BT[i] ))

        total_tat=$(( total_tat + TAT[i] ))
        total_wt=$(( total_wt + WT[i] ))
    done

    AVG_TAT=$(awk -v t="$total_tat" -v n="$n" 'BEGIN { printf "%.2f", t / n }')
    AVG_WT=$(awk -v t="$total_wt"  -v n="$n" 'BEGIN { printf "%.2f", t / n }')

    return 0
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    PIDS=(P1 P2 P3)
    AT=(0 1 2)
    BT=(5 3 2)
    PRIO=(2 1 3)
    CT=(7 10 4)

    calculate_metrics || exit 1

    for i in "${!PIDS[@]}"; do
        echo "${PIDS[i]}: CT=${CT[i]} TAT=${TAT[i]} WT=${WT[i]}"
    done
    echo "Average TAT = $AVG_TAT"
    echo "Average WT  = $AVG_WT"
fi
