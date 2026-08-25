# Handoff — Cursor on pi, remaining work

**Date:** 2026-08-25  
**Repo:** `/home/vgpnk/Projects/prime/314`  
**HEAD when written:** after `dbefb5e` (wrap PONG live)  
**Pickup:** next L1 on this cwd. Do not re-map the grant. Do not copy kernels.

This is the later work left after Cursor-on-pi **wrap PONG** shipped. Hangar `xask --provider cursor` is not this work.

---

## What is already live

| Fact | Detail |
|---|---|
| Wrap PONG | `pi --approve --provider cursor --model kimi-k3-max --thinking off -p --no-session -- "Reply with exactly PONG and nothing else."` → stdout `PONG`, exit 0 |
| Extension | `.xbgst/skeletons/cursor-oauth.ts` — **not** under `.pi/extensions/` (auto-load). Named load: `.pi/settings.json` extra-path `../.xbgst/skeletons/cursor-oauth.ts` |
| Stream today | `streamSimple` spawns PATH `cursor-agent -p --trust --output-format text --model <id> --workspace $PWD -- <last user text>` (xask argv, no `--mode ask`, refuse argv0 `agent`) |
| Auth today | Dummy `apiKey: "cursor-wrap"` so the provider lists **without** a pi oauth slot. Chat rides `~/.config/cursor/auth.json` inside cursor-agent. pi `auth.json` has **no** `cursor` key |
| Path N bodies | Same file: `loginCursor` / `refreshCursorToken` implement Deep Control + poll + Origin-style refresh. Default throw `E-browser not unparked` unless `PI_CURSOR_OAUTH_FIRE=1` |
| TUI | `scripts/pi-tui.sh` cycles `cursor/kimi-k3-max`; unsets `PI_CURSOR_OAUTH_FIRE`, `CURSOR_AUTH_TOKEN`, `CURSOR_API_KEY`, Cursor endpoint envs |
| Login script | `scripts/pi-login-oauth.sh` **refuses** `cursor` / `cursor-agent` (exit 2) until E-browser unparks |
| Oracles | `tests/identity-split-ok.sh`, `tests/no-kernel-copy-ok.sh`, `tests/git-secrets-ok.sh` green |
| Origin CLI | Installed `origin` `2026.08.24-21-50-47-ef4ede3`. **Not** logged in. Grant Rosetta only — same `loginDeepControl`+`/auth/poll`, `redirectTarget=origin` vs agent `cli`. Store would be `~/.config/origin-cli/credentials.json`. Forge REST `api.cursor.com/v1/origin` is **not** `kimi-k3-max` |

**Do not treat wrap PONG as Path N oauth.** `pi auth print-bearer-token --provider cursor` is not an oauth bearer today.

---

## Remaining work (in order)

### 1. One pi-owned Deep Control mint (human click)

Unpark **one** Path N login. Independent mint — pi generates its own verifier/challenge/uuid. Never slurp `~/.config/cursor/auth.json` or Origin `credentials.json`. Never Path P (`!cat`, ambient `CURSOR_AUTH_TOKEN`).

**Grant (already in the skeleton):**

```
https://cursor.com/loginDeepControl?challenge=<b64url(sha256(verifier))>&uuid=<uuid>&mode=login&redirectTarget=cli
GET https://api2.cursor.sh/auth/poll?uuid=<uuid>&verifier=<verifier>
  150 tries; backoff min(1000*1.2^n, 10000) ms; 404 wait; 403 sign_in_policy_violation abort;
  200 requires accessToken AND refreshToken
POST https://api2.cursor.sh/oauth/token  {grant_type:refresh_token, refresh_token}
  → access_token (snake). expires = jwt.exp*1000 − 5min (ms, not seconds)
```

Contract: `.xbgst/evidence/gx-scout-poll-contract.md`

**How to fire (named load, not auto-discovery):**

```bash
# burnerchrome CDP 127.0.0.1:9222 only — never daily-browser, never cookie-export
PI_CURSOR_OAUTH_FIRE=1 \
  pi --approve -e .xbgst/skeletons/cursor-oauth.ts \
  # then interactive /login cursor  (not scripts/pi-login-oauth.sh until denylist lifted)
```

Must lift `scripts/pi-login-oauth.sh` cursor denylist **in the same change** as the unpark, or login stays refused.

**Method gate (not PONG):**

```bash
pi auth check --provider cursor --json --no-refresh
# authType=oauth
pi auth print-bearer-token --provider cursor >/dev/null
# exit 0; discard stdout
python3 -c "
import json, pathlib
pi=json.loads(pathlib.Path.home().joinpath('.pi/agent/auth.json').read_text())
c=pi['cursor']
assert c['type']=='oauth' and set(c)>= {'type','access','refresh','expires'}
assert c['expires']>1e11  # ms
assert set(c)!={'accessToken','refreshToken'}
"
bash tests/no-kernel-copy-ok.sh
```

Token Plan PONG must still work after the mint. A crashing extension in `.pi/extensions/*.ts` kills the whole substrate.

### 2. Native ConnectRPC stream (replace the wrap)

`api2.cursor.sh` is `agent.v1.AgentService` ConnectRPC, **not** OpenAI `/v1/chat/completions`. A `baseUrl`+Bearer `models.json` will not work.

Replace `streamCursorWrap` in `.xbgst/skeletons/cursor-oauth.ts` with a real `streamSimple` that speaks ConnectRPC using **pi-owned** `getAuth()` oauth (`cred.access`), not a child `cursor-agent`.

Do **not** pass `CURSOR_AUTH_TOKEN=$pi_access` into cursor-agent — that can reverse-persist into `~/.config/cursor/auth.json` and poison Hangar xask.

Keep wrap only as a fallback if the child is proven getAuth-driven and does not write the Cursor kernel (temp `HOME` probe first).

**PONG gate after stream:**

```bash
pi --approve --provider cursor --model kimi-k3-max --thinking off -p --no-session -- \
  "Reply with exactly PONG and nothing else."
# stdout contains PONG; pi auth.json still has type=oauth cursor slot; no kernel copy
```

### 3. Docs / AGENTS.md

`AGENTS.md` still says Cursor Ultra is not a pi provider (hangar-only). That sentence is stale vs wrap PONG. Rewrite at M_final **after** you decide whether wrap, Path N oauth, or both are the supported story. Hangar FIRST stays `xask --provider cursor --model-id kimi-k3-max --gs` either way.

---

## Hard rules (do not regress)

- Never copy `~/.config/cursor/auth.json` → `~/.pi/agent/auth.json` (including reshape `{access,refresh}`).
- Never put this file under `.pi/extensions/` — pi auto-loads every `*.ts` there; omitting it from settings is **not** unload. Named extra-path or `-e` only.
- Never `codex-titanium` from pi. Never exec host pi as prime-agent.
- Spark stays omitted from `enabledModels`. Default provider stays Token Plan until a later freeze.
- Origin Apps `oit_` / EdDSA OIDC is the code forge, not chat.

---

## Suggested next freeze

1. E-browser unpark for **one** mint (item 1). Stream stays wrap until item 1 is green.
2. E-cursor-stream ConnectRPC (item 2).
3. AGENTS.md Cursor sentence (item 3).

Maps of record: `.xbgst/plan-r0-cursor-oauth-pi.md`, `.xbgst/evidence/pi-oauth-map.md`, `.xbgst/evidence/cursor-agent-recon.md`, `.xbgst/evidence/origin-cli-auth.md`.
