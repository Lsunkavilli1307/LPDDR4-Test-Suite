#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# ID-03: ZQ calibration resistor is connected
# Environment: Kernel space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "ID-03" "ZQ calibration resistor is connected"
log_warn "ID-03 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
