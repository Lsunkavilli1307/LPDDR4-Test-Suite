#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Report whether this board is ready to run the suite. Exit 0 when everything is ready.
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export LPDDR4_ROOT="$ROOT"
# shellcheck source=config/board.conf
source "$ROOT/config/board.conf"
# shellcheck disable=SC1091
[[ -f "$ROOT/config/local.conf" ]] && source "$ROOT/config/local.conf"

missing=0
ok()   { printf '  [ OK ] %s\n' "$*"; }
bad()  { printf '  [MISS] %s\n' "$*"; missing=$((missing + 1)); }
item() { if eval "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1${3:+ -> $3}"; fi; }

echo "Board and OS"
item "Jetson Nano device tree"   "grep -q 'Jetson Nano' /proc/device-tree/model"
item "L4T R32.7.1"               "grep -q 'R32 (release), REVISION: 7.1' /etc/nv_tegra_release" "other L4T versions are untested"
item "running as root"           "[[ \$EUID -eq 0 ]]" "use sudo"
echo "User-space tools"
for c in memtester mbw stress-ng tegrastats jetson_clocks rtcwake md5sum python3; do
    item "$c" "command -v $c" "sudo scripts/setup_board.sh"
done
echo "EMC clock control (debugfs, needs root)"
item "$EMC_OVERRIDE_DIR/clk_update_rate" "[[ -e $EMC_OVERRIDE_DIR/clk_update_rate ]]"
item "$EMC_OVERRIDE_DIR/clk_state"       "[[ -e $EMC_OVERRIDE_DIR/clk_state ]]"
item "$EMC_RATE_FILE"                     "[[ -e $EMC_RATE_FILE ]]"
echo "Sleep"
item "suspend to RAM (mem in /sys/power/state)" "grep -qw mem /sys/power/state" "SR tests will be BLOCKED"
echo "Kernel space (emctool)"
item "kernel headers" "[[ -d /lib/modules/\$(uname -r)/build ]]" "sudo apt install nvidia-l4t-kernel-headers"
item "emctool.ko built" "[[ -f $EMCTOOL_KO ]]" "scripts/build_emctool.sh"

echo
if (( missing )); then
    echo "$missing item(s) missing. Tests that need them will report BLOCKED."
    exit 1
fi
echo "Ready."
