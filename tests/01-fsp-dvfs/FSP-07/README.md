# FSP-07: Two requesters at the same time

| Field | Value |
|---|---|
| Area | [Frequency set points (FSP) and memory speed scaling (DVFS)](../README.md) |
| Environment | User space |
| Tags | none |
| Script | [`test.sh`](test.sh) |

## Purpose

Several pieces of software can ask for a memory speed at the same moment. The driver must finish one switch completely before starting the next; overlapping switches could leave the DRAM with half the settings of each speed. Two loops request opposite speeds as fast as possible for 10 minutes while memtester runs.

## Spec basis

JEDEC JESD209-4 §4.22 (set points exist to avoid 'a partial configuration change'). Keeping switches apart is the driver's job.

## Expected outcome (pass criteria)

No hang. memtester reports no failures. No new errors in dmesg.
After both loops end, the rate is a table rate.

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
3. memtester 256M 1000 > /root/mt.log 2>&1 & MT=$!
4. Loop A, in the background: end=$((SECONDS+600)); while [ $SECONDS -lt $end ]; do echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; done & LA=$!
5. Loop B, in the background (same shell): end=$((SECONDS+600)); while [ $SECONDS -lt $end ]; do echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; done & LB=$!
6. wait $LA $LB; kill $MT
7. cat $RATE; grep -i fail /root/mt.log
8. dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
9. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run FSP-07
```
