# Test plan

Generated from `docs/source/LPDDR4_System_Validation_Suite.xlsx` by `tools/import_xlsx.py`. Do not edit by hand.

## Frequency set points (FSP) and memory speed scaling (DVFS)

The memory on the Jetson Nano (4 GB LPDDR4, four DRAM dies) can run at two speeds: 1600 MHz for maximum bandwidth (about 25.6 GB/s) and 204 MHz to save power when the system is idle. Changing the speed while the system is running is called DVFS, and works like a car changing gear while it keeps moving. The difficulty is that many DRAM settings, such as how many clock ticks it waits before returning data, signal strength and termination, are only valid for one speed, and the 1600 MHz settings are fine-tuned ("trained") by the boot software for this particular board. LPDDR4 solves this with frequency set points (FSP): the DRAM keeps two complete sets of speed-dependent settings in two slots. While it runs on one slot, the controller fills the other with the settings for the next speed, changes the clock, and flips to the other slot with a single command (MR13), so the DRAM is never in a half-configured state. On this board the boot software trains both speeds and passes the results to Linux as tables (emc-table@204000, emc-table@1600000); the Linux EMC driver performs each switch, and a governor decides when. The tests check that switching keeps stored data intact, that memory works at each speed, that only trained speeds are used, and that switching stays reliable over thousands of switches, long runs and reboots.
References: JEDEC JESD209-4 §4.22 Frequency Set Point (pages 105–109), §3.4.14 MR13 (page 28), §4.37 (page 150); Micron MT53D512M32D2 Frequency Set Points (pages 206–209), Table 29 (page 53).

| ID | Name | Environment | Tags |
|---|---|---|---|
| [FSP-01](../tests/01-fsp-dvfs/FSP-01/README.md) | Test setup: supported speeds and speed readout | User space |  |
| [FSP-02](../tests/01-fsp-dvfs/FSP-02/README.md) | Switch up: 204 → 1600 MHz with data, memory test and bandwidth | User space |  |
| [FSP-03](../tests/01-fsp-dvfs/FSP-03/README.md) | Switch down: 1600 → 204 MHz with data, memory test and bandwidth | User space |  |
| [FSP-04](../tests/01-fsp-dvfs/FSP-04/README.md) | Repeated switching: round trips, fast switching and random timing | User space | long |
| [FSP-05](../tests/01-fsp-dvfs/FSP-05/README.md) | Requests for speeds the board does not support | User space |  |
| [FSP-06](../tests/01-fsp-dvfs/FSP-06/README.md) | Automatic speed scaling follows load | User space |  |
| [FSP-07](../tests/01-fsp-dvfs/FSP-07/README.md) | Two requesters at the same time | User space |  |
| [FSP-08](../tests/01-fsp-dvfs/FSP-08/README.md) | 24-hour soak with automatic scaling | User space | long |
| [FSP-09](../tests/01-fsp-dvfs/FSP-09/README.md) | Reboot from the high speed | User space | manual |
| [FSP-10](../tests/01-fsp-dvfs/FSP-10/README.md) | Controller settings after switching | Kernel space | emctool |

## Data integrity, data patterns and data bus inversion (DBI)

Memory has one job: every bit read back must be exactly the bit that was written. The board has about 34 billion bits and no error-correcting code, so a single flipped bit goes unnoticed until a program crashes or produces a wrong result. On its way, each bit passes through the memory controller, one of 64 data wires and finally a tiny capacitor inside a DRAM die; a fault anywhere (a weak cell, a broken or shorted wire, an address fault, or noise when many wires switch at once at high speed) shows up as wrong data. Each kind of fault appears only with certain data, so testing uses many patterns: walking ones and zeros find bad wires, checkerboards stress neighbouring cells, address-in-address finds addressing faults and random data covers the rest. This board also uses read data bus inversion (DBI): to save power the DRAM inverts any byte with more than four 1s before sending it and flags it on an extra wire, and the controller inverts it back; if the two ever disagreed, exactly those bytes would be corrupted. The tests check all patterns at both speeds, almost all of memory, DBI-sensitive bytes and maximum traffic.
References: JEDEC JESD209-4 §4.10 Data Mask and Data Bus Inversion (pages 58–59); Micron MT53D512M32D2 Table 5 (page 27), Table 29 (page 53).

| ID | Name | Environment | Tags |
|---|---|---|---|
| [DI-01](../tests/02-data-integrity/DI-01/README.md) | Full pattern memory test at each speed | User space |  |
| [DI-02](../tests/02-data-integrity/DI-02/README.md) | Memory test across almost all of memory | User space | long |
| [DI-03](../tests/02-data-integrity/DI-03/README.md) | Data patterns that trigger read data bus inversion | User space |  |
| [DI-04](../tests/02-data-integrity/DI-04/README.md) | Maximum memory traffic at the high speed | User space |  |

## Refresh

