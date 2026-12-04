#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# SR-02: Data retention for different sleep durations
# Environment: User space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "SR-02" "Data retention for different sleep durations"
log_warn "SR-02 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
