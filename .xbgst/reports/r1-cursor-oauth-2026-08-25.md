# M01 — Round 1 Cursor OAuth on pi (map + Origin)
**Status:** COMPLETE (M01 map) · M02 BLOCKED | **Date:** 2026-08-25 | **Session:** 1
**Role:** gx-scribe-r1-cursor-oauth (filter-exempt; transcribes; does not re-run gates; does not commit)
**Planner-gate:** `[planner-gate: advisory, risks-open]`
**Plan:** `.xbgst/plan-r0-cursor-oauth-pi.md` (read-only)
**Freeze:** `.xbgst/r1-cursor-oauth-freeze.md` (operating freeze this round) · `.xbgst/r2-cursor-oauth-freeze.md` (already on disk after distiller; not executed this report)
**Distiller:** `.xbgst/evidence/gx-distiller-r1-cursor-oauth.md` **SYNTHESIS_READY**
**xask FIRST (this scribe):** PATH `xask --provider cursor --model-id kimi-k3-max --gs` — exit 0, not dry. Consult matched the one claim: shared `loginDeepControl` poll; pi has no cursor provider; method gate is oauth not wrap PONG.

## Does
Round 1 mapped pi 0.84.3 OAuth (seven bundled loaders, **no** `cursor` in `KnownProvider`), classified Cursor CLI login as hosted `loginDeepControl` + `GET api2.cursor.sh/auth/poll` (split `redirectTarget`, split stores), installed Origin CLI as grant Rosetta without firing login, and left M02 blocked — shared grant unlocks the Path N *recipe*, not kernel keys.

## Gate
Scribe transcribed labrat/sentinel/scout evidence; did **not** re-run gates. No single executor `evidence:` block captures a post-map composite `echo PI_OAUTH_MAP_OK`. Dry commands and oracles are bit-exact from peers; map-file existence is the scout artifact. M02 was not run.

### Axis scoreboard (distiller snapshot; Round 1 M01)

| # | Axis | Dir | Ruling | Evidence |
|---|---|---|---|---|
| 1 | oauth-map | ↑ | **GREEN** (map file present; plan python assert stale) | `pi-oauth-map.md`; `gx-labrat-pi-auth-dry.md`; `gx-revenger-pi-oauth.md` |
| 2 | cursor-grant | ↑ | **GREEN** | `cursor-agent-recon.md`; `gx-revenger-cursor-cli.md`; `origin-cli-auth.md` |
| 3 | origin-exposed | ↑ | **GREEN** (install + help; login not fired) | `gx-labrat-origin-install.md`; `origin-cli-auth.md`; `gx-revenger-origin-cli.md` |
| 4 | no-kernel-copy | ↑ | **GREEN live / canary weak** | `gx-sentinel-kernel-copy.md`; `gx-reviewer-pi-auth-schema.md` |
| 5 | method-unlock | ↑ | **facts ready** (no impl) | `gx-critic-cursor-path.md`; `gitlab-duo-oauth-pattern.md`; `xask-cursor-transport.md`; `gx-connector-r1.md` |
| 6 | identity-split | ↑ | **oracle green / incomplete** | `gx-sentinel-kernel-copy.md` (`IDENTITY_SPLIT_OK`); misses cursor + origin-cli dirs |
| 7 | secrets-hygiene | ↑ | **oracle green / holes** | `gx-sentinel-kernel-copy.md` (`GIT_SECRETS_OK`); `models.json` + `!.xbgst/**` |
| 8 | pong-readiness | → | **HOLD** | M02 blocked; cursor-agent authenticated + `kimi-k3-max` listed; no pi cursor row |

### Milestone table

| M | Gate | Round 1 result | Owner evidence |
|---|---|---|---|
| M01 | `PI_OAUTH_MAP_OK` (map + dry, no `/login`) | **PASS artifacts** (seven loaders + cursor-agent + Origin rows). Labrat dry **green** except stale `assert list(d)==['qwen-token-plan']` (EXIT:1) and map-file-absent **at labrat time**. Scout later wrote `pi-oauth-map.md`. Distiller: oauth-map GREEN. | labrat-pi-auth-dry; scout `pi-oauth-map.md`; recon; origin-cli-auth |
| M02 | `CURSOR_OAUTH_PONG_OK` | **BLOCKED** — E-cursor-path / E-browser / E-kernel-copy. Not run. r2 freeze drops fused PONG as method gate. | freeze r1 L19/L28; freeze r2 E-cursor-cred / E-cursor-stream |
| M03–M_final | RE method / secrets / generalize / AGENTS.md | **not started** | plan L119–126 |

