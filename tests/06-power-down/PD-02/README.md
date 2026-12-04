# PD-02: The DRAM really enters power-down and self-refresh when idle

| Field | Value |
|---|---|
| Area | [Power-down and idle power states](../README.md) |
| Environment | Kernel space |
| Tags | emctool |
| Script | [`test.sh`](test.sh) |

## Purpose

A switch being on does not prove the DRAM ever rests. The controller reports, per channel, whether the DRAM is in power-down (EMC status bits 5:4) or self-refresh (bits 9:8). This test samples that status 10,000 times over one second while the board is idle, then while it is busy, and counts how often the DRAM was resting.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.36 Power-Down Mode, page 143 (PDF 147); JEDEC JESD209-4 (Aug 2014) §4.13 Self Refresh Operation, page 76 (PDF 80); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Power-Down Mode, page 142. Register layout: Linux drivers/memory/tegra/tegra210-emc.h (EMC_EMC_STATUS).

## Expected outcome (pass criteria)

Idle: on each channel the power-down count or the self-refresh count is greater than 0 (if the matching switch in the previous test is on).
Busy: the counts are lower than when idle.
Record all counts at each speed.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
1. sudo apt install stress-ng (once)
2. Build emctool once (see the Tools tab). If it does not build or load, stop and mark the test Blocked.
3. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
4. echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
5. Idle (no other programs running):
   insmod ~/emctool/emctool.ko addr=0x7001E2B4,0x7001F2B4 count=10000 delay_us=100 mask=0x30; dmesg | grep emctool | tail -2; rmmod emctool
   insmod ~/emctool/emctool.ko addr=0x7001E2B4,0x7001F2B4 count=10000 delay_us=100 mask=0x300; dmesg | grep emctool | tail -2; rmmod emctool
6. Busy: stress-ng --vm 2 --vm-bytes 512M -t 60 & SN=$!; sleep 5; repeat the two lines of step 5; kill $SN
7. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
8. Repeat steps 5 and 6.
9. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run PD-02
```
