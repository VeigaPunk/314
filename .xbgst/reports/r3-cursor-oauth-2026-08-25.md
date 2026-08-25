# M03-park — Round 3 Cursor OAuth on pi (park + deny + Path P)
**Status:** COMPLETE (r3 keep-moves 1–4) · method-unlock unload **GREEN** · Path N bodies still RED · E-browser parked | **Date:** 2026-08-25 | **Session:** 3
**Role:** gx-scribe-r3-cursor-oauth (filter-exempt; transcribes; does not re-run gates; does **not** commit)
**Planner-gate:** `[planner-gate: advisory, risks-open]`
**Plan:** `.xbgst/plan-r0-cursor-oauth-pi.md` (read-only)
**Freeze:** `.xbgst/r3-cursor-oauth-freeze.md` (operating freeze this round) · `.xbgst/r4-cursor-oauth-freeze.md` (already on disk after distiller; not executed this report)
**Distiller:** `.xbgst/evidence/gx-distiller-r3-cursor-oauth.md` **SYNTHESIS_READY**
**xask FIRST (this scribe):** `xask --provider cursor --model-id kimi-k3-max --gs '6-section r3 report: parked skeleton unloads Path N auto-load.'` — exit 0, not dry. Consult matched the one claim: park by location unloads Path N; bodies still RED.

## Does
Round 3 parked the Path N skeleton by **location**, closing r2's false-green: `.pi/extensions/cursor-oauth.ts` was moved to `.xbgst/skeletons/cursor-oauth.ts` (trusted auto-discovery loads every non-dot `*.ts` under `.pi/extensions/`; settings-omit was never a denylist). `scripts/pi-login-oauth.sh` now refuses `cursor | cursor-agent` with exit 2 before any pane send. `tests/no-kernel-copy-ok.sh` Path P regex gained `\.config[/\\]cursor`, killing the r2 absolute/`$HOME`/bare survivors 5/5. Labrat proved the unload empirically — `pi --provider cursor -p` → `Unknown provider "cursor"` under trusted `--approve` discovery; `--list-models` 32 rows, zero cursor — and Token Plan PONG held. No login fired; no tokens copied; no settings edit.

## Gate
Scribe transcribed executor/labrat/sentinel/reviewer/mutation/distiller `evidence:` blocks; did **not** re-run gates. Freeze items 1–4 green.

### Freeze scoreboard (r3 items 1–4)

| # | Freeze item | Result | Evidence |
|---|---|---|---|
| 1 | Move skeleton → `.xbgst/skeletons/cursor-oauth.ts`; delete from `.pi/extensions/`; no `!`-only fix | **GREEN** | `gx-executor-park-skeleton.md`; `gx-sentinel-r3.md` P1 (`PARK_ABSENT_OK`, sha256 prefix `2b86938c7b325ebfed30`); live disk: `.pi/extensions/` = `gx-teams-mailbox.ts` only |
| 2 | Deny `cursor` / `cursor-agent` in `scripts/pi-login-oauth.sh` | **GREEN** | `gx-executor-login-deny-cursor.md` (exit 2 both providers); `scripts/pi-login-oauth.sh:17-21`; sentinel P3 |
| 3 | Tighten Path P regex abs `$HOME/.config/cursor` + bare `.config/cursor` | **GREEN** | `gx-executor-nkc-abspath.md`; `gx-mutation-tester-r3.md` 5/5 killed, 0 survivors; `tests/no-kernel-copy-ok.sh:34-45` |
| 4 | Labrat: no cursor from project auto-discovery; Token Plan PONG green | **GREEN** | `gx-labrat-r3-noload.md` (`LIST_MODELS_NO_CURSOR` / `TOKEN_PLAN_PONG_OK` / `EXT_NO_CURSOR` / `SKELETON_PRESENT`); reviewer-r3 `Unknown provider "cursor"` under `--approve` |

### Axis scoreboard (distiller r3 snapshot)

