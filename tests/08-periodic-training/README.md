# Periodic training (drift compensation)

Training at boot finds the best timing for the temperature at that moment, but as the board warms up or cools down, the timing inside the DRAM drifts. At 1600 MHz, where each bit lasts only 0.31 ns, even a small drift can push data out of its valid window. LPDDR4 lets the controller measure the drift with a built-in counter (the DQS interval oscillator, read through MR18 and MR19) and adjust its write delays while the system runs, like retuning a guitar between songs. The Linux driver for this chip contains this compensation for LPDDR4 at high speed, and the adjusted delays are visible in controller registers. The tests run memory tests through a heat-up and cool-down at 1600 MHz while logging those registers, with 204 MHz as a comparison.
References: JEDEC JESD209-4 §4.26 DQS Interval Oscillator (page 119); Micron MT53D512M32D2 DQS Interval Oscillator (page 199).

## Tests

| ID | Name | Environment | Tags |
|---|---|---|---|
| [PT-01](PT-01/README.md) | Memory stays correct through a heat-up and cool-down at 1600 MHz | Kernel space | emctool, long, heat |
| [PT-02](PT-02/README.md) | Same heat-up and cool-down at 204 MHz (comparison) | Kernel space | emctool, long, heat |
