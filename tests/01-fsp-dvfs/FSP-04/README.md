# FSP-04: Repeated switching: round trips, fast switching and random timing

| Field | Value |
|---|---|
| Area | [Frequency set points (FSP) and memory speed scaling (DVFS)](../README.md) |
| Environment | User space |
| Tags | long |
| Script | [`test.sh`](test.sh) |

## Purpose

A product switches speed many times a minute for years, so one good switch proves little. Phase A makes 50 round trips and checks stored data after every switch, so a failure points to the exact switch. Phase B makes 10,000 fast switches to catch rare faults. Phase C switches at random moments for one hour, so switches land at every point relative to refresh and other activity. memtester keeps memory busy during phases B and C.

## Spec basis

JEDEC JESD209-4 §4.22 (pages 105–109, Figure 58), §4.37 (page 150); Micron MT53D512M32D2 pages 206–209.

## Expected outcome (pass criteria)

Phase A: no FAIL lines over 100 switches.
Phase B: no FAIL lines over 10,000 switches; memtester reports no failures.
Phase C: no FAIL lines over 1 hour; memtester reports no failures.
md5sum -c reports OK at the end.
No new errors in dmesg; the board does not hang.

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
3. echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
4. dd if=/dev/urandom of=/dev/shm/pat.bin bs=1M count=512
   md5sum /dev/shm/pat.bin > /root/pat.md5
5. dmesg -C
6. Phase A (about 2 minutes):
   for i in $(seq 1 50); do
     for r in 1600000000 204000000; do
       echo $r > $OV/clk_update_rate; echo 1 > $OV/clk_state
       [ "$(cat $RATE)" = "$r" ] || echo "FAIL rate $r"
       md5sum -c --quiet /root/pat.md5 || echo "FAIL data $i $r"
     done; done; echo phase A done
7. Phase B:
   memtester 512M 1000 > /root/mtB.log 2>&1 & MT=$!
   for i in $(seq 1 5000); do
     for r in 1600000000 204000000; do
       echo $r > $OV/clk_update_rate; echo 1 > $OV/clk_state
       [ "$(cat $RATE)" = "$r" ] || echo "FAIL rate $r"
     done; done; echo phase B done
   kill $MT; grep -i fail /root/mtB.log
8. Phase C (1 hour):
   memtester 512M 1000 > /root/mtC.log 2>&1 & MT=$!
   end=$((SECONDS+3600)); while [ $SECONDS -lt $end ]; do
     for r in 1600000000 204000000; do
       echo $r > $OV/clk_update_rate; echo 1 > $OV/clk_state
       [ "$(cat $RATE)" = "$r" ] || echo "FAIL rate $r"
       sleep $(awk -v r=$RANDOM 'BEGIN{printf "%.3f", r/32767*2}')
     done; done; echo phase C done
   kill $MT; grep -i fail /root/mtC.log
9. md5sum -c /root/pat.md5
10. dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
11. rm /dev/shm/pat.bin; echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run FSP-04
```
