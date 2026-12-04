# ID-02: Density and data width match the board

| Field | Value |
|---|---|
| Area | [Device identity, ZQ resistor and row-hammer capability](../README.md) |
| Environment | Kernel space |
| Tags | emctool |
| Script | [`test.sh`](test.sh) |

## Purpose

MR8 reports the die's size, data width and type. The board needs four dies of 8 Gb each, 16 bits wide per channel, to make its 64-bit, 4 GB memory. A different density or width would mean the memory map and timing configuration do not fit the chips.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §3.4.6 MR5 to §3.4.9 MR8, page 23–24 (PDF 27–28); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Table 5 Mode Register Contents, page 27; Table 41 MR8, page 57 (MR8 OP[5:2] = 0100b: 8Gb single-channel die, OP[7:6] = 00b: x16/channel).

## Expected outcome (pass criteria)

MR8 bits 7:0 = 0x10 on both EMC channels (width 00 = x16, density 0100 = 8 Gb, type 00 = S16).
All 5 reads identical; no TIMEOUT lines.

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
4. insmod ~/emctool/emctool.ko mr=8 count=5; dmesg | grep emctool | tail -10; rmmod emctool
5. For each value: v=$(( 0xVALUE & 0xFF )); echo width=$(( v>>6 )) density=$(( (v>>2)&0xF )) type=$(( v&3 ))
6. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run ID-02
```
