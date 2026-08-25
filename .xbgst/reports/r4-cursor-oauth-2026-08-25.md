# M02-track — Round 4 Cursor OAuth on pi (Path N bodies landed; review raced stubs)
**Status:** COMPLETE (r4 freeze keep-move landed on disk) · post-land peer verification **RED** (review wave sampled stubs) · E-browser parked, one-mint r5+ | **Date:** 2026-08-25 | **Session:** 4
**Role:** gx-scribe-r4-cursor-oauth (filter-exempt; transcribes; does not re-run gates; does **not** commit)
**Planner-gate:** `[planner-gate: advisory, risks-open]`
**Plan:** `.xbgst/plan-r0-cursor-oauth-pi.md` (read-only)
**Freeze:** `.xbgst/r4-cursor-oauth-freeze.md` (operating freeze this round)
**Distiller:** none this wave (r3 distiller last SYNTHESIS_READY)
**xask FIRST (this scribe):** `xask --provider cursor --model-id kimi-k3-max --gs '6-section r4 report: Path N bodies landed in parked skeleton after a review race on stubs.'` — exit 0, not dry. Consult matched the one claim: bodies landed after reviewers measured the stub; every r4 RED verdict is stale-by-land; land is executor-self-attested only.

## Does
Round 4 converted the parked Path N skeleton from throw-stubs to an executable, call-gated recipe **in place** under `.xbgst/skeletons/cursor-oauth.ts` (1782 B / sha256 prefix `2b86938c…` → 7182 B / 245 lines / sha256 `7d723089c57ac778af98dfcdb919f511d017e52a83f823fbcb4675014418f304`): `loginCursor` / `refreshCursorToken` implement the poll contract (`loginDeepControl?challenge&uuid&mode=login&redirectTarget=cli`, `GET /auth/poll`, `POST /oauth/token`, camelCase→`{access,refresh,expires}` with `jwt.exp*1000 − 5m`); `requireFire()` throws `E-browser not unparked` unless `PI_CURSOR_OAUTH_FIRE=1`; header rewritten so settings-omit ≠ unload and the file MUST NOT live under `.pi/extensions/`. **Race:** labrat-r4 (06:42:15Z), sentinel-r4 (06:43:10Z), reviewer-r4 (~06:43Z), connector-r4 (06:43:30Z) all measured the **stub** and scored bodies/FIRE/header **RED**; executor evidence then recorded the land (`STATIC_ASSERT:OK`, `EXT_NO_CURSOR:OK`). Park holds post-land (mailbox-only extensions). No login fired; no tokens copied; no settings edit; `streamSimple` still throws `E-cursor-stream deferred`. **No commit this turn.**

## Gate
Scribe transcribed executor `evidence:` plus peer race timestamps; did **not** re-run pi gates. Live disk this scribe turn confirms size/hash/park only (obs, not a re-gate of executor smoke).

### Executor evidence (paste verbatim from `gx-executor-path-n-bodies.md`)

```
# xask
BLOCKED: xask [timeout/killed] → [xask dry]

# pre: skeleton threw unconditionally (park stub); FIRE gate was freeze-text only (gx-labrat-r4)
# post asserts
EXT_NO_CURSOR:OK
MAILBOX_ONLY:OK
SKELETON:OK
SMOKE_HELPERS:OK  # base64url challenge len 43; expires skew −5m; unparsable → +50d; gate default throw
STATIC_ASSERT:OK  # PI_CURSOR_OAUTH_FIRE gate + MUST NOT live under .pi/extensions header
extensions ["./extensions/gx-teams-mailbox.ts"]
node --experimental-strip-types --check .xbgst/skeletons/cursor-oauth.ts → exit 0 (or syntax OK via static)
```

Expected (freeze r4): bodies + default park unless `PI_CURSOR_OAUTH_FIRE=1` + header rewrite; no re-drop; no login fire.  
Actual: executor asserts above; live disk this turn: 245 lines / 7182 B / sha256 `7d723089…`; `.pi/extensions/` = `gx-teams-mailbox.ts` only.

### Freeze scoreboard (r4 keep-moves)