### M01 dry (transcribed from `gx-labrat-pi-auth-dry.md`)

Plan command (`.xbgst/plan-r0-cursor-oauth-pi.md` L131–151; never `/login`, never cat secrets):

```bash
test "$(pi --version)" = "0.84.3"
pi auth --help | rg -n 'print-bearer-token|print-api-key|auth check'
test -d "$HOME/.npm/_npx/99fca8174466655b/node_modules/@earendil-works/pi-coding-agent/node_modules/@earendil-works/pi-ai/dist/auth/oauth"
ls "$HOME/.npm/_npx/99fca8174466655b/node_modules/@earendil-works/pi-coding-agent/node_modules/@earendil-works/pi-ai/dist/auth/oauth" \
  | rg -n 'anthropic|openai-codex|github-copilot|openrouter|kimi-coding|xai|radius|pkce|device-code'
! rg -n '"cursor"' "$HOME/.npm/_npx/99fca8174466655b/node_modules/@earendil-works/pi-coding-agent/node_modules/@earendil-works/pi-ai/dist/types.d.ts"
pi --list-models >/tmp/pi-models-m01.txt
rg -n 'qwen-token-plan' /tmp/pi-models-m01.txt
python3 -c "import json; d=json.load(open('$HOME/.pi/agent/auth.json')); print(sorted(d)); assert list(d)==['qwen-token-plan']"
cursor-agent status --format json | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('isAuthenticated'), sorted(d)); assert 'accessToken' not in d"
test -f "$HOME/.config/cursor/auth.json"
test -s /home/vgpnk/Projects/prime/314/.xbgst/evidence/pi-oauth-map.md
rg -n 'anthropic|openai-codex|github-copilot|openrouter|kimi-coding|xai|radius|cursor-agent' \
  /home/vgpnk/Projects/prime/314/.xbgst/evidence/pi-oauth-map.md
echo PI_OAUTH_MAP_OK
```

Expected (plan): `PI_OAUTH_MAP_OK`; seven bundled flows + cursor-agent named; dry providers without `/login`.

Actual (labrat, verbatim slices; map file **absent at this probe**):

```
### 1. pi --version
stdout=[0.84.3]
EXIT:0

### 3. pi auth --help | rg -n 'print-bearer-token|print-api-key|auth check'
2:  pi auth print-api-key [--provider <provider>] [--model <model>]
3:  pi auth print-bearer-token [--provider <provider>] [--model <model>] [--min-expiry <duration>]
4:  pi auth check [--provider <provider>] [--model <model>] [--json] [--credentials] [--no-refresh]
EXIT:0

### 4. pi auth check --provider qwen-token-plan --json --no-refresh
{"status":"ready","provider":"qwen-token-plan","authType":"api_key"}
EXIT:0

### 5. pi auth print-bearer-token --provider qwen-token-plan
Error: Provider "qwen-token-plan" is not configured with an OAuth bearer token
EXIT:1

### 9. --provider cursor (not a pi provider)
pi auth print-bearer-token --provider cursor
Error: Unknown provider "cursor". Use --list-models to see available providers.
EXIT:1

pi auth check --provider cursor --json --no-refresh
{"status":"not_ready","provider":"cursor","reason":"provider_not_found"}
EXIT:1

### 10. plan python assert (stale)
stdout ['kimi-coding', 'openai-codex', 'qwen-token-plan', 'xai'] then AssertionError — EXIT:1

### 12. KnownProvider has no "cursor"
rg -n '"cursor"' …/pi-ai/dist/types.d.ts — no match, EXIT:1; inverted ! rg — EXIT:0

### 14. cursor-agent status --format json
isAuthenticated True
SORTED_KEYS ['hasAccessToken', 'hasRefreshToken', 'isAuthenticated', 'status', 'userInfo']
accessToken_in_d False
refreshToken_in_d False
FIELD hasAccessToken True
FIELD hasRefreshToken True
FIELD status authenticated
EXIT:0

### 15. scout map artifact (this labrat)
test -s …/pi-oauth-map.md
EXIT:1
ls: cannot access '.../pi-oauth-map.md': No such file or directory
echo PI_OAUTH_MAP_OK **not claimed**
```

