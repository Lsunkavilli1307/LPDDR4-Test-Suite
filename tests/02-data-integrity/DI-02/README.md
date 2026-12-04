# DI-02: Memory test across almost all of memory

| Field | Value |
|---|---|
| Area | [Data integrity, data patterns and data bus inversion (DBI)](../README.md) |
| Environment | User space |
| Tags | long |
| Script | [`test.sh`](test.sh) |

## Purpose

The board has four LPDDR4 dies (two packages, two dies each). The memory controller spreads neighbouring addresses across channels and banks, so a large test reaches every die, while a small test may stay on a few banks. This test runs memtester on nearly all free memory at the high speed, which is where timing is tightest.

## Spec basis

Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Table 5 Mode Register Contents, page 27; Table 41 MR8, page 57 (8 Gb per die, x16); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Table 29 Frequency Ranges for RL, WL, nWR and nRTP, page 53.

## Expected outcome (pass criteria)

memtester completes 1 loop over the full size with no failures.
Record the size tested (MB) and MemTotal.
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
3. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
4. Close other programs. N=$(awk '/MemAvailable/{print int($2/1024)-300}' /proc/meminfo); echo $N MB
5. memtester ${N}M 1
6. dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
7. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run DI-02
```