| # | Freeze item | Result | Evidence |
|---|---|---|---|
| 1 | Implement `loginCursor` / `refreshCursorToken` from poll contract in parked skeleton | **GREEN (landed)** / **unverified by post-land peers** | `gx-executor-path-n-bodies.md` evidence block; live skeleton L163+ `loginDeepControl` / poll (obs this turn) |
| 2 | Default throw unless `PI_CURSOR_OAUTH_FIRE=1` | **GREEN (landed)** | `requireFire()` at `.xbgst/skeletons/cursor-oauth.ts:29-33`; executor `STATIC_ASSERT:OK` |
| 3 | Header rewrite (settings-omit ≠ unload; MUST live outside `.pi/extensions/`) | **GREEN (landed)** | skeleton L1–7 (`MUST NOT live under`); kills reviewer-r3/r4 header landmine on disk |
| 4 | No copy into `.pi/extensions/`; no settings list; no login fire; stream deferred | **GREEN (hold)** | executor `EXT_NO_CURSOR:OK` / `MAILBOX_ONLY:OK`; labrat-r4 park still true pre-land; live extensions mailbox-only this turn |

### Race table (stale-by-land review artifacts)

| Artifact (ts) | Measured | Verdict then | Status now |
|---|---|---|---|
| `gx-labrat-r4.md` (2026-08-25T06:42:15Z) | stub 1782 B sha prefix `2b86938c…` | `FIRE_GATE_IN_SKELETON: STALE`; park/PONG/nkc green | **stale** on FIRE/bodies — gate exists L29–33 |
| `gx-sentinel-r4.md` (~06:43:10Z) | stub sha `2b86938c…` | WARN: `NO_FIRE_GATE_IN_SKELETON`, `HEADER_LANDMINE`; park OK | **stale** on gate/header; **live** on `PI_TUI_NO_FIRE_SCRUB` |
| `gx-reviewer-r4.md` (~06:43Z) | stub | verdict **fail** (bodies high, FIRE blocker, header high) | **stale** — all three remediated by land |
| `gx-connector-r4.md` / mailbox `06:43:30Z` | stub | "bodies NOT landed"; not saturated | **stale** on bodies; **live** on r5 mint-not-automatable |

### Axis scoreboard

| Axis | Dir | Ruling | Why |
|---|---|---|---|
| method-unlock | ↑ | recipe **landed** · empirical mint still **RED** · post-land oracles missing | do not score full green on executor word alone (critic-r4 split) |
| no-kernel-copy | → | GREEN hold | no slurp path prescribed; labrat `NO_KERNEL_COPY_OK` last green pre-land |
| pong-readiness | → | HOLD Token Plan · Cursor red | labrat-r4 `PONG` exit 0; Cursor blocked until r5 mint (+ stream later) |
| cursor-grant | hold | facts GREEN · fire parked · bodies now on disk | recipe executable behind FIRE |
| identity-split / secrets-hygiene | hold | GREEN | oracles last run pre-land; land touched only the skeleton |

### Pre-land park / PONG (transcribed from `gx-labrat-r4.md` — still valid for unload)

```
.pi/extensions/                = gx-teams-mailbox.ts only
.pi/extensions/cursor-oauth.ts ABSENT   EXT_NO_CURSOR:OK
pi --approve -p --no-session --list-models → providers {kimi-coding, openai-codex, qwen-token-plan, xai}; RG_NO_CURSOR: OK
Token Plan PONG → stdout: PONG exit: 0
bash scripts/pi-login-oauth.sh cursor|cursor-agent → refuse exit 2
IDENTITY_SPLIT_OK / NO_KERNEL_COPY_OK / GIT_SECRETS_OK → exit 0
```

## Touches
- `.xbgst/skeletons/cursor-oauth.ts` — Path N bodies + `requireFire()` + header rewrite (1782 B → 7182 B / 245 lines; sha `7d723089…`)
- `.xbgst/evidence/gx-executor-path-n-bodies.md` — executor self-attest (`[xask dry]`; FIRST xask BLOCKED)
- `.xbgst/reports/r4-cursor-oauth-2026-08-25.md` — this audit (scribe; no commit)
- **Unchanged (verified live this turn):** `.pi/extensions/` mailbox-only; park-by-location holds
- **Not landed (open):** `scripts/pi-tui.sh` `env -u PI_CURSOR_OAUTH_FIRE` scrub (sentinel T4 / `PI_TUI_NO_FIRE_SCRUB`)

