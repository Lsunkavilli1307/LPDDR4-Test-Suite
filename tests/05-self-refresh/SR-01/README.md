# SR-01: Sleep and wake at each speed

| Field | Value |
|---|---|
| Area | [Self-refresh during system sleep](../README.md) |
| Environment | User space |
| Tags | none |
| Script | [`test.sh`](test.sh) |

## Purpose

When the board sleeps, the DRAM keeps its data by refreshing itself (self-refresh). On waking, the memory must work at a valid speed and every stored byte must be unchanged. This test stores data, sleeps and wakes the board, then checks the data and the speed, starting once from each set point.

## Spec basis

Micron MT53D512M32D2 data sheet (Rev. H 1/2021): SELF REFRESH Operation, page 136 ('used to retain data in the device without external REFRESH commands'); JEDEC JESD209-4 (Aug 2014) §4.37 Input Clock Stop and Frequency Change, page 150 (PDF 154).

## Expected outcome (pass criteria)

The board wakes each time.
md5sum -c reports OK after each wake.
The rate after wake is a table rate (record it, with the rate before sleep).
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
3. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
4. dd if=/dev/urandom of=/dev/shm/pat.bin bs=1M count=512
   md5sum /dev/shm/pat.bin > /root/pat.md5
5. rtcwake -m mem -s 30   (sleeps and wakes after 30 s; if rtcwake is unavailable use systemctl suspend and wake with the power button)
6. cat $RATE; md5sum -c /root/pat.md5
7. echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
8. Repeat steps 5 and 6.
9. dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
10. rm /dev/shm/pat.bin; echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run SR-01
```
