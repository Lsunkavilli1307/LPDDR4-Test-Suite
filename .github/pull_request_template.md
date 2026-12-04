## What

<!-- Which test or feature, and what changed. -->

## Why

## Tested on

- Board / revision:
- L4T:
- Power supply:
- Command: `sudo ./lpddr4-test run ...`

<details><summary>summary.md</summary>

<!-- paste results/<run>/summary.md -->

</details>

## Checklist

- [ ] `make lint` passes
- [ ] `python3 tools/import_xlsx.py` run (catalog status up to date)
- [ ] Test restores the board on exit (EMC clock unlocked, temp files removed, emctool unloaded)
- [ ] No DRAM or EMC settings are written
