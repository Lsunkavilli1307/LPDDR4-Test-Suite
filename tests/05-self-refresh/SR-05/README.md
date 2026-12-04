# SR-05: Speed changes requested while the system goes to sleep

| Field | Value |
|---|---|
| Area | [Self-refresh during system sleep](../README.md) |
| Environment | User space |
| Tags | none |
| Script | [`test.sh`](test.sh) |

## Purpose

Going to sleep hands the DRAM over into self-refresh. If a program asks for a speed change at that same moment, the two must not overlap, or the DRAM could enter self-refresh half-way through a switch. This test keeps switching speed while the board is put to sleep, then checks the data and the speed after wake.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.13 Self Refresh Operation, page 76 (PDF 80); JEDEC JESD209-4 (Aug 2014) §4.22 Frequency Set Point, pages 105–109 (PDF 109–113).

## Expected outcome (pass criteria)

The board sleeps and wakes in each of 10 cycles.
md5sum -c reports OK after each wake.
The rate after wake is a table rate.
No new errors in dmesg.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
1. grep mem /sys/power/state   (if 'mem' is not listed, stop and mark the test Blocked)
2. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
3. dd if=/dev/urandom of=/dev/shm/pat.bin bs=1M count=512
   md5sum /dev/shm/pat.bin > /root/pat.md5
4. for i in $(seq 1 10); do
     ( for k in $(seq 1 200); do echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; done ) & TG=$!
     sleep 0.5; rtcwake -m mem -s 20 > /dev/null
     wait $TG; cat $RATE; md5sum -c --quiet /root/pat.md5 || echo "FAIL $i"
   done; echo done
5. dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
6. rm /dev/shm/pat.bin; echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run SR-05
```
