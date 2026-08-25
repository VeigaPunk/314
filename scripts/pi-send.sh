#!/bin/sh
# Send one literal prompt + Enter to the interactive pi pane.
# Usage: pi-send.sh [-t %N] <prompt...>
set -eu

WS="${PI_WS:-/home/vgpnk/Projects/prime/314}"
STATE_FILE="${PI_PANE_FILE:-$WS/.xbgst/pi-pane.id}"
WIN="${PI_WIN:-0:4}"

pane=""
if [ "${1:-}" = "-t" ]; then
	[ $# -ge 3 ] || {
		echo "usage: pi-send.sh [-t %N] <prompt...>" >&2
		exit 2
	}
	pane="$2"
	shift 2
fi
[ $# -ge 1 ] || {
	echo "usage: pi-send.sh [-t %N] <prompt...>" >&2
	exit 2
}

command -v tmux >/dev/null 2>&1 || { echo "pi-send: tmux missing" >&2; exit 1; }
[ -n "${TMUX:-}" ] || { echo "pi-send: not inside tmux" >&2; exit 1; }

if [ "$WIN" = "current" ]; then
	WIN="$(tmux display-message -p '#{session_name}:#{window_index}')"
fi

pane_in_win() {
	tmux list-panes -t "$WIN" -F '#{pane_id}' | grep -Fx "$1" >/dev/null 2>&1
}

# identity: pi-coding-agent (or argv0 pi), never prime-agent; bare node/npx never qualifies
pane_looks_like_pi() {
	cmd="$(tmux display-message -t "$1" -p '#{pane_current_command}')"
	case "$cmd" in
	prime-agent) return 1 ;;
	esac
	pid="$(tmux display-message -t "$1" -p '#{pane_pid}')"
	tree="$(ps -eo pid=,ppid=,args= 2>/dev/null |
		awk -v p="$pid" '$1 == p || $2 == p { $1 = ""; $2 = ""; print }')"
	if printf '%s\n' "$tree" | grep -q 'prime-agent'; then
		return 1
	fi
	if printf '%s\n' "$tree" | grep -q 'pi-coding-agent'; then
		return 0
	fi
	[ "$cmd" = "pi" ]
}

if [ -n "$pane" ]; then
	pane_in_win "$pane" || {
		echo "pi-send: pane $pane is not in $WIN" >&2
		exit 1
	}
	pane_looks_like_pi "$pane" || {
		echo "pi-send: pane $pane is not pi-coding-agent" >&2
		exit 1
	}
fi

if [ -z "$pane" ] && [ -f "$STATE_FILE" ]; then
	cand="$(tr -d ' \t\n\r' <"$STATE_FILE")"
	if [ -n "$cand" ] && pane_in_win "$cand" && pane_looks_like_pi "$cand"; then
		pane="$cand"
	fi
fi

if [ -z "$pane" ]; then
	for id in $(tmux list-panes -t "$WIN" -F '#{pane_id}'); do
		if pane_looks_like_pi "$id"; then
			pane="$id"
			break
		fi
	done
fi

[ -n "$pane" ] || { echo "pi-send: no pi pane (run tmux-split-pi.sh first)" >&2; exit 1; }

text="$*"
# literal text then a real Enter (avoids key-name misfires in the prompt)
tmux send-keys -t "$pane" -l -- "$text"
tmux send-keys -t "$pane" Enter
echo "pi-send: delivered to $pane" >&2
