# DI-01: Full pattern memory test at each speed

| Field | Value |
|---|---|
| Area | [Data integrity, data patterns and data bus inversion (DBI)](../README.md) |
| Environment | User space |
| Tags | none |
| Script | [`test.sh`](test.sh) |

## Purpose

A baseline. memtester writes and checks many patterns: stuck address, random values, walking ones and zeros, checkerboard, bit spread and bit flip. Walking ones and zeros move a single 1 (or 0) across every data line, so a stuck, shorted or swapped data line shows up as an error on specific bits. The stuck-address pattern stores each location's own address, so two addresses that land on the same cell show up too. Each speed uses its own latency and timing settings, which the data sheet allows only within a frequency range, so the test runs at both speeds with no switching.

## Spec basis

Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Table 29 Frequency Ranges for RL, WL, nWR and nRTP, page 53; JEDEC JESD209-4 (Aug 2014) §2.3 Pad Definition and Description (DQ, DMI, CA pins).

## Expected outcome (pass criteria)

memtester completes 3 loops with no failures at 204 MHz and at 1600 MHz.
No new errors in dmesg.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
1. sudo apt install memtester (once)
2. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
3. echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
4. memtester 1G 3
5. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
6. memtester 1G 3
7. dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
8. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run DI-01
```
