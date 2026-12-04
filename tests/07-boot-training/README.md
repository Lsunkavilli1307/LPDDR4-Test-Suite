# Power-up, initialization and boot-time training

At power-on the DRAM must be brought up in a fixed order: supplies ramp up, reset is released, the DRAM calibrates its signal strength against a precise resistor (ZQ calibration) and receives its basic settings. Then comes training. At 1600 MHz each bit lasts only 0.31 ns, and the wires and chips are never exactly alike, so the controller measures the real board to find the best timing and reference voltages for commands, writes and reads (command bus training, write leveling, read and write training), like tuning a guitar on the actual instrument before playing. On the Jetson Nano the boot software does this at every cold boot using the board configuration (BCT) and passes the results to Linux as one table per speed. The tests check repeated cold boots, whether training results stay consistent from boot to boot, booting hot and then cooling, and recovery after power is lost during boot.
References: JEDEC JESD209-4 §3.3 Power-up (page 12), §4.21 Command Bus Training (page 96), §4.23 Write Leveling (page 110), §4.24 RD DQ Calibration (page 114); Micron MT53D512M32D2 Power-Up (page 41).

## Tests

| ID | Name | Environment | Tags |
|---|---|---|---|
| [BT-01](BT-01/README.md) | Repeated cold power cycles | User space | manual |
| [BT-02](BT-02/README.md) | Training results are repeatable across cold boots | User space | manual |
| [BT-03](BT-03/README.md) | Boot right after the board has been hot | User space | manual, heat |
| [BT-04](BT-04/README.md) | Recovery after power is lost during boot | User space | manual |
