# SPDX-License-Identifier: GPL-2.0-only
# shellcheck shell=bash
# Common helpers sourced by every test script and by the runner.
#
# A test script calls:
#   test_begin ID "name"
#   ...checks, using check_eq / record / log_* ...
#   test_end            # derives PASS or FAIL from the checks, or
#   test_end "$BLOCKED" # explicit result
#
# Exit codes form the contract with the runner (see docs/writing-a-test.md).

# shellcheck disable=SC2034  # constants are used by the scripts that source this file
PASS=0
FAIL=1
BLOCKED=2
SKIPPED=3
NOT_IMPLEMENTED=4

LPDDR4_ROOT="${LPDDR4_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
export LPDDR4_ROOT

# Board configuration, with optional local overrides (config/local.conf is git-ignored).
# shellcheck source=config/board.conf
source "$LPDDR4_ROOT/config/board.conf"
if [[ -f "$LPDDR4_ROOT/config/local.conf" ]]; then
    # shellcheck disable=SC1091
    source "$LPDDR4_ROOT/config/local.conf"
fi

# Where this test writes extra artifacts. The runner sets it; standalone runs use a temp dir.
TEST_ARTIFACTS="${TEST_ARTIFACTS:-$(mktemp -d /tmp/lpddr4-test.XXXXXX)}"
mkdir -p "$TEST_ARTIFACTS"

_TEST_ID=""
_CHECKS_FAILED=0
_CHECKS_TOTAL=0
_CLEANUP_HOOKS=()

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    _C_RED=$'\e[31m'; _C_GRN=$'\e[32m'; _C_YEL=$'\e[33m'; _C_BLU=$'\e[34m'; _C_OFF=$'\e[0m'
else
    _C_RED=""; _C_GRN=""; _C_YEL=""; _C_BLU=""; _C_OFF=""
fi

_ts() { date '+%Y-%m-%dT%H:%M:%S'; }
log_info()  { echo "$(_ts) ${_C_BLU}INFO${_C_OFF}  $*"; }
log_warn()  { echo "$(_ts) ${_C_YEL}WARN${_C_OFF}  $*"; }
log_error() { echo "$(_ts) ${_C_RED}ERROR${_C_OFF} $*"; }
log_step()  { echo "$(_ts) ----  $*"; }

# record KEY VALUE: a measured value, collected into the test's measurements file.
record() {
    local key="$1"; shift
    echo "$(_ts) DATA  $key = $*"
    printf '%s\t%s\n' "$key" "$*" >> "$TEST_ARTIFACTS/measurements.tsv"
}

# check_eq DESCRIPTION EXPECTED ACTUAL
check_eq() {
    local what="$1" exp="$2" act="$3"
    _CHECKS_TOTAL=$((_CHECKS_TOTAL + 1))
    if [[ "$exp" == "$act" ]]; then
        echo "$(_ts) ${_C_GRN}OK${_C_OFF}    $what (= $act)"
    else
        echo "$(_ts) ${_C_RED}NOK${_C_OFF}   $what: expected '$exp', got '$act'"
        _CHECKS_FAILED=$((_CHECKS_FAILED + 1))
    fi
}

# check_true DESCRIPTION COMMAND...: passes when the command succeeds.
check_true() {
    local what="$1"; shift
    _CHECKS_TOTAL=$((_CHECKS_TOTAL + 1))
    if "$@"; then
        echo "$(_ts) ${_C_GRN}OK${_C_OFF}    $what"
    else
        echo "$(_ts) ${_C_RED}NOK${_C_OFF}   $what"
        _CHECKS_FAILED=$((_CHECKS_FAILED + 1))
    fi
}

# on_exit COMMAND: run COMMAND when the test ends, even on Ctrl+C (last registered runs first).
on_exit() { _CLEANUP_HOOKS=("$*" "${_CLEANUP_HOOKS[@]}"); }

_run_cleanup() {
    local h
    for h in "${_CLEANUP_HOOKS[@]}"; do
        eval "$h" || log_warn "cleanup failed: $h"
    done
    _CLEANUP_HOOKS=()
}
trap '_run_cleanup' EXIT
trap 'log_error "interrupted"; exit 130' INT TERM

test_begin() {
    _TEST_ID="$1"
    log_info "=== $1: $2"
    log_info "artifacts: $TEST_ARTIFACTS"
}

# test_end [CODE]: finish the test. Without CODE, PASS if every check passed.
test_end() {
    local code="${1:-}"
    if [[ -z "$code" ]]; then
        if (( _CHECKS_TOTAL == 0 )); then
            log_error "no checks were made"; code=$FAIL
        elif (( _CHECKS_FAILED > 0 )); then
            code=$FAIL
        else
            code=$PASS
        fi
    fi
    log_info "=== $_TEST_ID: $(result_name "$code") ($((_CHECKS_TOTAL - _CHECKS_FAILED))/$_CHECKS_TOTAL checks passed)"
    exit "$code"
}

# blocked REASON: the test cannot run on this setup (missing tool, path, module...).
blocked() { log_error "BLOCKED: $*"; test_end "$BLOCKED"; }

result_name() {
    case "$1" in
        0) echo PASS ;; 1) echo FAIL ;; 2) echo BLOCKED ;; 3) echo SKIPPED ;;
        4) echo NOT_IMPLEMENTED ;; 130) echo ABORTED ;; *) echo ERROR ;;
    esac
}

require_root() { [[ $EUID -eq 0 ]] || blocked "must run as root (use sudo)"; }

# require_cmd CMD...: block the test if a command is missing.
require_cmd() {
    local c
    for c in "$@"; do
        command -v "$c" >/dev/null 2>&1 || blocked "'$c' not installed (run scripts/setup_board.sh)"
    done
}

# dmesg_errors: memory-controller related kernel messages, as in the spec procedures.
dmesg_errors() { dmesg | grep -iE 'emc|mc-err|tegra-mc|error' || true; }
