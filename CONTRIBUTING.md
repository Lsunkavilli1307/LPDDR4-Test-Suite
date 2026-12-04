# Contributing

Thanks for helping. The most useful contribution is automating one of the placeholder tests;
running the suite on your board and reporting the results is next.

## Workflow

1. Open or pick an issue (for a test: "Automate DI-01").
2. Branch from `main`: `test/<ID>` for a test, `feat/<topic>`, `fix/<topic>` or `docs/<topic>`.
3. Make the change. For a test, follow [docs/writing-a-test.md](docs/writing-a-test.md).
4. Check it:
   ```sh
   make lint                          # shellcheck, Python syntax, runner dry-run
   python3 tools/import_xlsx.py       # refresh catalog.csv status after automating a test
   sudo ./lpddr4-test run <ID>        # on a Jetson Nano
   ```
5. Commit with a clear message, e.g. `DI-01: automate full pattern memory test`.
6. Open a pull request using the template, and attach the run's `summary.md` and the
   test's `output.log`.

`main` is protected: changes go through a pull request with passing CI.

## Coding rules

* Tests: Bash, `set -uo pipefail`, source `lib/common.sh`, use the helpers, end with `test_end`.
* Target environment is L4T R32.7.1: Bash 4.4, `mawk` (no `gawk` extensions), Python 3.6
  (no `dataclasses`, no `capture_output`).
* Never write DRAM or EMC settings. Restore everything you change, using `on_exit`.
* Return BLOCKED, not FAIL, when the bench is the problem.
* Keep test logic in the test and shared code in `lib/`.
* Add an `SPDX-License-Identifier: GPL-2.0-only` line to new files.

## Changing the specification

The test specification is `docs/source/LPDDR4_System_Validation_Suite.xlsx`. To change a
test's description, pass criteria or procedure, edit the spreadsheet, run
`python3 tools/import_xlsx.py`, and commit both the spreadsheet and the regenerated files.
Do not edit generated READMEs by hand.

## Reporting results or bugs

Use the issue templates. For a test failure, include `summary.md`, `sysinfo.txt` and the
test's `output.log` from the results directory, plus the board revision and power supply.

## Versioning

Releases follow [Semantic Versioning](https://semver.org/) and are listed in
[CHANGELOG.md](CHANGELOG.md).