| Axis | Dir | Ruling | Why |
|---|---|---|---|
| method-unlock | ↑ | **GREEN unload** · Path N bodies still RED | park closed auto-load false-green; stubs remain |
| no-kernel-copy | ↑ | **GREEN abs Path P** | mutation 5/5; `NO_KERNEL_COPY_OK` |
| pong-readiness | → | **HOLD** Token Plan / Cursor red | first-visible-success needs unpark + mint (+ stream later) |
| cursor-grant | hold | GREEN facts / fire parked | recipe known; E-browser no fire |
| identity-split | hold | GREEN | §3b intact; identity oracle exit 0 |
| secrets-hygiene | hold | GREEN | deny + `GIT_SECRETS_OK` |

### Unload proof (transcribed from `gx-reviewer-r3.md` + `gx-sentinel-r3.md` + `gx-labrat-r3-noload.md`)

```
.pi/extensions/: gx-teams-mailbox.ts only
pi --provider cursor -p                        → Unknown provider "cursor"
pi --approve -p --no-session --list-models     → providers {kimi-coding, openai-codex, qwen-token-plan, xai}; cursor_provider_count=0
pi -ne -e .xbgst/skeletons/cursor-oauth.ts --provider cursor -p → No API key found for cursor  (factory still registers when forced — move is the gate, not the factory)
pi-login-oauth.sh cursor / cursor-agent        → refuse, exit 2
qwen-token-plan PONG                           → PONG exit 0
NO_KERNEL_COPY_OK / IDENTITY_SPLIT_OK / GIT_SECRETS_OK → all exit 0
```

### Token Plan PONG (transcribed from `gx-labrat-r3-noload.md`)

```bash
pi --provider qwen-token-plan --model qwen3.8-max --thinking off -p --no-session -- "Reply with exactly PONG and nothing else."
```
Expected: exact `PONG` exit 0.
Actual:
```
stdout: PONG
exit: 0
TOKEN_PLAN_PONG_OK:    PASS  exit=0 stdout=PONG
```

### Login deny (transcribed from `gx-executor-login-deny-cursor.md`)

```bash
sh scripts/pi-login-oauth.sh cursor; echo $?
# Expected: refuse message; exit 2
```
Actual:
```
pi-login-oauth: refuse cursor (E-browser parked — no /login fire; see .xbgst/r3-cursor-oauth-freeze.md)
2
```
```
pi-login-oauth: refuse cursor-agent (E-browser parked — no /login fire; see .xbgst/r3-cursor-oauth-freeze.md)
2
```

### Path P abs (transcribed from `gx-executor-nkc-abspath.md` + `gx-mutation-tester-r3.md`)

```bash
bash tests/no-kernel-copy-ok.sh
```
Expected: `NO_KERNEL_COPY_OK` EXIT:0; abs/`$HOME`/bare fixtures PASS.
Actual (executor): last line `NO_KERNEL_COPY_OK` EXIT:0; mutation plants n8/n8c/n8home/n8bare/n8dummy **KILLED** on product; **SURVIVED** on old `~/` regex.

Mechanism (obs, certain): `discoverAndLoadExtensions` scans `cwd/.pi/extensions/`, `~/.pi/agent/extensions/`, explicit `-e` only — `loader.js:624-646`, `package-manager.js:1989-1990`. `.xbgst/skeletons/` is outside all discover roots.

## Touches
Scribe wrote **only** this report. Product files below landed by Round 3 peers.

### Round 3 product (freeze items 1–4)
- `.xbgst/skeletons/cursor-oauth.ts` — Path N skeleton (parked; login/refresh throw `E-browser not unparked`; streamSimple throws `E-cursor-stream deferred`)
- `.pi/extensions/` — `cursor-oauth.ts` **deleted**; mailbox-only
- `scripts/pi-login-oauth.sh:17-21` — `cursor | cursor-agent` deny arm
- `tests/no-kernel-copy-ok.sh:34-45` — `PATH_P_RE` += `\.config[/\\]cursor`; three new abs/`$HOME`/bare fixtures
- `.pi/settings.json` — **unchanged** (`extensions: ["./extensions/gx-teams-mailbox.ts"]`)

