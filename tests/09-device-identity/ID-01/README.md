# ID-01: Manufacturer and revision

| Field | Value |
|---|---|
| Area | [Device identity, ZQ resistor and row-hammer capability](../README.md) |
| Environment | Kernel space |
| Tags | emctool |
| Script | [`test.sh`](test.sh) |

## Purpose

Mode registers MR5, MR6 and MR7 hold the manufacturer and revision. The board's boot configuration was generated for a Micron part, and the timing values in it are only valid for that part. Reading the IDs confirms the DRAM actually fitted is the one the configuration expects.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §3.4.6 MR5 to §3.4.9 MR8, page 23–24 (PDF 27–28); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Table 5 Mode Register Contents, page 27; Table 41 MR8, page 57 (MR5 = 1111 1111b Micron, MR6 = 0000 0000b); JEDEC JESD209-4 (Aug 2014) §4.16 Mode Register Read (MRR), page 81 (PDF 85).

## Expected outcome (pass criteria)

MR5 bits 7:0 = 0xFF on both EMC channels.
MR6 bits 7:0 = 0x00 on both channels.
Record MR7.
All 5 reads identical; no TIMEOUT lines; same at both speeds.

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
4. insmod ~/emctool/emctool.ko mr=5 count=5; dmesg | grep emctool | tail -10; rmmod emctool
5. insmod ~/emctool/emctool.ko mr=6 count=5; dmesg | grep emctool | tail -10; rmmod emctool
6. insmod ~/emctool/emctool.ko mr=7 count=5; dmesg | grep emctool | tail -10; rmmod emctool
7. For each value: echo $(( 0xVALUE & 0xFF ))
8. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
9. Repeat steps 4 to 7.
10. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run ID-01
```
