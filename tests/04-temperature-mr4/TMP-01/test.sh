#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# TMP-01: MR4 reports a normal temperature at room temperature
# Environment: Kernel space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "TMP-01" "MR4 reports a normal temperature at room temperature"
log_warn "TMP-01 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
