# gx-distiller-r2-cursor-oauth — SYNTHESIS_READY

**Date:** 2026-08-25  
**Role:** gx-distiller-r2-cursor-oauth (dedup only; no product writes; no login fire)  
**Freeze:** `.xbgst/r2-cursor-oauth-freeze.md`  
**xask FIRST:** `xask --provider cursor --model-id kimi-k3-max --gs 'Dedup r2: does omitting cursor-oauth.ts from settings.json prevent pi from auto-loading it from .pi/extensions/? One claim.'` — exit 0, not dry. Native peers + pinned 0.84.3 dist are SSoT.

Duplicates collapsed: **reviewer + sentinel + connector + this-turn xask + package-manager.js → 1 claim**; simplifier/executor “unloaded” collapsed as **false premise** on the same claim (not a second finding).

---

# One claim

**No — omitting `cursor-oauth.ts` from `.pi/settings.json` `extensions` does not prevent auto-load.** [certain]

Pi 0.84.3, on a **trusted** project (`defaultProjectTrust: always` on this host), runs `collectAutoExtensionEntries(.pi/extensions/)` and loads every non-dot `*.ts`/`*.js`. The settings `extensions` array is an **extra-path + override** list: only `!` / `+` / `-` patterns change enablement; plain paths like `"./extensions/gx-teams-mailbox.ts"` do **not** denylist siblings. Live disk: `.pi/extensions/cursor-oauth.ts` present; settings has no `cursor-oauth` substring and no `!` override → factory `registerProvider("cursor", {oauth, streamSimple})` runs; login/refresh throw only when invoked (`E-browser not unparked`).

**Unload requires one of:** `"!**/cursor-oauth.ts"` (or equivalent `!`/`-` pattern) in settings, move the file out of auto-discovered `.pi/extensions/`, or factory early-return that never calls `registerProvider`. Freeze letter “not referenced from settings” is **not** a load gate.

Sources (multi-agree): this-turn xask; `gx-reviewer-r2.md` (empirical LOADED + pendingProviders); `gx-sentinel-r2.md` (package-manager.js:1988–1990, 516–535); `gx-connector-r2.md` Pattern 1; `docs/extensions.md:113–120` via peers; live `.pi/settings.json` + `.pi/extensions/`.

---

# State

## Keep (stable_context — not re-litigated)

- obs: identity-split §3b PASS / `IDENTITY_SPLIT_OK` names `~/.config/cursor` + `~/.config/origin-cli`; keep auth.json `-ef` [certain] — sources: reviewer-r2, mutation-tester-r2, connector-r2
- obs: `scripts/pi-tui.sh` unsets `CURSOR_AUTH_TOKEN` / `CURSOR_API_KEY` [certain] — sources: reviewer-r2, sentinel-r2, connector-r2
- obs: `tests/no-kernel-copy-ok.sh` → `NO_KERNEL_COPY_OK`; no `cursor` key in pi auth; qwen `!token-plan-key` intact [certain] — sources: sentinel-r2, connector-r2, labrat-m01-gate-r2
- obs: gitignore `models.json` + `oauth-last-*` after `!.xbgst/**`; `GIT_SECRETS_OK` [certain] — sources: reviewer-r2, sentinel-r2
- obs: M01 map / Token Plan PONG hold green; `pi --list-models` has qwen, no cursor row (unauthed custom provider) [certain] — sources: connector-r2, simplifier PASS_NO_CURSOR_PROVIDER_ROW (true but **misleading** on load)

## Axis snapshot (Round 2)

| Axis | Dir | Ruling | Why |
|---|---|---|---|
| oauth-map | hold | GREEN | still no bundled `cursor` KnownProvider; map intact |
| cursor-grant | hold | GREEN facts / fire parked | grant recipe known; E-browser no fire |
| origin-exposed | hold | GREEN | Rosetta only; credentials.json absent |
| no-kernel-copy | ↑ | GREEN canary | oracle landed; live hash/shape ok |
| method-unlock | ↓ | **RED on skeleton-not-loaded** | file auto-loads; freeze premise broken |
| identity-split | ↑ | GREEN §3b | named kernels + `-ef` kill A2/A3 |
| secrets-hygiene | ↑ | GREEN ignore holes | models.json / oauth-last-* |
| pong-readiness | → | HOLD Token Plan / Cursor still red | first-visible-success still needs r3 login fire |

