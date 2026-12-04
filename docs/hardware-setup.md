# Hardware and software setup

## Device under test

| Item | Value |
|---|---|
| Board | NVIDIA Jetson Nano Developer Kit, P3450 (P3448 module on P3449 carrier) |
| SoC | Tegra210 (Tegra X1) |
| Memory | 4 GB LPDDR4, 64-bit, two EMC channels, four DRAM dies (Micron MT53D512M32D2 class) |
| Trained EMC rates | 204 MHz and 1600 MHz (`emc-table@204000`, `emc-table@1600000`) |
| Peak bandwidth | about 25.6 GB/s at 1600 MHz |
| Software | JetPack 4.6.1, L4T R32.7.1, Linux 4.9, Ubuntu 18.04 |

Other L4T releases may work, but debugfs paths and register addresses are only validated on
R32.7.1. Run `./lpddr4-test check` to see what your image provides.

## Bench

| Needed for | Item |
|---|---|
| All tests | 5 V / 4 A barrel-jack supply with jumper J48 fitted; fan on the heatsink |
| All tests | microSD card (32 GB or more) flashed with JetPack 4.6.1, plus a backup image |
| All tests | network or keyboard/monitor for a shell; SSH is easiest |
| Boot (BT) and sleep (SR) tests | USB-to-serial 3.3 V adapter on the carrier board's debug UART, to watch boot and resume |
| Boot (BT) tests | a way to cut power: pull the barrel jack, or a switched supply / smart plug |
| Thermal tests | ability to stop the fan, and a thermometer or the board's thermal zones |

## Software setup on the board

```sh
git clone <repository-url> lpddr4-validation-suite
cd lpddr4-validation-suite
sudo scripts/setup_board.sh      # packages, kernel headers, debugfs, emctool build
sudo ./lpddr4-test check         # readiness report
```

`setup_board.sh` installs `memtester`, `mbw`, `stress-ng`, `python3`, `build-essential` and
`nvidia-l4t-kernel-headers`, mounts debugfs, builds `kernel/emctool/emctool.ko` and runs
`check_env.sh`. `tegrastats`, `jetson_clocks` and `rtcwake` come with L4T.

### Recommended board state before a run

```sh
sudo nvpmodel -m 0              # 10 W mode, all CPU cores online
sudo systemctl isolate multi-user.target   # optional: no desktop, frees ~400 MB and reduces noise
```

Do not run `jetson_clocks` (without `--show`) before a run: it pins clocks and hides the DVFS
behaviour that the FSP tests check.
