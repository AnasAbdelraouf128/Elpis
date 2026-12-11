#!/usr/bin/env bash
# main.sh - owner: Anas Abdelraouf (M1)
# Entry point of the CPU Scheduling project (Priority Scheduling + SJF tie-break).
# Run with:  bash main.sh
#
# Pipeline: read_processes -> schedule_processes -> calculate_metrics
#           -> print_sequence -> print_gantt -> print_report

# Always work from the folder that contains this script, so it can be run from anywhere.
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

# Load every module. Each file only defines functions/variables when sourced.
for module in input.sh scheduler.sh metrics.sh gantt.sh report.sh; do
    if [[ ! -f ./$module ]]; then
        printf 'main.sh: error: missing file %s\n' "$module" >&2
        exit 1
    fi
    # shellcheck disable=SC1090
    source "./$module"
done

main() {
    printf '=====================================\n'
    printf '   CPU Scheduling Simulator\n'
    printf '   Priority (higher number = first)\n'
    printf '   Tie-break: SJF, then earlier arrival\n'
    printf '=====================================\n\n'

    # 1) Input (M2)
    read_processes || { printf '\nInput was cancelled.\n' >&2; return 1; }

    # 2) Scheduling (M3)
    schedule_processes || { printf 'main.sh: scheduling failed.\n' >&2; return 1; }

    # 3) Metrics (M4)
    calculate_metrics || { printf 'main.sh: metrics calculation failed.\n' >&2; return 1; }

    # 4) Output (M5 + M6)
    printf '\n'
    print_sequence
    printf '\n'
    print_gantt
    print_report
}

main "$@"