## obs (multi-source, certain)

- obs: omission ≠ exclusion; auto-discover + default-enabled [certain] — sources: xask, reviewer, sentinel, connector
- obs: `--extension` mailbox **merges**, does not replace auto-set [certain] — sources: sentinel, connector, reviewer
- obs: factory does not throw at load; stubs throw on login/refresh/stream invoke [certain] — sources: reviewer, connector, executor-cursor-ext-skeleton
- obs: `pi-login-oauth.sh` denylist omits `cursor` → would send `/login cursor` after stub edit [certain] — sources: sentinel-r2
- obs: CURSOR scrub is TUI-lane only; `pi -p` inherits ambient unless wrapped [certain] — sources: connector Pattern 3, reviewer risk

## inf

- inf: freeze item 5 “not referenced” satisfied as **text**, broken as **runtime unload** [strong] — sources: freeze L26/L38 vs reviewer/sentinel
- inf: next factory-throw or register-validation throw → Token Plan `process.exit(1)` on every trusted start [strong] — sources: reviewer “production blow-up”
- inf: critic — skeleton is stall unless r3 fires login; scoring method-unlock on “not loaded” was false deposit [moderate→strong now that load is proven] — source: gx-critic-r2

## gap

- gap: labrat probe — confirm `!**/cursor-oauth.ts` (or move/park) actually drops LOADED line without breaking mailbox / Token Plan PONG
- gap: whether `pi-login-oauth.sh` deny-filter for `cursor` lands before any E-browser unpark

---

# Unknowns / CONFLICTS (mandatory)

| Conflict | Source A | Source B | Affects |
|---|---|---|---|
| **auto-load vs unloaded** | reviewer-r2 + sentinel-r2 + connector-r2 + this xask: **AUTO-LOADS** via `collectAutoExtensionEntries`; settings omit is extra-path not denylist | simplifier-r2 `PASS_SETTINGS_UNLOADED` + executor-cursor-ext-skeleton title “unloaded” + freeze axis “skeleton-not-loaded ↑” | **method-unlock** observable is **false green**; judge must treat unload as open debt (add `!` / move / factory no-op) |
| freeze letter vs intent | freeze: “must not be listed / not referenced” | unload intent requires `!` which **names** the file in settings | E-browser park wording; prefer factory no-op if letter must stay “not listed as enabled” |
| list-models no cursor row | simplifier PASS_NO_CURSOR_PROVIDER_ROW | reviewer: `pendingProviders=['cursor']` /login registered | catalog absence ≠ unload |
| Path P regex / absolute `$HOME/.config/cursor` | mutation-tester-r2: keep auth.json `-ef` | handoff: Path P regex may miss absolute HOME paths | no-kernel-copy oracle hardening (do not drop `-ef`) |
| first-visible-success | critic: still red until login fire | freeze: pong-readiness hold on Token Plan | do not call Cursor PONG green on qwen hold |

Judge owns: park/unload fix this round vs r3; factory no-op vs `!` glob vs move; when to unpark E-browser; deny `cursor` in `pi-login-oauth.sh`.

---

# Keep-moves (text/gates only — no login fire)

1. Treat **one claim** as SSoT: omission does not unload; auto-load is live.  
2. Harm-none unload before any login impl: `!**/cursor-oauth.ts` **or** move out of `.pi/extensions/` **or** factory early-return without `registerProvider`.  
3. Keep identity §3b `-ef`, pi-tui CURSOR unsets, no-kernel-copy oracle, gitignore models/oauth-last.  
4. Deny `cursor` in `pi-login-oauth.sh` before E-browser unpark.  
5. Do **not** fire `/login`; do **not** paste tokens; Hangar FIRST stays xask cursor/kimi-k3-max.

---

SYNTHESIS_READY
