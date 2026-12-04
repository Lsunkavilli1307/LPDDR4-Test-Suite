# References

The spec basis of every test (section and page) is in its README. The main sources are:

| Document | Used for |
|---|---|
| JEDEC JESD209-4, Low Power Double Data Rate 4 (LPDDR4), Aug 2014 | Mode registers (MR4, MR5 to MR8, MR13, MR24), refresh, self-refresh, power-down, FSP, ZQ calibration, MRR |
| Micron MT53D512M32D2 LPDDR4 data sheet, Rev. H 1/2021 | Part-specific values: manufacturer ID, density, refresh, FSP, thermal behaviour |
| NVIDIA Tegra X1 (Tegra210) Technical Reference Manual, EMC and MC chapters | EMC register offsets (EMC_MRR, EMC_EMC_STATUS, channel blocks) |
| NVIDIA Jetson Linux R32.7.1 Developer Guide | debugfs clock controls, `tegrastats`, `jetson_clocks`, `nvpmodel`, power modes |
| Jetson Nano Developer Kit carrier board specification (P3449) | Power input, J48 jumper, debug UART |
| Linux 4.9 L4T kernel, `drivers/memory/tegra/tegra210-emc*.c` | `tegra210_emc_mrr_read`, MR4 polling, DVFS sequence |

The JEDEC standard and the Tegra X1 TRM need a (free) account with JEDEC and the NVIDIA
developer program. They are not included in this repository.
