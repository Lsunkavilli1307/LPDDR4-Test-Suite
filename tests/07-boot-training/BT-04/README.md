# BT-04: Recovery after power is lost during boot

| Field | Value |
|---|---|
| Area | [Power-up, initialization and boot-time training](../README.md) |
| Environment | User space |
| Tags | manual |
| Script | [`test.sh`](test.sh) |

## Purpose

Power can be lost at any moment, including while the boot firmware is initialising or training the DRAM. The standard defines what must happen on an uncontrolled power-off, and the next boot must still bring the DRAM up from scratch. This test cuts power at different moments during boot, then lets the board boot normally and checks memory.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §3.3 Power-up, Initialization and Power-off Procedure, page 12 (PDF 16) (voltage ramp and power-off conditions apply to controlled and uncontrolled power-off, Table 4 note 2); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Power-Up and Initialization, page 41.

## Expected outcome (pass criteria)

After each of 10 interrupted boots, the next full boot succeeds.
The switch to 1600 MHz and memtester pass after each.
Record when power was cut each time.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
Repeat 10 times, cutting power at a different moment each time (about 1 s, 3 s, 5 s, 10 s, 20 s after power-on, and during the desktop start):
1. Connect power, wait the chosen time, remove the power cable.
2. Wait 10 s, reconnect, let the board boot fully and log in.
3. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
4. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE; memtester 256M 1; echo 0 > $OV/clk_state
5. Record pass or fail.
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run BT-04
```
