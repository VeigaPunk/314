#!/bin/sh
# start-musketeer-chrome.sh — POSIX launcher for musketeer-chrome.
# Isolated profile (~/.local/share/the-musketeer/chrome-profile), CDP on
# 127.0.0.1:9222 only. Idempotent: if CDP already answers, exits 0 without
# firing a second instance (sequential-fire policy). Never daily-browser.
# Env passthrough honored by the wrapper: MUSKETEER_CHROME_BIN,
# MUSKETEER_CHROME_ROOT, MUSKETEER_CHROME_PROFILE, MUSKETEER_CDP_PORT.
# Usage: start-musketeer-chrome.sh [url ...]   # no urls => family defaults
set -eu

CDP_HOST=127.0.0.1
CDP_PORT=${MUSKETEER_CDP_PORT:-9222}
CDP_URL="http://$CDP_HOST:$CDP_PORT"
STATE_DIR=${XDG_STATE_HOME:-"$HOME/.local/state"}/the-musketeer
LOG="$STATE_DIR/chrome.log"
TRIES=75          # 75 x 0.2s = 15s readiness budget
SLEEP=0.2

die() { printf '%s: %s\n' "${0##*/}" "$1" >&2; exit "${2:-1}"; }

command -v musketeer-chrome >/dev/null 2>&1 || die "musketeer-chrome not on PATH" 2
command -v curl >/dev/null 2>&1 || die "curl not on PATH" 2

cdp_ready() { curl -fsS --max-time 2 "$CDP_URL/json/version" >/dev/null 2>&1; }

port_listen() {
    ss -ltn 2>/dev/null | grep -E "127\\.0\\.0\\.1:${CDP_PORT}[[:space:]]" >/dev/null 2>&1
}

print_ws_url() {
    curl -fsS --max-time 2 "$CDP_URL/json/version" 2>/dev/null \
        | sed -n 's/.*"webSocketDebuggerUrl":[[:space:]]*"\([^"]*\)".*/\1/p' \
        | head -n 1
}

if cdp_ready; then
    printf 'cdp already listening on %s (sequential-fire: no second launch)\n' "$CDP_URL"
    print_ws_url
    exit 0
fi

if port_listen; then
    die "port $CDP_HOST:$CDP_PORT is in use but CDP /json/version did not answer (sequential-fire: refusing second launch)" 3
fi

mkdir -p "$STATE_DIR" || die "cannot create $STATE_DIR"

# Detach from the calling pane/job-control so the browser outlives the launcher.
( setsid musketeer-chrome "$@" </dev/null >>"$LOG" 2>&1 & )

i=0
while [ "$i" -lt "$TRIES" ]; do
    if cdp_ready; then
        printf 'cdp ready on %s\n' "$CDP_URL"
        print_ws_url
        exit 0
    fi
    i=$((i + 1))
    sleep "$SLEEP"
done

die "cdp not ready after $((TRIES * 2 / 10))s; inspect $LOG (stale Singleton lock or Wayland failure are the usual causes)"
