# Data integrity, data patterns and data bus inversion (DBI)

Memory has one job: every bit read back must be exactly the bit that was written. The board has about 34 billion bits and no error-correcting code, so a single flipped bit goes unnoticed until a program crashes or produces a wrong result. On its way, each bit passes through the memory controller, one of 64 data wires and finally a tiny capacitor inside a DRAM die; a fault anywhere (a weak cell, a broken or shorted wire, an address fault, or noise when many wires switch at once at high speed) shows up as wrong data. Each kind of fault appears only with certain data, so testing uses many patterns: walking ones and zeros find bad wires, checkerboards stress neighbouring cells, address-in-address finds addressing faults and random data covers the rest. This board also uses read data bus inversion (DBI): to save power the DRAM inverts any byte with more than four 1s before sending it and flags it on an extra wire, and the controller inverts it back; if the two ever disagreed, exactly those bytes would be corrupted. The tests check all patterns at both speeds, almost all of memory, DBI-sensitive bytes and maximum traffic.
References: JEDEC JESD209-4 §4.10 Data Mask and Data Bus Inversion (pages 58–59); Micron MT53D512M32D2 Table 5 (page 27), Table 29 (page 53).

## Tests

| ID | Name | Environment | Tags |
|---|---|---|---|
| [DI-01](DI-01/README.md) | Full pattern memory test at each speed | User space |  |
| [DI-02](DI-02/README.md) | Memory test across almost all of memory | User space | long |
| [DI-03](DI-03/README.md) | Data patterns that trigger read data bus inversion | User space |  |
| [DI-04](DI-04/README.md) | Maximum memory traffic at the high speed | User space |  |
