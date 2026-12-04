# Device identity, ZQ resistor and row-hammer capability

Besides settings, an LPDDR4 chip holds read-only mode registers that describe the chip itself, which the controller reads with a mode register read (MRR): the manufacturer (MR5, 0xFF = Micron), revision (MR6, MR7), size, width and type of each die (MR8), the result of the chip's own check of its ZQ calibration resistor (MR0), and how many activations a row tolerates before neighbouring rows are disturbed, known as row hammer (MR24). The board's boot configuration was made for one specific chip, and a wrong or missing calibration resistor would degrade every signal, so these values confirm that the hardware matches what the configuration expects. On this board the read-only emctool module (Tools tab) performs the read exactly as the Linux driver does. The tests read each identity register and check that reads are reliable at high speed under load.
References: JEDEC JESD209-4 §3.4.1 MR0 (page 17), §3.4.6–§3.4.9 MR5–MR8 (pages 23–24), §3.4.24 MR24 (page 38), §4.16 MRR (page 81); Micron MT53D512M32D2 Table 5 (page 27).

## Tests

| ID | Name | Environment | Tags |
|---|---|---|---|
| [ID-01](ID-01/README.md) | Manufacturer and revision | Kernel space | emctool |
| [ID-02](ID-02/README.md) | Density and data width match the board | Kernel space | emctool |
| [ID-03](ID-03/README.md) | ZQ calibration resistor is connected | Kernel space | emctool |
| [ID-04](ID-04/README.md) | Row-hammer limit reported by the DRAM | Kernel space | emctool |
| [ID-05](ID-05/README.md) | Mode-register reads are reliable at high speed and under load | Kernel space | emctool |
