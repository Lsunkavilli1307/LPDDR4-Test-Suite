# BT-01: Repeated cold power cycles

| Field | Value |
|---|---|
| Area | [Power-up, initialization and boot-time training](../README.md) |
| Environment | User space |
| Tags | manual |
| Script | [`test.sh`](test.sh) |

## Purpose

Training for the high-speed set point is measured again at every power-on, so its result can differ slightly each time. This test removes power completely 20 times and checks, after every boot, that the trained high-speed table exists and a switch to it works.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.22 Frequency Set Point, pages 105–109 (PDF 109–113) (high-frequency set point must be trained, Figure 57, page 108); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Frequency Set Points, pages 206–209 (Tables 135, 137, 138, 139) page 209.

## Expected outcome (pass criteria)

20 of 20 cold boots succeed.
After each boot, emc-table@1600000 is present, the switch to 1600 MHz succeeds and memtester 256M 1 passes.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
Repeat 20 times:
1. Shut down: sudo poweroff. Remove the power cable for 10 s, reconnect.
2. After login: find /proc/device-tree -name 'emc-table@1600000'
3. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
4. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
5. memtester 256M 1
6. echo 0 > $OV/clk_state
7. Record pass or fail for this cycle.
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run BT-01
```
