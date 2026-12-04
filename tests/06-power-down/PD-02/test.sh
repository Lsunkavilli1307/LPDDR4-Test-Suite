#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# PD-02: The DRAM really enters power-down and self-refresh when idle
# Environment: Kernel space
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${LPDDR4_ROOT:?run this test through ./lpddr4-test}/lib/common.sh"

test_begin "PD-02" "The DRAM really enters power-down and self-refresh when idle"
log_warn "PD-02 is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
