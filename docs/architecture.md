# Architecture

```
                   docs/source/LPDDR4_System_Validation_Suite.xlsx   (test specification)
                                      │  tools/import_xlsx.py
                                      ▼
   tests/catalog.csv ◄──── tests/<NN-area>/<ID>/README.md + test.sh ────► docs/test-plan.md
          │                                    │
          ▼                                    │ sources
   ./lpddr4-test (runner) ───── runs ─────────►│ lib/common.sh   results, checks, logging, cleanup
          │                                    │ lib/emc.sh      EMC clock lock / readout (debugfs)
          │                                    │ lib/emctool.sh  register + mode-register reads
          │                                    │ config/board.conf (+ local.conf)
          ▼                                    ▼
   results/<run>/  summary.{md,csv,json}, sysinfo.txt, <ID>/output.log      kernel/emctool/emctool.ko
```

## Pieces

| Path | Role |
|---|---|
| `lpddr4-test` | Runner CLI (Python 3.6+). Selects tests by id, profile, area or tag, runs each `test.sh`, captures output, applies gates, writes the results directory. |
| `tests/catalog.csv` | Index of all 39 tests: id, area, name, environment (user/kernel), tags, status, path. |
| `tests/<NN-area>/` | One directory per test area, with an area README and one directory per test. |
| `lib/` | Bash libraries the tests source. Tests contain test logic only. |
| `config/board.conf` | Board constants: debugfs paths, trained rates, register bases. `config/local.conf` overrides it. |
| `config/profiles/*.list` | Named test sets: smoke, standard, soak, thermal, manual. |
| `kernel/emctool/` | Read-only kernel module for EMC registers and DRAM mode registers. |
| `scripts/` | Board setup, emctool build, readiness check, system snapshot. |
| `tools/import_xlsx.py` | Regenerates catalog, per-test READMEs and the test plan from the spreadsheet. |

## Tags

| Tag | Meaning |
|---|---|
| `emctool` | kernel-space test, needs the emctool module |
| `manual` | needs an operator (reboot or power cycle); not run by `--all` unless `--include-manual` |
| `long` | runs for about an hour or more |
| `heat` | needs the board heated |

## Gates

FSP-01 checks the bench (trained rates and speed readout). When it runs and does not pass,
every later FSP test in the same run is reported BLOCKED instead of being run. Gates are
defined in `GATES` in the runner.

## Design decisions

* **Bash for tests, Python for the runner.** Test procedures in the specification are shell
  commands, so tests stay close to them and can be compared line by line. The runner needs
  argument parsing and JSON, which Python 3.6 on L4T provides without extra packages.
* **One process per test.** A crashing or hanging test cannot corrupt the runner's state, and
  each test's cleanup (`on_exit`) runs in its own shell.
* **Spreadsheet as the source of the specification.** Engineers review the spreadsheet;
  the importer keeps the repository in sync and never overwrites an implemented `test.sh`.
* **Observe, never tune.** No test writes DRAM timing, drive or training settings.
