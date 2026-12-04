# PT-01: Memory stays correct through a heat-up and cool-down at 1600 MHz

| Field | Value |
|---|---|
| Area | [Periodic training (drift compensation)](../README.md) |
| Environment | Kernel space |
| Tags | emctool, long, heat |
| Script | [`test.sh`](test.sh) |

## Purpose

Inside the DRAM, the delay between the data strobe and the data changes with temperature and voltage. The DRAM has a built-in oscillator so the controller can measure that drift and adjust its write delays. If it did not keep up, errors would appear as the board warms or cools. This test runs a memory test at 1600 MHz for 30 minutes of heating and 30 minutes of cooling, and logs the controller's write-delay registers (EMC_PMACRO_OB_DDLL_LONG_DQ_RANK0_0 to _5 and EMC_DATA_BRLSHFT_0/1) every minute.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.26 DQS Interval Oscillator, page 119 (PDF 123); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): DQS Interval Oscillator, page 199. Register layout: Linux drivers/memory/tegra/tegra210-emc.h.

## Expected outcome (pass criteria)

memtester reports no failures over the whole hour.
No new errors in dmesg.
Record the register values against temperature: changing values show the controller is compensating.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
1. sudo apt install memtester stress-ng (once)
2. Build emctool once (see the Tools tab). If it does not build or load, stop and mark the test Blocked.
3. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
4. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
5. memtester 256M 1000 > /root/mt.log 2>&1 & MT=$!
6. stress-ng --cpu 4 -t 1800 > /dev/null 2>&1 &
7. for m in $(seq 1 60); do
     date; for z in /sys/class/thermal/thermal_zone*; do echo "$(cat $z/type) $(cat $z/temp)"; done
     insmod ~/emctool/emctool.ko addr=0x7001B640,0x7001B644,0x7001B648,0x7001B64C,0x7001B650,0x7001B654,0x7001B588,0x7001B58C; dmesg | grep emctool | tail -8; rmmod emctool
     sleep 60; done   (the stress stops after 30 minutes, so the second half is cooling)
8. kill $MT; grep -i fail /root/mt.log
9. dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
10. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run PT-01
```
