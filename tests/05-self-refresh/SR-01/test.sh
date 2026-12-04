#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# SR-01: Sleep and wake at each speed
# Environment: User space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "SR-01" "Sleep and wake at each speed"
log_warn "SR-01 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
