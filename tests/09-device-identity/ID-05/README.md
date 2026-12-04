# ID-05: Mode-register reads are reliable at high speed and under load

| Field | Value |
|---|---|
| Area | [Device identity, ZQ resistor and row-hammer capability](../README.md) |
| Environment | Kernel space |
| Tags | emctool |
| Script | [`test.sh`](test.sh) |

## Purpose

The driver reads mode registers while the system runs, for example MR4 to follow temperature. Those reads use the same data lines as normal traffic, so they must be correct at the high speed and while memory is busy. This test reads two registers with known values 50 times each at 1600 MHz under heavy load.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.16 Mode Register Read (MRR), page 81 (PDF 85); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Table 5 Mode Register Contents, page 27; Table 41 MR8, page 57.

## Expected outcome (pass criteria)

All 50 reads of MR5 give 0xFF and all 50 reads of MR8 give 0x10 (bits 7:0) on both EMC channels.
No TIMEOUT lines.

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
4. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
5. stress-ng --vm 3 --vm-bytes 512M -t 120 > /dev/null 2>&1 & SN=$!; sleep 5
6. insmod ~/emctool/emctool.ko mr=5 count=50; dmesg | grep emctool | tail -100; rmmod emctool > /root/mr5.log
7. insmod ~/emctool/emctool.ko mr=8 count=50; dmesg | grep emctool | tail -100; rmmod emctool > /root/mr8.log
8. grep -c TIMEOUT /root/mr5.log /root/mr8.log; awk '{print $NF}' /root/mr5.log /root/mr8.log | sort | uniq -c
9. kill $SN; echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run ID-05
```
