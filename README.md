# CPU Scheduling Simulator (Bash)

Operating Systems course project, built by a team of 7 (M1 to M7).
The program simulates **non-preemptive Priority Scheduling** with **SJF (shortest job first)** as the tie-breaker, written entirely in Bash.

> If you only have 2 minutes: read **1. Project at a glance**, **3. How to run** and **7. Shared variables**. The rest is the detail behind them.

---

## Table of contents

1. [Project at a glance](#1-project-at-a-glance)
2. [Requirements from the assignment](#2-requirements-from-the-assignment)
3. [How to run](#3-how-to-run)
4. [Team and file ownership](#4-team-and-file-ownership)
5. [Architecture and data flow](#5-architecture-and-data-flow)
6. [The scheduling algorithm in detail](#6-the-scheduling-algorithm-in-detail)
7. [Shared variables (the contract between files)](#7-shared-variables-the-contract-between-files)
8. [File-by-file guide](#8-file-by-file-guide)
9. [Formulas](#9-formulas)
10. [Worked example](#10-worked-example)
11. [Input validation rules](#11-input-validation-rules)
12. [Tests](#12-tests)
13. [Assumptions and design decisions](#13-assumptions-and-design-decisions)
14. [Known limitations](#14-known-limitations)
15. [Team Git workflow](#15-team-git-workflow)
16. [Troubleshooting](#16-troubleshooting)
17. [Change history and integration notes](#17-change-history-and-integration-notes)

---

## 1. Project at a glance

| Question | Answer |
|----------|--------|
| What does it do? | Takes a list of processes, decides the order the CPU serves them, and prints the results. |
| Language | Bash (needs `bash` and `awk`) |
| Scheduling type | Non-preemptive Priority Scheduling |
| Tie-break rule | Shortest burst time (SJF), then earlier arrival time |
| Priority meaning | **Higher number = higher priority** (served first) |
| Idle CPU | If no process has arrived yet, the CPU stays `IDLE` until the next arrival |
| Entry point | `main.sh` |
| Run the tests | `bash tests.sh` |

What the user sees when running `bash main.sh`:

1. A prompt asking for the number of processes, then PID, AT, BT and priority for each.
2. The **sequence of served processes**, for example `P1 -> P2 -> P3`.
3. A **Gantt chart** with time intervals, including IDLE periods.
4. A **results table** with CT, TAT and WT for every process.
5. The **average waiting time** and **average turnaround time**.

---

## 2. Requirements from the assignment

The assignment (a Bash script) requires:

**Inputs per process:** Process ID, Arrival Time (AT), Burst Time (BT), Priority.

**Rules:**
- Use Priority Scheduling to choose the next process; higher priority is served before lower priority.
- If priorities are equal, use **one** of: Round Robin (with a suitable quantum), SJF (non-preemptive), or SRTF (preemptive). **We chose non-preemptive SJF.**
- The algorithm must consider arrival times.
- The CPU stays idle if no process has arrived yet.

**Outputs:**
1. The sequence of served processes.
2. A Gantt chart with execution order and time intervals.
3. For each process: Completion Time (CT), Turnaround Time (TAT), Waiting Time (WT).
4. Average Waiting Time.
5. Average Turnaround Time.

| Requirement | Where it is done |
|-------------|------------------|
| Read PID, AT, BT, priority | `input.sh` |
| Priority scheduling + SJF tie-break + arrival times + idle | `scheduler.sh` |
| CT | `scheduler.sh` |
| TAT, WT, averages | `metrics.sh` |
| Sequence of served processes | `gantt.sh` (`print_sequence`) |
| Gantt chart | `gantt.sh` (`print_gantt`) |
| Per-process table and averages | `report.sh` |
| Putting it all together | `main.sh` |

---

## 3. How to run

**Requirements:** Bash 4 or newer and `awk`. Works on Linux, macOS (install a newer Bash if needed), WSL, and Git Bash on Windows.

```bash
git clone https://github.com/AnasAbdelraouf128/Elpis.git
cd Elpis

bash main.sh      # run the full program (interactive)
bash tests.sh     # run all automated tests
bash gantt.sh     # demo of the Gantt chart using sample data
bash input.sh     # test only the input module
bash metrics.sh   # test only the metrics module with sample data
```

`main.sh` can be started from any folder; it moves to its own folder first.

### Running without typing (piping input)

All answers are read one per line, in this order: `n`, then for each process `PID`, `AT`, `BT`, `PRIORITY`.

```bash
printf '3\n1\n0\n3\n1\n2\n2\n2\n2\n3\n10\n1\n1\n' | bash main.sh
```

This is the same data as the worked example in section 10.

---

## 4. Team and file ownership

| Member | Name | File | Responsibility |
|--------|------|------|----------------|
| M1 | Anas Abdelraouf | `main.sh` | Entry point; loads modules and runs the pipeline in order; README; integration |
| M2 | Mina Sabry | `input.sh` | Reads and validates the processes |
| M3 | Ahmed Mahmud | `scheduler.sh` | Scheduling logic, timeline, completion times |
| M4 | Hassan Mohammed | `metrics.sh` | Turnaround/waiting times and averages |
| M5 | Saif Ayman | `gantt.sh` | Served sequence and Gantt chart |
| M6 | Moataz Mohammed | `report.sh` | Final results table |
| M7 | Moaz Allam | `tests.sh` | Automated tests |

Each member owns one file. If you need to change something in another member's file, tell its owner, and tell everyone if you change a shared variable name.

---

## 5. Architecture and data flow

`main.sh` sources (loads) every module, then calls their functions in this order:

```
 user types data
       |
       v
 read_processes        (input.sh)      -> PIDS, AT, BT, PRIO
       |
       v
 schedule_processes    (scheduler.sh)  -> SCHED_LABEL, SCHED_START, SCHED_END, CT
       |
       v
 calculate_metrics     (metrics.sh)    -> TAT, WT, AVG_TAT, AVG_WT
       |
       v
 print_sequence        (gantt.sh)      reads SCHED_*
 print_gantt           (gantt.sh)      reads SCHED_*
 print_report          (report.sh)     reads everything
```

Key design points:
- Every module file **only defines functions and variables** when loaded. Nothing runs until `main.sh` calls the functions.
- Each file (except `main.sh` and `tests.sh`) also has a small demo block at the bottom that runs **only** when the file is executed directly (`bash gantt.sh`). It does not run when `main.sh` sources it.
- Data moves between modules **only through the shared global variables** listed in section 7.
- Process data is stored in **parallel arrays**: index `i` in `PIDS`, `AT`, `BT`, `PRIO`, `CT`, `TAT`, `WT` always refers to the same process, in the **order it was entered**.

---

## 6. The scheduling algorithm in detail

The scheduler keeps a clock `time` starting at 0 and repeats until every process is finished:

1. Collect the processes that are **not finished** and have **arrived** (`AT <= time`).
2. If there are some, choose one using these rules in order:
   1. **Highest priority number** wins.
   2. If tied, **smallest burst time** wins (SJF).
   3. If still tied, **earliest arrival time** wins.
   4. If still tied, the one entered first wins (lowest index).
3. Run the chosen process **to completion** (non-preemptive): record a segment `[time, time + BT]`, set its completion time, and move `time` forward by its burst time.
4. If **nobody** has arrived yet, record an `IDLE` segment from `time` to the earliest arrival time among the unfinished processes, and jump the clock there.

Important consequence of non-preemption: if a higher-priority process arrives while another is running, it **waits** until the running one finishes.

---

## 7. Shared variables (the contract between files)

These names are the contract. If one is renamed, every file that uses it must be updated.

| Variable | Type | Written by | Read by | Meaning |
|----------|------|-----------|---------|---------|
| `PIDS` | array | `input.sh` | scheduler, metrics, report | Process IDs (stored as normalized numbers, e.g. `01` becomes `1`) |
| `AT` | array | `input.sh` | scheduler, metrics, report | Arrival times |
| `BT` | array | `input.sh` | scheduler, metrics, report | Burst times |
| `PRIO` | array | `input.sh` | scheduler, report | Priorities (higher = served first) |
| `SCHED_LABEL` | array | `scheduler.sh` | `gantt.sh` | Segment label: a PID, or the word `IDLE` |
| `SCHED_START` | array | `scheduler.sh` | `gantt.sh` | Start time of each segment |
| `SCHED_END` | array | `scheduler.sh` | `gantt.sh` | End time of each segment |
| `CT` | array | `scheduler.sh` | metrics, report | Completion time per process (same index as `PIDS`) |
| `TAT` | array | `metrics.sh` | report | Turnaround time per process |
| `WT` | array | `metrics.sh` | report | Waiting time per process |
| `AVG_TAT` | string | `metrics.sh` | report | Average turnaround time, 2 decimals |
| `AVG_WT` | string | `metrics.sh` | report | Average waiting time, 2 decimals |

Note: `SCHED_*` arrays are indexed **by timeline segment** (in time order), while `PIDS`, `AT`, `BT`, `PRIO`, `CT`, `TAT`, `WT` are indexed **by process** (in input order). Do not mix the two.

Internal variables used only inside `gantt.sh`: `GANTT_L`, `GANTT_S`, `GANTT_E` (merged segments) and `GANTT_PREFIX` (default `P`, the text put before each PID).

---

## 8. File-by-file guide

### `main.sh` (M1) - entry point
- Moves to its own folder, so it works from any directory.
- Sources `input.sh`, `scheduler.sh`, `metrics.sh`, `gantt.sh`, `report.sh`; stops with an error message if one is missing.
- Defines `main()` which prints a banner and then calls, in order: `read_processes`, `schedule_processes`, `calculate_metrics`, `print_sequence`, `print_gantt`, `print_report`.
- If a step fails (for example input ends early), it prints an error and exits with a failure code.

### `input.sh` (M2) - reading and validating input
Functions:
- `read_processes` - asks for the number of processes, then PID, AT, BT, priority for each. Re-asks until a value is valid. Returns failure if input ends (EOF).
- `reset_processes` - empties `PIDS`, `AT`, `BT`, `PRIO`.
- `is_int`, `is_pos`, `norm` - helpers: non-negative integer check (1 to 9 digits), strictly positive check, and conversion to base 10 (so `08` is read as 8, not as invalid octal).
- `pid_exists` - checks for duplicate PIDs.
- `dump_processes` - prints the stored processes (used by the standalone demo).

### `scheduler.sh` (M3) - scheduling logic
- `schedule_processes` - implements section 6. Clears `SCHED_*` and `CT` first, so it can safely be called again. Produces the timeline (including `IDLE` segments) and each process's completion time.

### `metrics.sh` (M4) - time calculations
- `calculate_metrics` - for each process computes `TAT = CT - AT` and `WT = TAT - BT`, then the averages using `awk` for decimals. Returns an error if there are no processes or a completion time is missing.

### `gantt.sh` (M5) - sequence and Gantt chart
- `print_sequence` - prints the served processes in order, skipping IDLE, e.g. `Sequence of served processes: P1 -> P2 -> P3`.
- `print_gantt` - prints a boxed chart with time marks. Back-to-back segments of the same process are merged, IDLE is shown, and long charts wrap to the terminal width.

Example chart:
```
+----+----+------+----+
| P1 | P2 | IDLE | P3 |
0    3    5      10   11
```

### `report.sh` (M6) - results table
- `print_report` - prints the table (PID, AT, BT, PRI, CT, TAT, WT) followed by "Average Waiting Time" and "Average Turnaround Time".

### `tests.sh` (M7) - automated tests
- Runs scenarios through the real modules and `main.sh` and prints `PASS` / `FAIL` plus a summary. See section 12.

---

## 9. Formulas

- **Completion Time (CT):** the clock value when the process finishes.
- **Turnaround Time:** `TAT = CT - AT`
- **Waiting Time:** `WT = TAT - BT`
- **Average TAT** = sum of all TAT / number of processes
- **Average WT** = sum of all WT / number of processes

Averages are printed with 2 decimal places.

---

## 10. Worked example

Input:

| PID | AT | BT | Priority |
|-----|----|----|----------|
| 1 | 0 | 3 | 1 |
| 2 | 2 | 2 | 2 |
| 3 | 10 | 1 | 1 |

Trace:
- `time = 0`: only P1 has arrived, so P1 runs `0 -> 3`. (P2 arrives at 2 with a higher priority but must wait: non-preemptive.)
- `time = 3`: P2 has arrived and P3 has not, so P2 runs `3 -> 5`.
- `time = 5`: nobody is ready (P3 arrives at 10), so the CPU is `IDLE` from `5 -> 10`.
- `time = 10`: P3 runs `10 -> 11`.

| PID | AT | BT | Priority | CT | TAT = CT - AT | WT = TAT - BT |
|-----|----|----|----------|----|---------------|---------------|
| 1 | 0 | 3 | 1 | 3 | 3 | 0 |
| 2 | 2 | 2 | 2 | 5 | 3 | 1 |
| 3 | 10 | 1 | 1 | 11 | 1 | 0 |

- Average TAT = (3 + 3 + 1) / 3 = **2.33**
- Average WT = (0 + 1 + 0) / 3 = **0.33**

Program output:
```
Sequence of served processes: P1 -> P2 -> P3

Gantt Chart:
+----+----+------+----+
| P1 | P2 | IDLE | P3 |
0    3    5      10   11

=== Final Report ===

PID    AT    BT    PRI    CT     TAT    WT
-----  ----  ----  -----  -----  -----  -----
1      0     3     1      3      3      0
2      2     2     2      5      3      1
3      10    1     1      11     1      0

Average Waiting Time : 0.33
Average Turnaround Time : 2.33
```

Tie-break example: two processes arrive at 0 with the same priority, P1 with BT 5 and P2 with BT 2. P2 goes first (shorter burst), so the sequence is `P2 -> P1`.

---

## 11. Input validation rules

| Field | Accepted | Rejected (re-asked) |
|-------|----------|---------------------|
| Number of processes | Positive integer | 0, negative, letters, empty, decimals |
| PID | Non-negative integer, **unique** | Duplicates (`01` and `1` count as the same PID), non-numbers |
| Arrival time | Non-negative integer | Negative, decimals, letters |
| Burst time | **Positive** integer (at least 1) | 0, negative, letters |
| Priority | Non-negative integer, no upper limit | Negative, decimals, letters |

Numbers have at most 9 digits. Leading zeros are accepted and removed (`08` becomes `8`). If input ends before all data is entered (for example Ctrl+D), the program stops with a message.

---

## 12. Tests

Run with `bash tests.sh`. It prints `PASS` or `FAIL` for each case and finishes with `N passed, M failed`; the exit code is non-zero if anything fails.

Current tests (10):
1. Sequence with an idle gap is `P1 -> P2 -> P3`.
2. The Gantt chart shows `| P1 | P2 | IDLE | P3 |`.
3. A higher priority number is served first.
4. Equal priorities: SJF picks the shorter burst.
5. Priority `08` is accepted (no octal crash).
6. Duplicate PID `01` vs `1` is rejected.
7-10. Full program through `main.sh`: correct sequence, IDLE shown, average waiting time `0.33`, average turnaround time `2.33`.

**How to add a test** (M7): in `tests.sh`, use

```bash
check "test name" 'answers typed by the user, separated by \n' "text that must appear in the output"
```

Ideas not yet covered: single process; equal priority and equal burst (earlier arrival wins); first arrival after time 0; a higher-priority arrival during execution; multiple processes arriving at the same time; invalid input recovery; large numbers.

---

## 13. Assumptions and design decisions

- **Higher priority number = higher priority.** The assignment does not define the numbering, so we chose this and wrote it in the prompt.
- **Non-preemptive.** The assignment does not say whether priority scheduling must be preemptive. A running process is never interrupted.
- **SJF as the equal-priority rule.** The assignment allows RR, SJF, or SRTF; we implemented only SJF (non-preemptive).
- **Extra tie-breaks:** earlier arrival, then input order, so results are always deterministic.
- **Numeric PIDs.** PIDs are numbers; the Gantt chart and sequence add the prefix `P` (so PID `1` is shown as `P1`), while the final table shows the plain number.
- **No upper limit on priority.** The assignment does not ask for one.

If the instructor expects a different convention (for example lower number = higher priority), the only place to change is the priority comparison in `scheduler.sh` (and the prompt text in `input.sh` / `main.sh`).

---

## 14. Known limitations

- Only one equal-priority rule (SJF) is implemented, not RR or SRTF.
- Integers only; no decimal times.
- Values are limited to 9 digits.
- The Gantt chart is text-only and wraps based on the `COLUMNS` terminal width (default 80).
- Metrics are calculated only after scheduling is complete; there is no step-by-step mode.
- The final table prints plain PID numbers while the chart uses the `P` prefix.

---

## 15. Team Git workflow

Repository: https://github.com/AnasAbdelraouf128/Elpis

**First time (clone):**
```bash
git clone https://github.com/AnasAbdelraouf128/Elpis.git
cd Elpis
```
The owner must add each teammate as a collaborator with write access (Repository **Settings -> Collaborators**).

**Daily workflow:**
```bash
git pull origin main                 # always get the latest first
# edit only your own file
bash -n yourfile.sh                  # syntax check
bash tests.sh                        # make sure everything still passes
git add yourfile.sh
git commit -m "Short message about what you changed"
git push origin main
```

**Safer option, one branch per member:**
```bash
git switch -c m2-input               # use your own branch name
git push -u origin m2-input          # then open a Pull Request on GitHub
```

**Rules:**
- Edit your own file only; ask the owner for changes in other files.
- Never rename a shared variable (section 7) without telling everyone.
- Run `bash tests.sh` before pushing.
- If `git push` is rejected, run `git pull origin main`, resolve any conflicts, then push again.
- If a push gives a 403 error, you are signed in to GitHub with the wrong account or lack write permission.

---

## 16. Troubleshooting

| Problem | Likely cause and fix |
|---------|----------------------|
| `bash: main.sh: No such file` | You are in the wrong folder. `cd` into the project folder. |
| `main.sh: error: missing file ...` | A module file is missing or misnamed. Run `git pull` and check `ls`. |
| Report table is empty or shows blanks | A shared variable was renamed. Compare with section 7. |
| `metrics.sh: error: missing Completion Time` | `schedule_processes` did not fill `CT`. Check `scheduler.sh`. |
| Gantt chart looks broken | Terminal too narrow, or the font is not monospaced. |
| `syntax error` or `\r: command not found` | The file has Windows (CRLF) line endings. Convert with `dos2unix file.sh`, or in Git Bash run `sed -i 's/\r$//' file.sh`. |
| `git push` returns 403 | Wrong GitHub account or no write access (see section 15). |
| Typing the same PID again | PIDs must be unique; `01` and `1` are the same PID. |

---

## 17. Change history and integration notes

**M5 (Saif Ayman)** wrote `gantt.sh` and the first version of `tests.sh`. To unblock testing he also:
- fixed `input.sh`: priority `08`/`09` no longer crashes (base-10 parsing), leading zeros are removed before the duplicate-PID check, and the 0-10 priority limit was removed;
- wrote a first working `scheduler.sh` (owned by M3, who may improve it as long as the variable names stay the same);
- added `.gitignore` for his local test file.

**M1 (Anas Abdelraouf)** integrated everything:
- wrote `main.sh`;
- aligned variable names: `metrics.sh` and `report.sh` originally used `PID`, `PRI` and `N`, and now use `PIDS`, `PRIO` and `${#PIDS[@]}` to match `input.sh`;
- added 4 full-program tests to `tests.sh`;
- rewrote this README.
