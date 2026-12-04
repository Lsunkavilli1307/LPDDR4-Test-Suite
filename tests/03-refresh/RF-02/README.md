# RF-02: Untouched data survives a long idle period

| Field | Value |
|---|---|
| Area | [Refresh](../README.md) |
| Environment | User space |
| Tags | long |
| Script | [`test.sh`](test.sh) |

## Purpose

Data that nobody reads or writes is kept alive only by refresh (or by self-refresh, if the controller puts an idle DRAM into it). This is the purest refresh test: store data, touch nothing for 8 hours, then check every byte. It is done at each speed because the refresh count is reloaded for each speed.

## Spec basis

Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Table 112 Refresh Requirement Parameters, pages 135–136 (tREFW 32 ms: every row refreshed within 32 ms); JEDEC JESD209-4 (Aug 2014) §4.12 Refresh command and §4.12.1 Refresh Requirement, page 70–75 (PDF 74–79); JEDEC JESD209-4 (Aug 2014) §4.13 Self Refresh Operation, page 76 (PDF 80).

## Expected outcome (pass criteria)

md5sum -c reports OK after 8 hours at 1600 MHz and after 8 hours at 204 MHz.
No new errors in dmesg.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
1. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
2. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
3. dd if=/dev/urandom of=/dev/shm/idle.bin bs=1M count=1024; md5sum /dev/shm/idle.bin > /root/idle.md5
4. Leave the board idle for 8 hours (no other programs, screen may sleep, system must not suspend).
5. md5sum -c /root/idle.md5
6. echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
7. Repeat steps 3 to 5.
8. rm /dev/shm/idle.bin; echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run RF-02
```
