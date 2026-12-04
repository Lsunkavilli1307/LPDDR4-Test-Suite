#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# FSP-02: Switch up: 204 → 1600 MHz with data, memory test and bandwidth
# Environment: User space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "FSP-02" "Switch up: 204 → 1600 MHz with data, memory test and bandwidth"
log_warn "FSP-02 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