## Out-of-scope
- git commit / push — handoff: **No commit**; judge has not APPROVED a ship
- Post-land verification pass (labrat/sentinel/reviewer re-run against sha `7d723089…`) — next wave's first move
- E-browser unpark / any login fire — one-mint dated **r5+** (freeze L23); human burnerchrome or `NO_OPEN_BROWSER` paste; not automatable (connector-r4)
- `pi-tui.sh` FIRE-env scrub; optional `!` belt; TUI `/login` bypass of deny script after any re-drop
- `streamSimple` / ConnectRPC — deferred; must not veto the r5 mint (critic-r4)
- Editing `AGENTS.md`, settings, host auth.json; Path P; ambient `CURSOR_*` as pi cred; Path W as method-unlock green

## Findings
**One claim** (obs, certain — live disk + peer timestamps): **Path N bodies landed in the parked skeleton after the entire r4 review wave measured the stub; every r4 RED verdict on bodies/FIRE/header is stale-by-land, and the land itself is executor-self-attested only (no post-land oracle pass).** Quote (xask FIRST this scribe): "Classic review race on stubs: every r4 RED verdict describes a file that no longer exists."

`[CONFLICTS_UNRESOLVED: 3]` CONFLICTS_RELAY (judge is arbiter — scribe does not resolve):

| Conflict | Source A | Source B | Affects |
|---|---|---|---|
| mint calendar | critic-r3 demanded dated **r4** one-mint | r4 freeze slid to **r5+**; critic-r4: "dated-but-moved is still a slide" | governance debt; r5 must not invent new pre-reqs |
| method-unlock scoring | executor: bodies = keep-move done | critic-r4: bodies-without-fire ≠ first-visible-success; unloaded code is invisible | split recipe vs empirical gate |
| FIRE gate value | freeze: env gate preserves E-browser | critic-r4: gate on never-loaded file is a switch with no circuit; sentinel: `pi-tui.sh` won't scrub the env | r5 needs named probe-load path (`-e` or ephemeral settings), never re-drop |

Cited (not dissent):
- Reviewer-r4 landmines closed on disk now: FIRE gate L29–33; header L1–7; expires skew `FIVE_MIN_MS` / contract L12 (`−5m`) — avoids scout paste missing-skew footgun noted in `gx-reviewer-r4.md:45`.
- Park still holds: `.pi/extensions/` = `gx-teams-mailbox.ts` only (obs this turn; executor `EXT_NO_CURSOR:OK`).
- Sentinel T4 scrub gap **still live**: `rg PI_CURSOR_OAUTH_FIRE scripts/pi-tui.sh` → no match (`PI_TUI_NO_FIRE_SCRUB`) — `gx-sentinel-r4.md:129-134`.
- Labrat-r4 pre-land: `FIRE_GATE_IN_SKELETON: STALE` at stub — `.xbgst/evidence/gx-labrat-r4.md:83`.
- Connector mailbox 06:43:30Z: "Path N bodies NOT landed (stubs; FIRE gate freeze-text only)" — stale relative to landed file.

## Links
- Plan: `.xbgst/plan-r0-cursor-oauth-pi.md`
- Freeze r4: `.xbgst/r4-cursor-oauth-freeze.md`
- Executor: `.xbgst/evidence/gx-executor-path-n-bodies.md`
- Skeleton: `.xbgst/skeletons/cursor-oauth.ts`
- Stale-by-land: `.xbgst/evidence/gx-reviewer-r4.md` (fail) · `gx-sentinel-r4.md` · `gx-labrat-r4.md` · `gx-connector-r4.md` · mailbox `gx-connector-r4.jsonl`
- Live critique: `.xbgst/evidence/gx-critic-r4.md`
- Prior report: `.xbgst/reports/r3-cursor-oauth-2026-08-25.md`
- Next: r5 wave-1 = post-land verification against sha `7d723089…` + judge-named one-mint load path; `pi-tui.sh` FIRE scrub; no commit this turn.
