# FSP-02: Switch up: 204 → 1600 MHz with data, memory test and bandwidth

| Field | Value |
|---|---|
| Area | [Frequency set points (FSP) and memory speed scaling (DVFS)](../README.md) |
| Environment | User space |
| Tags | none |
| Script | [`test.sh`](test.sh) |

## Purpose

One switch from 204 to 1600 MHz, as happens when a program suddenly needs bandwidth. Three things must hold afterwards: data already stored in memory is unchanged (checksum of 512 MB), memory works at the new speed (memtester), and the speed really changed (measured bandwidth goes up, which does not depend on what the rate file reports).

## Spec basis

JEDEC JESD209-4 §4.22 (pages 105–109: the DRAM is never left untrained during a switch), §4.37 (page 150: refresh continues during the change); Micron MT53D512M32D2 pages 206–209.

## Expected outcome (pass criteria)

Rate reads 1600000000 after the switch.
md5sum -c reports OK (stored data unchanged).
memtester reports no failures.
Average bandwidth (MiB/s) at 1600 MHz is higher than at 204 MHz. Record both values.
No new errors in dmesg; no hang.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
1. sudo apt install memtester mbw (once)
2. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
3. echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
4. dd if=/dev/urandom of=/dev/shm/pat.bin bs=1M count=512
   md5sum /dev/shm/pat.bin > /root/pat.md5
5. mbw -n 5 256 | grep AVG   (record the 204 MHz bandwidth)
6. dmesg -C   (clear the kernel log)
7. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE   (must print 1600000000)
8. md5sum -c /root/pat.md5
9. memtester 512M 1
10. mbw -n 5 256 | grep AVG   (record the 1600 MHz bandwidth)
11. dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
12. rm /dev/shm/pat.bin; echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run FSP-02
```
