# SR-04: Sleep while the board is hot

| Field | Value |
|---|---|
| Area | [Self-refresh during system sleep](../README.md) |
| Environment | User space |
| Tags | heat |
| Script | [`test.sh`](test.sh) |

## Purpose

Hot cells leak faster, so in self-refresh the DRAM must refresh more often by itself. The standard also warns that if a hot spot on the processor makes the DRAM much hotter on one side than its sensor reads, self-refresh may not keep the data. This test heats the board for 20 minutes, sleeps for 10 minutes straight away, and checks the data.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.13 Self Refresh Operation, page 76 (PDF 80); JEDEC JESD209-4 (Aug 2014) §4.29 Thermal Offset, page 129 (PDF 133).

## Expected outcome (pass criteria)

md5sum -c reports OK after waking.
No new errors in dmesg.
Record temperatures before sleep and after wake.

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
1. sudo apt install stress-ng (once)
2. grep mem /sys/power/state   (if 'mem' is not listed, stop and mark the test Blocked)
3. Open a root shell and set two shortcuts:
   sudo -s
   OV=/sys/kernel/debug/clk/override.emc
   RATE=/sys/kernel/debug/clk/emc/clk_rate
Check they exist: ls $OV/clk_update_rate $OV/clk_state $RATE
If any of the three is missing, stop and mark the test Blocked.
4. dd if=/dev/urandom of=/dev/shm/pat.bin bs=1M count=512
   md5sum /dev/shm/pat.bin > /root/pat.md5
5. stress-ng --cpu 4 --vm 2 --vm-bytes 512M -t 1200
6. for z in /sys/class/thermal/thermal_zone*; do echo "$(cat $z/type) $(cat $z/temp)"; done
7. rtcwake -m mem -s 600; md5sum -c /root/pat.md5
8. for z in /sys/class/thermal/thermal_zone*; do echo "$(cat $z/type) $(cat $z/temp)"; done; dmesg | grep -iE 'emc|mc-err|tegra-mc|error'
9. rm /dev/shm/pat.bin
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run SR-04
```
