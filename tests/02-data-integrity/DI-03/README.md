# DI-03: Data patterns that trigger read data bus inversion

| Field | Value |
|---|---|
| Area | [Data integrity, data patterns and data bus inversion (DBI)](../README.md) |
| Environment | User space |
| Tags | none |
| Script | [`test.sh`](test.sh) |

## Purpose

With read DBI on, the DRAM inverts any byte that has more than four 1s before sending it, and raises the DMI line so the controller inverts it back. This board boots with read DBI on (MR3 = 0x71 in its boot configuration). If the DRAM and the controller disagreed about DBI, exactly those bytes would come back corrupted. This test stores 512 MB made of bytes chosen around that rule: 0xFF, 0xFE, 0xF7, 0x7F and 0x1F (five or more 1s, inverted), 0x0F and 0xF0 (exactly four, not inverted), and mixed bytes such as 0xAA, 0x55 and 0x00. It reads them back 10 times at each speed.

## Spec basis

JEDEC JESD209-4 (Aug 2014) §4.10 Data Mask and Data Bus Inversion, Table 19 note 5, page 58–59 (PDF 62–63) ('inverts Read data … when the number of 1 data bits within a given byte lane is greater than four').

## Expected outcome (pass criteria)

Every md5sum -c check reports OK at 204 MHz and at 1600 MHz (10 reads each).
No FAIL lines.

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
2. python3 -c "import sys; p=bytes([0xFF,0xFE,0xF7,0x7F,0x1F,0xF8,0x0F,0xF0,0x00,0x01,0xAA,0x55,0x3C,0xC3,0xE7,0x18])*65536; [sys.stdout.buffer.write(p) for _ in range(512)]" > /dev/shm/dbi.bin
3. md5sum /dev/shm/dbi.bin > /root/dbi.md5
4. echo 204000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
5. for i in $(seq 1 10); do md5sum -c --quiet /root/dbi.md5 || echo FAIL $i; done; echo done
6. echo 1600000000 > $OV/clk_update_rate; echo 1 > $OV/clk_state; cat $RATE
7. Repeat step 5.
8. rm /dev/shm/dbi.bin; echo 0 > $OV/clk_state
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run DI-03
```
