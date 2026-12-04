#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# RF-01: Refresh interval meets the limit at 204 MHz
# Environment: Kernel space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "RF-01" "Refresh interval meets the limit at 204 MHz"
log_warn "RF-01 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
