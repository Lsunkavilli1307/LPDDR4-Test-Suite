#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# One-time setup of a Jetson Nano for the LPDDR4 suite: packages, kernel headers, emctool.
# Usage: sudo scripts/setup_board.sh [--no-emctool]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

[[ $EUID -eq 0 ]] || { echo "run as root: sudo $0"; exit 1; }

echo "== Board"
model="$(tr -d '\0' < /proc/device-tree/model 2>/dev/null || echo unknown)"
echo "model: $model"
[[ "$model" == *"Jetson Nano"* ]] || echo "WARNING: this suite targets the Jetson Nano P3450; continuing anyway"
if [[ -f /etc/nv_tegra_release ]]; then
    head -1 /etc/nv_tegra_release
    grep -q 'R32 (release), REVISION: 7.1' /etc/nv_tegra_release ||
        echo "WARNING: suite is validated on L4T R32.7.1; register addresses and debugfs paths may differ"
else
    echo "WARNING: /etc/nv_tegra_release not found (not an L4T image?)"
fi

echo "== Packages"
apt-get update
apt-get install -y memtester mbw stress-ng python3 build-essential util-linux
if [[ ! -d "/lib/modules/$(uname -r)/build" ]]; then
    echo "kernel headers missing, installing nvidia-l4t-kernel-headers"
    apt-get install -y nvidia-l4t-kernel-headers || echo "WARNING: could not install kernel headers; emctool tests will be BLOCKED"
fi

echo "== debugfs"
mountpoint -q /sys/kernel/debug || mount -t debugfs none /sys/kernel/debug

if [[ "${1:-}" != "--no-emctool" ]]; then
    echo "== emctool"
    "$ROOT/scripts/build_emctool.sh" || echo "WARNING: emctool build failed; kernel-space tests will be BLOCKED"
fi

echo
"$ROOT/scripts/check_env.sh"
