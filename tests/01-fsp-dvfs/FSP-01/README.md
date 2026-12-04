# FSP-01: Test setup: supported speeds and speed readout

| Field | Value |
|---|---|
| Area | [Frequency set points (FSP) and memory speed scaling (DVFS)](../README.md) |
| Environment | User space |
| Tags | none |
| Script | [`test.sh`](test.sh) |

## Purpose

Checks the test bench before any switching test; it does not test the DRAM. It lists the speeds the boot software trained (one device-tree table per speed) and confirms that the three tools that report the memory speed (clk_rate, tegrastats, jetson_clocks) agree at 204 and 1600 MHz. Every later test uses these speeds and trusts clk_rate. If this fails, the later tests are Blocked, not Failed.

## Spec basis

JEDEC JESD209-4 §4.22 Frequency Set Point (pages 105–109); Micron MT53D512M32D2 Frequency Set Points (pages 206–209).

## Expected outcome (pass criteria)

Device tree contains emc-table@204000 and emc-table@1600000 (there may be more than one copy of each). Record every rate found.
jetson_clocks --show reports EMC MinFreq 204000000 and MaxFreq 1600000000 (copy the line as printed).
With the speed locked at 204 MHz: clk_rate = 204000000, tegrastats EMC_FREQ shows @204, jetson_clocks CurrentFreq = 204000000.
With the speed locked at 1600 MHz: the same three show 1600000000 / @1600 / 1600000000.
Pass = later FSP tests may run, using these rates and clk_rate as the trusted reading. Fail = later FSP tests are Blocked.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
1. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
2. find /proc/device-tree -name 'emc-table@*' | sort
   Note the rate in each node name (in kHz).
3. jetson_clocks --show | grep -i emc
   Note MinFreq and MaxFreq and compare them with step 2.
4. echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
5. tegrastats --interval 1000
   Let it print 3 lines, press Ctrl+C, note the number after @ in EMC_FREQ (MHz).
6. jetson_clocks --show | grep -i emc
   Note CurrentFreq.
7. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
8. Repeat steps 5 and 6.
9. echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run FSP-01
```
