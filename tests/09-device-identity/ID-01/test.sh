#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# ID-01: Manufacturer and revision
# Environment: Kernel space (needs emctool)
# Reads MR5 (manufacturer), MR6 and MR7 (revision) on both EMC channels at both speeds.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"
source "$LPDDR4_ROOT/lib/emc.sh"
source "$LPDDR4_ROOT/lib/emctool.sh"

test_begin "ID-01" "Manufacturer and revision"

require_emc_debugfs
require_emctool

READS=5
EXPECTED_MR5=0xff   # Micron
EXPECTED_MR6=0x00

# check_mr MR EXPECTED RATE: read MR READS times; all reads must agree, no timeouts.
check_mr() {
    local mr="$1" expected="$2" rate="$3" ch values
    local out; out="$(emctool_mrr "$mr" "$READS")"
    echo "$out" > "$TEST_ARTIFACTS/MR${mr}_${rate}.txt"
    check_eq "MR$mr @ $rate: TIMEOUT lines" 0 "$(grep -c TIMEOUT <<< "$out")"
    for ch in 0 1; do
        # low byte of each read on this channel, as 0xNN, de-duplicated
        values="$(awk -v c="$ch" '$2 == c && $3 != "TIMEOUT" {print $3}' <<< "$out" |
            while read -r v; do printf '0x%02x\n' $(( v & 0xff )); done | sort -u)"
        check_eq "MR$mr @ $rate ch$ch: $READS identical reads" 1 "$(grep -c . <<< "$values")"
        record "MR${mr}_${rate}_ch${ch}" "$values"
        if [[ -n "$expected" ]]; then
            check_eq "MR$mr @ $rate ch$ch value" "$expected" "$values"
        fi
    done
}

for rate in $EMC_RATES; do
    log_step "EMC at $rate Hz"
    emc_lock "$rate" || blocked "could not lock EMC at $rate"
    check_mr 5 "$EXPECTED_MR5" "$rate"
    check_mr 6 "$EXPECTED_MR6" "$rate"
    check_mr 7 "" "$rate"          # revision 2: recorded only
done

emc_unlock
test_end
