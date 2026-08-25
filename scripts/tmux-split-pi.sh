#!/bin/sh
# Split tmux 0:4 (PI_WIN override), start interactive pi-tui.sh, print pane id.
# Reuses a live pi pane in that window. POSIX sh. Focus stays on caller (-d).
set -eu

WS="${PI_WS:-/home/vgpnk/Projects/prime/314}"
SPLIT_FLAG="${PI_SPLIT:--h}"
PERCENT="${PI_PERCENT:-40}"
STATE_FILE="${PI_PANE_FILE:-$WS/.xbgst/pi-pane.id}"
WRAP="$WS/scripts/pi-tui.sh"
WIN="${PI_WIN:-0:4}"

[ -n "${TMUX:-}" ] || { echo "tmux-split-pi: not inside tmux" >&2; exit 1; }
command -v tmux >/dev/null 2>&1 || { echo "tmux-split-pi: tmux missing" >&2; exit 1; }
[ -x "$WRAP" ] || { echo "tmux-split-pi: wrapper not executable: $WRAP" >&2; exit 1; }
if [ "$WIN" = "current" ]; then
	WIN="$(tmux display-message -p '#{session_name}:#{window_index}')"
fi
tmux list-panes -t "$WIN" >/dev/null 2>&1 || {
	echo "tmux-split-pi: no such window $WIN" >&2
	exit 1
}

is_live_in_win() {
	tmux list-panes -t "$WIN" -F '#{pane_id}' | grep -Fx "$1" >/dev/null 2>&1
}

pane_looks_like_pi() {
	cmd="$(tmux display-message -t "$1" -p '#{pane_current_command}')"
	case "$cmd" in
	prime-agent | codex | codex-titanium) return 1 ;;
	pi) return 0 ;;
	esac
	pid="$(tmux display-message -t "$1" -p '#{pane_pid}')"
	args="$(ps -eo pid=,ppid=,args= 2>/dev/null |
		awk -v p="$pid" '$1 == p || $2 == p { $1 = ""; $2 = ""; print }')"
	printf '%s\n' "$args" | grep -E -q 'prime-agent|codex-titanium' && return 1
	printf '%s\n' "$args" | grep -F -q 'pi-coding-agent'
}

reuse() {
	echo "tmux-split-pi: reusing $1" >&2
	mkdir -p "$(dirname "$STATE_FILE")"
	printf '%s\n' "$1" >"$STATE_FILE"
	printf '%s\n' "$1"
	exit 0
}

if [ -f "$STATE_FILE" ]; then
	old="$(tr -d ' \t\n\r' <"$STATE_FILE")"
	if [ -n "$old" ] && is_live_in_win "$old" && pane_looks_like_pi "$old"; then
		reuse "$old"
	fi
fi

for id in $(tmux list-panes -t "$WIN" -F '#{pane_id}'); do
	if pane_looks_like_pi "$id"; then
		reuse "$id"
	fi
done

mkdir -p "$(dirname "$STATE_FILE")"
# -d: do not switch focus; -t WIN: this window only; never create sessions/windows
pane="$(tmux split-window -d -t "$WIN" "$SPLIT_FLAG" -p "$PERCENT" -c "$WS" -P -F '#{pane_id}' \
	"exec env -u CODEX_BIN '$WRAP'")"

printf '%s\n' "$pane" >"$STATE_FILE"
echo "tmux-split-pi: $WIN pane=$pane cwd=$WS cmd='pi-tui.sh'" >&2
printf '%s\n' "$pane"
