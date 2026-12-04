# ID-03: ZQ calibration resistor is connected

| Field | Value |
|---|---|
| Area | [Device identity, ZQ resistor and row-hammer capability](../README.md) |
| Environment | Kernel space |
| Tags | emctool |
| Script | [`test.sh`](test.sh) |

## Purpose

Every drive strength and termination value in the DRAM is calibrated against one precise 240 Ω resistor on the board's ZQ pin. If that resistor is missing or shorted, the DRAM falls back to factory defaults and ignores calibration, so signal quality drifts with temperature. The DRAM checks the resistor itself and reports the result in MR0 bits 4:3.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §3.4.1 MR0 Register Information (RZQI), page 17 (PDF 21) (11B: self-test completed, no error; 01B or 10B: possible assembly error); JEDEC JESD209-4 (Aug 2014) §4.31 ZQ Calibration, page 131 (PDF 135); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Table 5 Mode Register Contents, page 27; Table 41 MR8, page 57 (MR0 OP[1:0] = 00b).

## Expected outcome (pass criteria)

MR0 bits 4:3 = 11 on both EMC channels (resistor detected).
If 00: the self-test is not supported; record it.
Fail if 01 or 10.
Also MR0 bits 1:0 = 00, as Micron specifies.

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
4. insmod ~/emctool/emctool.ko mr=0 count=5; dmesg | grep emctool | tail -10; rmmod emctool
5. For each value: v=$(( 0xVALUE & 0xFF )); echo rzqi=$(( (v>>3)&3 )) bits1_0=$(( v&3 ))
6. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run ID-03
```
