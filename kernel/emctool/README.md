# emctool

A small, read-only Linux kernel module used by the 14 kernel-space tests. User space cannot
read the Tegra210 memory-controller (EMC) registers or the DRAM mode registers, so the
module does it at load time, prints the result to the kernel log, and is unloaded again.

## Build

On the Jetson Nano (native build, needs `nvidia-l4t-kernel-headers`):

```sh
scripts/build_emctool.sh      # or: make -C kernel/emctool
```

If the build fails, every test tagged `emctool` reports **BLOCKED**, not FAIL.

## Modes

| Mode | Command | Output in `dmesg` |
|---|---|---|
| Read registers | `insmod emctool.ko addr=0x7001B070,0x7001B00C` | `emctool 0x7001b070 = 0x........` |
| Sample a register | `insmod emctool.ko addr=0x7001E2B4 count=10000 delay_us=100 mask=0x30` | `... mask 0x30 set in N of 10000 reads` |
| Read a DRAM mode register | `insmod emctool.ko mr=8 count=5` | `emctool MR8 read0 ch0 = 0x....` per channel |

Unload with `rmmod emctool` after each use. Tests use the wrappers in
[`lib/emctool.sh`](../../lib/emctool.sh) (`emctool_read`, `emctool_sample`, `emctool_mrr`),
which load, parse and unload for you.

## How the mode-register read works

Exactly as the Linux driver (`tegra210_emc_mrr_read`): write the register number into
`EMC_MRR` (0x7001B0EC) bits 23:16 with device 0, wait up to 1 ms for `MRR_DIVLD` (bit 20 of
`EMC_EMC_STATUS`, offset 0x2B4) on each channel block (0x7001E000, 0x7001F000), then read
`EMC_MRR` bits 15:0 from each channel block. The mode register value is in bits 7:0.

## Safety

* The module never writes a setting. Its only write is the MRR request in mode 2.
* **Known race:** the EMC driver polls MR4 (temperature) on its own. If it does so at the same
  moment, one read can be disturbed. That is why tests read each register several times
  (`count=5`) and require all reads to agree.
* Reading a wrong physical address can hang the board. Use only the addresses in
  `config/board.conf` and the test procedures.
* Do not leave the module loaded; it holds no state and is meant to be loaded per read.

License: GPL-2.0-only (required for a kernel module).
