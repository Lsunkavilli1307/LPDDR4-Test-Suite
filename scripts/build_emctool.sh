#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Build kernel/emctool/emctool.ko against the running kernel and do a safe test load.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
KDIR="${KDIR:-/lib/modules/$(uname -r)/build}"

[[ -d "$KDIR" ]] || { echo "kernel headers not found at $KDIR (sudo apt install nvidia-l4t-kernel-headers)"; exit 1; }
make -C "$ROOT/kernel/emctool" KDIR="$KDIR"
echo "built: $ROOT/kernel/emctool/emctool.ko"

if [[ $EUID -eq 0 ]]; then
    # Smoke test: one plain register read (no MRR), the same register the spec Tools tab uses.
    lsmod | grep -q '^emctool ' && rmmod emctool
    insmod "$ROOT/kernel/emctool/emctool.ko" addr=0x7001B00C
    rmmod emctool
    dmesg | grep emctool | tail -1
fi
