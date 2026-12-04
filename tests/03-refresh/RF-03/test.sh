#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# RF-03: Refresh keeps up under heavy traffic
# Environment: User space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "RF-03" "Refresh keeps up under heavy traffic"
log_warn "RF-03 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
