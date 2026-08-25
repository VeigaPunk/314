# M02-track — Round 5 Cursor OAuth on pi (Path N bodies confirmed post-race)
**Status:** COMPLETE (post-land verification GREEN on bodies/park/PONG) · residuals abort-signal + FIRE scrub dated **r6** · E-browser parked | **Date:** 2026-08-25 | **Session:** 5
**Role:** gx-scribe-r5-cursor-oauth (filter-exempt; transcribes; does not re-run gates; does **not** commit)
**Planner-gate:** `[planner-gate: advisory, risks-open]`
**Plan:** `.xbgst/plan-r0-cursor-oauth-pi.md` (read-only)
**Freeze:** `.xbgst/r4-cursor-oauth-freeze.md` (still binding — **no** `r5-cursor-oauth-freeze.md` on disk)
**Distiller:** none this wave (r3 distiller last SYNTHESIS_READY)
**xask FIRST (this scribe):** `xask --provider cursor --model-id kimi-k3-max --gs '6-section r5 report: Path N bodies confirmed; remaining automatable is abort signal and FIRE scrub.'` — exit 0, not dry. Consult matched the one claim against sha `7d723089…`: bodies confirmed; remaining automatable is abort signal and FIRE scrub.

## Does
Round 5 closed the r4 review-race: labrat-r5 / sentinel-r5 / reviewer-r5 re-walked the **landed** parked skeleton (245 lines / sha256 `7d723089c57ac778af98dfcdb919f511d017e52a83f823fbcb4675014418f304` at wave-close) and confirmed Path N bodies against the poll contract. r4 RED verdicts on bodies/FIRE/header (measured against the 1782 B stub) are **stale**. All five contract targets PASS: 404 continues, 200-missing-keys aborts, `expires = jwt.exp*1000 − 5m`, `requireFire()` unless `PI_CURSOR_OAUTH_FIRE=1`, no kernel slurp. Park holds (mailbox-only extensions; settings lists no skeleton; `Unknown provider "cursor"`). Token Plan PONG green; `IDENTITY_SPLIT_OK` / `NO_KERNEL_COPY_OK` / `GIT_SECRETS_OK` green; login driver still refuses `cursor`/`cursor-agent` exit 2; FIRE left unset. **No login fired; no tokens copied; no commit.** Remaining automatable at r5 close is exactly two keep-moves, dated **r6**: thread `callbacks.signal` at `loginCursor` `:173`, and `env -u PI_CURSOR_OAUTH_FIRE` in `scripts/pi-tui.sh`.

## Gate
Scribe transcribed labrat-r5 / reviewer-r5 / sentinel-r5 evidence; did **not** re-run pi gates.

### Labrat-r5 gate summary (paste verbatim from `gx-labrat-r5.md`)

```
FIRE_GATE_IN_SKELETON: PASS  requireFire + PI_CURSOR_OAUTH_FIRE !== "1" → throw
POLL_BODY:             PASS  auth/poll
REFRESH_BODY:          PASS  oauth/token
LOGIN_DEEP_CONTROL:    PASS  loginDeepControl URL
EXT_NO_CURSOR:         PASS
SKELETON_245:          PASS  wc -l = 245
SETTINGS_NO_CURSOR:    PASS
TOKEN_PLAN_PONG_OK:    PASS  exit=0 stdout=PONG
IDENTITY_SPLIT_OK:     PASS  exit=0
NO_KERNEL_COPY_OK:     PASS  exit=0
GIT_SECRETS_OK:        PASS  exit=0
LOGIN_REFUSE_CURSOR:   PASS  exit=2 (FIRE unset)
PI_CURSOR_OAUTH_FIRE:  UNSET (honored — never set to 1)
```

### Token Plan PONG (paste verbatim from `gx-labrat-r5.md`)

```bash
env -u CURSOR_AUTH_TOKEN -u CURSOR_API_KEY -u PI_CURSOR_OAUTH_FIRE \
  pi --provider qwen-token-plan --model qwen3.8-max --thinking off -p --no-session -- \
  "Reply with exactly PONG and nothing else."
stdout: PONG
exit: 0
```

Expected: `PONG` / exit 0; 12/12 labrat lines PASS; FIRE unset.
Actual: as pasted (labrat-r5).

### Reviewer-r5 contract (paste verbatim from `gx-reviewer-r5.md` Proof)

```
.xbgst/skeletons/cursor-oauth.ts          245 lines; bodies landed
:102-103  404 → consecutiveErrors=0; no return/json
:138-145  missing keys → throw Login failed → catch rethrow (not consecutive++)
:54-66    expires = exp*1000 - FIVE_MIN_MS
:29-33,:164,:185  requireFire / PI_CURSOR_OAUTH_FIRE !== "1"
:173      pollForTokens(uuid, verifier)  // signal dropped
pi-ai extension-oauth-types.d.ts:36       signal?: AbortSignal
provider-composer.js:148                  signal: callbacks.signal
.pi/extensions/                           gx-teams-mailbox.ts only
.pi/settings.json:20                      extensions: [mailbox only]
scripts/pi-tui.sh:69-70                   no -u PI_CURSOR_OAUTH_FIRE
```