Labrat verdict table: pi 0.84.3 PASS; auth help PASS; qwen bearer-fail PASS; oauth loaders PASS; KnownProvider no cursor PASS; list-models 17 qwen rows PASS; cursor-agent authenticated PASS; plan keys-only-qwen **FAIL**; `pi-oauth-map.md` **FAIL at labrat time**.

Post-labrat: `gx-scout-oauth-map` wrote `.xbgst/evidence/pi-oauth-map.md` (header `Gate: PI_OAUTH_MAP_OK`; closer `echo PI_OAUTH_MAP_OK` listed at L257; no pasted composite stdout). Distiller: oauth-map **GREEN** because the freeze-named file exists and cites seven loaders + cursor-agent + Origin.

### Origin install (transcribed from `gx-labrat-origin-install.md`)

```
origin --version → 2026.08.24-21-50-47-ef4ede3 (exit 0)
origin config get-channel → stable (default) (exit 0)
Installer stdout: Installed origin 2026.08.24-21-50-47-ef4ede3 to /home/vgpnk/.local/bin/origin

origin auth status (unauthenticated — expected)
Not logged in. Run `origin auth login` to sign in.
exit 1
```

Dummy-env (non-secret; value not recorded):

```
Auth method: auth-token (ambient CURSOR_AUTH_TOKEN environment variable)
Endpoint:    https://api.origin.cursor.com
Token:       valid
```

exit 0. **Did not** write `credentials.json`. Clean-env status immediately after: unauthenticated again.

### Oracles (transcribed from `gx-sentinel-kernel-copy.md`)

```
tests/git-secrets-ok.sh     → GIT_SECRETS_OK  exit 0
tests/identity-split-ok.sh  → IDENTITY_SPLIT_OK exit 0
git ls-files | grep auth.json → NONE_TRACKED
tracked JWT / accessToken   → zero hits
```

### M02

**Not run.** Freeze r1 L19: pong-readiness HOLD. Freeze r2: fused `CURSOR_OAUTH_PONG_OK` dropped as method gate; method = `pi auth check --json` `authType=oauth` + `print-bearer-token` (stdout discarded).

## Touches
Scribe wrote **only** this report. Product/auth/settings were **not** mutated this round. Peers landed M01 evidence (not rewritten here).

### This artifact (scribe)
- `.xbgst/reports/r1-cursor-oauth-2026-08-25.md` — this audit

### M01 map files (freeze-named)
- `.xbgst/evidence/pi-oauth-map.md` — seven loaders + cursor-agent + Origin stubs; `KnownProvider` has no `cursor`
- `.xbgst/evidence/cursor-agent-recon.md` — `loginDeepControl` + `/auth/poll`; ConnectRPC `agent.v1.AgentService`
- `.xbgst/evidence/origin-cli-auth.md` — Origin as Rosetta; `redirectTarget=origin`; stores not shared

