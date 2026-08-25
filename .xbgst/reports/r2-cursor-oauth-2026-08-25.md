# M02-harden — Round 2 Cursor OAuth on pi (hardening + skeleton)
**Status:** COMPLETE (hardening keep-moves) · method-unlock RED (auto-load) · M02 Path N BLOCKED | **Date:** 2026-08-25 | **Session:** 2
**Role:** gx-scribe-r2-cursor-oauth (filter-exempt; transcribes; does not re-run gates; does **not** commit)
**Planner-gate:** `[planner-gate: advisory, risks-open]`
**Plan:** `.xbgst/plan-r0-cursor-oauth-pi.md` (read-only)
**Freeze:** `.xbgst/r2-cursor-oauth-freeze.md` (operating freeze this round) · `.xbgst/r3-cursor-oauth-freeze.md` (park text after distiller; not claimed as this report's work)
**Distiller:** `.xbgst/evidence/gx-distiller-r2-cursor-oauth.md` **SYNTHESIS_READY**
**xask FIRST (this scribe):** `xask --provider cursor --model-id kimi-k3-max --gs '6-section r2 report: hardening green; cursor-oauth.ts auto-loads despite settings omit.'` — exit 0, not dry. Consult matched the one claim: hardening oracles green; omit-from-settings ≠ unload.

## Does
Round 2 landed the four hardening keep-moves (identity §3b cursor/origin-cli kernels, `pi-tui.sh` CURSOR unsets, `tests/no-kernel-copy-ok.sh`, gitignore `models.json`/`oauth-last-*`) and a Path N skeleton at `.pi/extensions/cursor-oauth.ts`, and produced the round's load-bearing discovery: **omitting `cursor-oauth.ts` from `.pi/settings.json` does not unload it** — pi 0.84.3 auto-discovers every non-dot `*.ts` under `.pi/extensions/` on a trusted project and runs `registerProvider("cursor", …)`. No login fired; no tokens copied; Token Plan PONG held.

## Gate
Scribe transcribed executor/labrat/sentinel/reviewer/distiller `evidence:` blocks; did **not** re-run gates. Freeze items 1–4 green; item 5 letter-compliant / runtime unload **FALSE**.

### Freeze scoreboard (r2 items 1–5)

| # | Freeze item | Result | Evidence |
|---|---|---|---|
| 1 | Identity-split names `~/.config/cursor` + `~/.config/origin-cli` | **GREEN** §3b | `gx-labrat-r2-oracles.md` 44 PASS / 1 SKIP / 0 FAIL → `IDENTITY_SPLIT_OK`; `gx-sentinel-r2.md` L218–224 |
| 2 | `scripts/pi-tui.sh` `env -u CURSOR_AUTH_TOKEN -u CURSOR_API_KEY` | **PARTIAL** — TUI lane only, 2 of N `CURSOR_*` names | `scripts/pi-tui.sh:69-70` via `gx-reviewer-r2.md:30`; `gx-sentinel-r2.md` P3 / L163–171 |
| 3 | `tests/no-kernel-copy-ok.sh` | **GREEN** canary | `gx-sentinel-r2.md` L179–185 → `NO_KERNEL_COPY_OK` exit 0; fixtures reject whole-file/nested/reshape/Path P/seconds-expires |
| 4 | gitignore `models.json` / `oauth-last-*` after `!.xbgst/**` | **GREEN** | `gx-labrat-r2-oracles.md` → `GIT_SECRETS_OK` exit 0; `.gitignore:49-52` via reviewer |
| 5 | Tracked skeleton, login throws, **not referenced** from settings | settings text **honored**; runtime unload **FALSE** | `gx-reviewer-r2.md:44-52` empirical LOADED; distiller one claim |

### Axis scoreboard (distiller r2 snapshot)

| # | Axis | Dir | Ruling | Evidence |
|---|---|---|---|---|
| 1 | oauth-map | hold | **GREEN** | M01 map intact; no bundled `cursor` KnownProvider — `gx-labrat-m01-gate-r2.md`; distiller L39 |
| 2 | cursor-grant | hold | **GREEN facts / fire parked** | grant recipe known; E-browser no fire — freeze r2 E-browser |
| 3 | origin-exposed | hold | **GREEN** | Rosetta only; `credentials.json` absent — `gx-sentinel-r2.md` L62 |
| 4 | no-kernel-copy | ↑ | **GREEN canary** | `NO_KERNEL_COPY_OK`; no `cursor` key in pi auth — sentinel/labrat |
| 5 | method-unlock | ↓ | **RED on skeleton-not-loaded** | auto-load proven — distiller L43; reviewer L26–27 |
| 6 | identity-split | ↑ | **GREEN §3b** | named kernels + `-ef` — labrat 44 PASS |
| 7 | secrets-hygiene | ↑ | **GREEN ignore holes** | models.json / oauth-last-* — `GIT_SECRETS_OK` |
| 8 | pong-readiness | → | **HOLD** Token Plan / Cursor still red | labrat exact `PONG`; Cursor method still parked |

### Primary oracles (transcribed from `gx-labrat-r2-oracles.md`)

```bash
/usr/bin/bash tests/git-secrets-ok.sh
/usr/bin/bash tests/identity-split-ok.sh
# plus sibling: bash tests/no-kernel-copy-ok.sh  (sentinel/connector)
```

Expected: `GIT_SECRETS_OK` exit 0; `IDENTITY_SPLIT_OK` exit 0; `NO_KERNEL_COPY_OK` exit 0.
Actual (labrat 06:11–06:13Z; NKC from sentinel):

```
/usr/bin/bash tests/git-secrets-ok.sh
# stdout: GIT_SECRETS_OK
# exit=0

/usr/bin/bash tests/identity-split-ok.sh
# last line: IDENTITY_SPLIT_OK
# exit=0
# tally: 44 PASS, 1 SKIP (hardlink plant, cross-fs), 0 FAIL

bash tests/no-kernel-copy-ok.sh
# → NO_KERNEL_COPY_OK exit 0
# (gx-sentinel-r2.md L179 / L223)
```

### Token Plan PONG (transcribed from `gx-labrat-r2-oracles.md` L56–71)

```bash
pi --provider qwen-token-plan --model qwen3.8-max --thinking off -p --no-session -- "Reply with exactly PONG and nothing else."
```

Expected: exact `PONG` exit 0.
Actual:

```
utc_start: 2026-08-25T06:13:33Z
utc_end:   2026-08-25T06:13:37Z
stdout:    PONG
duration_s=3.895
pong_exit=0
MATCH:exact-PONG
```

### Auto-load CRIT (transcribed from `gx-reviewer-r2.md` L44–52; mechanism `gx-sentinel-r2.md` L82–99)

Empirical (no `/login`, no token values):

```
trusted true
settings.extensions = ["./extensions/gx-teams-mailbox.ts"]
LOADED .../.pi/extensions/gx-teams-mailbox.ts
LOADED .../.pi/extensions/cursor-oauth.ts
LOADED ~/.pi/agent/extensions/omarchy-system-theme.ts
pendingProviders [ 'cursor' ]
validate cursor OK
```

Mechanism (pi 0.84.3): `package-manager.js:1988-1990` `collectAutoExtensionEntries` on trusted project; `:516-535` `isEnabledByOverrides` defaults `enabled=true` — only `!`/`+`/`-` patterns gate. Plain settings paths are **extra-path + override**, not a denylist. Distiller one claim (certain): **omit from settings ≠ unload.**

### Skeleton contract (transcribed from `gx-executor-cursor-ext-skeleton.md`)

```
CURSOR_OAUTH_FILE_OK
17:const E_BROWSER_PARKED = "E-browser not unparked";
20:throw new Error(E_BROWSER_PARKED);
53:throw new Error("E-cursor-stream deferred");
FIELD_SCAN_OK   (no apiKey: / CURSOR_AUTH_TOKEN / CURSOR_API_KEY / !cat / !jq / accessToken)
['./extensions/gx-teams-mailbox.ts']
SETTINGS_UNCHANGED_OK
SETTINGS_NO_CURSOR_OK
…

jiti harness:
PASS login: E-browser not unparked
PASS refresh: E-browser not unparked
PASS streamSimple: E-cursor-stream deferred
PASS registerProvider:cursor
ALL_PASS
```

Executor titled the drop “unloaded”; reviewer/sentinel/connector/distiller/xask collapse that as **false premise** on the same auto-load claim.

## Touches
Scribe wrote **only** this report. Product files below were landed by Round 2 peers (not rewritten here).

### This artifact (scribe)
- `.xbgst/reports/r2-cursor-oauth-2026-08-25.md` — this audit

### Round 2 product (freeze items 1–5)
- `tests/identity-split-ok.sh` — §3b cursor + origin-cli kernels named; `-ef` guards
- `scripts/pi-tui.sh` — `env -u CURSOR_AUTH_TOKEN -u CURSOR_API_KEY` (L69–70)
- `tests/no-kernel-copy-ok.sh` — new hash/shape/Path P/ms-expires oracle → `NO_KERNEL_COPY_OK`
- `tests/git-secrets-ok.sh` / `.gitignore:49-52` — `models.json` / `oauth-last-*` after `!.xbgst/**`
- `.pi/extensions/cursor-oauth.ts` — Path N skeleton (r2 placement); login/refresh/stream stubs throw; **not** listed in settings
- `.pi/settings.json` — **unchanged** extensions mailbox-only (`./extensions/gx-teams-mailbox.ts`)

### Observe / review / distill (this round)
- `.xbgst/evidence/gx-executor-cursor-ext-skeleton.md` — skeleton write + harness
- `.xbgst/evidence/gx-executor-tui-env-scrub.md` / related tui scrub evidence
- `.xbgst/evidence/gx-executor-settings-r2.md` / gitignore-r2 peers as applicable
- `.xbgst/evidence/gx-labrat-r2-oracles.md` — identity / git-secrets / Token Plan PONG
- `.xbgst/evidence/gx-labrat-m01-gate-r2.md` — M01 dry still green (stale only-qwen assert skipped)
- `.xbgst/evidence/gx-sentinel-r2.md` — CRIT auto-load; NKC/GIT/IDENTITY live; scrub PARTIAL
- `.xbgst/evidence/gx-reviewer-r2.md` — empirical LOADED + pendingProviders; verdict fail on unload
- `.xbgst/evidence/gx-connector-r2.md` — Pattern 1 auto-discovery; list-models ≠ unload
- `.xbgst/evidence/gx-simplifier-r2.md` — `PASS_SETTINGS_UNLOADED` / `PASS_NO_CURSOR_PROVIDER_ROW` (true-but-misleading)
- `.xbgst/evidence/gx-critic-r2.md` — method-unlock stall until login fire / unload fix
- `.xbgst/evidence/gx-mutation-tester-r2.md` — keep auth.json `-ef`
- `.xbgst/evidence/gx-distiller-r2-cursor-oauth.md` — SYNTHESIS_READY; one claim + CONFLICTS

### Host (out of git; keys-only, no values) — from sentinel r2
- `~/.pi/agent/auth.json` 0600 — keys `kimi-coding` / `openai-codex` / `qwen-token-plan` / `xai`; **no** `cursor`; sha12 `c052730b7035`
- `~/.config/cursor/auth.json` 0600 — keys **only** `{accessToken, refreshToken}`; sha12 `4a90a10c040b`
- `~/.config/origin-cli/credentials.json` — **ABSENT**

**Not touched this round:** `AGENTS.md`, `.pi/settings.json` extensions pin, host `auth.json` mutation, `cursor-agent login`, `origin auth login`, `pi /login`.

**Post-round disk note (not this milestone's Does):** at scribe time, r3 park already visible — `.pi/extensions/` holds only `gx-teams-mailbox.ts`; skeleton at `.xbgst/skeletons/cursor-oauth.ts`. Report documents Round 2 as executed; r3 freeze owns the move.

## Out-of-scope
- **git commit / push** — judge has not APPROVED a ship (1:1:1 deviation: report without commit, explicit)
- M02 provider implementation / login fire / wrap PONG / Path P / kernel-copy (E-browser / E-cursor-stream / E-kernel-copy)
- Editing `AGENTS.md` / listing cursor in settings / writing host `auth.json`
- Firing `pi /login`, `cursor-agent login`, or `origin auth login`
- Claiming Round 3 park/deny/regex as this report's product (r3 freeze text exists; work is next)
- Re-running executor gates (scribe transcribes)
- Writing mailbox JSONL (scope = this report file only)
- Amending plan text (judge owns plan / freeze revisions)
- Resolving CONFLICTS_RELAY (judge is arbiter)

## Findings
**One claim** (distiller-r2, certain, multi-source): **omitting `cursor-oauth.ts` from settings does not prevent auto-load.** Unload requires `"!**/cursor-oauth.ts"` (or equivalent), moving the file out of `.pi/extensions/`, or a factory early-return that never calls `registerProvider`. Freeze letter “not referenced from settings” is **not** a load gate. Quote: distiller L14–18.

CONFLICTS_RELAY (verbatim table from `.xbgst/evidence/gx-distiller-r2-cursor-oauth.md` L71–76; judge is arbiter — scribe does not resolve):

| Conflict | Source A | Source B | Affects |
|---|---|---|---|
| **auto-load vs unloaded** | reviewer-r2 + sentinel-r2 + connector-r2 + xask: **AUTO-LOADS** via `collectAutoExtensionEntries`; settings omit is extra-path not denylist | simplifier-r2 `PASS_SETTINGS_UNLOADED` + executor-cursor-ext-skeleton title “unloaded” + freeze axis “skeleton-not-loaded ↑” | **method-unlock** observable is **false green**; judge must treat unload as open debt (add `!` / move / factory no-op) |
| freeze letter vs intent | freeze: “must not be listed / not referenced” | unload intent requires `!` which **names** the file in settings | E-browser park wording; prefer factory no-op if letter must stay “not listed as enabled” |
| list-models no cursor row | simplifier `PASS_NO_CURSOR_PROVIDER_ROW` | reviewer: `pendingProviders=['cursor']` /login registered | catalog absence ≠ unload |
| Path P regex / absolute `$HOME/.config/cursor` | mutation-tester-r2: keep auth.json `-ef` | handoff: Path P regex may miss absolute HOME paths | no-kernel-copy oracle hardening (do not drop `-ef`) |
| first-visible-success | critic: still red until login fire | freeze: pong-readiness hold on Token Plan | do not call Cursor PONG green on qwen hold |

Cited (not dissent):

- Identity §3b green: 44 PASS / 1 SKIP / 0 FAIL → `IDENTITY_SPLIT_OK` — `gx-labrat-r2-oracles.md:40-48`.
- `GIT_SECRETS_OK` exit 0 after models.json / oauth-last-* ignore — `gx-labrat-r2-oracles.md:31-37`; `.gitignore:49-52` via `gx-reviewer-r2.md:32`.
- `NO_KERNEL_COPY_OK` exit 0; live pi keys `['kimi-coding','openai-codex','qwen-token-plan','xai']`, no cursor slot, qwen `!token-plan-key`, expires ms — `gx-sentinel-r2.md:57-66,179-185`.
- `pi-tui.sh:69-70` unsets `CURSOR_AUTH_TOKEN` / `CURSOR_API_KEY`; scrub is TUI-lane only; `CURSOR_API_ENDPOINT` / `CURSOR_WEBSITE_URL` / `CURSOR_API_BASE_URL` remain set under partial `-u` — `gx-sentinel-r2.md:163-171`; `gx-connector-r2.md` Pattern 3.
- Auto-load empirical: `LOADED …/cursor-oauth.ts`; `pendingProviders ['cursor']`; validate OK — `gx-reviewer-r2.md:44-52`.
- Auto-load mechanism: `package-manager.js:1988-1990` + `:516-535` — `gx-sentinel-r2.md:87-99`; distiller L16.
- Skeleton stubs throw only on invoke (`E-browser not unparked` / `E-cursor-stream deferred`); factory does not throw at load — `gx-executor-cursor-ext-skeleton.md:74-85`; `gx-reviewer-r2.md:28`.
- Token Plan exact `PONG` exit 0 in 3.895s — `gx-labrat-r2-oracles.md:64-71`.
- `pi --list-models` showing no cursor row is auth-gating, **not** unload — `gx-connector-r2.md:57`; simplifier `PASS_NO_CURSOR_PROVIDER_ROW` true-but-misleading.
- `pi-login-oauth.sh` denylist (r2) omitted `cursor` → would send-keys `/login cursor` after stub edit — `gx-sentinel-r2.md:50,34`; distiller L53.
- Pairwise kernel `-ef` false; sha12 distinct (`pi=c052730b7035`, `cursor=4a90a10c040b`); cursor bytes not substring of pi — `gx-sentinel-r2.md:57-66`.
- Critic: scoring method-unlock on “not loaded” was a false deposit; skeleton stalls until unload fix or E-browser unpark — `gx-critic-r2.md` via distiller L59.
- Hangar FIRST stays `xask --provider cursor --model-id kimi-k3-max --gs` (E-agents-cursor). Do not edit AGENTS.md until M_final.
- r3 freeze (post-distiller text): **Move** skeleton to `.xbgst/skeletons/cursor-oauth.ts`; deny cursor in `pi-login-oauth.sh`; tighten Path P abs regex — `.xbgst/r3-cursor-oauth-freeze.md:14-17`. Not claimed done by this scribe.

Rejected alternatives (not re-litigated): treating settings omit as unload; greening method-unlock on list-models absence; wrap PONG as OAuth unlock; Path P / ambient `CURSOR_*` as pi cred; firing login this round; factory-throw at load (would `process.exit(1)` Token Plan — reviewer L56–59).

## Links
- Plan: `.xbgst/plan-r0-cursor-oauth-pi.md`
- Freeze r1: `.xbgst/r1-cursor-oauth-freeze.md`
- Freeze r2: `.xbgst/r2-cursor-oauth-freeze.md`
- Freeze r3 (park after this synthesis): `.xbgst/r3-cursor-oauth-freeze.md`
- Distiller: `.xbgst/evidence/gx-distiller-r2-cursor-oauth.md`
- Connector: `.xbgst/evidence/gx-connector-r2.md`
- Sentinel: `.xbgst/evidence/gx-sentinel-r2.md`
- Reviewer: `.xbgst/evidence/gx-reviewer-r2.md`
- Critic: `.xbgst/evidence/gx-critic-r2.md`
- Oracles: `.xbgst/evidence/gx-labrat-r2-oracles.md`
- Skeleton: `.xbgst/evidence/gx-executor-cursor-ext-skeleton.md`
- Prior report: `.xbgst/reports/r1-cursor-oauth-2026-08-25.md`
- Next: M03-park / r3 keep-moves (move skeleton out of auto-discovery; deny cursor in login driver; abs Path P) — **blocked on judge APPROVE**; E-browser still parked; no commit this turn.
