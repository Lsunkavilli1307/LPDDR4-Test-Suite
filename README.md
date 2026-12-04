# LPDDR4 System Validation Suite for Jetson Nano

An open, scriptable test suite that validates the LPDDR4 memory subsystem of the
**NVIDIA Jetson Nano Developer Kit (P3450)** running **L4T R32.7.1**: the DRAM devices, the
Tegra210 external memory controller (EMC), and the Linux driver that switches memory speed,
refreshes, sleeps and trains the interface.

Clone it onto a Jetson Nano, run one setup script, and run any of the 39 tests with one
command. Every run produces a self-contained results directory with a pass/fail summary,
measured values and full logs.

> **Status:** project skeleton. All 39 tests are specified (purpose, JEDEC/Micron spec basis,
> pass criteria and a step-by-step manual procedure). **FSP-01** and **ID-01** are automated
> as reference implementations; the other 37 are placeholders that report
> `NOT_IMPLEMENTED` and can be run by hand from their README until they are automated.
> See the [roadmap](#roadmap).

---

## Contents

- [Why this project](#why-this-project)
- [What is tested](#what-is-tested)
- [Requirements](#requirements)
- [Quick start](#quick-start)
- [Running tests](#running-tests)
- [Results](#results)
- [Test catalog](#test-catalog)
- [Repository layout](#repository-layout)
- [How it works](#how-it-works)
- [Safety](#safety)
- [Contributing](#contributing)
- [Roadmap](#roadmap)
- [References](#references)
- [License](#license)

---

## Why this project

Memory faults are among the hardest system failures to diagnose: they show up as random
crashes, corrupted files or a board that fails to wake, long after the real cause. LPDDR4
adds features that each have to work on a real board, not only on paper: two frequency set
points switched at run time, temperature-controlled refresh, self-refresh during sleep,
power-down when idle, and boot-time and periodic training.

This suite checks each of those features on the Jetson Nano, in a repeatable way, with a
clear expected outcome traced to the JEDEC LPDDR4 standard (JESD209-4) and the Micron
data sheet. It is meant for:

* **Board bring-up and qualification:** confirm a board, a DRAM part or a new L4T release.
* **Regression testing:** run the same suite after a kernel, driver or boot-firmware change.
* **Learning:** each test README explains the LPDDR4 feature it checks in plain language.

The suite **observes**; it never changes DRAM timings, drive strength or training values.

## What is tested

| Area | Tests | What it checks |
|---|---:|---|
| [Frequency set points and DVFS](tests/01-fsp-dvfs/README.md) | 10 | Switching between 204 and 1600 MHz keeps data intact, works under load, over thousands of switches, a 24-hour soak and reboots; only trained speeds are used |
| [Data integrity and DBI](tests/02-data-integrity/README.md) | 4 | Every bit reads back as written at each speed, across almost all memory, with data-bus-inversion patterns and at maximum traffic |
| [Refresh](tests/03-refresh/README.md) | 3 | Refresh interval meets the limit; untouched data survives hours of idle; refresh keeps up under heavy traffic |
| [Temperature sensor (MR4)](tests/04-temperature-mr4/README.md) | 3 | The DRAM temperature register is sane and refresh rate follows it as the board heats |
| [Self-refresh during sleep](tests/05-self-refresh/README.md) | 5 | Data survives suspend to RAM at each speed, for long sleeps, 100 cycles, when hot, and with speed changes racing the suspend |
| [Power-down and idle](tests/06-power-down/README.md) | 3 | Idle power-saving is enabled, the DRAM really enters it, and data stays correct across thousands of idle-to-active transitions |
| [Boot and training](tests/07-boot-training/README.md) | 4 | Cold boots are reliable, training results repeat, hot boots work, and power loss during boot recovers |
| [Periodic training](tests/08-periodic-training/README.md) | 2 | Memory stays correct as timing drifts through a heat-up and cool-down |
| [Device identity](tests/09-device-identity/README.md) | 5 | Manufacturer, density and width match the board configuration; ZQ resistor present; row-hammer capability; reliable mode-register reads |

**25 tests run in user space** with standard tools (`memtester`, `mbw`, `stress-ng`,
`tegrastats`, `rtcwake`, and the EMC clock controls in debugfs). **14 tests run in kernel
space**: they need [`emctool`](kernel/emctool/README.md), a small read-only kernel module in
this repository that reads EMC registers and DRAM mode registers.

## Requirements

### Hardware

| Item | Notes |
|---|---|
| Jetson Nano Developer Kit P3450, 4 GB | the device under test |
| 5 V / 4 A barrel-jack supply, jumper J48 fitted | micro-USB power is not enough for stress tests |
| Fan on the heatsink | thermal tests switch it off on purpose |
| microSD card, 32 GB or more | plus a backup image; boot tests cut power |
| USB-to-serial 3.3 V adapter (recommended) | to watch boot and resume in BT and SR tests |

### Software

| Item | Version |
|---|---|
| JetPack / L4T | 4.6.1 / **R32.7.1** (Linux 4.9, Ubuntu 18.04) |
| Packages | `memtester`, `mbw`, `stress-ng`, `python3` (3.6+), `build-essential` |
| Kernel headers | `nvidia-l4t-kernel-headers` (for emctool) |
| Access | root (`sudo`): tests use debugfs and load a kernel module |

`scripts/setup_board.sh` installs all of these. Details: [docs/hardware-setup.md](docs/hardware-setup.md).

## Quick start

On the Jetson Nano:

```sh
# 1. Clone
git clone <repository-url> lpddr4-validation-suite
cd lpddr4-validation-suite

# 2. One-time setup: packages, kernel headers, debugfs, build emctool
sudo scripts/setup_board.sh

# 3. Check the board is ready (lists anything missing)
sudo ./lpddr4-test check

# 4. Run the smoke profile (about 15 minutes)
sudo ./lpddr4-test run --profile smoke

# 5. Read the summary
cat results/*/summary.md
```

## Running tests

```sh
./lpddr4-test list                           # all tests with status and tags
./lpddr4-test list --tag emctool             # filter by tag: emctool, manual, long, heat
./lpddr4-test info DI-03                     # full specification of one test

sudo ./lpddr4-test run FSP-01 ID-01          # selected tests
sudo ./lpddr4-test run --area data-integrity # one area
sudo ./lpddr4-test run --profile standard    # a named profile
sudo ./lpddr4-test run --all                 # everything except manual tests
sudo ./lpddr4-test run --all --include-manual
sudo ./lpddr4-test run --profile soak --stop-on-fail
./lpddr4-test run --profile smoke --dry-run  # show what would run
```

Or through `make`: `make check`, `make smoke`, `make standard`, `make list`.

### Profiles

Profiles live in [`config/profiles/`](config/profiles) and are plain lists of test ids.

| Profile | Duration | Contents |
|---|---|---|
| `smoke` | about 15 min | bench check, pattern test, DBI, identity and MR4 reads |
| `standard` | a few hours | every unattended test that finishes within about an hour |
| `soak` | a day or more | 24-hour scaling soak, long idle retention, 100 sleep cycles, full-memory test |
| `thermal` | operator present | tests that need the board heated |
| `manual` | operator present | reboot and cold power-cycle tests |

### Recommended order

1. **FSP-01** first on a new board or image. It confirms the trained speeds and that the speed
   readouts agree. If it does not pass, the runner reports every later FSP test as BLOCKED.
2. **ID-01 / ID-02** to confirm emctool works and the DRAM part matches the configuration.
3. `smoke`, then `standard`, then `soak` overnight; `thermal` and `manual` with an operator.

### Running a test by hand

Every test README has the manual procedure, step by step, exactly as specified. Use it for
placeholders, to debug a failure, or to cross-check the automation.

## Results

Each run writes `results/<date-time>_<host>/`:

| File | Content |
|---|---|
| `summary.md` | table of results, ready to paste into a report |
| `summary.csv` / `summary.json` | machine-readable results; JSON includes every recorded measurement |
| `sysinfo.txt` | board, L4T, kernel, EMC tables, clocks, temperatures, package versions |
| `run.log` | full console output |
| `<ID>/output.log`, `<ID>/measurements.tsv` | per-test log, measured values and artifacts |

Results are **PASS**, **FAIL**, **BLOCKED** (the bench could not run it: missing tool, module,
root or a failed gate), **SKIPPED**, **NOT_IMPLEMENTED**, **ERROR** (script error) or
**ABORTED** (Ctrl+C). BLOCKED is never a memory failure. The runner exits non-zero when any
test is FAIL, ERROR or ABORTED, so it can drive CI or a lab scheduler.
More in [docs/results.md](docs/results.md).

## Test catalog

All 39 tests. Click an id for its purpose, spec basis, pass criteria and manual procedure.
Tags: `emctool` = kernel module needed, `manual` = operator needed, `long` = an hour or more,
`heat` = board must be heated.

**[Frequency set points and DVFS](tests/01-fsp-dvfs/README.md)**

| ID | Test | Env | Tags | Status |
|---|---|---|---|---|
| [FSP-01](tests/01-fsp-dvfs/FSP-01/README.md) | Test setup: supported speeds and speed readout | user |  | automated |
| [FSP-02](tests/01-fsp-dvfs/FSP-02/README.md) | Switch up: 204 → 1600 MHz with data, memory test and bandwidth | user |  | placeholder |
| [FSP-03](tests/01-fsp-dvfs/FSP-03/README.md) | Switch down: 1600 → 204 MHz with data, memory test and bandwidth | user |  | placeholder |
| [FSP-04](tests/01-fsp-dvfs/FSP-04/README.md) | Repeated switching: round trips, fast switching and random timing | user | long | placeholder |
| [FSP-05](tests/01-fsp-dvfs/FSP-05/README.md) | Requests for speeds the board does not support | user |  | placeholder |
| [FSP-06](tests/01-fsp-dvfs/FSP-06/README.md) | Automatic speed scaling follows load | user |  | placeholder |
| [FSP-07](tests/01-fsp-dvfs/FSP-07/README.md) | Two requesters at the same time | user |  | placeholder |
| [FSP-08](tests/01-fsp-dvfs/FSP-08/README.md) | 24-hour soak with automatic scaling | user | long | placeholder |
| [FSP-09](tests/01-fsp-dvfs/FSP-09/README.md) | Reboot from the high speed | user | manual | placeholder |
| [FSP-10](tests/01-fsp-dvfs/FSP-10/README.md) | Controller settings after switching | kernel | emctool | placeholder |

**[Data integrity and DBI](tests/02-data-integrity/README.md)**

| ID | Test | Env | Tags | Status |
|---|---|---|---|---|
| [DI-01](tests/02-data-integrity/DI-01/README.md) | Full pattern memory test at each speed | user |  | placeholder |
| [DI-02](tests/02-data-integrity/DI-02/README.md) | Memory test across almost all of memory | user | long | placeholder |
| [DI-03](tests/02-data-integrity/DI-03/README.md) | Data patterns that trigger read data bus inversion | user |  | placeholder |
| [DI-04](tests/02-data-integrity/DI-04/README.md) | Maximum memory traffic at the high speed | user |  | placeholder |

**[Refresh](tests/03-refresh/README.md)**

| ID | Test | Env | Tags | Status |
|---|---|---|---|---|
| [RF-01](tests/03-refresh/RF-01/README.md) | Refresh interval meets the limit at 204 MHz | kernel | emctool | placeholder |
| [RF-02](tests/03-refresh/RF-02/README.md) | Untouched data survives a long idle period | user | long | placeholder |
| [RF-03](tests/03-refresh/RF-03/README.md) | Refresh keeps up under heavy traffic | user |  | placeholder |

**[Temperature sensor (MR4)](tests/04-temperature-mr4/README.md)**

| ID | Test | Env | Tags | Status |
|---|---|---|---|---|
| [TMP-01](tests/04-temperature-mr4/TMP-01/README.md) | MR4 reports a normal temperature at room temperature | kernel | emctool | placeholder |
| [TMP-02](tests/04-temperature-mr4/TMP-02/README.md) | Refresh follows MR4 as the board heats up | kernel | emctool, long, heat | placeholder |
| [TMP-03](tests/04-temperature-mr4/TMP-03/README.md) | Speed switching and data are correct when hot | kernel | emctool, heat | placeholder |

**[Self-refresh during sleep](tests/05-self-refresh/README.md)**

| ID | Test | Env | Tags | Status |
|---|---|---|---|---|
| [SR-01](tests/05-self-refresh/SR-01/README.md) | Sleep and wake at each speed | user |  | placeholder |
| [SR-02](tests/05-self-refresh/SR-02/README.md) | Data retention for different sleep durations | user | long | placeholder |
| [SR-03](tests/05-self-refresh/SR-03/README.md) | Repeated sleep and wake cycles | user | long | placeholder |
| [SR-04](tests/05-self-refresh/SR-04/README.md) | Sleep while the board is hot | user | heat | placeholder |
| [SR-05](tests/05-self-refresh/SR-05/README.md) | Speed changes requested while the system goes to sleep | user |  | placeholder |

**[Power-down and idle](tests/06-power-down/README.md)**

| ID | Test | Env | Tags | Status |
|---|---|---|---|---|
| [PD-01](tests/06-power-down/PD-01/README.md) | Idle power-saving features are enabled | kernel | emctool | placeholder |
| [PD-02](tests/06-power-down/PD-02/README.md) | The DRAM really enters power-down and self-refresh when idle | kernel | emctool | placeholder |
| [PD-03](tests/06-power-down/PD-03/README.md) | Data is correct across thousands of idle-to-active transitions | user | long | placeholder |

**[Boot and training](tests/07-boot-training/README.md)**

| ID | Test | Env | Tags | Status |
|---|---|---|---|---|
| [BT-01](tests/07-boot-training/BT-01/README.md) | Repeated cold power cycles | user | manual | placeholder |
| [BT-02](tests/07-boot-training/BT-02/README.md) | Training results are repeatable across cold boots | user | manual | placeholder |
| [BT-03](tests/07-boot-training/BT-03/README.md) | Boot right after the board has been hot | user | manual, heat | placeholder |
| [BT-04](tests/07-boot-training/BT-04/README.md) | Recovery after power is lost during boot | user | manual | placeholder |

**[Periodic training](tests/08-periodic-training/README.md)**

| ID | Test | Env | Tags | Status |
|---|---|---|---|---|
| [PT-01](tests/08-periodic-training/PT-01/README.md) | Memory stays correct through a heat-up and cool-down at 1600 MHz | kernel | emctool, long, heat | placeholder |
| [PT-02](tests/08-periodic-training/PT-02/README.md) | Same heat-up and cool-down at 204 MHz (comparison) | kernel | emctool, long, heat | placeholder |

**[Device identity](tests/09-device-identity/README.md)**

| ID | Test | Env | Tags | Status |
|---|---|---|---|---|
| [ID-01](tests/09-device-identity/ID-01/README.md) | Manufacturer and revision | kernel | emctool | automated |
| [ID-02](tests/09-device-identity/ID-02/README.md) | Density and data width match the board | kernel | emctool | placeholder |
| [ID-03](tests/09-device-identity/ID-03/README.md) | ZQ calibration resistor is connected | kernel | emctool | placeholder |
| [ID-04](tests/09-device-identity/ID-04/README.md) | Row-hammer limit reported by the DRAM | kernel | emctool | placeholder |
| [ID-05](tests/09-device-identity/ID-05/README.md) | Mode-register reads are reliable at high speed and under load | kernel | emctool | placeholder |

The same catalog is in machine-readable form in [`tests/catalog.csv`](tests/catalog.csv) and
as one document in [`docs/test-plan.md`](docs/test-plan.md).

## Repository layout

```
lpddr4-validation-suite/
├── lpddr4-test                 # runner CLI: list, info, check, run, report
├── Makefile                    # shortcuts: make setup | check | smoke | standard | lint
├── config/
│   ├── board.conf              # board constants: debugfs paths, EMC rates, register bases
│   ├── local.conf.example      # copy to local.conf to override for your board
│   └── profiles/               # smoke, standard, soak, thermal, manual test lists
├── lib/
│   ├── common.sh               # result codes, checks, logging, cleanup, measurements
│   ├── emc.sh                  # lock / unlock / read the EMC clock
│   └── emctool.sh              # register and mode-register reads through emctool
├── tests/
│   ├── catalog.csv             # index of all tests (generated)
│   ├── 01-fsp-dvfs/            # one directory per area, with an area README
│   │   ├── README.md
│   │   └── FSP-01/
│   │       ├── README.md       # specification and manual procedure (generated)
│   │       └── test.sh         # automation
│   ├── 02-data-integrity/  03-refresh/  04-temperature-mr4/  05-self-refresh/
│   └── 06-power-down/  07-boot-training/  08-periodic-training/  09-device-identity/
├── kernel/emctool/             # read-only kernel module: emctool.c, Makefile, README
├── scripts/
│   ├── setup_board.sh          # one-time board setup
│   ├── build_emctool.sh        # build and smoke-load emctool
│   ├── check_env.sh            # readiness report
│   └── collect_sysinfo.sh      # board snapshot saved with each run
├── tools/import_xlsx.py        # regenerate catalog and test READMEs from the spreadsheet
├── docs/
│   ├── source/LPDDR4_System_Validation_Suite.xlsx   # original test specification
│   ├── test-plan.md  architecture.md  hardware-setup.md
│   ├── writing-a-test.md  results.md  safety.md  references.md
├── results/                    # run output (git-ignored)
└── .github/                    # CI (shellcheck, runner checks), issue and PR templates
```

## How it works

1. The **specification** lives in `docs/source/LPDDR4_System_Validation_Suite.xlsx`.
   `tools/import_xlsx.py` turns it into `tests/catalog.csv`, one README per test and
   `docs/test-plan.md`. It never overwrites an implemented `test.sh`.
2. The **runner** (`lpddr4-test`, Python 3.6+) selects tests, runs each `test.sh` in its own
   process with a private artifacts directory, maps the exit code to a result, applies gates
   (FSP-01 gates the FSP area) and writes the summaries.
3. A **test** is a Bash script that sources `lib/`, checks preconditions (`BLOCKED` if the bench
   cannot run it), locks the EMC clock where needed, runs the procedure, compares against the
   expected outcome with `check_eq` / `check_true`, records measurements, and always restores
   the board on exit.
4. **emctool** gives kernel-space tests read access to EMC registers and DRAM mode registers.

Details: [docs/architecture.md](docs/architecture.md). To automate a placeholder:
[docs/writing-a-test.md](docs/writing-a-test.md).

## Safety

Read [docs/safety.md](docs/safety.md) before running anything beyond `smoke`. In short:

* Use a dedicated board and a backed-up SD card; boot tests cut power.
* Use the 4 A barrel-jack supply. Brown-outs look like memory failures.
* Thermal tests heat the board on purpose: stay with it and watch `tegrastats`.
* Tests lock the memory clock and always release it on exit. After a hard kill, release it with
  `echo 0 | sudo tee /sys/kernel/debug/clk/override.emc/clk_state`.
* emctool is read-only, but it is a kernel module: use only the documented addresses. Its
  mode-register read can collide with the driver's own MR4 polling, so tests read several times
  and require identical results.

## Contributing

Contributions are welcome: automating a placeholder test is the best place to start.
See [CONTRIBUTING.md](CONTRIBUTING.md) for the workflow, coding rules and how to report a
result or a bug. In short:

1. Create a branch, e.g. `test/DI-01`.
2. Replace the placeholder `test.sh` following [docs/writing-a-test.md](docs/writing-a-test.md).
3. Run it on a Jetson Nano and attach `summary.md` to the pull request.
4. Run `make lint` and `python3 tools/import_xlsx.py`, then open the pull request.

## Roadmap

- [x] Repository structure, runner, libraries, emctool, documentation
- [x] Reference tests: FSP-01 (user space) and ID-01 (kernel space)
- [ ] Remaining user-space tests: DI, FSP-02 to FSP-08, RF-02/03, SR, PD-03
- [ ] Remaining kernel-space tests: FSP-10, RF-01, TMP, PD-01/02, PT, ID-02 to ID-05
- [ ] Operator prompts and resume-after-reboot for manual tests (FSP-09, BT)
- [ ] HTML report comparing runs across boards and L4T releases

## References

JEDEC JESD209-4 (LPDDR4), the Micron MT53D512M32D2 data sheet, the Tegra X1 TRM and the
Jetson Linux R32.7.1 developer guide. Section and page for every test are in its README;
the full list is in [docs/references.md](docs/references.md).

## License

Scripts, runner and documentation: [GPL-2.0-only](LICENSE), the same license the emctool
kernel module requires. JEDEC, Micron and NVIDIA documents are referenced, not included.

NVIDIA, Jetson and Tegra are trademarks of NVIDIA Corporation. This is an independent
project, not affiliated with or endorsed by NVIDIA, Micron or JEDEC.
