# TMP-02: Refresh follows MR4 as the board heats up

| Field | Value |
|---|---|
| Area | [Temperature sensor and temperature-based refresh (MR4)](../README.md) |
| Environment | Kernel space |
| Tags | emctool, long, heat |
| Script | [`test.sh`](test.sh) |

## Purpose

The standard says the controller must use the refresh rate the DRAM reports in MR4. When the DRAM gets hot (above 85 °C) it reports 100 (refresh twice as often) or 101/110 (four times as often). This test heats the board with a heavy load at 204 MHz, where one controller clock is 4.90 ns so the refresh count converts directly to time, and logs MR4 and the refresh interval every minute. If the DRAM reports a hotter code, the interval must shrink to match.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §3.4.5 MR4 Register Information, page 22 (PDF 26) (note 1, refresh multipliers); JEDEC JESD209-4 (Aug 2014) §3.4.14 MR13, page 28 (PDF 32) note 5 ('Controller should follow the refresh mode reported by MR4'); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Table 112 Refresh Requirement Parameters, pages 135–136 (tREFI 3.904 µs).

## Expected outcome (pass criteria)

MR4 bits 2:0 are never 000 or 111.
Whenever MR4 bits 2:0 = 100, the refresh interval is ≤ 1952 ns; whenever 101 or 110, ≤ 976 ns.
If MR4 stays at 011 or below for the whole run, record the highest temperature reached: the response could not be exercised.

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
5. stress-ng --cpu 4 --vm 2 --vm-bytes 512M -t 2700 > /dev/null 2>&1 & HT=$!   (remove any fan to heat faster)
6. for m in $(seq 1 45); do
     date; for z in /sys/class/thermal/thermal_zone*; do echo "$(cat $z/type) $(cat $z/temp)"; done
     insmod ~/emctool/emctool.ko mr=4 count=1; dmesg | grep emctool | tail -2; rmmod emctool
     insmod ~/emctool/emctool.ko addr=0x7001B070; dmesg | grep emctool | tail -1; rmmod emctool
     sleep 60; done
7. For each minute: MR4 code = value & 7; interval ns = (EMC_REFRESH & 0xFFFF) × 1000 ÷ 204.
8. kill $HT; echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run TMP-02
```
