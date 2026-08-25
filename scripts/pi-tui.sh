#!/bin/sh
# Interactive host-pi TUI with titanium always-on flags. POSIX sh.
# Fail-closed: realpath $HOME/.local/bin/pi only; never prime-agent/codex.
# Usage: pi-tui.sh [extra pi flags] [--] [messages...]
set -eu

WS="${PI_WS:-/home/vgpnk/Projects/prime/314}"
HOST_SRC="$HOME/.local/bin/pi"
SKILL_DIR="$WS/.pi/skills/titanium-ban"
EXT="$WS/.pi/extensions/gx-teams-mailbox.ts"
# E4/E6 Ctrl+P cycle: explicit ids, no globs, no L3 catalog[0].
MODELS="qwen-token-plan/qwen3.8-max,qwen-token-plan/deepseek-v4-flash-0731,qwen-token-plan/deepseek-v4-pro-0813,xai/grok-4.6,openai-codex/gpt-5.6-sol,openai-codex/gpt-5.6-luna,kimi-coding/k3,cursor/kimi-k3-max"

die() { echo "pi-tui: $*" >&2; exit 1; }

same_path() {
	[ "$(readlink -f "$1")" = "$(readlink -f "$2")" ]
}

deny_same() {
	other="$(command -v "$1" 2>/dev/null || true)"
	[ -n "$other" ] || return 0
	same_path "$PI_BIN" "$other" && die "identity guard: pi resolves to $1"
	return 0
}

[ -x "$HOST_SRC" ] || die "host pi not executable: $HOST_SRC"
HOST_PI="$(readlink -f "$HOST_SRC")"
[ -n "$HOST_PI" ] && [ -x "$HOST_PI" ] || die "host pi realpath failed: $HOST_SRC"

if [ -n "${PI_BIN:-}" ]; then
	PI_BIN="$(readlink -f "$PI_BIN")"
else
	PI_BIN="$HOST_PI"
fi
[ -n "$PI_BIN" ] && [ -x "$PI_BIN" ] || die "pi not executable: ${PI_BIN:-unset}"
[ "$PI_BIN" = "$HOST_PI" ] || die "identity guard: $PI_BIN is not $HOST_PI"
[ "$(basename "$PI_BIN")" = "pi" ] || die "identity guard: basename $(basename "$PI_BIN")"

# deny ELF (codex-titanium renamed to pi)
magic="$(od -An -tx1 -N4 "$PI_BIN" 2>/dev/null | tr -d ' \n')"
[ "$magic" != "7f454c46" ] || die "identity guard: ELF"

# deny node cli.js (prime-agent body)
shebang=""
IFS= read -r shebang <"$PI_BIN" || true
case "$shebang" in
*node*) die "identity guard: node shebang" ;;
esac

grep -F -q 'package="@earendil-works/pi-coding-agent"' "$PI_BIN" ||
	die "identity guard: missing package=@earendil-works/pi-coding-agent"

deny_same prime-agent
deny_same codex
deny_same codex-titanium

[ -f "$SKILL_DIR/SKILL.md" ] || die "missing $SKILL_DIR/SKILL.md"
[ -f "$EXT" ] || die "missing $EXT"

ver="$("$PI_BIN" --version 2>/dev/null || true)"
[ "$ver" = "0.84.3" ] || die "version guard: got ${ver:-empty} want 0.84.3"

cd "$WS"

OAUTH_BIN="$WS/scripts/oauth-bin"
[ -x "$OAUTH_BIN/xdg-open" ] || die "missing $OAUTH_BIN/xdg-open"

exec env -u XBRD_SPARK_MODEL -u XBRD_SPARK_FALLBACK_MODEL -u CODEX_BIN \
	-u CURSOR_AUTH_TOKEN -u CURSOR_API_KEY \
	-u PI_CURSOR_OAUTH_FIRE \
	-u CURSOR_API_BASE_URL -u CURSOR_API_ENDPOINT -u CURSOR_WEBSITE_URL \
	PATH="$OAUTH_BIN:$PATH" \
	AGENT_BROWSER_SESSION="${AGENT_BROWSER_SESSION:-pi-oauth-314}" \
	"$PI_BIN" \
	--approve \
	--skill "$SKILL_DIR" \
	--extension "$EXT" \
	--exclude-tools ask_question \
	--models "$MODELS" \
	"$@"
