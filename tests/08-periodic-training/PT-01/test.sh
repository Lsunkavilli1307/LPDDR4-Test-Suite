#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# PT-01: Memory stays correct through a heat-up and cool-down at 1600 MHz
# Environment: Kernel space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "PT-01" "Memory stays correct through a heat-up and cool-down at 1600 MHz"
log_warn "PT-01 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
