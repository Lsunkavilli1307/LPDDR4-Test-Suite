#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Print a snapshot of the board state; the runner saves it as sysinfo.txt for each run.
section() { printf '\n===== %s\n' "$1"; }
run() { section "$*"; eval "$*" 2>&1 || true; }

run "date -Is"
run "tr -d '\\0' < /proc/device-tree/model"
run "cat /etc/nv_tegra_release"
run "uname -a"
run "cat /proc/cmdline"
run "free -m"
run "grep -E 'MemTotal|MemAvailable' /proc/meminfo"
run "find /proc/device-tree -name 'emc-table@*' | sort"
run "cat /sys/kernel/debug/clk/emc/clk_rate"
run "cat /sys/kernel/debug/clk/override.emc/clk_state"
run "jetson_clocks --show"
run "cat /sys/devices/virtual/thermal/thermal_zone*/type"
run "cat /sys/devices/virtual/thermal/thermal_zone*/temp"
run "cat /sys/power/state"
run "nvpmodel -q"
run "dpkg-query -W memtester mbw stress-ng"
run "lsmod"
run "dmesg | grep -iE 'emc|mc-err|tegra-mc' | tail -50"
