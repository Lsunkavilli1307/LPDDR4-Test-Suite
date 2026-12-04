#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# FSP-08: 24-hour soak with automatic scaling
# Environment: User space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "FSP-08" "24-hour soak with automatic scaling"
log_warn "FSP-08 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
