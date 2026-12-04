# Writing or automating a test

Every test lives in `tests/<NN-area>/<ID>/` with two files:

* `README.md`: the specification (purpose, spec basis, pass criteria, manual procedure).
  Generated from the spreadsheet; do not edit by hand, edit the spreadsheet and re-import.
* `test.sh`: the automation. Placeholders exit with `NOT_IMPLEMENTED`.

## The contract

The runner calls `bash tests/<area>/<ID>/test.sh` with two environment variables:

| Variable | Meaning |
|---|---|
| `LPDDR4_ROOT` | repository root |
| `TEST_ARTIFACTS` | an empty directory for this test's logs, dumps and measurements |

The exit code is the result:

| Code | Result | Meaning |
|---|---|---|
| 0 | PASS | every check met the expected outcome |
| 1 | FAIL | the DRAM, controller or driver did not behave as specified |
| 2 | BLOCKED | the test could not run here (missing tool, debugfs path, emctool, root) |
| 3 | SKIPPED | deliberately not run |
| 4 | NOT_IMPLEMENTED | placeholder |
| other | ERROR | the script itself broke |

BLOCKED is not FAIL: it says nothing about the memory, only about the bench.

## Template

```bash
#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# XX-01: Short name
# Environment: User space
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"
source "$LPDDR4_ROOT/lib/emc.sh"
# source "$LPDDR4_ROOT/lib/emctool.sh"     # kernel-space tests only

test_begin "XX-01" "Short name"
require_emc_debugfs                      # BLOCKED if the debugfs controls are missing
require_cmd memtester                    # BLOCKED if a tool is missing

for rate in $EMC_RATES; do
    emc_lock "$rate" || blocked "could not lock EMC at $rate"   # unlocked again on exit
    check_true "memtester at $rate" memtester "$MEMTESTER_SIZE" 1
    record "clk_rate_$rate" "$(emc_rate)"
done
check_eq "no memory-controller errors in dmesg" "" "$(dmesg_errors | grep -i 'mc-err')"

test_end                                  # PASS if every check passed, else FAIL
```

## Helpers

| Helper | From | What it does |
|---|---|---|
| `test_begin ID NAME`, `test_end [CODE]` | common.sh | start and finish; `test_end` derives PASS/FAIL from the checks |
| `check_eq WHAT EXPECTED ACTUAL` | common.sh | compare and log OK/NOK |
| `check_true WHAT CMD...` | common.sh | pass when the command succeeds |
| `record KEY VALUE` | common.sh | save a measurement (ends up in `summary.json`) |
| `blocked REASON`, `require_root`, `require_cmd` | common.sh | end the test as BLOCKED |
| `on_exit CMD` | common.sh | cleanup that runs even on Ctrl+C |
| `dmesg_errors` | common.sh | EMC / MC error lines from the kernel log |
| `require_emc_debugfs`, `emc_lock RATE`, `emc_unlock`, `emc_rate`, `emc_dt_rates` | emc.sh | EMC clock control |
| `require_emctool`, `emctool_read`, `emctool_sample`, `emctool_mrr` | emctool.sh | kernel-module reads |

## Rules

1. Follow the procedure in the test's README. If the automation must differ, say why in a
   comment and in the pull request.
2. Always restore the board: unlock the EMC clock, delete files in `/dev/shm`, unload emctool.
   Register cleanups with `on_exit` right after the change they undo.
3. Never write EMC or DRAM settings. The suite observes; it does not tune.
4. Long or manual tests must log progress at least every few minutes and be safe to Ctrl+C.
5. Keep scripts POSIX-tool friendly: L4T R32 ships `mawk`, not `gawk`, and Python 3.6.
6. Run `make lint` before opening a pull request.
7. When a placeholder becomes a real test, run `python3 tools/import_xlsx.py` so
   `tests/catalog.csv` marks it `implemented`.
