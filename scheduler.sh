#!/usr/bin/env bash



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
