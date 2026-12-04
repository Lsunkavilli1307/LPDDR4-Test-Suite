# Frequency set points (FSP) and memory speed scaling (DVFS)

The memory on the Jetson Nano (4 GB LPDDR4, four DRAM dies) can run at two speeds: 1600 MHz for maximum bandwidth (about 25.6 GB/s) and 204 MHz to save power when the system is idle. Changing the speed while the system is running is called DVFS, and works like a car changing gear while it keeps moving. The difficulty is that many DRAM settings, such as how many clock ticks it waits before returning data, signal strength and termination, are only valid for one speed, and the 1600 MHz settings are fine-tuned ("trained") by the boot software for this particular board. LPDDR4 solves this with frequency set points (FSP): the DRAM keeps two complete sets of speed-dependent settings in two slots. While it runs on one slot, the controller fills the other with the settings for the next speed, changes the clock, and flips to the other slot with a single command (MR13), so the DRAM is never in a half-configured state. On this board the boot software trains both speeds and passes the results to Linux as tables (emc-table@204000, emc-table@1600000); the Linux EMC driver performs each switch, and a governor decides when. The tests check that switching keeps stored data intact, that memory works at each speed, that only trained speeds are used, and that switching stays reliable over thousands of switches, long runs and reboots.
References: JEDEC JESD209-4 §4.22 Frequency Set Point (pages 105–109), §3.4.14 MR13 (page 28), §4.37 (page 150); Micron MT53D512M32D2 Frequency Set Points (pages 206–209), Table 29 (page 53).

## Tests

| ID | Name | Environment | Tags |
|---|---|---|---|
| [FSP-01](FSP-01/README.md) | Test setup: supported speeds and speed readout | User space |  |
| [FSP-02](FSP-02/README.md) | Switch up: 204 → 1600 MHz with data, memory test and bandwidth | User space |  |
| [FSP-03](FSP-03/README.md) | Switch down: 1600 → 204 MHz with data, memory test and bandwidth | User space |  |
| [FSP-04](FSP-04/README.md) | Repeated switching: round trips, fast switching and random timing | User space | long |
| [FSP-05](FSP-05/README.md) | Requests for speeds the board does not support | User space |  |
| [FSP-06](FSP-06/README.md) | Automatic speed scaling follows load | User space |  |
| [FSP-07](FSP-07/README.md) | Two requesters at the same time | User space |  |
| [FSP-08](FSP-08/README.md) | 24-hour soak with automatic scaling | User space | long |
| [FSP-09](FSP-09/README.md) | Reboot from the high speed | User space | manual |
| [FSP-10](FSP-10/README.md) | Controller settings after switching | Kernel space | emctool |
