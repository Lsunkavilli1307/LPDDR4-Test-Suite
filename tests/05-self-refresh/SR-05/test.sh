#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# SR-05: Speed changes requested while the system goes to sleep
# Environment: User space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "SR-05" "Speed changes requested while the system goes to sleep"
log_warn "SR-05 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
