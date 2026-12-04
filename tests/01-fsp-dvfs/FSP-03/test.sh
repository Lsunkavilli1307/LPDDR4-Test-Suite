#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# FSP-03: Switch down: 1600 → 204 MHz with data, memory test and bandwidth
# Environment: User space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "FSP-03" "Switch down: 1600 → 204 MHz with data, memory test and bandwidth"
log_warn "FSP-03 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
