#!/usr/bin/env bash
# tests.sh - owner: Moaz Allam (M7)
# Started by Saif Ayman (M5) so the pipeline is already wired and working.
# Moaz: add more cases at the bottom with the check function.
# Run with: bash tests.sh

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
PASS=0
FAIL=0

# Runs input -> scheduler -> gantt on whatever is piped in.
run_pipeline() {
    bash -c 'source ./input.sh; source ./scheduler.sh; source ./gantt.sh
             read_processes > /dev/null || exit 1
             schedule_processes
             print_sequence
             print_gantt' 2>&1
}

# check "test name" "answers typed by the user" "text that must appear in the output"
check() {
    local name=$1 input=$2 expected=$3 out
    out=$(printf '%b' "$input" | run_pipeline)
    if [[ $out == *"$expected"* ]]; then
        printf 'PASS: %s\n' "$name"
        PASS=$((PASS + 1))
    else
        printf 'FAIL: %s\n  expected to find: %s\n  got:\n%s\n' "$name" "$expected" "$out"
        FAIL=$((FAIL + 1))
    fi
}

# Example from the team: P1 runs 0-3, P2 runs 3-5, CPU idle 5-10, P3 runs 10-11.
# Same as: printf '3\n1\n0\n3\n2\n2\n1\n2\n5\n3\n10\n1\n1\n' | bash m5-test.sh
EXAMPLE='3\n1\n0\n3\n2\n2\n1\n2\n5\n3\n10\n1\n1\n'
check "sequence with idle gap" "$EXAMPLE" "P1 -> P2 -> P3"
check "gantt shows IDLE"       "$EXAMPLE" "| P1 | P2 | IDLE | P3 |"

# Both arrive at 0, P2 has the higher priority number so it goes first.
check "higher priority first" '2\n1\n0\n4\n1\n2\n0\n4\n5\n' "P2 -> P1"

# Same priority, P2 has the shorter burst so SJF picks it first.
check "SJF breaks priority tie" '2\n1\n0\n5\n3\n2\n0\n2\n3\n' "P2 -> P1"

# input.sh fixes: priority 08 used to crash, and 01 is the same PID as 1.
check "priority 08 accepted"  '1\n1\n0\n3\n08\n' "P1"
check "duplicate PID 01 vs 1" '2\n1\n0\n3\n1\n01\n2\n0\n3\n1\n' "Duplicate PID"

# Add more tests below this line.

# Full program (main.sh): P1(AT0,BT3,PR1) P2(AT2,BT2,PR2) P3(AT10,BT1,PR1)
# P1 0-3, P2 3-5, IDLE 5-10, P3 10-11 -> TAT 3,3,1 and WT 0,1,0
full_out=$(printf '3\n1\n0\n3\n1\n2\n2\n2\n2\n3\n10\n1\n1\n' | bash ./main.sh 2>&1)
for expected in "P1 -> P2 -> P3" "IDLE" "Average Waiting Time : 0.33" "Average Turnaround Time : 2.33"; do
    if [[ $full_out == *"$expected"* ]]; then
        printf 'PASS: main.sh shows "%s"\n' "$expected"; PASS=$((PASS + 1))
    else
        printf 'FAIL: main.sh missing "%s"\n%s\n' "$expected" "$full_out"; FAIL=$((FAIL + 1))
    fi
done

printf '\n%d passed, %d failed\n' "$PASS" "$FAIL"
(( FAIL == 0 ))