# Temperature sensor and temperature-based refresh (MR4)

DRAM cells leak faster when hot, and above 85 °C the normal refresh rate is no longer enough to keep data. LPDDR4 chips therefore contain a temperature sensor and report the refresh rate they need in mode register MR4 (bits 2:0): 011 means normal, 001/010 mean cool, 100 means refresh twice as often, 101/110 four times as often, and 000/111 mean the chip is outside its operating limits. The DRAM cannot change the refresh rate itself while the system runs, so the standard says the controller should read MR4 regularly and follow it. The Linux processor temperatures (/sys/class/thermal) show how warm the board is, but they are not the DRAM's own temperature. The tests read MR4, heat the board to see whether refresh follows MR4, and repeat speed switching and memory tests while hot.
References: JEDEC JESD209-4 §3.4.5 MR4 (page 22), §4.29–§4.30 Thermal Offset and Temperature Sensor (page 129); Micron MT53D512M32D2 Temperature Sensor (page 202).

## Tests

| ID | Name | Environment | Tags |
|---|---|---|---|
| [TMP-01](TMP-01/README.md) | MR4 reports a normal temperature at room temperature | Kernel space | emctool |
| [TMP-02](TMP-02/README.md) | Refresh follows MR4 as the board heats up | Kernel space | emctool, long, heat |
| [TMP-03](TMP-03/README.md) | Speed switching and data are correct when hot | Kernel space | emctool, heat |
