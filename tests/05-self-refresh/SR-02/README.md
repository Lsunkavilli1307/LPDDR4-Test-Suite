# SR-02: Data retention for different sleep durations

| Field | Value |
|---|---|
| Area | [Self-refresh during system sleep](../README.md) |
| Environment | User space |
| Tags | long |
| Script | [`test.sh`](test.sh) |

## Purpose

In self-refresh the DRAM uses its own timer, adjusted for temperature, to refresh every row. A fault in that timer shows up only after the DRAM has been on its own long enough. This test sleeps for 30 seconds, 10 minutes and 60 minutes, checking every byte after each.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.13 Self Refresh Operation, page 76 (PDF 80); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): SELF REFRESH Operation, page 136 ('used to retain data … without external REFRESH commands'; 'The device has a built-in timer').

## Expected outcome (pass criteria)

md5sum -c reports OK after each of the three sleeps.
The board wakes by itself each time.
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
4. rtcwake -m mem -s 30; md5sum -c /root/pat.md5
5. rtcwake -m mem -s 600; md5sum -c /root/pat.md5
6. rtcwake -m mem -s 3600; md5sum -c /root/pat.md5
7. dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
8. rm /dev/shm/pat.bin
If rtcwake does not wake the board by itself, mark the test Blocked.
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run SR-02
```