### Observe / review / distill (this round)
- `.xbgst/evidence/gx-executor-park-skeleton.md` / `gx-executor-login-deny-cursor.md` / `gx-executor-nkc-abspath.md`
- `.xbgst/evidence/gx-labrat-r3-noload.md` — unload + PONG + oracles
- `.xbgst/evidence/gx-sentinel-r3.md` — P1–P4 live proofs; residual WARN
- `.xbgst/evidence/gx-reviewer-r3.md` — empirical unload oracle; doctrine landmine
- `.xbgst/evidence/gx-mutation-tester-r3.md` — abs Path P 5/5 kill; regression mutant re-opens gap without `\.config`
- `.xbgst/evidence/gx-connector-r3.md` — next keep-move = Path N bodies while parked
- `.xbgst/evidence/gx-critic-r3.md` — dated-exit demand (answered by r4 freeze text)
- `.xbgst/evidence/gx-distiller-r3-cursor-oauth.md` — SYNTHESIS_READY; one claim + CONFLICTS

### Host (out of git; keys-only, no values) — from sentinel r3
- `~/.pi/agent/auth.json` 0600 4627 B — keys `kimi-coding` / `openai-codex` / `qwen-token-plan` / `xai`; **no** `cursor`; sha12 `b8ae67b23279`
- `~/.config/cursor/auth.json` 0600 875 B — keys **only** `{accessToken, refreshToken}`; sha12 `4a90a10c040b`; disjoint ino/sha
- ambient `CURSOR_AUTH_TOKEN` / `CURSOR_API_KEY` unset

**Not touched this round:** `AGENTS.md`, `.pi/settings.json`, host `auth.json`, `cursor-agent login`, `origin auth login`, `pi /login`, skeleton stub bodies.

## Out-of-scope
- **git commit / push** — judge has not APPROVED a ship (1:1:1 deviation: report without commit, explicit)
- Path N bodies (`loginCursor` / `refreshCursorToken`) — r4 freeze scope; skeleton stays parked
- E-browser unpark / any login fire (r4 freeze dates one-mint unpark **r5+**, after bodies exist and auto-load stays red)
- Skeleton header rewrite (reviewer-r3 severity-high landmine; r4 freeze owns it)
- `!**/cursor-oauth.ts` settings belt (additive option; must not replace MOVE)
- Editing `AGENTS.md` / listing cursor in settings / host `auth.json` mutation
- Re-running executor gates (scribe transcribes); mailbox JSONL; plan/freeze text amendments (judge owns)

## Findings
**One claim** (distiller-r3, certain, multi-source): **moving `cursor-oauth.ts` out of `.pi/extensions/` into `.xbgst/skeletons/` unloads Path N from project auto-discovery; r3 freeze moves 1–4 all landed.** Unload gate is **filesystem location**, not settings-omit. Quote: distiller L14–16.

`[CONFLICTS_UNRESOLVED: 4]` CONFLICTS_RELAY (verbatim from `gx-distiller-r3-cursor-oauth.md` L67–72; judge is arbiter — scribe does not resolve):

| Conflict | Source A | Source B | Affects |
|---|---|---|---|
| **next keep-move order** | connector-r3 + this xask: implement Path N bodies **while unloaded**, E-browser last | critic-r3: do not mint in r3, but **date r4 unpark now** in freeze text | method-unlock calendar; judge owns freeze wording |
| unload oracle | labrat/connector: list-models no cursor + auth-check `provider_not_found` as supporting | reviewer: auth-check is **false** unload oracle (never loads extensions); gate = `Unknown provider` + file absent | labrat gates must not false-green a restored auto-load |
| method-unlock green? | freeze/labrat: actually-unloaded ↑ | connector/simplifier risk: unload ≠ Path N bodies complete | do not score method-unlock fully GREEN on park alone |
| TUI `/login` coverage | deny covers `pi-login-oauth.sh` only | reviewer: `pi-send` / typed `/login` bypass deny after re-arm | latent after re-drop; not live today |

