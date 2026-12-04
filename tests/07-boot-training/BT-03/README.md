# BT-03: Boot right after the board has been hot

| Field | Value |
|---|---|
| Area | [Power-up, initialization and boot-time training](../README.md) |
| Environment | User space |
| Tags | manual, heat |
| Script | [`test.sh`](test.sh) |

## Purpose

Training measures timing at the temperature the board has at that moment. If the board is trained while hot and then cools down (or the reverse), the trained values must still work. This test heats the board, reboots it while still hot, checks the high speed, lets it cool, and checks again; then compares with a table trained when cool.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.21 Command Bus Training (page 96), §4.23 Write Leveling (page 110), §4.24 RD DQ Calibration (page 114); JEDEC JESD209-4 (Aug 2014) §4.26 DQS Interval Oscillator, page 119 (PDF 123) (timing drifts with temperature).

## Expected outcome (pass criteria)

Both boots succeed.
memtester passes at 1600 MHz right after the hot boot and again after 30 minutes of cooling.
Record the diff between the hot-trained and cool-trained tables.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
1. sudo apt install memtester stress-ng (once)
2. Cool boot: after the board has been off for 30 minutes, power on and copy the table (as in BT-02 steps 2 and 3) to /root/tables/cool.
3. stress-ng --cpu 4 --vm 2 --vm-bytes 512M -t 1800
4. for z in /sys/class/thermal/thermal_zone*; do echo "$(cat $z/type) $(cat $z/temp)"; done; sudo reboot
5. After login: copy the table to /root/tables/hot; diff -rq /root/tables/cool /root/tables/hot
6. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
7. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE; memtester 512M 1
8. sleep 1800; for z in /sys/class/thermal/thermal_zone*; do echo "$(cat $z/type) $(cat $z/temp)"; done; memtester 512M 1
9. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run BT-03
```
