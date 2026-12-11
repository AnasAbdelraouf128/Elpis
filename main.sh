#!/usr/bin/env bash

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

for module in input.sh scheduler.sh metrics.sh gantt.sh report.sh; do
    if [[ ! -f ./$module ]]; then
        printf 'main.sh: error: missing file %s\n' "$module" >&2
        exit 1
    fi
    source "./$module"
done

main() {
    printf '=====================================\n'
    printf '   CPU Scheduling Simulator\n'
    printf '   Priority (higher number = first)\n'
    printf '   Tie-break: SJF, then earlier arrival\n'
    printf '=====================================\n\n'

    read_processes || { printf '\nInput was cancelled.\n' >&2; return 1; }

    schedule_processes || { printf 'main.sh: scheduling failed.\n' >&2; return 1; }

    calculate_metrics || { printf 'main.sh: metrics calculation failed.\n' >&2; return 1; }

    printf '\n'
    print_sequence
    printf '\n'
    print_gantt
    print_report
}

main "$@"
