#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# BT-03: Boot right after the board has been hot
# Environment: User space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "BT-03" "Boot right after the board has been hot"
log_warn "BT-03 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
