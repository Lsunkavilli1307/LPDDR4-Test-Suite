# SR-03: Repeated sleep and wake cycles

| Field | Value |
|---|---|
| Area | [Self-refresh during system sleep](../README.md) |
| Environment | User space |
| Tags | long |
| Script | [`test.sh`](test.sh) |

## Purpose

Every sleep and wake moves the DRAM into self-refresh and back, and the controller is re-initialised on wake. A problem that happens once in many cycles needs many cycles to find. This test does 100 sleep and wake cycles, checking the stored data after each one.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.13 Self Refresh Operation, page 76 (PDF 80) (self-refresh entry and exit); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): SELF REFRESH Operation, page 136.

## Expected outcome (pass criteria)

100 of 100 cycles complete.
No FAIL lines.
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
4. for i in $(seq 1 100); do rtcwake -m mem -s 20 > /dev/null; md5sum -c --quiet /root/pat.md5 || echo "FAIL $i"; sleep 5; done; echo done
5. dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
6. rm /dev/shm/pat.bin
If rtcwake does not wake the board by itself, mark the test Blocked.
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run SR-03
```
