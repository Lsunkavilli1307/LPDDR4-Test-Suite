#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# DI-04: Maximum memory traffic at the high speed
# Environment: User space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "DI-04" "Maximum memory traffic at the high speed"
log_warn "DI-04 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
