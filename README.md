# CPU Scheduling Project

Bash simulation of CPU scheduling for our OS course.
It uses non-preemptive Priority Scheduling with SJF tie-breaking.
A higher priority number means the process is served first.

## Team

| Member | Name | File |
|--------|------|------|
| M1 | Anas Abdelraouf | main.sh |
| M2 | Mina Sabry | input.sh |
| M3 | Ahmed Mahmud | scheduler.sh |
| M4 | Hassan Mohammed | metrics.sh |
| M5 | Saif Ayman | gantt.sh |
| M6 | Moataz Mohammed | report.sh |
| M7 | Moaz Allam | tests.sh |

## How to run

- Run the tests: `bash tests.sh`
- Quick Gantt demo: `bash gantt.sh`
- The full program is `main.sh` (M1 is still connecting it).

The order is always: `read_processes` -> `schedule_processes` -> `calculate_metrics` -> `print_sequence` / `print_gantt` / `print_report`.

## How the files talk to each other

- `input.sh` fills `PIDS`, `AT`, `BT`, `PRIO`.
- `scheduler.sh` fills `SCHED_LABEL`, `SCHED_START`, `SCHED_END` (the word `IDLE` is used for idle time) and `CT`.
- `gantt.sh` only reads `SCHED_LABEL`, `SCHED_START`, `SCHED_END`, so if M3 changes the scheduler these three names must stay the same.

## What I did (Saif Ayman)

- Wrote `gantt.sh` with `print_sequence` and `print_gantt`. It shows the served processes in order and a boxed Gantt chart with time marks, including IDLE periods. It merges back-to-back slots of the same process and wraps long charts to the terminal width.
- Wrote a first working `tests.sh` so the pipeline can be run with one command. Moaz will add more cases.

## Edits I'm (Saif) made to other's files, and why

I did these so I could test my part, and so nobody is blocked waiting. Everyone can still edit their own file.

- `input.sh` (M2, Mina): fixed three bugs.
  - Priority `08` or `09` crashed because bash read it as octal. Now it is read as base 10.
  - PID `01` and `1` were treated as different PIDs, so the duplicate check missed them. Leading zeros are now removed first.
  - Removed the 0-10 priority limit because the project statement does not ask for one.
- `scheduler.sh` (M3, Ahmed): it was still empty and my Gantt chart needs its output, so I added a working non-preemptive version. Ahmed owns it and can change it, as long as the array names above stay the same.
- `.gitignore`: ignores my local test file `m5-test.sh`.

## Assumptions

- Higher priority number = served first.
- Scheduling is non-preemptive. A running process is never interrupted.
- If priorities are equal: shortest burst first (SJF), then earlier arrival.
- If no process has arrived yet, the CPU stays IDLE.