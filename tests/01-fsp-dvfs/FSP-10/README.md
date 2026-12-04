# FSP-10: Controller settings after switching

| Field | Value |
|---|---|
| Area | [Frequency set points (FSP) and memory speed scaling (DVFS)](../README.md) |
| Environment | Kernel space |
| Tags | emctool |
| Script | [`test.sh`](test.sh) |

## Purpose

Looks inside the memory controller after switching, read-only, using emctool. Part 1: the controller counts the DRAM's timing limits in clock ticks, so a faster clock needs larger counts. Five timing registers must be identical on every visit to a speed, and the refresh counts must be larger at 1600 MHz. Wrong timings may fail only now and then, so data tests can miss them. Part 2: the ZQ calibration interval and the idle power-saving switches (EMC_CFG bits 31:28) must be the same at 204 MHz before and after 10 round trips. If a switch left them off, nothing would fail at once.

## Spec basis

Micron MT53D512M32D2 Table 112 (pages 135–136: tRFCab 280 ns, tREFI 3.904 µs); JEDEC JESD209-4 §4.37 (page 150), §4.31 ZQ Calibration (page 131), §4.36 Power-Down (page 143).

## Expected outcome (pass criteria)

Part 1: for each speed, the five values are identical in all 3 visits.
EMC_RFC (0x...030) at 1600 MHz > at 204 MHz.
EMC_REFRESH (0x...070) bits 15:0 at 1600 MHz > at 204 MHz.
Record all values. Run at room temperature (the refresh count can change if the DRAM gets hot).
Part 2: EMC_CFG and EMC_ZCAL_INTERVAL at 204 MHz are identical before and after the 10 round trips. Record EMC_CFG bits 31:28.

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
3. A=0x7001B02C,0x7001B030,0x7001B034,0x7001B038,0x7001B070
   C=0x7001B00C,0x7001B2E0
4. Part 1. Repeat 3 times:
   a. echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
   b. insmod ~/emctool/emctool.ko addr=$A; dmesg | grep emctool | tail -5; rmmod emctool
   c. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
   d. insmod ~/emctool/emctool.ko addr=$A; dmesg | grep emctool | tail -5; rmmod emctool
   Compare the values per speed across the 3 rounds, then 204 MHz against 1600 MHz.
5. Part 2. echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
6. insmod ~/emctool/emctool.ko addr=$C; dmesg | grep emctool | tail -2; rmmod emctool
7. for i in $(seq 1 10); do for r in 1600000000 204000000; do echo $r > $OV/clk_update_rate; echo 1 > $OV/clk_state; done; done
8. Repeat step 6 and compare with the first reading.
9. Decode EMC_CFG bits 31:28: echo $(( (0xVALUE >> 28) & 0xF ))
10. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run FSP-10
```
