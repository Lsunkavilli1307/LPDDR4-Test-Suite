#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# FSP-05: Requests for speeds the board does not support
# Environment: User space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "FSP-05" "Requests for speeds the board does not support"
log_warn "FSP-05 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
