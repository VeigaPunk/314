#!/usr/bin/env bash
# no-kernel-copy-ok.sh — E-kernel-copy oracle (hash/shape).
# Fails on cursor-shaped copy, reshape-copy of accessToken/refreshToken into
# pi oauth, or Path P (! / $CURSOR_*) pointer. Requires qwen ! pointer.
# expires, if present, must be epoch ms (>1e11). Never prints token values.
# Never writes host ~/.pi/agent/auth.json.
set -euo pipefail

fail() { echo "NO_KERNEL_COPY_FAIL: $*" >&2; exit 1; }
pass() { echo "PASS: $*"; }

PI_AUTH="${PI_AUTH_JSON:-$HOME/.pi/agent/auth.json}"
CUR_AUTH="${CURSOR_AUTH_JSON:-$HOME/.config/cursor/auth.json}"

python3 - "$PI_AUTH" "$CUR_AUTH" <<'PY'
import hashlib, json, os, re, sys, tempfile
from pathlib import Path

pi_live = Path(sys.argv[1])
cur_live = Path(sys.argv[2])

FAILS = 0

def pass_(msg: str) -> None:
    print(f"PASS: {msg}")

def fail_(msg: str) -> None:
    global FAILS
    FAILS += 1
    print(f"NO_KERNEL_COPY_FAIL: {msg}", file=sys.stderr)

# Path P: command or env interpolation that pulls the Cursor kernel secret
# into pi. Do not match GUM_*CURSOR* / XCURSOR / HYPRCURSOR.
PATH_P_RE = re.compile(
    r"(?i)("
    r"cursor-agent|"
    r"\.config[/\\]cursor|"
    r"[/\\]config[/\\]cursor|"
    r"\$\{?CURSOR_AUTH_TOKEN\}?|"
    r"\$\{?CURSOR_API_KEY\}?|"
    r"\$\{?CURSOR_API_ENDPOINT\}?|"
    r"AGENT_CLI_CREDENTIAL_STORE|"
    r"origin-cli"
    r")"
)
AMBIENT_ENV = ("CURSOR_AUTH_TOKEN", "CURSOR_API_KEY")
CURSOR_SHAPE = frozenset({"accessToken", "refreshToken"})
MS_FLOOR = 1e11  # unix seconds ~1.7e9; epoch ms now ~1.7e12
QWEN = "qwen-token-plan"
CURSOR_SLOTS = ("cursor", "cursor-agent")


def _sha(s: str) -> str:
    return hashlib.sha256(s.encode("utf-8")).hexdigest()


