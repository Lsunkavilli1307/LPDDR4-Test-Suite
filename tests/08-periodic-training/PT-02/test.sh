#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# PT-02: Same heat-up and cool-down at 204 MHz (comparison)
# Environment: Kernel space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "PT-02" "Same heat-up and cool-down at 204 MHz (comparison)"
log_warn "PT-02 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
