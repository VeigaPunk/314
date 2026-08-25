#!/bin/sh
# Drive one pi TUI /login from L1. Sequential. Never daily-browser.
# Usage: pi-login-oauth.sh <provider> [device|browser]
set -eu

WS="${PI_WS:-/home/vgpnk/Projects/prime/314}"
WIN="${PI_WIN:-0:4}"
STATE="${PI_PANE_FILE:-$WS/.xbgst/pi-pane.id}"
SEND="$WS/scripts/pi-send.sh"
SESSION="${AGENT_BROWSER_SESSION:-pi-oauth-314}"
PROVIDER="${1:-}"
METHOD="${2:-device}"
[ -n "$PROVIDER" ] || {
	echo "usage: pi-login-oauth.sh <provider> [device|browser]" >&2
	exit 2
}
case "$PROVIDER" in
cursor | cursor-agent)
	echo "pi-login-oauth: refuse $PROVIDER (E-browser parked — no /login fire; see .xbgst/r3-cursor-oauth-freeze.md)" >&2
	exit 2
	;;
github-copilot | anthropic | claude | claude-pro | claude-max)
	echo "pi-login-oauth: refuse $PROVIDER (not a freeze OAuth)" >&2
	exit 2
	;;
esac

pane="$(tr -d ' \t\n\r' <"$STATE" 2>/dev/null || true)"
[ -n "$pane" ] || {
	echo "pi-login-oauth: no pane id (run tmux-split-pi.sh)" >&2
	exit 1
}

capture() { tmux capture-pane -t "$pane" -p; }

wait_text() {
	need="$1"
	i=0
	while [ "$i" -lt 40 ]; do
		if capture | grep -F -q "$need"; then
			return 0
		fi
		i=$((i + 1))
		sleep 0.4
	done
	echo "pi-login-oauth: timeout waiting for: $need" >&2
	capture | tail -30 >&2
	return 1
}

extract_code() {
	capture | sed -n 's/.*Enter code:[[:space:]]*//p' | head -1 | tr -d '[:space:]'
}

extract_http() {
	capture | tr -d '\r' | grep -Eo 'https://[^ ]+' | head -1
}

keys() {
	tmux send-keys -t "$pane" "$@"
}

echo "pi-login-oauth: pane=$pane provider=$PROVIDER method=$METHOD" >&2
"$SEND" -t "$pane" "/login $PROVIDER"
sleep 0.8

# xai/kimi/google may show subscription vs API key — Enter keeps first (oauth).
if capture | grep -F -q "Select authentication method"; then
	keys Enter
	sleep 0.6
fi

# openai-codex: Browser (default) vs Device code — Down then Enter for device.
if capture | grep -F -q "Select OpenAI Codex login method"; then
	if [ "$METHOD" = "device" ]; then
		keys Down
		sleep 0.2
		keys Enter
	else
		keys Enter
	fi
	sleep 0.8
fi

if [ "$METHOD" = "device" ]; then
	wait_text "Enter code:" || wait_text "Waiting for authentication" || true
	code="$(extract_code)"
	uri="$(extract_http)"
	echo "pi-login-oauth: code=${code:-none} uri=${uri:-none}" >&2
	[ -n "$uri" ] || {
		echo "pi-login-oauth: no verification URI in TUI" >&2
		exit 1
	}
	agent-browser --cdp 9222 --session "$SESSION" open "$uri"
	printf '%s\n' "$code" >"$WS/.xbgst/oauth-last-code.txt"
	printf '%s\n' "$uri" >"$WS/.xbgst/oauth-last-uri.txt"
else
	wait_text "http" || true
	uri="$(extract_http)"
	echo "pi-login-oauth: browser uri=${uri:-none}" >&2
	[ -n "$uri" ] && agent-browser --cdp 9222 --session "$SESSION" open "$uri"
	printf '%s\n' "$uri" >"$WS/.xbgst/oauth-last-uri.txt"
fi
