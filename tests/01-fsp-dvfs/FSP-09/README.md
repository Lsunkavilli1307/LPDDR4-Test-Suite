# FSP-09: Reboot from the high speed

| Field | Value |
|---|---|
| Area | [Frequency set points (FSP) and memory speed scaling (DVFS)](../README.md) |
| Environment | User space |
| Tags | manual |
| Script | [`test.sh`](test.sh) |

## Purpose

The DRAM always starts on set point 0 with low-speed settings. A reboot while the memory runs at 1600 MHz (on the other set point) is the hardest case for the boot software, and it happens in the field after updates, crashes and watchdog resets. The board is restarted 20 times from 1600 MHz and must boot and pass a memory test each time.

## Spec basis

JEDEC JESD209-4 §4.22 (page 108: defaults to FSP-OP[0] at power-up), §3.4.14 MR13 (page 28); Micron MT53D512M32D2 pages 206–209.

## Expected outcome (pass criteria)

20 of 20 restarts reach the login prompt.
After each restart, the rate is a table rate and memtester 256M 1 passes.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
Once: sudo apt install memtester
Repeat 20 times:
1. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
2. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
3. reboot
4. After login: sudo cat /sys/kernel/debug/clk/emc/clk_rate   (must be a table rate)
5. sudo memtester 256M 1
6. Record pass or fail for this cycle.
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run FSP-09
```