Each DRAM bit is a tiny electric charge that slowly leaks away, like water from a leaky bucket. Refresh tops it up: the DRAM reads a group of rows and writes them back at full strength. Every row must be refreshed at least every 32 ms, so the controller sends a refresh command about every 3.9 µs (8,192 commands per 32 ms); each one blocks that channel for 280 ns, and the controller may postpone at most 8 in a row when busy. On the Jetson Nano the memory controller does this in hardware; the interval is stored as a number of clock ticks in the EMC_REFRESH register and is reloaded for each speed. Data lost through missing refresh gives no error message, only wrong bits later, often in data nobody has touched for a while. The tests check the programmed interval, data left untouched for 8 hours, and data kept while the rest of memory is under maximum traffic.
References: JEDEC JESD209-4 §4.12 Refresh (pages 70–75, Table 24); Micron MT53D512M32D2 Table 112 (pages 135–136).

| ID | Name | Environment | Tags |
|---|---|---|---|
| [RF-01](../tests/03-refresh/RF-01/README.md) | Refresh interval meets the limit at 204 MHz | Kernel space | emctool |
| [RF-02](../tests/03-refresh/RF-02/README.md) | Untouched data survives a long idle period | User space | long |
| [RF-03](../tests/03-refresh/RF-03/README.md) | Refresh keeps up under heavy traffic | User space |  |

## Temperature sensor and temperature-based refresh (MR4)

DRAM cells leak faster when hot, and above 85 °C the normal refresh rate is no longer enough to keep data. LPDDR4 chips therefore contain a temperature sensor and report the refresh rate they need in mode register MR4 (bits 2:0): 011 means normal, 001/010 mean cool, 100 means refresh twice as often, 101/110 four times as often, and 000/111 mean the chip is outside its operating limits. The DRAM cannot change the refresh rate itself while the system runs, so the standard says the controller should read MR4 regularly and follow it. The Linux processor temperatures (/sys/class/thermal) show how warm the board is, but they are not the DRAM's own temperature. The tests read MR4, heat the board to see whether refresh follows MR4, and repeat speed switching and memory tests while hot.
References: JEDEC JESD209-4 §3.4.5 MR4 (page 22), §4.29–§4.30 Thermal Offset and Temperature Sensor (page 129); Micron MT53D512M32D2 Temperature Sensor (page 202).

| ID | Name | Environment | Tags |
|---|---|---|---|
| [TMP-01](../tests/04-temperature-mr4/TMP-01/README.md) | MR4 reports a normal temperature at room temperature | Kernel space | emctool |
| [TMP-02](../tests/04-temperature-mr4/TMP-02/README.md) | Refresh follows MR4 as the board heats up | Kernel space | emctool, long, heat |
| [TMP-03](../tests/04-temperature-mr4/TMP-03/README.md) | Speed switching and data are correct when hot | Kernel space | emctool, heat |

## Self-refresh during system sleep

When the board goes to sleep (suspend to RAM), the memory controller is switched off and can no longer send refresh commands. In self-refresh mode the DRAM keeps its data on its own: it uses an internal timer to refresh every row and adjusts it to its temperature, while the clock from the controller can be stopped completely, like a plant in a self-watering pot while you are away. On wake-up the controller is set up again and takes the DRAM out of self-refresh, and every byte must be exactly as before, because Linux and all programs continue where they stopped. On this board Linux sleeps through the 'mem' state, and rtcwake can put the board to sleep and wake it automatically. The tests check data after sleeps of different lengths, after many sleep cycles, when sleeping hot, and when a speed change is requested just as the board goes to sleep.
References: JEDEC JESD209-4 §4.13 Self Refresh (page 76); Micron MT53D512M32D2 Self Refresh (pages 135–136).

| ID | Name | Environment | Tags |
|---|---|---|---|
| [SR-01](../tests/05-self-refresh/SR-01/README.md) | Sleep and wake at each speed | User space |  |
| [SR-02](../tests/05-self-refresh/SR-02/README.md) | Data retention for different sleep durations | User space | long |
| [SR-03](../tests/05-self-refresh/SR-03/README.md) | Repeated sleep and wake cycles | User space | long |
| [SR-04](../tests/05-self-refresh/SR-04/README.md) | Sleep while the board is hot | User space | heat |
| [SR-05](../tests/05-self-refresh/SR-05/README.md) | Speed changes requested while the system goes to sleep | User space |  |

## Power-down and idle power states

Memory traffic comes in bursts with short idle gaps, and keeping the DRAM fully awake during those gaps wastes power. So the controller lets it nap: in power-down it lowers a control signal (CKE) and the DRAM stops listening but keeps its data; the controller can also stop the clock, and after longer idle periods put the DRAM into self-refresh while the system is still running (dynamic self-refresh). The DRAM must be woken in time for every refresh and every new request, and the standard forbids entering power-down in the middle of reads, writes or mode-register access. On this board these features are switched on in the controller register EMC_CFG (bits 31:28), and the controller reports per channel whether the DRAM is resting. The tests check that the features are on, that the DRAM really rests when idle, and that data stays correct across thousands of rest-and-wake transitions.
References: JEDEC JESD209-4 §4.36 Power-Down (page 143), §4.13 Self Refresh (page 76); Micron MT53D512M32D2 Power-Down (page 142).

