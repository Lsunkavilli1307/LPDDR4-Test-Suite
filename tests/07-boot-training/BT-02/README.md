# BT-02: Training results are repeatable across cold boots

| Field | Value |
|---|---|
| Area | [Power-up, initialization and boot-time training](../README.md) |
| Environment | User space |
| Tags | manual |
| Script | [`test.sh`](test.sh) |

## Purpose

At every power-on, the boot firmware measures the best timing delays and reference voltages for the high speed (command bus training, write leveling, read and write training) and writes the results into the emc-table@1600000 node of the device tree. If those results change a lot from boot to boot, the board is close to the edge of what works. This test saves the trained table after each of 20 cold boots and compares them.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.21 Command Bus Training (page 96), §4.23 Write Leveling (page 110), §4.24 RD DQ Calibration (page 114); JEDEC JESD209-4 (Aug 2014) §4.22 Frequency Set Point, pages 105–109 (PDF 109–113) (Figure 57, training the high-speed set point); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Command Bus Training (page 172), Write Leveling (page 179).

## Expected outcome (pass criteria)

The table is present after all 20 boots, and the switch to 1600 MHz plus memtester pass every time.
Record which property files differ from boot 1 (diff output) and how many boots differ.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
Repeat for N = 1 to 20:
1. sudo poweroff. Remove the power cable for 10 s, reconnect, log in.
2. sudo -s; mkdir -p /root/tables/boot$N
3. k=0; for t in $(find /proc/device-tree -type d -name 'emc-table@1600000'); do k=$((k+1)); cp -r $t /root/tables/boot$N/$k; done; echo $k tables
4. diff -rq /root/tables/boot1 /root/tables/boot$N
5. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
6. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE; memtester 256M 1; echo 0 > $OV/clk_state
7. Record the diff output and pass or fail for this boot.
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run BT-02
```
