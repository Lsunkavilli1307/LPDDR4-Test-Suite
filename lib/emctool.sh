# SPDX-License-Identifier: GPL-2.0-only
# shellcheck shell=bash
# Wrappers around the emctool kernel module (kernel/emctool). Source after lib/common.sh.
#
#   require_emctool                  block the test if emctool.ko is not built
#   emctool_read ADDR[,ADDR] [ARGS]  read registers, prints "ADDR VALUE" lines
#   emctool_mrr MR [COUNT]           read a DRAM mode register,
#                                    prints "READ CHANNEL VALUE" lines (16-bit) or "READ CHANNEL TIMEOUT"
#
# emctool prints into the kernel log. Each call writes a unique marker into /dev/kmsg first,
# so only the lines of this call are parsed.

require_emctool() {
    require_root
    [[ -f "$EMCTOOL_KO" ]] || blocked "emctool not built: run scripts/build_emctool.sh"
    if lsmod | grep -q '^emctool '; then
        rmmod emctool || blocked "emctool is loaded and cannot be removed"
    fi
}

# _emctool_run ARGS...: load emctool with ARGS, print its log lines, unload it.
_emctool_run() {
    local marker="lpddr4-suite-$$-$RANDOM"
    echo "$marker" > /dev/kmsg
    if ! insmod "$EMCTOOL_KO" "$@"; then
        log_error "insmod emctool $* failed"
        return 1
    fi
    rmmod emctool
    dmesg | sed -n "/$marker/,\$p" | grep -o 'emctool .*'
}

emctool_read() {
    _emctool_run "addr=$1" "${@:2}" | awk '/= 0x/ {print $2, $4}'
}

emctool_mrr() {
    local mr="$1" count="${2:-5}"
    _emctool_run "mr=$mr" "count=$count" | awk '
        /TIMEOUT/ {sub("read","",$3); sub("ch","",$4); print $3, $4, "TIMEOUT"; next}
        /= 0x/    {sub("read","",$3); sub("ch","",$4); print $3, $4, $6}'
}

# emctool_sample ADDR MASK COUNT DELAY_US: prints "HITS COUNT", how many reads had any MASK bit set.
emctool_sample() {
    _emctool_run "addr=$1" "mask=$2" "count=$3" "delay_us=$4" |
        awk '/set in/ {print $(NF-3), $(NF-1)}'
}
