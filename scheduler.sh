#!/usr/bin/env bash

# How it works (M3 - Ahmed Mahmud owns this file and can edit it freely):
# It is non-preemptive priority scheduling. At every step it looks at the processes
# that already arrived and picks the one with the highest priority number. If priorities
# are equal, the shortest burst time goes first (SJF), then the earlier arrival.
# If nobody has arrived yet, the CPU stays IDLE until the next arrival.
# It fills SCHED_LABEL / SCHED_START / SCHED_END (used by gantt.sh) and CT (used by metrics.sh).
# If you change it, please keep those four array names so the other files keep working.

SCHED_LABEL=(); SCHED_START=(); SCHED_END=(); CT=()

schedule_processes() {
    SCHED_LABEL=(); SCHED_START=(); SCHED_END=(); CT=()
    local n=${#PIDS[@]} finished=0 time=0 i best next_at
    local -a is_done=()

    for (( i = 0; i < n; i++ )); do
        is_done[i]=0
        CT[i]=0
    done

    while (( finished < n )); do
        # Find the best arrived, unfinished process.
        best=-1
        for (( i = 0; i < n; i++ )); do
            (( is_done[i] == 1 )) && continue
            (( AT[i] > time )) && continue
            if (( best == -1 )); then
                best=$i
            elif (( PRIO[i] > PRIO[best] )); then
                best=$i
            elif (( PRIO[i] == PRIO[best] )); then
                if (( BT[i] < BT[best] )); then
                    best=$i
                elif (( BT[i] == BT[best] && AT[i] < AT[best] )); then
                    best=$i
                fi
            fi
        done

        if (( best == -1 )); then
            # Nobody has arrived yet: CPU is idle until the next arrival.
            next_at=-1
            for (( i = 0; i < n; i++ )); do
                (( is_done[i] == 1 )) && continue
                if (( next_at == -1 || AT[i] < next_at )); then next_at=${AT[i]}; fi
            done
            SCHED_LABEL+=("IDLE"); SCHED_START+=("$time"); SCHED_END+=("$next_at")
            time=$next_at
        else
            SCHED_LABEL+=("${PIDS[best]}")
            SCHED_START+=("$time")
            time=$(( time + BT[best] ))
            SCHED_END+=("$time")
            CT[best]=$time
            is_done[best]=1
            finished=$(( finished + 1 ))
        fi
    done
}