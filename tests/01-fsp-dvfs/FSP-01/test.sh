#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# FSP-01: Test setup: supported speeds and speed readout
# Environment: User space
# Gate for every later FSP test: if this does not pass, the speed tests are Blocked.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"
source "$LPDDR4_ROOT/lib/emc.sh"

test_begin "FSP-01" "Test setup: supported speeds and speed readout"

require_emc_debugfs
require_cmd jetson_clocks tegrastats

# --- Trained rates from the device tree (kHz) ---
log_step "Trained EMC tables in the device tree"
dt_rates="$(emc_dt_rates | tr '\n' ' ')"
record dt_emc_tables_khz "$dt_rates"
check_true "device tree has emc-table@$((EMC_RATE_LOW / 1000))" \
    grep -qw "$((EMC_RATE_LOW / 1000))" <<< "$dt_rates"
check_true "device tree has emc-table@$((EMC_RATE_HIGH / 1000))" \
    grep -qw "$((EMC_RATE_HIGH / 1000))" <<< "$dt_rates"

# --- Limits reported by jetson_clocks ---
jc_field() { jetson_clocks --show | grep -i '^EMC' | grep -o "$1=[0-9]*" | cut -d= -f2; }
log_step "jetson_clocks EMC limits"
jetson_clocks --show | grep -i emc | tee "$TEST_ARTIFACTS/jetson_clocks_emc.txt"
check_eq "jetson_clocks MinFreq" "$EMC_RATE_LOW" "$(jc_field MinFreq)"
check_eq "jetson_clocks MaxFreq" "$EMC_RATE_HIGH" "$(jc_field MaxFreq)"

# --- The three readouts agree at each locked rate ---
tegrastats_emc_mhz() {
    # three samples one second apart; EMC_FREQ looks like "EMC_FREQ 3%@1600"
    timeout 4 tegrastats --interval 1000 2>/dev/null | tail -1 |
        grep -o 'EMC_FREQ [^ ]*' | grep -o '@[0-9]*' | tr -d '@'
}

for rate in $EMC_RATES; do
    log_step "Lock EMC at $rate Hz"
    emc_lock "$rate" || true
    check_eq "clk_rate at $rate" "$rate" "$(emc_rate)"
    check_eq "tegrastats EMC_FREQ at $rate (MHz)" "$((rate / 1000000))" "$(tegrastats_emc_mhz)"
    check_eq "jetson_clocks CurrentFreq at $rate" "$rate" "$(jc_field CurrentFreq)"
done

emc_unlock
test_end
