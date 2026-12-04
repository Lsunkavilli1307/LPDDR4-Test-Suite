#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# TMP-02: Refresh follows MR4 as the board heats up
# Environment: Kernel space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "TMP-02" "Refresh follows MR4 as the board heats up"
log_warn "TMP-02 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
