# TMP-01: MR4 reports a normal temperature at room temperature

| Field | Value |
|---|---|
| Area | [Temperature sensor and temperature-based refresh (MR4)](../README.md) |
| Environment | Kernel space |
| Tags | emctool |
| Script | [`test.sh`](test.sh) |

## Purpose

Each DRAM has a temperature sensor and reports its state in mode register MR4, bits 2:0. Code 011 means normal refresh, corresponding to 85 °C; 001 and 010 mean it is cooler and could refresh less often; 100 to 110 mean it is hotter and needs refresh more often; 000 and 111 mean it is outside its operating limits. This test reads MR4 at room temperature at both speeds. It also proves the mode-register read path works, which the driver relies on to follow temperature.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §3.4.5 MR4 Register Information, page 22 (PDF 26) (note 1: 011B corresponds to 85 °C); JEDEC JESD209-4 (Aug 2014) §4.30 Temperature Sensor, page 129 (PDF 133); JEDEC JESD209-4 (Aug 2014) §4.16 Mode Register Read (MRR), page 81 (PDF 85); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Temperature Sensor, page 202.

## Expected outcome (pass criteria)

On both EMC channels, bits 2:0 of every read are 001, 010 or 011 (below 85 °C).
Never 000 or 111.
No TIMEOUT lines.
Record bit 7 (temperature update flag) and the thermal-zone temperatures.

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
3. for z in /sys/class/thermal/thermal_zone*; do echo "$(cat $z/type) $(cat $z/temp)"; done
4. echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
5. insmod ~/emctool/emctool.ko mr=4 count=5; dmesg | grep emctool | tail -10; rmmod emctool
6. For each value: echo $(( 0xVALUE & 7 ))  (bits 2:0)
7. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
8. Repeat steps 5 and 6.
9. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run TMP-01
```
