# TMP-03: Speed switching and data are correct when hot

| Field | Value |
|---|---|
| Area | [Temperature sensor and temperature-based refresh (MR4)](../README.md) |
| Environment | Kernel space |
| Tags | emctool, heat |
| Script | [`test.sh`](test.sh) |

## Purpose

Timing gets tighter as silicon warms up, and a hot DRAM needs more frequent refresh. A switch that works at room temperature can fail when hot. This test heats the board for 30 minutes, then repeats the switching and data checks while the load keeps it hot.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.22 Frequency Set Point, pages 105–109 (PDF 109–113); JEDEC JESD209-4 (Aug 2014) §3.4.5 MR4 Register Information, page 22 (PDF 26); JEDEC JESD209-4 (Aug 2014) §4.30 Temperature Sensor, page 129 (PDF 133).

## Expected outcome (pass criteria)

No FAIL lines over 50 round trips.
memtester passes at 1600 MHz while hot.
No new errors in dmesg.
Record temperatures and MR4 at the start and end.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
1. sudo apt install memtester stress-ng (once)
2. Build emctool once (see the Tools tab). If it does not build or load, stop and mark the test Blocked.
3. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
4. stress-ng --cpu 4 --vm 2 --vm-bytes 512M -t 3600 > /dev/null 2>&1 & HT=$!
5. sleep 1800
6. for z in /sys/class/thermal/thermal_zone*; do echo "$(cat $z/type) $(cat $z/temp)"; done; insmod ~/emctool/emctool.ko mr=4 count=1; dmesg | grep emctool | tail -2; rmmod emctool
7. dd if=/dev/urandom of=/dev/shm/pat.bin bs=1M count=512
   md5sum /dev/shm/pat.bin > /root/pat.md5
8. for i in $(seq 1 50); do for r in 1600000000 204000000; do echo $r > $OV/clk_update_rate; echo 1 > $OV/clk_state; [ "$(cat $RATE)" = "$r" ] || echo "FAIL rate $i $r"; md5sum -c --quiet /root/pat.md5 || echo "FAIL data $i $r"; done; done; echo done
9. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE; memtester 512M 1
10. for z in /sys/class/thermal/thermal_zone*; do echo "$(cat $z/type) $(cat $z/temp)"; done; insmod ~/emctool/emctool.ko mr=4 count=1; dmesg | grep emctool | tail -2; rmmod emctool
11. kill $HT; dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
12. rm /dev/shm/pat.bin; echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run TMP-03
```
