# FSP-06: Automatic speed scaling follows load

| Field | Value |
|---|---|
| Area | [Frequency set points (FSP) and memory speed scaling (DVFS)](../README.md) |
| Environment | User space |
| Tags | none |
| Script | [`test.sh`](test.sh) |

## Purpose

In normal use nobody locks the speed: the governor picks it from how busy the memory is. With no lock, the test logs the speed while idle, under heavy load, and idle again. The speed must only take trained values and must not be lower under load than when idle. If it stays at 1600 MHz throughout, record it as a configuration finding, not a memory failure.

## Spec basis

JEDEC JESD209-4 §4.22 (Figure 58: switching between trained set points during normal operation).

## Expected outcome (pass criteria)

Every logged rate is one of the table rates.
The rate during the load phase is equal to or higher than during the idle phases.
Record the rates seen in each phase.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
1. sudo apt install stress-ng (once)
2. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
3. echo 0 > $OV/clk_state   (make sure no lock is active)
4. tegrastats --interval 1000 --logfile /root/dvfs.log &
5. sleep 60   (idle phase)
6. stress-ng --vm 4 --vm-bytes 512M -t 60   (load phase)
7. sleep 60   (idle phase)
8. tegrastats --stop
9. grep -o 'EMC_FREQ [^ ]*' /root/dvfs.log
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run FSP-06
```