### Observe / empirical / critic / connector (this campaign)
- `.xbgst/evidence/gx-labrat-pi-auth-dry.md` — M01 dry matrix
- `.xbgst/evidence/gx-labrat-cursor-status.md` — cursor-agent authenticated; `kimi-k3-max` listed
- `.xbgst/evidence/gx-labrat-origin-install.md` — Origin install SHA-verified; login not fired
- `.xbgst/evidence/gx-revenger-pi-oauth.md` — pi-ai oauth RE
- `.xbgst/evidence/gx-revenger-cursor-cli.md` — grant classified; this agent bundle has no session `POST /oauth/token`
- `.xbgst/evidence/gx-revenger-origin-cli.md` — same grant; Origin `POST api2.cursor.sh/oauth/token`
- `.xbgst/evidence/gitlab-duo-oauth-pattern.md` — Path N **registration** skeleton (not Cursor login UX)
- `.xbgst/evidence/xask-cursor-transport.md` — Path W argv contract
- `.xbgst/evidence/gx-critic-cursor-path.md` — ACH cred × stream; RETHINK fused PONG
- `.xbgst/evidence/gx-critic-origin-vs-agent.md` — Origin ≠ cursor-agent keys; four planes
- `.xbgst/evidence/gx-reviewer-pi-auth-schema.md` — M02 shape canary identity no-op; `expires` must be ms
- `.xbgst/evidence/gx-sentinel-kernel-copy.md` — live no-kernel-copy; oracle holes
- `.xbgst/evidence/gx-connector-r1.md` — Patterns 1–6; keep-moves
- `.xbgst/evidence/gx-distiller-r1-cursor-oauth.md` — SYNTHESIS_READY; one claim + 8 conflicts

### Host (out of git; keys-only, no values)
- `~/.pi/agent/auth.json` 0600 4627 B — keys `kimi-coding` / `openai-codex` / `qwen-token-plan` / `xai`; **no** `cursor`
- `~/.config/cursor/auth.json` 0600 875 B — keys **only** `{accessToken, refreshToken}`
- `~/.config/origin-cli/config.json` 0600 54 B — `{channel, channelExplicit}`; **no** `credentials.json`

**Not touched:** `AGENTS.md`, `.pi/settings.json`, any `auth.json` mutation, `cursor-agent login`, `origin auth login`, `pi /login`.

## Out-of-scope
- **git commit / push** — judge has not APPROVED a ship (1:1:1 deviation: report without commit, explicit)
- M02 provider implementation (Path W / N / P / R); wrapping `cursor-agent` into pi
- Firing `pi /login`, `cursor-agent login`, or `origin auth login` (E-browser)
- Editing `AGENTS.md` / `.pi/settings.json` / host `auth.json`
- Copying `~/.config/cursor/auth.json` or Origin `credentials.json` into pi (E-kernel-copy)
- Path P `"key": "!…"` / ambient `CURSOR_AUTH_TOKEN` as pi cred
- Origin Apps `oit_` / EdDSA as the overfit instance
- Re-running executor gates (scribe transcribes)
- Writing mailbox JSONL (scope = this report file only)
- Amending plan text (judge owns plan / freeze revisions)

## Findings
One non-obvious claim (distiller, transcribed): **shared `loginDeepControl` + `/auth/poll` (split `redirectTarget`, split stores) unlocks the grant *recipe* for Path N on pi, not the *keys* from either Cursor kernel.** Auth unlock ≠ PONG. Origin is Rosetta (refresh URL), not a kimi-k3-max dispenser. gitlab-duo is the registration template, not the login UX.

CONFLICTS_RELAY (verbatim from `.xbgst/evidence/gx-distiller-r1-cursor-oauth.md` L94–106; judge is arbiter — scribe does not resolve):

| Conflict | Source A | Source B | Affects |
|---|---|---|---|
| freeze axis 4 “still only `qwen-token-plan`” | `.xbgst/r1-cursor-oauth-freeze.md` L15 | live 4 keys (labrat-pi-auth-dry, sentinel, reviewer) | no-kernel-copy observable text **stale**; E-prior-M04 parked but already landed; **not** a cursor copy |
| plan M01 `assert list(d)==['qwen-token-plan']` | plan Phase 0 / M01 gate | labrat EXIT:1 with Token Plan intact | false-red if re-run as regression |
| grant “still unclassified / copy PKCE paste if PKCE” | early `gitlab-duo-oauth-pattern.md` L39 | recon + revengers: hosted poll classified | method-unlock UX; copy skeleton only |
| “Origin uninstalled; M01 files absent” | `gx-critic-cursor-path.md` live-facts snapshot | Origin installed; `pi-oauth-map` / recon / origin-cli-auth present | critic ACH conclusions on N still stand; install status **stale** |
| Origin token = chat Bearer? | connector: poll pair is Bearer to api2 GetMe (agent plane) | critic H-B/H-C: Origin **product** API is forge; Origin user token unobserved | do **not** pick; Path N mints with `redirectTarget=cli` for agent; do not slurp Origin |
| `redirectTarget` for pi | xask: use `cli` as known-good | connector: do not guess; judge owns URL construction | E-browser / E-cursor-cred freeze text |
| agent `/oauth/token` | some earlier notes implied both refresh | revenger-cursor-cli + recon: **this** agent bundle does **not** POST refresh_token; Origin sibling does | Path N refresh invent from Origin |
| identity-split “four kernels” | freeze axis 6 | Origin adds `~/.config/origin-cli` (fifth); oracle still omits cursor+origin | identity-split hardening |

