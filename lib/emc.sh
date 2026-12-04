# SPDX-License-Identifier: GPL-2.0-only
# shellcheck shell=bash
# EMC clock helpers. Source after lib/common.sh.
#
#   require_emc_debugfs        block the test if the debugfs controls are missing
#   emc_rate                   print the current EMC rate in Hz
#   emc_lock RATE              lock the EMC clock at RATE (Hz) and verify it
#   emc_unlock                 hand the EMC clock back to the governor
#   emc_dt_rates               print the trained rates (kHz) from the device tree

require_emc_debugfs() {
    require_root
    mountpoint -q /sys/kernel/debug || mount -t debugfs none /sys/kernel/debug 2>/dev/null
    local f
    for f in "$EMC_OVERRIDE_DIR/clk_update_rate" "$EMC_OVERRIDE_DIR/clk_state" "$EMC_RATE_FILE"; do
        [[ -e "$f" ]] || blocked "missing $f"
    done
}

emc_rate() { cat "$EMC_RATE_FILE"; }

emc_lock() {
    local rate="$1"
    echo "$rate" > "$EMC_OVERRIDE_DIR/clk_update_rate"
    echo 1 > "$EMC_OVERRIDE_DIR/clk_state"
    on_exit emc_unlock
    local now; now="$(emc_rate)"
    log_info "EMC locked: requested $rate Hz, clk_rate $now Hz"
    [[ "$now" == "$rate" ]]
}

emc_unlock() {
    [[ -e "$EMC_OVERRIDE_DIR/clk_state" ]] || return 0
    echo 0 > "$EMC_OVERRIDE_DIR/clk_state"
}

emc_dt_rates() {
    find /proc/device-tree -name 'emc-table@*' 2>/dev/null | sed 's/.*@//' | sort -un
}
