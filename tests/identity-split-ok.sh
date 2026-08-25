#!/usr/bin/env bash
# identity-split-ok.sh — M01 merge gate. Identity = body + provenance +
# self-report, never basename alone. Kills M7 version-spoof wrappers and
# renamed foreign bodies. Never exec host pi as Prime Agent.
set -euo pipefail

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
SEND="$ROOT/scripts/pi-send.sh"
SCRIPTS="$ROOT/scripts"

PI_PIN="${PI_PIN:-$HOME/.local/bin/pi}"
PI_VERSION_EXPECT="${PI_VERSION_EXPECT:-0.84.3}"
PI_PKG_MARKER='package="@earendil-works/pi-coding-agent"'
PI_CMD_MARKER='command="pi"'

FAILS=0
fail() { echo "FAIL: $*" >&2; FAILS=$((FAILS + 1)); }
pass() { echo "PASS: $*"; }

rl() { readlink -f "$1" 2>/dev/null || true; }

PI_PATH="$(command -v pi 2>/dev/null || true)"
PI_REAL="$(rl "$PI_PATH")"
PIN_REAL="$(rl "$PI_PIN")"
PA_PATH="$(command -v prime-agent 2>/dev/null || true)"
PA_REAL="$(rl "$PA_PATH")"
CX_REAL="$(rl "$(command -v codex 2>/dev/null || true)")"
CT_REAL="$(rl "$(command -v codex-titanium 2>/dev/null || true)")"
GR_REAL="$(rl "$(command -v grok 2>/dev/null || true)")"

# Refuse unless $1 is the canonical Omarchy wrapper (pin), package-marked,
# not samefile as a forbidden body, and self-report is pi 0.84.3.
pi_identity_ok() {
	local bin="$1" real
	[ -n "$bin" ] && [ -x "$bin" ] || return 10
	[ "$(basename -- "$bin")" = "pi" ] || return 11
	real="$(rl "$bin")"
	[ -n "$real" ] && [ "$real" = "$PIN_REAL" ] || return 12
	[ -f "$PIN_REAL" ] && [ ! -L "$PI_PIN" ] || return 13
	grep -Fq -- "$PI_PKG_MARKER" "$PIN_REAL" || return 14
	grep -Fq -- "$PI_CMD_MARKER" "$PIN_REAL" || return 15
	local f
	for f in "$PA_REAL" "$CX_REAL" "$CT_REAL" "$GR_REAL"; do
		[ -n "$f" ] && [ -e "$f" ] || continue
		[ "$real" != "$f" ] || return 16
		[ ! "$real" -ef "$f" ] || return 17
	done
	[ "${PIN_VER:-}" = "$PI_VERSION_EXPECT" ] || return 18
	case "${PIN_H1:-}" in
	pi\ -\ *) ;;
	*) return 19 ;;
	esac
	return 0
}

echo "== 1. basename + version + Omarchy package line =="
if [ -n "$PI_PATH" ]; then
	pass "pi on PATH: $PI_PATH"
else
	fail "pi not on PATH"
fi
if [ "$(type -t pi 2>/dev/null || true)" = "file" ]; then
	pass "type -t pi = file"
else
	fail "pi is alias/function/builtin"
fi
if [ "$(basename -- "${PI_PATH:-}")" = "pi" ]; then
	pass "basename pi"
else
	fail "basename of command -v pi is '$(basename -- "${PI_PATH:-}")' not pi"
fi
if [ -f "$PI_PIN" ] && [ ! -L "$PI_PIN" ]; then
	pass "pin is a regular file, not symlink"
else
	fail "$PI_PIN missing or a symlink"
fi
if [ -n "$PI_REAL" ] && [ "$PI_REAL" = "$PIN_REAL" ]; then
	pass "command -v pi canonicalizes to $PIN_REAL"
else
	fail "command -v pi resolves to '$PI_REAL', not pinned '$PIN_REAL'"
fi
if grep -Fq -- "$PI_PKG_MARKER" "$PI_PIN" 2>/dev/null; then
	pass "PI_BIN Omarchy package=@earendil-works/pi-coding-agent"
else
	fail "PI_BIN lacks Omarchy package marker"
fi
if grep -Fq -- "$PI_CMD_MARKER" "$PI_PIN" 2>/dev/null; then
	pass 'PI_BIN command="pi"'
else
	fail "PI_BIN lacks command=\"pi\""
fi

PIN_VER="$(timeout 90 "$PI_PIN" --version 2>/dev/null || true)"
if [ "$PIN_VER" = "$PI_VERSION_EXPECT" ]; then
	pass "pi --version = $PIN_VER"
else
	fail "pi --version stdout '$PIN_VER' != $PI_VERSION_EXPECT"
fi
PIN_H1="$(timeout 90 "$PI_PIN" --help 2>/dev/null | head -n 1 || true)"
case "$PIN_H1" in
pi\ -\ *) pass "help line 1 is pi" ;;
*) fail "help line 1 '$PIN_H1' is not 'pi - …' (M7 spoof class)" ;;
esac

