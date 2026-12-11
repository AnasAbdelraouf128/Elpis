#!/bin/bash

print_report() {
echo
echo "=== Final Report ==="
echo

printf "%-6s %-5s %-5s %-6s %-6s %-6s %-6s\n" \
"PID" "AT" "BT" "PRI" "CT" "TAT" "WT"

printf "%-6s %-5s %-5s %-6s %-6s %-6s %-6s\n" \
"-----" "----" "----" "-----" "-----" "-----" "-----"

local i n=${#PIDS[@]}
for ((i=0; i<n; i++)); do
printf "%-6s %-5s %-5s %-6s %-6s %-6s %-6s\n" \
"${PIDS[$i]}" "${AT[$i]}" "${BT[$i]}" "${PRIO[$i]}" \
"${CT[$i]}" "${TAT[$i]}" "${WT[$i]}"
done

 echo
echo "Average Waiting Time : $AVG_WT"
echo "Average Turnaround Time : $AVG_TAT"
}
