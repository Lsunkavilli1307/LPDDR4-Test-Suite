# RF-01: Refresh interval meets the limit at 204 MHz

| Field | Value |
|---|---|
| Area | [Refresh](../README.md) |
| Environment | Kernel space |
| Tags | emctool |
| Script | [`test.sh`](test.sh) |

## Purpose

DRAM forgets its data unless every row is refreshed regularly. The data sheet sets the average refresh interval (tREFI) to 3.904 µs at normal temperature. The controller holds the interval as a count of clock ticks in EMC_REFRESH. At 204 MHz one tick is 1 ÷ 204 MHz = 4.90 ns, so the count converts directly to time. This test checks the interval is not longer than the limit.

## Spec basis

Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Table 112 Refresh Requirement Parameters, pages 135–136 (tREFI 3.904 µs); JEDEC JESD209-4 (Aug 2014) §4.12 Refresh command, pages 72–73 (PDF 76–77) (refresh every tREFI).

## Expected outcome (pass criteria)

EMC_REFRESH bits 15:0 × 4.902 ns ≤ 3904 ns.
(The boot configuration value is 772, which gives about 3.78 µs.) Record the value read.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
1. Build emctool once (see the Tools tab). If it does not build or load, stop and mark the test Blocked.
2. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
3. echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
4. insmod ~/emctool/emctool.ko addr=0x7001B070; dmesg | grep emctool | tail -1; rmmod emctool
5. Convert (replace V with the value printed):  V=0x00000304; awk -v c=$((V & 0xFFFF)) 'BEGIN{printf "%.1f ns\n", c*1000/204}'
6. Compare with 3904 ns.
7. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run RF-01
```