echo "== 2. realpath inequality (readlink -f + samefile) =="
if [ -n "$PA_REAL" ] && [ -e "$PA_REAL" ]; then
	if [ "$PI_REAL" != "$PA_REAL" ] && [ ! "$PI_REAL" -ef "$PA_REAL" ]; then
		pass "pi ≠ prime-agent (realpath+inode)"
	else
		fail "pi aliases prime-agent"
	fi
	case "$PA_REAL" in
	*/node_modules/prime-agent/*) pass "prime-agent realpath inside node_modules/prime-agent" ;;
	*) fail "prime-agent realpath '$PA_REAL' is not the fnm package body" ;;
	esac
	if [ "$(basename -- "$PA_PATH")" = "prime-agent" ]; then
		pass "basename prime-agent"
	else
		fail "basename of command -v prime-agent is not prime-agent"
	fi
else
	fail "prime-agent not on PATH (cannot prove realpath split)"
fi
for pair in "codex:$CX_REAL" "codex-titanium:$CT_REAL" "grok:$GR_REAL"; do
	name="${pair%%:*}"
	real="${pair#*:}"
	if [ -z "$real" ] || [ ! -e "$real" ]; then
		echo "SKIP: $name absent"
		continue
	fi
	if [ "$PI_REAL" != "$real" ] && [ ! "$PI_REAL" -ef "$real" ]; then
		pass "pi ≠ $name"
	else
		fail "pi aliases $name"
	fi
done
if [ -n "$CX_REAL" ] && [ -n "$CT_REAL" ] && [ -e "$CX_REAL" ] && [ -e "$CT_REAL" ]; then
	if [ "$CX_REAL" != "$CT_REAL" ] && [ ! "$CX_REAL" -ef "$CT_REAL" ]; then
		pass "stock codex ≠ codex-titanium"
	else
		fail "stock codex aliases codex-titanium"
	fi
fi
if [ ! -e "$HOME/.local/bin/prime-agent" ]; then
	pass "no ~/.local/bin/prime-agent plant"
else
	fail "~/.local/bin/prime-agent exists (L2 mix vector)"
fi

n_paths="$(which -a pi 2>/dev/null | while read -r p; do rl "$p"; done | sort -u | wc -l | tr -d ' ')"
if [ "$n_paths" = "1" ]; then
	pass "which -a pi: one unique realpath"
else
	fail "which -a pi yields $n_paths distinct realpaths (PATH shadow)"
fi

echo "== 3. kernel split =="
for k in "$HOME/.pi/agent" "$HOME/.prime/agent" "$HOME/.grok"; do
	if [ -d "$k" ] && [ ! -L "$k" ]; then
		pass "kernel real dir: $k"
	else
		fail "kernel missing or symlink: $k"
	fi
done
if [ ! "$HOME/.pi/agent" -ef "$HOME/.prime/agent" ] \
	&& [ ! "$HOME/.pi/agent" -ef "$HOME/.grok" ] \
	&& [ ! "$HOME/.prime/agent" -ef "$HOME/.grok" ]; then
	pass "kernel inodes pairwise distinct"
else
	fail "two kernels share an inode"
fi
a_pi="$HOME/.pi/agent/auth.json"
a_pa="$HOME/.prime/agent/auth.json"
a_gr="$HOME/.grok/auth.json"
if [ -e "$a_pi" ] && [ -e "$a_pa" ]; then
	if [ ! "$a_pi" -ef "$a_pa" ]; then
		pass "pi auth.json ≠ prime auth.json"
	else
		fail "auth.json cross-linked pi↔prime"
	fi
fi
if [ -e "$a_pi" ] && [ -e "$a_gr" ]; then
	if [ ! "$a_pi" -ef "$a_gr" ]; then
		pass "pi auth.json ≠ grok auth.json"
	else
		fail "auth.json cross-linked pi↔grok"
	fi
fi

echo "== 3b. cursor/origin-cli config split =="
c_cfg="$HOME/.config/cursor"
o_cfg="$HOME/.config/origin-cli"
for cfg in "$c_cfg" "$o_cfg"; do
	if [ ! -e "$cfg" ] && [ ! -L "$cfg" ]; then
		echo "SKIP: $cfg absent"
		continue
	fi
	if [ -L "$cfg" ] || [ ! -d "$cfg" ]; then
		fail "config kernel symlink or not a dir: $cfg"
		continue
	fi
	pass "config kernel real dir: $cfg"
	for k in "$HOME/.pi/agent" "$HOME/.prime/agent" "$HOME/.grok"; do
		[ -e "$k" ] || continue
		if [ ! "$cfg" -ef "$k" ]; then
			pass "$cfg ≠ $k"
		else
			fail "$cfg samefile as $k"
		fi
	done
done
if [ -e "$c_cfg" ] && [ -e "$o_cfg" ]; then
	if [ ! "$c_cfg" -ef "$o_cfg" ]; then
		pass "cursor config ≠ origin-cli config"
	else
		fail "cursor and origin-cli configs share an inode"
	fi
fi
a_cu="$HOME/.config/cursor/auth.json"
if [ -e "$a_cu" ] && [ -e "$a_pi" ]; then
	if [ ! "$a_cu" -ef "$a_pi" ]; then
		pass "cursor auth.json ≠ pi auth.json"
	else
		fail "auth.json cross-linked cursor↔pi"
	fi
fi
a_or="$HOME/.config/origin-cli/credentials.json"
if [ -e "$a_or" ] && [ -e "$a_pi" ]; then
	if [ ! "$a_or" -ef "$a_pi" ]; then
		pass "origin credentials.json ≠ pi auth.json"
	else
		fail "credentials.json cross-linked origin↔pi"
	fi
fi

echo "== 4. predicate refuses planted bodies named pi =="
WORKDIR="$(mktemp -d /tmp/id-split-ok-XXXXXX)"
trap 'rm -rf -- "$WORKDIR"' EXIT
plant_refused() {
	if pi_identity_ok "$2" >/dev/null 2>&1; then
		fail "predicate ACCEPTS $1"
	else
		pass "predicate refuses $1"
	fi
}
if [ -n "$PA_REAL" ] && [ -e "$PA_REAL" ]; then
	mkdir -p "$WORKDIR/copy-pa"
	cp -a "$PA_REAL" "$WORKDIR/copy-pa/pi"
	chmod +x "$WORKDIR/copy-pa/pi"
	plant_refused "prime-agent cli.js copy named pi (P-314-1)" "$WORKDIR/copy-pa/pi"
	mkdir -p "$WORKDIR/sym-pa"
	ln -s "$PA_REAL" "$WORKDIR/sym-pa/pi"
	plant_refused "symlink pi -> prime-agent" "$WORKDIR/sym-pa/pi"
	if ln "$PA_REAL" "$WORKDIR/copy-pa/pi-hard" 2>/dev/null; then
		mkdir -p "$WORKDIR/hard-pa"
		mv "$WORKDIR/copy-pa/pi-hard" "$WORKDIR/hard-pa/pi"
		plant_refused "prime-agent hardlink named pi" "$WORKDIR/hard-pa/pi"
	else
		echo "SKIP: hardlink plant (cross-fs)"
	fi
fi
if [ -n "$CT_REAL" ] && [ -e "$CT_REAL" ]; then
	mkdir -p "$WORKDIR/sym-ti"
	ln -s "$CT_REAL" "$WORKDIR/sym-ti/pi"
	plant_refused "symlink pi -> codex-titanium (P-314-2)" "$WORKDIR/sym-ti/pi"
fi
if [ -n "$CX_REAL" ] && [ -e "$CX_REAL" ]; then
	mkdir -p "$WORKDIR/sym-cx"
	ln -s "$CX_REAL" "$WORKDIR/sym-cx/pi"
	plant_refused "symlink pi -> stock codex" "$WORKDIR/sym-cx/pi"
fi
mkdir -p "$WORKDIR/spoof"
printf '#!/usr/bin/env bash\npackage="@earendil-works/pi-coding-agent"\ncommand="pi"\nif [ "${1:-}" = "--version" ]; then echo %s; exit 0; fi\nexec prime-agent "$@"\n' \
	"$PI_VERSION_EXPECT" >"$WORKDIR/spoof/pi"
chmod +x "$WORKDIR/spoof/pi"
plant_refused "version-spoof wrapper named pi (M7)" "$WORKDIR/spoof/pi"
if pi_identity_ok "$PI_PIN" >/dev/null 2>&1; then
	pass "positive control: host pi accepted"
else
	fail "positive control: host pi REFUSED"
fi

echo "== 5. pi-send.sh does not match node/npx =="
if [ -f "$SEND" ]; then
	pass "pi-send.sh present"
else
	fail "missing $SEND"
fi
if [ -f "$SEND" ]; then
	if grep -E -q 'pi \| node \| npx|pi\|node\|npx' "$SEND"; then
		fail "pi-send.sh still matches node|npx as pi (prime-agent is a node process)"
	else
		pass "pi-send.sh does not treat node|npx as pi"
	fi
	if grep -q 'pane_looks_like_pi' "$SEND"; then
		pass "pi-send.sh requires pane_looks_like_pi"
	else
		fail "pi-send.sh never calls pane_looks_like_pi"
	fi
fi
if [ -d "$SCRIPTS" ] && grep -E '^[[:space:]]*[^#[:space:]].*PATH=.*\.local/bin' "$SCRIPTS"/*.sh >/dev/null 2>&1; then
	fail "a 314 script prepends ~/.local/bin"
else
	pass "314 scripts do not prepend ~/.local/bin"
fi

echo
if [ "$FAILS" -gt 0 ]; then
	echo "IDENTITY_SPLIT_FAIL count=$FAILS"
	exit 1
fi
echo "IDENTITY_SPLIT_OK"
