#!/usr/bin/env bash
# run by rc.lua on every (re)start; run() skips what is already running

CFG="${XDG_CONFIG_HOME:-$HOME/.config}/awesome"
LOG="${XDG_CACHE_HOME:-$HOME/.cache}/awesome/autorun.log"

mkdir -p "${LOG%/*}"
exec >>"$LOG" 2>&1
echo "── autorun $(date '+%F %T') ──"

run() {
    local name="${1##*/}"
    # pgrep -x membandingkan nama proses (dipotong kernel jadi 15 karakter)
    if pgrep -x "${name:0:15}" >/dev/null 2>&1; then
        return
    fi
    if ! command -v "$1" >/dev/null 2>&1; then
        printf 'autorun: %s not found\n' "$1" >&2
        return
    fi
    "$@" >/dev/null 2>&1 &
}

# Desktop Environment Services
run /usr/lib/mate-polkit/polkit-mate-authentication-agent-1
run xsettingsd

# User Services
run dex -a -s
run dunst -config "$CFG/dunst/dunstrc"
run picom --config "$CFG/picom/picom.conf"
run xsetroot -cursor_name left_ptr