| ID | Name | Environment | Tags |
|---|---|---|---|
| [PD-01](../tests/06-power-down/PD-01/README.md) | Idle power-saving features are enabled | Kernel space | emctool |
| [PD-02](../tests/06-power-down/PD-02/README.md) | The DRAM really enters power-down and self-refresh when idle | Kernel space | emctool |
| [PD-03](../tests/06-power-down/PD-03/README.md) | Data is correct across thousands of idle-to-active transitions | User space | long |

## Power-up, initialization and boot-time training

At power-on the DRAM must be brought up in a fixed order: supplies ramp up, reset is released, the DRAM calibrates its signal strength against a precise resistor (ZQ calibration) and receives its basic settings. Then comes training. At 1600 MHz each bit lasts only 0.31 ns, and the wires and chips are never exactly alike, so the controller measures the real board to find the best timing and reference voltages for commands, writes and reads (command bus training, write leveling, read and write training), like tuning a guitar on the actual instrument before playing. On the Jetson Nano the boot software does this at every cold boot using the board configuration (BCT) and passes the results to Linux as one table per speed. The tests check repeated cold boots, whether training results stay consistent from boot to boot, booting hot and then cooling, and recovery after power is lost during boot.
References: JEDEC JESD209-4 §3.3 Power-up (page 12), §4.21 Command Bus Training (page 96), §4.23 Write Leveling (page 110), §4.24 RD DQ Calibration (page 114); Micron MT53D512M32D2 Power-Up (page 41).

| ID | Name | Environment | Tags |
|---|---|---|---|
| [BT-01](../tests/07-boot-training/BT-01/README.md) | Repeated cold power cycles | User space | manual |
| [BT-02](../tests/07-boot-training/BT-02/README.md) | Training results are repeatable across cold boots | User space | manual |
| [BT-03](../tests/07-boot-training/BT-03/README.md) | Boot right after the board has been hot | User space | manual, heat |
| [BT-04](../tests/07-boot-training/BT-04/README.md) | Recovery after power is lost during boot | User space | manual |

## Periodic training (drift compensation)

Training at boot finds the best timing for the temperature at that moment, but as the board warms up or cools down, the timing inside the DRAM drifts. At 1600 MHz, where each bit lasts only 0.31 ns, even a small drift can push data out of its valid window. LPDDR4 lets the controller measure the drift with a built-in counter (the DQS interval oscillator, read through MR18 and MR19) and adjust its write delays while the system runs, like retuning a guitar between songs. The Linux driver for this chip contains this compensation for LPDDR4 at high speed, and the adjusted delays are visible in controller registers. The tests run memory tests through a heat-up and cool-down at 1600 MHz while logging those registers, with 204 MHz as a comparison.
References: JEDEC JESD209-4 §4.26 DQS Interval Oscillator (page 119); Micron MT53D512M32D2 DQS Interval Oscillator (page 199).

| ID | Name | Environment | Tags |
|---|---|---|---|
| [PT-01](../tests/08-periodic-training/PT-01/README.md) | Memory stays correct through a heat-up and cool-down at 1600 MHz | Kernel space | emctool, long, heat |
| [PT-02](../tests/08-periodic-training/PT-02/README.md) | Same heat-up and cool-down at 204 MHz (comparison) | Kernel space | emctool, long, heat |

## Device identity, ZQ resistor and row-hammer capability

Besides settings, an LPDDR4 chip holds read-only mode registers that describe the chip itself, which the controller reads with a mode register read (MRR): the manufacturer (MR5, 0xFF = Micron), revision (MR6, MR7), size, width and type of each die (MR8), the result of the chip's own check of its ZQ calibration resistor (MR0), and how many activations a row tolerates before neighbouring rows are disturbed, known as row hammer (MR24). The board's boot configuration was made for one specific chip, and a wrong or missing calibration resistor would degrade every signal, so these values confirm that the hardware matches what the configuration expects. On this board the read-only emctool module (Tools tab) performs the read exactly as the Linux driver does. The tests read each identity register and check that reads are reliable at high speed under load.
References: JEDEC JESD209-4 §3.4.1 MR0 (page 17), §3.4.6–§3.4.9 MR5–MR8 (pages 23–24), §3.4.24 MR24 (page 38), §4.16 MRR (page 81); Micron MT53D512M32D2 Table 5 (page 27).

| ID | Name | Environment | Tags |
|---|---|---|---|
| [ID-01](../tests/09-device-identity/ID-01/README.md) | Manufacturer and revision | Kernel space | emctool |
| [ID-02](../tests/09-device-identity/ID-02/README.md) | Density and data width match the board | Kernel space | emctool |
| [ID-03](../tests/09-device-identity/ID-03/README.md) | ZQ calibration resistor is connected | Kernel space | emctool |
| [ID-04](../tests/09-device-identity/ID-04/README.md) | Row-hammer limit reported by the DRAM | Kernel space | emctool |
| [ID-05](../tests/09-device-identity/ID-05/README.md) | Mode-register reads are reliable at high speed and under load | Kernel space | emctool |
