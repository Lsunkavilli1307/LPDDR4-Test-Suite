# PD-01: Idle power-saving features are enabled

| Field | Value |
|---|---|
| Area | [Power-down and idle power states](../README.md) |
| Environment | Kernel space |
| Tags | emctool |
| Script | [`test.sh`](test.sh) |

## Purpose

The controller has four idle power-saving switches in EMC_CFG bits 31:28: stop the clock in power-down (31), stop the clock in self-refresh (30), active power-down (29) and dynamic self-refresh (28). The board's boot configuration turns all four on (EmcCfg = 0xF3200000). This test reads which ones are on at each speed, because a feature that is switched off saves no power.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.36 Power-Down Mode, page 143 (PDF 147); JEDEC JESD209-4 (Aug 2014) §4.13 Self Refresh Operation, page 76 (PDF 80); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Power-Down Mode, page 142. Register layout: Linux drivers/memory/tegra/tegra210-emc.h.

## Expected outcome (pass criteria)

At 204 MHz, EMC_CFG bits 31:28 = 1111, as in the boot configuration.
Record bits 31:28 at 1600 MHz.
If 204 MHz differs from 1111, record which bit and investigate.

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
4. insmod ~/emctool/emctool.ko addr=0x7001B00C; dmesg | grep emctool | tail -1; rmmod emctool
5. Decode: echo $(( (0xVALUE >> 28) & 0xF ))   (15 = all four on)
6. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
7. Repeat steps 4 and 5.
8. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run PD-01
```