Cited (not dissent):

- Seven bundled pi OAuth loaders; **no** `cursor` in `KnownProvider` / oauth tree — `pi-oauth-map.md:28-38`; labrat-pi-auth-dry §12 inverted `! rg` EXIT:0.
- `print-bearer-token --provider cursor` EXIT:1 `Unknown provider "cursor"`; `auth check --provider cursor` EXIT:1 `provider_not_found` — `gx-labrat-pi-auth-dry.md:96-104`.
- Grant = hosted authenticator + PKCE-shaped poll, not RFC 8628 (`device_code` count 0), not CLI loopback (`localhost:8787` is MCP OAuth) — `cursor-agent-recon.md:39-64`.
- Agent default `redirectTarget=cli`; Origin hard-codes `redirectTarget=origin`; poll `GET https://api2.cursor.sh/auth/poll?uuid=&verifier=` 150 tries — `cursor-agent-recon.md:48-64`; `origin-cli-auth.md:195-216`.
- Stores **not** shared: cursor-agent authenticated (`hasAccessToken`/`hasRefreshToken` true); Origin `Not logged in` exit 1; `credentials.json` absent — `gx-labrat-cursor-status.md:49-70`; `gx-labrat-origin-install.md:179-185`; `origin-cli-auth.md:119-126`.
- Cursor Linux token land = `~/.config/cursor/auth.json` keys **only** `{accessToken,refreshToken}` mode 0600 875 B; JWT `iss=authentication.cursor.sh`, `aud=https://cursor.com`, `type=session`; **not** `~/.cursor/` — `gx-labrat-cursor-status.md:86-99`; `cursor-agent-recon.md:24-27`; `gx-critic-origin-vs-agent.md:69-79`.
- This cursor-agent bundle: **no** session `POST /oauth/token`; Origin `refreshSessionToken` POSTs `api2.cursor.sh/oauth/token` `{grant_type:refresh_token}` — `cursor-agent-recon.md:148-155`; `gx-revenger-cursor-cli.md:21`.
- Chat path = ConnectRPC Bearer on `api2.cursor.sh` `agent.v1.AgentService`; `chat/completions` count **0** — `cursor-agent-recon.md:191-200`.
- Origin product API = forge REST `api.cursor.com/v1/origin` / Connect `api.origin.cursor.com`; four credential planes must not collapse — `gx-critic-origin-vs-agent.md:101-128`; `origin-cli-auth.md:149-162`.
- Dummy `CURSOR_AUTH_TOKEN` makes `origin auth status` say `Token: valid` **without** writing files / without network — `gx-labrat-origin-install.md:223-233`; `gx-revenger-origin-cli.md:148-152`.
- Host pi keys `['kimi-coding','openai-codex','qwen-token-plan','xai']`; qwen `{type:api_key, key:!token-plan-key}` len 15; three oauth slots prior-campaign native, **not** cursor copies; **no** `cursor` key — `gx-labrat-pi-auth-dry.md:113-120`; `gx-sentinel-kernel-copy.md:33`.
- Live no-kernel-copy: pairwise `-ef` false; sha256_12 distinct (`pi=c052730b7035`, `cursor=4a90a10c040b`); cursor bytes not a substring of pi; `NO_KERNEL_COPY_SHAPE_OK` (no cursor provider key) — `gx-sentinel-kernel-copy.md:41-42`.
- M02 `assert pi is not cur` is identity no-op (always True); remap-copy + Path P **pass** the plan shape canary — `gx-reviewer-pi-auth-schema.md:38-42`; `gx-connector-r1.md` Pattern 4; plan L166–178.
- Production `AuthStorage.parseStorageData` is bare `JSON.parse`; only `ReadOnlyAuthStorage.load()` validates — `gx-reviewer-pi-auth-schema.md:36-37` citing `auth-storage.js:294-299` vs `:163-203`.
- `expires` must be epoch **ms** (>1e11); JWT `exp` seconds → perpetual refresh-storm / possible cursor session rotation — `gx-reviewer-pi-auth-schema.md:43`; connector Pattern 4.
- gitlab-duo registration = `registerProvider` + `oauth.{login,refreshToken,getApiKey}` + custom `api` + `streamSimple`; `models.json` oauth literal is `"radius"` only — `gitlab-duo-oauth-pattern.md:43-65`; `pi-oauth-map.md:105`.
- Early gitlab-duo note “grant still unclassified; copy PKCE paste if PKCE” (`gitlab-duo-oauth-pattern.md:39`) is **stale vs recon**; Cursor login is hosted poll, not paste-callback.
- Path W argv contract = `env -u CODEX_BIN -u XBRD_SPARK_MODEL cursor-agent -p --mode ask --trust --output-format text --model --workspace --` (plan L107 abbreviated) — `xask-cursor-transport.md:45-56`.
- `kimi-k3-max` present at cursor-agent `--list-models` line 203; **absent** from `pi --list-models` — `gx-labrat-cursor-status.md:74-84`; `gx-labrat-pi-auth-dry.md:184-186`.
- `pi --list-models` this round: 32 rows (`kimi-coding` 4, `openai-codex` 7 including `gpt-5.3-codex-spark`, `qwen-token-plan` 17, `xai` 4); no unmatched-pattern warnings; no `cursor` rows — `gx-labrat-pi-auth-dry.md:144-186`.
- Identity oracle does not name `~/.config/cursor` or `~/.config/origin-cli` (fifth kernel) — `gx-sentinel-kernel-copy.md:74,152-157`.
- `models.json` TRACK; `.xbgst/oauth-last-*` TRACK under `!.xbgst/**` — `gx-sentinel-kernel-copy.md:63,109-117`.
- Critic ACH: split E-cursor-path into **E-cursor-cred** × **E-cursor-stream**; gate method on oauth print-bearer, not PONG — `gx-critic-cursor-path.md:11-18`. r2 freeze already records that split (not executed this report).
- Connector Pattern 5: crashing cursor extension listed in `.pi/settings.json` kills Token Plan PONG — `gx-connector-r1.md:172-176`.
- Hangar FIRST stays `xask --provider cursor --model-id kimi-k3-max --gs` (E-agents-cursor). Do not edit AGENTS.md until M_final.

Rejected alternatives (distiller table, not re-litigated): byte-copy/reshape cursor auth.json; Path P / ambient `CURSOR_*`; Origin login then slurp `credentials.json`; Origin Apps `oit_`; `models.json` `baseUrl`+Bearer against api2; Path W as “OAuth unlock”; Path R as distinct mechanism; gitlab-duo PKCE paste as Cursor login.

## Links
- Plan: `.xbgst/plan-r0-cursor-oauth-pi.md`
- Freeze r1: `.xbgst/r1-cursor-oauth-freeze.md`
- Freeze r2 (after this synthesis; hardening next): `.xbgst/r2-cursor-oauth-freeze.md`
- Distiller: `.xbgst/evidence/gx-distiller-r1-cursor-oauth.md`
- Connector: `.xbgst/evidence/gx-connector-r1.md`
- Map: `.xbgst/evidence/pi-oauth-map.md`
- Recon: `.xbgst/evidence/cursor-agent-recon.md`
- Origin: `.xbgst/evidence/origin-cli-auth.md`
- Next: M02 (blocked on E-cursor-cred / E-cursor-stream / E-browser; judge owns unpark). Hardening keep-moves in r2 freeze are text/gates only until APPROVED.