Cited (not dissent):

- Park landed: `.pi/extensions/` mailbox-only; skeleton present 1782 B; `rg cursor-oauth .pi/` no match — `gx-executor-park-skeleton.md`; `gx-sentinel-r3.md` P1; live disk this turn (obs, certain).
- Empirical unload: `Unknown provider "cursor"` under trusted `--approve`; forced `-e` load still registers (`No API key found`) — `gx-reviewer-r3.md:34`, L62–76.
- Deny exit 2 both spellings — `scripts/pi-login-oauth.sh:17-21`; `gx-executor-login-deny-cursor.md:29-37`.
- Path P `\.config[/\\]cursor` kills `/tmp`, `/home/vgpnk`, `/home/dummy`, `$HOME`, bare forms; old `~/` regex survived all five abs plants — `gx-mutation-tester-r3.md:50-60`.
- Skeleton header still teaches r2 false-green (`Unloaded: do not list in settings.json` at `.xbgst/skeletons/cursor-oauth.ts:2`) — `gx-reviewer-r3.md:38` severity **high**; next `mv` back re-arms Path N silently.
- Residual vectors (not auto today): drop into `~/.pi/agent/extensions/` (global auto-discovery live, `omarchy-system-theme.ts` only today); plain-path settings / `-e` at the skeleton; no `!` belt — `gx-sentinel-r3.md`; `gx-reviewer-r3.md:39-40`.
- Token Plan exact `PONG` exit 0 post-park — `gx-labrat-r3-noload.md:41-45`; `gx-reviewer-r3.md:36`.
- Host pi keys four, no cursor slot; pairwise ino/sha distinct; ambient `CURSOR_*` unset — `gx-sentinel-r3.md` P4.
- Hangar FIRST stays `xask --provider cursor --model-id kimi-k3-max --gs` (E-agents-cursor). Do not edit AGENTS.md until M_final.
- r4 freeze (post-distiller text): implement bodies in the **parked** skeleton, `PI_CURSOR_OAUTH_FIRE=1` gate, header rewrite, one-mint unpark dated **r5+** — `.xbgst/r4-cursor-oauth-freeze.md:8-23`. Not claimed done by this scribe.

Rejected alternatives (not re-litigated): settings-omit as unload; `!`-only park; `pi auth check` as unload gate; list-models absence as method-unlock green; same-wave mint (reopens auto-load blast); unparking a throw-stub (theater); Path P / ambient `CURSOR_*` as pi cred.

## Links
- Plan: `.xbgst/plan-r0-cursor-oauth-pi.md`
- Freeze r3: `.xbgst/r3-cursor-oauth-freeze.md` · Freeze r4 (bodies next, still parked): `.xbgst/r4-cursor-oauth-freeze.md`
- Distiller: `.xbgst/evidence/gx-distiller-r3-cursor-oauth.md`
- Sentinel: `.xbgst/evidence/gx-sentinel-r3.md` · Reviewer: `.xbgst/evidence/gx-reviewer-r3.md` · Labrat: `.xbgst/evidence/gx-labrat-r3-noload.md`
- Mutation: `.xbgst/evidence/gx-mutation-tester-r3.md` · Connector: `.xbgst/evidence/gx-connector-r3.md` · Critic: `.xbgst/evidence/gx-critic-r3.md`
- Prior reports: `.xbgst/reports/r1-cursor-oauth-2026-08-25.md`, `.xbgst/reports/r2-cursor-oauth-2026-08-25.md`
- Next: r4 — Path N bodies in parked skeleton + header rewrite (judge APPROVE gate); E-browser one-mint unpark r5+; no commit this turn.
