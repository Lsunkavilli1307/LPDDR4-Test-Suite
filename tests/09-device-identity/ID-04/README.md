# ID-04: Row-hammer limit reported by the DRAM

| Field | Value |
|---|---|
| Area | [Device identity, ZQ resistor and row-hammer capability](../README.md) |
| Environment | Kernel space |
| Tags | emctool |
| Script | [`test.sh`](test.sh) |

## Purpose

Opening one row over and over can disturb the charge in neighbouring rows and flip bits (row hammer). MR24 reports how many activations a row can take before it needs refreshing (the MAC value). Micron specifies this part as 'unlimited MAC'. Confirming the reported value tells the system designer whether extra row-hammer protection is needed in the controller.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §3.4.24 MR24 Register Information, page 38 (PDF 42); JEDEC JESD209-4 (Aug 2014) §4.39 TRR Mode, page 153 (PDF 157); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Table 5 Mode Register Contents, page 27; Table 41 MR8, page 57 (MR24 OP[3:0] = 1000b: Unlimited MAC); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): TRR Mode, page 220.

## Expected outcome (pass criteria)

MR24 bits 3:0 = 1000 on both EMC channels.
All 5 reads identical; no TIMEOUT lines.
Record the full value.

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
4. insmod ~/emctool/emctool.ko mr=24 count=5; dmesg | grep emctool | tail -10; rmmod emctool
5. For each value: echo $(( 0xVALUE & 0xF ))   (8 = unlimited)
6. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run ID-04
```
