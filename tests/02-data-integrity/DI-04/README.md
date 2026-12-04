# DI-04: Maximum memory traffic at the high speed

| Field | Value |
|---|---|
| Area | [Data integrity, data patterns and data bus inversion (DBI)](../README.md) |
| Environment | User space |
| Tags | none |
| Script | [`test.sh`](test.sh) |

## Purpose

The hardest case for the data lines is when every program is reading and writing as fast as possible at the top speed: many lines switch at the same moment, which creates the most electrical noise. Termination and data bus inversion exist to keep signals clean in exactly this situation. This test runs three memory-heavy workloads together for one hour, two of them checking their own data.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.35 ODT for DQ, DQS and DMI, page 141 (PDF 145); JEDEC JESD209-4 (Aug 2014) §4.10 Data Mask and Data Bus Inversion, Table 19 note 5, page 58–59 (PDF 62–63).

## Expected outcome (pass criteria)

stress-ng reports 0 verification failures.
memtester reports no failures.
No new errors in dmesg; no hang.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
1. sudo apt install memtester stress-ng mbw (once)
2. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
3. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
4. stress-ng --vm 2 --vm-bytes 512M --verify -t 3600 > /root/sng.log 2>&1 & SN=$!
5. memtester 512M 1000 > /root/mt.log 2>&1 & MT=$!
6. end=$((SECONDS+3600)); while [ $SECONDS -lt $end ]; do mbw -q -n 1 256 > /dev/null; done
7. wait $SN; kill $MT
8. grep -iE 'fail|error' /root/sng.log /root/mt.log
9. dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
10. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run DI-04
```
