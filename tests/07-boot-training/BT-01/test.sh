#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# BT-01: Repeated cold power cycles
# Environment: User space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "BT-01" "Repeated cold power cycles"
log_warn "BT-01 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
