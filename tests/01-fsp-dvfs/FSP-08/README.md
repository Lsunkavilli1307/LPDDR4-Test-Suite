# FSP-08: 24-hour soak with automatic scaling

| Field | Value |
|---|---|
| Area | [Frequency set points (FSP) and memory speed scaling (DVFS)](../README.md) |
| Environment | User space |
| Tags | long |
| Script | [`test.sh`](test.sh) |

## Purpose

Some faults only appear after many hours. The board runs for 24 hours alternating 10 minutes of heavy memory work with 10 minutes of rest, with automatic scaling on, so the speed changes by itself many times while memtester and stress-ng check the data. If the log shows only one speed, switching was not exercised: record it.

## Spec basis

JEDEC JESD209-4 §4.22; §4.12 (refresh must stay correct at every speed).

## Expected outcome (pass criteria)

stress-ng reports 0 verification failures in every load phase.
memtester reports no failures.
The tegrastats log shows the rate changing between table rates.
No new errors in dmesg; no hang or reboot during 24 h.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
1. sudo apt install memtester stress-ng (once)
2. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
3. echo 0 > $OV/clk_state
4. tegrastats --interval 5000 --logfile /root/soak.log &
5. memtester 256M 100000 > /root/mt.log 2>&1 & MT=$!
6. end=$((SECONDS+86400)); while [ $SECONDS -lt $end ]; do
     stress-ng --vm 3 --vm-bytes 512M --verify -t 600 >> /root/sng.log 2>&1; sleep 600
   done
7. tegrastats --stop; kill $MT
8. grep -iE 'fail|error' /root/sng.log /root/mt.log
9. grep -o 'EMC_FREQ [^ ]*' /root/soak.log | sort | uniq -c
10. dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run FSP-08
```