Expected (r5 close): five contract targets PASS; abort-signal MISS; FIRE-scrub MISS.
Actual: reviewer-r5 verdict **concerns** (not fail). Quote: "r4 stub gaps closed (bodies+FIRE+header+park). … ONE blow-up: loginCursor drops callbacks.signal at :173".

### Freeze scoreboard (r4 keep-moves, now peer-confirmed)

| # | Freeze item | Result | Evidence |
|---|---|---|---|
| 1 | Implement `loginCursor` / `refreshCursorToken` from poll contract in parked skeleton | **GREEN (confirmed)** | labrat-r5 `POLL_BODY`/`REFRESH_BODY`/`LOGIN_DEEP_CONTROL` PASS; reviewer-r5 404/missing-keys/expires PASS |
| 2 | Default throw unless `PI_CURSOR_OAUTH_FIRE=1` | **GREEN (confirmed)** | labrat-r5 `FIRE_GATE_IN_SKELETON: PASS`; `requireFire()` `:29-33` called `:164`/`:185` |
| 3 | Header rewrite (settings-omit ≠ unload; MUST live outside `.pi/extensions/`) | **GREEN (confirmed)** | sentinel-r5 P3 "header landmine (r4) CLOSED"; skeleton L1–7 |
| 4 | No copy into `.pi/extensions/`; no settings list; no login fire; stream deferred | **GREEN (hold)** | labrat-r5 `EXT_NO_CURSOR`/`SETTINGS_NO_CURSOR`/`LOGIN_REFUSE_CURSOR`; sentinel-r5 `PARK_ABSENT_OK`; stream `:241-243` |

### Axis scoreboard (r5 close)

| Axis | Dir | Ruling | Why |
|---|---|---|---|
| method-unlock | ↑ | recipe+park **GREEN** · abort wire **RED** before safe unpark · empirical mint still **RED** | reviewer-r5 concerns; critic-r5: stop-fire ≠ stop-dating |
| no-kernel-copy | → | GREEN hold | sentinel-r5 `CODE_HITS=0`; labrat `NO_KERNEL_COPY_OK` |
| pong-readiness | → | HOLD Token Plan · Cursor red | labrat-r5 `TOKEN_PLAN_PONG_OK`; stream deferred |
| cursor-grant | hold | facts GREEN · fire parked · bodies confirmed | recipe executable behind FIRE |
| secrets-hygiene | ↑ WARN | TUI FIRE scrub open at r5 close | sentinel-r5 T4; reviewer-r5 `:69-70` |
| identity-split | hold | GREEN | labrat `IDENTITY_SPLIT_OK` |

## Touches
- `.xbgst/reports/r5-cursor-oauth-2026-08-25.md` — this audit (scribe; no commit)
- **Unchanged this 1:1:1 (product):** `.xbgst/skeletons/cursor-oauth.ts` bodies confirmed at sha `7d723089…` (r4 land; r5 verified, did not re-edit)
- **Unchanged (park):** `.pi/extensions/` = `gx-teams-mailbox.ts` only; settings mailbox-only
- **Open at r5 close (dated r6):** `loginCursor` `:173` `pollForTokens(uuid, verifier)` — no `callbacks.signal`; `scripts/pi-tui.sh` no `-u PI_CURSOR_OAUTH_FIRE`