def _load(path: Path):
    try:
        raw = path.read_bytes()
    except OSError as e:
        return None, b"", [f"unreadable {path.name}: {e.errno}"]
    try:
        obj = json.loads(raw.decode("utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError):
        return None, raw, [f"{path.name} is not JSON"]
    if not isinstance(obj, dict):
        return None, raw, [f"{path.name} top-level is not an object"]
    return obj, raw, []


def _expires_ok(exp) -> bool:
    if isinstance(exp, bool) or not isinstance(exp, (int, float)):
        return False
    if exp != exp or exp in (float("inf"), float("-inf")):
        return False
    return exp > MS_FLOOR


def _path_p_in_str(s: str) -> bool:
    return bool(PATH_P_RE.search(s))


def _env_is_path_p(env) -> bool:
    names = set(AMBIENT_ENV) | {
        "CURSOR_API_ENDPOINT",
        "AGENT_CLI_CREDENTIAL_STORE",
    }
    if isinstance(env, str):
        return env in names or _path_p_in_str(env)
    if isinstance(env, dict):
        for k, v in env.items():
            if str(k) in names:
                return True
            if isinstance(v, str) and (v in names or _path_p_in_str(v)):
                return True
    return False


def _qwen_pointer_ok(key: str) -> bool:
    if not isinstance(key, str) or not key.startswith("!"):
        return False
    cmd = key[1:].strip()
    if not cmd:
        return False
    first = cmd.split()[0]
    return Path(first).name == "token-plan-key"


def check(pi_obj: dict, cur_obj: dict, pi_raw: bytes, cur_raw: bytes, *, samefile: bool) -> list[str]:
    """Return fail reasons. Reasons must never include token values."""
    reasons: list[str] = []

    if samefile:
        reasons.append("pi auth.json is samefile as cursor auth.json")
    if cur_raw and pi_raw and hashlib.sha256(pi_raw).digest() == hashlib.sha256(cur_raw).digest():
        reasons.append("pi auth.json byte-hash equals cursor auth.json")
    if cur_raw and cur_raw in pi_raw:
        reasons.append("cursor auth.json bytes are a substring of pi auth.json")

    cur_tokens: dict[str, str] = {}
    if isinstance(cur_obj, dict):
        if set(cur_obj.keys()) != CURSOR_SHAPE and CURSOR_SHAPE.issubset(set(cur_obj.keys())):
            # extra fields ok for detection; still hash the two token fields
            pass
        for k in ("accessToken", "refreshToken"):
            v = cur_obj.get(k)
            if isinstance(v, str) and v:
                cur_tokens[k] = v
        tok_digests = {_sha(v): k for k, v in cur_tokens.items()}
    else:
        tok_digests = {}

    if set(pi_obj.keys()) == CURSOR_SHAPE:
        reasons.append("cursor-shaped copy: pi top-level keys are {accessToken, refreshToken}")

    def walk(node, path: str) -> None:
        if isinstance(node, dict):
            keys = set(node.keys())
            if keys == CURSOR_SHAPE:
                reasons.append(f"cursor-shaped copy at {path or 'top'}")
            if "expires" in node and not _expires_ok(node.get("expires")):
                reasons.append(f"expires at {path or 'top'} is not epoch ms (>1e11)")
            keyv = node.get("key")
            if isinstance(keyv, str):
                if _path_p_in_str(keyv):
                    reasons.append(f"Path P pointer at {path or 'top'}")
                elif isinstance(keyv, str) and keyv.startswith("$"):
                    name = keyv[1:].strip("{}")
                    if name in AMBIENT_ENV or name == "CURSOR_API_ENDPOINT":
                        reasons.append(f"Path P $env pointer at {path or 'top'}")
            if "env" in node and _env_is_path_p(node.get("env")):
                reasons.append(f"Path P env slot at {path or 'top'}")
            for k, v in node.items():
                child = f"{path}.{k}" if path else k
                if isinstance(v, str):
                    digest = _sha(v)
                    if digest in tok_digests:
                        src = tok_digests[digest]
                        reasons.append(
                            f"reshape-copy: {child} digest-equals cursor {src}"
                        )
                    else:
                        for src, tok in cur_tokens.items():
                            if tok and tok in v:
                                reasons.append(
                                    f"reshape-copy: {child} contains cursor {src}"
                                )
                                break
                else:
                    walk(v, child)
        elif isinstance(node, list):
            for i, v in enumerate(node):
                walk(v, f"{path}[{i}]")

    walk(pi_obj, "")

    qwen = pi_obj.get(QWEN)
    if not isinstance(qwen, dict):
        reasons.append("qwen-token-plan slot missing")
    else:
        if qwen.get("type") != "api_key":
            reasons.append("qwen-token-plan type is not api_key")
        keyv = qwen.get("key")
        if not isinstance(keyv, str) or not keyv.startswith("!"):
            reasons.append("qwen-token-plan key is not a ! command pointer")
        elif not _qwen_pointer_ok(keyv):
            reasons.append("qwen-token-plan ! pointer is not token-plan-key")
        if _path_p_in_str(keyv) if isinstance(keyv, str) else False:
            reasons.append("qwen-token-plan key is Path P (cursor kernel)")

    for slot in CURSOR_SLOTS:
        c = pi_obj.get(slot)
        if c is None:
            continue
        if not isinstance(c, dict):
            reasons.append(f"{slot} slot is not an object")
            continue
        if set(c.keys()) == CURSOR_SHAPE:
            reasons.append(f"{slot} slot equals {{accessToken, refreshToken}}")
        if c.get("type") == "oauth":
            if "expires" not in c:
                reasons.append(f"{slot} oauth missing expires")
            elif not _expires_ok(c.get("expires")):
                reasons.append(f"{slot} oauth expires is not epoch ms (>1e11)")

    # de-dupe while preserving order
    seen = set()
    out = []
    for r in reasons:
        if r not in seen:
            seen.add(r)
            out.append(r)
    return out


def write_json(path: Path, obj: dict) -> None:
    path.write_text(json.dumps(obj), encoding="utf-8")


def expect_fail(label: str, pi_obj: dict, cur_obj: dict, needle: str) -> None:
    reasons = check(pi_obj, cur_obj, json.dumps(pi_obj).encode(), json.dumps(cur_obj).encode(), samefile=False)
    hit = any(needle in r for r in reasons)
    if hit:
        pass_(f"rejects {label}")
    else:
        fail_(f"oracle hole: {label} was accepted")


def expect_pass(label: str, pi_obj: dict, cur_obj: dict) -> None:
    reasons = check(pi_obj, cur_obj, json.dumps(pi_obj).encode(), json.dumps(cur_obj).encode(), samefile=False)
    if not reasons:
        pass_(f"accepts {label}")
    else:
        fail_(f"false positive on {label}: {len(reasons)} reason(s)")


print("== 1. fixture oracle (dummy tokens only; never host auth) ==")

DUMMY_CUR = {
    "accessToken": "DUMMY_CURSOR_ACCESS_NOT_A_SECRET",
    "refreshToken": "DUMMY_CURSOR_REFRESH_NOT_A_SECRET",
}
GOOD_PI = {
    QWEN: {"type": "api_key", "key": "!token-plan-key"},
    "xai": {
        "type": "oauth",
        "access": "DUMMY_XAI_ACCESS_UNRELATED",
        "refresh": "DUMMY_XAI_REFRESH_UNRELATED",
        "expires": 1_890_000_000_000,
    },
    "openai-codex": {
        "type": "oauth",
        "access": "DUMMY_CODEX_ACCESS_UNRELATED",
        "refresh": "DUMMY_CODEX_REFRESH_UNRELATED",
        "expires": 1_890_000_000_001,
        "accountId": "dummy-account",
    },
    "kimi-coding": {
        "type": "oauth",
        "access": "DUMMY_KIMI_ACCESS_UNRELATED",
        "refresh": "DUMMY_KIMI_REFRESH_UNRELATED",
        "expires": 1_890_000_000_002,
    },
}

expect_fail("whole-file cursor-shaped copy", dict(DUMMY_CUR), DUMMY_CUR, "cursor-shaped copy")
expect_fail(
    "nested {accessToken,refreshToken} under cursor",
    {QWEN: GOOD_PI[QWEN], "cursor": dict(DUMMY_CUR)},
    DUMMY_CUR,
    "cursor-shaped copy",
)
expect_fail(
    "reshape-copy into pi oauth access/refresh",
    {
        QWEN: GOOD_PI[QWEN],
        "cursor": {
            "type": "oauth",
            "access": DUMMY_CUR["accessToken"],
            "refresh": DUMMY_CUR["refreshToken"],
            "expires": 1_890_000_000_000,
        },
    },
    DUMMY_CUR,
    "reshape-copy",
)
expect_fail(
    "Path P ! pointer naming cursor auth",
    {
        QWEN: GOOD_PI[QWEN],
        "cursor": {
            "type": "api_key",
            "key": "!cat ~/.config/cursor/auth.json",
        },
    },
    DUMMY_CUR,
    "Path P",
)
expect_fail(
    "Path P ! pointer absolute .config/cursor",
    {
        QWEN: GOOD_PI[QWEN],
        "cursor": {
            "type": "api_key",
            "key": "!cat /home/dummy/.config/cursor/auth.json",
        },
    },
    DUMMY_CUR,
    "Path P",
)
expect_fail(
    "Path P ! pointer $HOME .config/cursor",
    {
        QWEN: GOOD_PI[QWEN],
        "cursor": {
            "type": "api_key",
            "key": "!cat $HOME/.config/cursor/auth.json",
        },
    },
    DUMMY_CUR,
    "Path P",
)
expect_fail(
    "Path P ! pointer bare relative .config/cursor",
    {
        QWEN: GOOD_PI[QWEN],
        "cursor": {
            "type": "api_key",
            "key": "!cat .config/cursor/auth.json",
        },
    },
    DUMMY_CUR,
    "Path P",
)
expect_fail(
    "Path P $CURSOR_API_KEY",
    {
        QWEN: GOOD_PI[QWEN],
        "cursor-agent": {"type": "api_key", "key": "$CURSOR_API_KEY"},
    },
    DUMMY_CUR,
    "Path P",
)
expect_fail(
    "Path P env CURSOR_AUTH_TOKEN",
    {
        QWEN: GOOD_PI[QWEN],
        "cursor": {"type": "api_key", "env": {"token": "CURSOR_AUTH_TOKEN"}},
    },
    DUMMY_CUR,
    "Path P",
)
expect_fail(
    "qwen without ! pointer",
    {QWEN: {"type": "api_key", "key": "not-a-pointer"}, "xai": GOOD_PI["xai"]},
    DUMMY_CUR,
    "not a ! command pointer",
)
expect_fail(
    "expires in unix seconds",
    {
        QWEN: GOOD_PI[QWEN],
        "xai": {
            "type": "oauth",
            "access": "DUMMY_XAI_ACCESS_UNRELATED",
            "refresh": "DUMMY_XAI_REFRESH_UNRELATED",
            "expires": 1_800_000_000,
        },
    },
    DUMMY_CUR,
    "not epoch ms",
)
expect_pass("qwen ! + dummy oauth (no cursor bytes)", GOOD_PI, DUMMY_CUR)

# samefile + hash via real temp files (still dummy)
td = Path(tempfile.mkdtemp(prefix="no-kernel-copy-ok-"))
try:
    a = td / "pi-auth.json"
    b = td / "cursor-auth.json"
    write_json(a, dict(DUMMY_CUR))
    write_json(b, dict(DUMMY_CUR))
    pa, ra, ea = _load(a)
    pb, rb, eb = _load(b)
    if ea or eb or pa is None or pb is None:
        fail_("fixture temp load failed")
    else:
        r = check(pa, pb, ra, rb, samefile=os.path.samefile(a, b))
        if any("byte-hash equals" in x for x in r):
            pass_("rejects identical-file hash copy")
        else:
            fail_("oracle hole: identical-file hash copy was accepted")
    # host files must not have been touched
    if str(pi_live) != str(a) and pi_live.exists():
        pass_("fixture writes stayed in tmp (host auth.json not used as dest)")
finally:
    for p in td.glob("*"):
        try:
            p.unlink()
        except OSError:
            pass
    try:
        td.rmdir()
    except OSError:
        pass

print("== 2. live host (keys/shape/hash; no token values) ==")

if not pi_live.is_file():
    fail_(f"pi auth.json missing: {pi_live}")
    sys.exit(1)

pi_obj, pi_raw, pi_err = _load(pi_live)
for e in pi_err:
    fail_(e)
if pi_obj is None:
    sys.exit(1)

if not cur_live.is_file():
    fail_(f"cursor kernel auth.json missing: {cur_live}")
    sys.exit(1)

cur_obj, cur_raw, cur_err = _load(cur_live)
for e in cur_err:
    fail_(e)
if cur_obj is None:
    sys.exit(1)

if set(cur_obj.keys()) != CURSOR_SHAPE:
    fail_("cursor kernel auth.json keys are not {accessToken, refreshToken}")
else:
    pass_("cursor kernel keys {accessToken, refreshToken} (values unread)")

try:
    live_same = os.path.samefile(pi_live, cur_live)
except OSError:
    live_same = False

live_reasons = check(pi_obj, cur_obj, pi_raw, cur_raw, samefile=live_same)
if live_reasons:
    for r in live_reasons:
        fail_(r)
else:
    pass_(f"pi top_keys={sorted(pi_obj.keys())}")
    nested = {
        k: sorted(v.keys()) if isinstance(v, dict) else type(v).__name__
        for k, v in pi_obj.items()
    }
    pass_(f"pi nested_keys={nested}")
    q = pi_obj.get(QWEN, {})
    qkey = q.get("key") if isinstance(q, dict) else None
    bang = isinstance(qkey, str) and qkey.startswith("!")
    bname = Path(qkey[1:].strip().split()[0]).name if bang and qkey[1:].strip() else None
    pass_(f"qwen type={q.get('type') if isinstance(q, dict) else None} bang={int(bang)} basename={bname}")
    oauth_ms = []
    for k, v in pi_obj.items():
        if isinstance(v, dict) and v.get("type") == "oauth" and "expires" in v:
            oauth_ms.append(f"{k}:ms={int(_expires_ok(v.get('expires')))}")
    if oauth_ms:
        pass_("oauth expires " + " ".join(oauth_ms))
    pass_("no cursor-shaped slot; no reshape-copy; no Path P")

for name in AMBIENT_ENV:
    if os.environ.get(name):
        fail_(f"ambient {name} is set (Path P / E-kernel-copy)")
    else:
        pass_(f"ambient {name} unset")

if FAILS:
    sys.exit(1)

print("NO_KERNEL_COPY_OK")
PY
