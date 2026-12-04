# RF-03: Refresh keeps up under heavy traffic

| Field | Value |
|---|---|
| Area | [Refresh](../README.md) |
| Environment | User space |
| Tags | none |
| Script | [`test.sh`](test.sh) |

## Purpose

The controller may postpone refresh commands while it is busy, but the standard allows at most 8 postponed refreshes before it must catch up. If heavy traffic made the controller skip too many, rows would lose charge. This test stores data that is never touched, then keeps the rest of memory under maximum traffic for one hour, and checks the stored data.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.12 Refresh command and §4.12.1 Refresh Requirement, page 70–75 (PDF 74–79) ('A maximum of 8 Refresh commands can be postponed', Table 24); Micron MT53D512M32D2 data sheet (Rev. H 1/2021): Table 112 Refresh Requirement Parameters, pages 135–136.

## Expected outcome (pass criteria)

md5sum -c reports OK after the hour.
stress-ng reports 0 verification failures.
No new errors in dmesg.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
1. sudo apt install stress-ng mbw (once)
2. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
3. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
4. dd if=/dev/urandom of=/dev/shm/pat.bin bs=1M count=512
   md5sum /dev/shm/pat.bin > /root/pat.md5
5. stress-ng --vm 3 --vm-bytes 512M --verify -t 3600 > /root/sng.log 2>&1 & SN=$!
6. end=$((SECONDS+3600)); while [ $SECONDS -lt $end ]; do mbw -q -n 1 256 > /dev/null; done; wait $SN
7. md5sum -c /root/pat.md5
8. grep -iE 'fail|error' /root/sng.log
9. dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
10. rm /dev/shm/pat.bin; echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run RF-03
```
