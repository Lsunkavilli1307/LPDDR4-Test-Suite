# Results and reporting

Each `./lpddr4-test run` creates one directory:

```
results/20261204-101500_jetson-nano/
├── summary.md          human-readable table, paste it into a report or pull request
├── summary.csv         one row per test: id, name, result, exit_code, duration_s, note
├── summary.json        run metadata + results + every recorded measurement
├── sysinfo.txt         board, L4T, kernel, EMC tables, clocks, thermal zones, packages
├── run.log             the full console output of the run
└── FSP-01/
    ├── output.log      this test's console output
    ├── measurements.tsv  values recorded with `record` (key<TAB>value)
    └── ...             any other artifacts the test saved (register dumps, tegrastats logs)
```

`results/` is git-ignored: runs are board-specific and can be large. Archive the ones you want
to keep, for example `tar czf run.tgz results/<run>`, and attach them to an issue or report.

## Result values

| Result | Meaning |
|---|---|
| PASS | all checks met the expected outcome |
| FAIL | a check failed: investigate the memory, the controller or the driver |
| BLOCKED | the bench could not run the test (missing tool, emctool, root, debugfs), or its gate test (FSP-01 for all FSP tests) did not pass |
| SKIPPED | deliberately not run |
| NOT_IMPLEMENTED | placeholder; run it by hand from its README |
| ERROR | the test script itself broke |
| ABORTED | stopped with Ctrl+C |

The runner exits non-zero if any test is FAIL, ERROR or ABORTED.

## Manual tests

For tests run by hand (the manual profile, or placeholders), record the outcome in the same
shape so all results stay comparable: one row in a copy of `summary.csv` with the result and a
note, and the console output saved next to it.

## Print a past run

```sh
./lpddr4-test report results/20261204-101500_jetson-nano
```