## Out-of-scope
- git commit / push — handoff: **No commit**; judge has not APPROVED a ship
- r6 keep-moves (abort-signal wire + `pi-tui.sh` FIRE scrub) — this report names them; it does **not** claim them. `gx-executor-r6.md` / `gx-reviewer-r6.md` already exist (reviewer-r6 raced the r6 land the same way r4 raced stubs) — judge owns r6 attestation
- Endpoint-env scrub (`CURSOR_API_BASE_URL` / `CURSOR_API_ENDPOINT` / `CURSOR_WEBSITE_URL`) — sentinel/reviewer prefer; executor-r6 explicitly left them out
- E-browser one-mint unpark (human burnerchrome / `NO_OPEN_BROWSER` paste) — judge-gated; needs r5 freeze naming load path (`pi -e` or ephemeral settings, never re-drop into `.pi/extensions/`)
- `streamSimple` / ConnectRPC implementation (and connector's map-only RE) — deferred; must not veto the mint
- Distiller-r4 / r5 synthesis — still absent
- Editing `AGENTS.md`, settings, host auth.json; Path P; Hangar wrap as method-unlock green

## Findings
**One claim** (obs, certain — r5 evidence + r4 race table): **Path N bodies are confirmed landed and contract-correct after the r4 review wave measured the stub; remaining automatable at r5 close is abort-signal wire + FIRE scrub (r6).** Quote (xask FIRST this scribe): "Path N bodies are confirmed landed and correct against the poll contract; the remaining *automatable* frontier is exactly two moves — thread the abort signal at `:173` and scrub `PI_CURSOR_OAUTH_FIRE` in `pi-tui.sh`."

`[CONFLICTS_UNRESOLVED: 4]` CONFLICTS_RELAY (judge is arbiter — scribe does not resolve):

| Conflict | Source A | Source B | Affects |
|---|---|---|---|
| mint calendar | r4 freeze L23: E-browser **r5+** after bodies+auto-load-red (both now green) | critic-r5: "Stop firing this activation — do not stop dating the mint door"; `r5-cursor-oauth-freeze.md` **ABSENT**; judge mailbox zero APPROVE | governance; r6 must not invent new mint pre-reqs |
| automatable remainder | reviewer-r5 / this directive: abort signal + FIRE scrub | connector-r5: re-verify + FIRE + ConnectRPC map + distiller-r4; critic-r5 closed list: FIRE scrub + named load path + mailbox judge (**no** abort in list) | r6 scope |
| expires double-buffer | freeze/contract: persist `jwt.exp*1000 − 5m` | reviewer-r5: pi `resolveStoredOAuth` already `expiresSoon = now+5m`; skeleton+pi = up to 10 min early vs scout plain `exp*1000` | freeze pick (low; ~59d token) |
| re-verify saturation | connector-r5: "no post-bodies re-verification wave has run" | labrat-r5 12/12 PASS; sentinel-r5 park/slurp INFO; reviewer-r5 concerns on landed 245-line file | whether r5 freeze may cite r4 stub-era oracles |

Cited (not dissent):
- r4 race closed: labrat-r4 `FIRE_GATE_IN_SKELETON: STALE` vs labrat-r5 `FIRE_GATE_IN_SKELETON: PASS` — `.xbgst/evidence/gx-labrat-r5.md:80`.
- Reviewer-r5 one blow-up: "`loginCursor` never threads `callbacks.signal` into `pollForTokens`" — `.xbgst/evidence/gx-reviewer-r5.md:56-58`; mailbox `gx-reviewer-r5.jsonl` verdict **concerns**.
- Sentinel-r5 T4: "`pi-tui.sh` still does not scrub `PI_CURSOR_OAUTH_FIRE`" — `.xbgst/evidence/gx-sentinel-r5.md:143-148`.
- Critic-r5 split ruling: unpark **this** activation **No**; stop campaign at parked bodies **No** — `.xbgst/evidence/gx-critic-r5.md:192-199`.
- Connector-r5: "remaining ≠ only human mint + ConnectRPC"; "Exactly one human move: Deep Control mint" — `.xbgst/mailbox/gx-connector-r5.jsonl`.
- Park/slurp positive proof: sentinel-r5 "Nothing in the pi substrate auto-loads or slurps cursor tokens after the Path N bodies landed." — `.xbgst/evidence/gx-sentinel-r5.md:49`.
- Live disk **this scribe turn** (obs, not an r5 gate): skeleton sha `2742d8ea…` / 7200 B with `pollForTokens(uuid, verifier, callbacks.signal)` at `:173`; `scripts/pi-tui.sh:71` `-u PI_CURSOR_OAUTH_FIRE`. Matches `gx-executor-r6.md` Green `SIGNAL_WIRE:OK` / `FIRE_SCRUB:OK`. Reviewer-r6 (mailbox `06:52:59Z`) still scored sha `7d723089…` **fail** — same race class as r4; **out of this 1:1:1**.

## Links
- Plan: `.xbgst/plan-r0-cursor-oauth-pi.md`
- Freeze r4 (still binding): `.xbgst/r4-cursor-oauth-freeze.md`
- Prior report: `.xbgst/reports/r4-cursor-oauth-2026-08-25.md`
- Confirmation: `.xbgst/evidence/gx-labrat-r5.md` · `gx-sentinel-r5.md` · `gx-reviewer-r5.md`
- Critique: `.xbgst/evidence/gx-critic-r5.md`
- Connector: `.xbgst/evidence/gx-connector-r5.md`
- r4 land (self-attest): `.xbgst/evidence/gx-executor-path-n-bodies.md`
- Skeleton: `.xbgst/skeletons/cursor-oauth.ts`
- Wrapper: `scripts/pi-tui.sh`
- Mailbox: `.xbgst/mailbox/the-judge.jsonl` (no APPROVE) · `gx-reviewer-r5.jsonl` · `gx-connector-r5.jsonl`
- Next: r6 abort-signal + FIRE scrub (then judge-named one-mint load path); no commit this turn.
