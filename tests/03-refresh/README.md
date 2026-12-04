# Refresh

Each DRAM bit is a tiny electric charge that slowly leaks away, like water from a leaky bucket. Refresh tops it up: the DRAM reads a group of rows and writes them back at full strength. Every row must be refreshed at least every 32 ms, so the controller sends a refresh command about every 3.9 µs (8,192 commands per 32 ms); each one blocks that channel for 280 ns, and the controller may postpone at most 8 in a row when busy. On the Jetson Nano the memory controller does this in hardware; the interval is stored as a number of clock ticks in the EMC_REFRESH register and is reloaded for each speed. Data lost through missing refresh gives no error message, only wrong bits later, often in data nobody has touched for a while. The tests check the programmed interval, data left untouched for 8 hours, and data kept while the rest of memory is under maximum traffic.
References: JEDEC JESD209-4 §4.12 Refresh (pages 70–75, Table 24); Micron MT53D512M32D2 Table 112 (pages 135–136).

## Tests

| ID | Name | Environment | Tags |
|---|---|---|---|
| [RF-01](RF-01/README.md) | Refresh interval meets the limit at 204 MHz | Kernel space | emctool |
| [RF-02](RF-02/README.md) | Untouched data survives a long idle period | User space | long |
| [RF-03](RF-03/README.md) | Refresh keeps up under heavy traffic | User space |  |
