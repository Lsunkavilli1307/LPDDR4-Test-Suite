# PD-03: Data is correct across thousands of idle-to-active transitions

| Field | Value |
|---|---|
| Area | [Power-down and idle power states](../README.md) |
| Environment | User space |
| Tags | long |
| Script | [`test.sh`](test.sh) |

## Purpose

Each time memory goes quiet the DRAM may drop into power-down; the next access must wake it up correctly. The standard forbids entering power-down during reads, writes and mode-register access, so the controller must time each entry and exit carefully. This test reads a 64 MB file with random pauses of up to 200 ms between reads, for one hour at each speed, so the DRAM keeps going in and out of its rest states.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.36 Power-Down Mode, page 143 (PDF 147) (CKE must not go LOW during Read, Write, MRR, MRW …); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Power-Down Mode, page 142.

## Expected outcome (pass criteria)

No FAIL lines at either speed.
No new errors in dmesg.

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
2. dd if=/dev/urandom of=/dev/shm/pd.bin bs=1M count=64; md5sum /dev/shm/pd.bin > /root/pd.md5
3. echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
4. end=$((SECONDS+3600)); while [ $SECONDS -lt $end ]; do md5sum -c --quiet /root/pd.md5 || echo FAIL; sleep $(awk -v r=$RANDOM 'BEGIN{printf "%.3f", r/32767*0.2}'); done; echo done
5. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
6. Repeat step 4.
7. dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
8. rm /dev/shm/pd.bin; echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run PD-03
```
