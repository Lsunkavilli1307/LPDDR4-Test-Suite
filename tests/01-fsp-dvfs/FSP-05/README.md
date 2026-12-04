# FSP-05: Requests for speeds the board does not support

| Field | Value |
|---|---|
| Area | [Frequency set points (FSP) and memory speed scaling (DVFS)](../README.md) |
| Environment | User space |
| Tags | none |
| Script | [`test.sh`](test.sh) |

## Purpose

The memory may only run at a speed it was trained for (204 or 1600 MHz on this board). The test asks for 800 MHz (no trained table), 1 MHz (below the chip's range) and 3000 MHz (above it). Each time the driver must stay on a trained speed, and memory must keep working.

## Spec basis

JEDEC JESD209-4 §4.22 (a set point must be trained before use, Figure 57); Micron MT53D512M32D2 Table 29 (page 53: settings valid only within a frequency range), page 1 (clock range).

## Expected outcome (pass criteria)

800 MHz request: rate read back is 204000000 or 1600000000, never 800000000. Record which.
1 MHz request: rate is a table rate (expected 204000000).
3000 MHz request: rate is a table rate (expected 1600000000).
memtester passes after each request. No new errors in dmesg.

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
3. dmesg -C
4. for r in 800000000 1000000 3000000000; do
     echo $r > $OV/clk_update_rate; echo 1 > $OV/clk_state
     echo "requested $r got $(cat $RATE)"
     memtester 256M 1 | tail -3
   done
5. dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
6. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run FSP-05
```
