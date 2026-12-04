# PT-02: Same heat-up and cool-down at 204 MHz (comparison)

| Field | Value |
|---|---|
| Area | [Periodic training (drift compensation)](../README.md) |
| Environment | Kernel space |
| Tags | emctool, long, heat |
| Script | [`test.sh`](test.sh) |

## Purpose

At the low speed each bit lasts about eight times longer, so the same drift is a much smaller part of the timing window and compensation should not be needed. Running the same test at 204 MHz gives the comparison: memory must still be correct, and the register log shows whether the controller adjusts anything at low speed.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.26 DQS Interval Oscillator, page 119 (PDF 123); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): DQS Interval Oscillator, page 199.

## Expected outcome (pass criteria)

memtester reports no failures over the whole hour.
No new errors in dmesg.
Record the register values against temperature and compare with PT-01.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
Same as PT-01, but in step 4 use:
   echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run PT-02
```
