# gx-distiller-r1-cursor-oauth — SYNTHESIS_READY

**Date:** 2026-08-25  
**Role:** gx-distiller-r1-cursor-oauth (dedup only; no product writes; no login fire)  
**Freeze:** `.xbgst/r1-cursor-oauth-freeze.md`  
**Plan:** `.xbgst/plan-r0-cursor-oauth-pi.md` (M01 map + Origin install; M02 blocked)  
**xask FIRST:** `xask --provider cursor --model-id kimi-k3-max --gs 'Dedup: Origin CLI and cursor-agent share loginDeepControl+/auth/poll…'` — exit 0, not dry. Native evidence is SSoT; consult matched the one claim below.

Corpus (Round 1 Cursor-OAuth peers): oauth-map, origin-cli, cursor-agent, gitlab-duo, xask-cursor, revenger×3, critic×2, sentinel-kernel-copy, reviewer-pi-auth-schema, labrat×3, connector-r1. Substrate-campaign distillers (`gx-distiller-r1.md` etc.) out of scope.

Duplicates collapsed: **~18 peer returns → 1 non-obvious claim + rejected alternatives + conflicts + axis snapshot**.

---

# One non-obvious claim

**Yes — shared `loginDeepControl` + `/auth/poll` (split `redirectTarget`, split stores) unlocks the *grant recipe* for Path N on pi, not the *keys* from either Cursor kernel.** [certain on grant/stores; strong on Path-N-auth implication; e2e login unproven]

A pi extension can mint its **own** challenge/verifier/uuid, open/print `…/loginDeepControl?…&redirectTarget=cli` (known-good agent-plane value; do not invent new targets), poll `GET https://api2.cursor.sh/auth/poll`, and persist a **pi-owned** `{type:"oauth", access, refresh, expires-ms}` under a new provider id via gitlab-duo's **registration** shape (`oauth.{login,refreshToken,getApiKey}` + custom `api` + `streamSimple`). That is zero kernel-copy: tokens come from Cursor's IdP for pi, never from `~/.config/cursor/auth.json` or `~/.config/origin-cli/credentials.json`. Separate live stores (cursor-agent authenticated; Origin **Not logged in**) prove the grant is re-runnable per client.

**Load-bearing caveats (same claim, not alternatives):**
1. **Auth unlock ≠ PONG.** Chat is ConnectRPC `agent.v1.AgentService` on `api2.cursor.sh`, not OpenAI-compat and not Origin REST (`api.cursor.com/v1/origin`). Method gate = `authType=oauth` + `print-bearer-token` (stdout discarded); stream is a second axis.
2. **Refresh invent from Origin, not from this cursor-agent bundle.** Origin POSTs `api2.cursor.sh/oauth/token` `{grant_type:refresh_token}`; agent session refresh re-exchanges `CURSOR_API_KEY` or keeps the long-lived JWT.
3. **gitlab-duo is the registration template, not the login UX.** Cursor grant is hosted poll (no loopback, no paste-callback code, not RFC 8628). Copy skeleton; invent poll/refresh endpoints.

Sources (multi-agree): xask this turn; `cursor-agent-recon.md`; `origin-cli-auth.md`; `gx-revenger-cursor-cli.md`; `gx-revenger-origin-cli.md`; `gx-critic-origin-vs-agent.md` (H-C); `gx-critic-cursor-path.md` (N-cred); `gx-connector-r1.md` Pattern 1; `gitlab-duo-oauth-pattern.md` (registration only); freeze E-kernel-copy / E-cursor-path.

---

# Rejected alternatives

| Alternative | Verdict | Why |
|---|---|---|
| Byte-copy / reshape `~/.config/cursor/auth.json` → pi oauth | **rejected** | E-kernel-copy; remap passes today's shape canary and can rotate cursor-agent via refresh |
| Path P `"key": "!…"` / ambient `CURSOR_AUTH_TOKEN` / `$CURSOR_*` as pi cred | **rejected** | same provenance sin; env does not launder; reverse-persist risk into cursor store |
| Origin login then pi reads `credentials.json` | **rejected** | fourth/fifth kernel still a copy; `redirectTarget=origin` is forge client |
| Origin Apps OIDC / `oit_` / EdDSA | **rejected** | machine forge plane; cannot list/run `kimi-k3-max` |
| `models.json` `baseUrl`+Bearer against api2 | **rejected** | ConnectRPC, not chat completions |
| Path W wrap-as-"OAuth unlock" | **rejected as answer** | cheapest PONG; pi owns no oauth; xask already is W on L1; keep only as stream fallback after method gate |
| Path R as distinct mechanism | **rejected** | collapses to W (wrap live CLI) or N (independent mint) or kernel-copy (slurp) |
| Copy gitlab-duo PKCE paste as Cursor login | **rejected** | wrong grant class; Cursor is hosted poll |

---

# State

## Axis snapshot (Round 1 M01)

| Axis | Dir | Ruling | Why |
|---|---|---|---|
| oauth-map | ↑ | **GREEN** | `pi-oauth-map.md` present; seven loaders + no `cursor` in KnownProvider; dry `pi auth` matrix green |
| cursor-grant | ↑ | **GREEN** | hosted Deep Control + PKCE-shaped poll; not RFC 8628; not loopback; MCP `:8787` is other OAuth |
| origin-exposed | ↑ | **GREEN** | `origin` `2026.08.24-21-50-47-ef4ede3` installed; help/status; stores mapped; login not fired |
| no-kernel-copy | ↑ | **GREEN live / canary weak** | no `cursor` in pi auth; distinct inodes; M02 shape gate misses remap-copy + Path P |
| method-unlock | ↑ | **facts ready** | W/N/P/R/Origin-as-Rosetta distinguished; E-cursor-path still deferred; no impl |
| identity-split | ↑ | **oracle green / incomplete** | IDENTITY_SPLIT_OK; misses `~/.config/cursor` + `~/.config/origin-cli` (5th kernel) |
| secrets-hygiene | ↑ | **oracle green / holes** | GIT_SECRETS_OK; `models.json` trackable; `!.xbgst/**` re-includes paste; no token values in evidence |
| pong-readiness | → | **HOLD** | M02 blocked; cursor-agent authenticated + `kimi-k3-max` listed; no pi cursor row |

## obs (multi-source, certain)

- obs: seven bundled pi OAuth loaders; **no** `cursor` in `KnownProvider` / oauth tree [certain] — sources: `pi-oauth-map.md`, `gx-revenger-pi-oauth.md`, `gx-labrat-pi-auth-dry.md`
- obs: Cursor CLI grant = `loginDeepControl` + S256 challenge/verifier/uuid + `GET api2.cursor.sh/auth/poll` (150 tries); success `{accessToken,refreshToken}` [certain] — sources: `cursor-agent-recon.md`, `gx-revenger-cursor-cli.md`, `origin-cli-auth.md`, xask
- obs: Origin uses same grant with `redirectTarget=origin`; agent default `redirectTarget=cli`; stores **not** shared [certain] — sources: `origin-cli-auth.md`, `gx-revenger-origin-cli.md`, `gx-critic-origin-vs-agent.md`, labrats
- obs: this host — cursor-agent authenticated (`hasAccessToken/hasRefreshToken`); Origin `Not logged in`; `credentials.json` absent; `config.json` channel-only [certain] — sources: `gx-labrat-cursor-status.md`, `gx-labrat-origin-install.md`, `gx-labrat-origin-install` / origin peers
- obs: cursor token land Linux = `~/.config/cursor/auth.json` keys **only** `{accessToken,refreshToken}` mode 0600; JWT `iss=authentication.cursor.sh`, `aud=https://cursor.com`, `type=session`; **not** `~/.cursor/` [certain] — sources: recon, labrat-cursor-status, sentinel
- obs: pi auth live keys `kimi-coding`/`openai-codex`/`qwen-token-plan`/`xai` — qwen is `api_key` `!token-plan-key`; three oauth slots are prior M04 native, **not** cursor copies; **no** `cursor` key [certain] — sources: labrat-pi-auth-dry, sentinel, reviewer-schema
- obs: `print-bearer-token` is oauth-only (default 30m floor); `print-api-key` skips oauth; qwen print-bearer fails as designed [certain] — sources: labrat-pi-auth-dry, revenger-pi-oauth, pi-oauth-map
- obs: Path W argv contract = `env -u CODEX_BIN -u XBRD_SPARK_MODEL cursor-agent -p --mode ask --trust --output-format text --model --workspace --` (plan L107 abbreviated) [certain] — sources: `xask-cursor-transport.md`
- obs: Path N registration = gitlab-duo `registerProvider` + `adaptOAuth`; `models.json` oauth literal is `"radius"` only [certain] — sources: `gitlab-duo-oauth-pattern.md`, pi-oauth-map
- obs: live no-kernel-copy holds (byte/length/inode proofs); `GIT_SECRETS_OK` + `IDENTITY_SPLIT_OK` exit 0 [certain] — sources: `gx-sentinel-kernel-copy.md`
- obs: production `AuthStorage.parse` is bare `JSON.parse`; only `ReadOnlyAuthStorage` validates; M02 canary `assert pi is not cur` is identity no-op; remap-copy + Path P **pass** canary [certain] — sources: `gx-reviewer-pi-auth-schema.md`, sentinel, connector Pattern 4
- obs: dummy `CURSOR_AUTH_TOKEN` makes `origin auth status` say Token valid **without** writing files / without network [certain] — sources: labrat-origin-install, revenger-origin-cli
- obs: agent chat path = ConnectRPC Bearer on `api2.cursor.sh`; Origin product = forge REST / `api.origin.cursor.com`; four credential planes must not collapse [certain] — sources: recon, critic-origin-vs-agent, connector

## inf (single-source or strong inference)

- inf: Path N-auth is unblocked on the **grant** axis; M02 still blocked on E-cursor-path / E-browser [strong] — sources: xask + connector + freeze
- inf: pi `refreshToken` for Cursor should implement Origin's `POST /oauth/token`, not agent's API-key-only refresher [strong] — sources: revenger-cursor-cli, origin-cli-auth, xask Unknowns
- inf: H-WN (oauth.login + wrap stream) is a contender only if child is getAuth-driven and proven not to persist Bearer into `~/.config/cursor/auth.json` [moderate] — sources: critic-cursor-path, connector Pattern 2
- inf: `expires` must be epoch **ms** (>1e11); JWT `exp` seconds → perpetual refresh-storm / possible cursor session rotation [strong] — sources: reviewer-schema, connector Pattern 4
- inf: Origin is grant Rosetta + refresh URL, not a kimi-k3-max key dispenser [strong] — sources: critic-origin-vs-agent H-C, freeze fold, connector Pattern 2

## gap (needs labrat / later freeze)

- gap: live `/auth/poll` 200 field set beyond `{accessToken,refreshToken}` — needs E-browser one login fire
- gap: whether IdP accepts a pi-specific `redirectTarget` — moot if M02 uses known-good `cli`
- gap: whether an Origin-minted user pair is accepted on agent ConnectRPC (unobserved; do not depend on it)
- gap: H-WN child persist probe (temp HOME) before any wrap that passes Bearer
- gap: hardened `NO_KERNEL_COPY_OK` (hash inequality + expires-ms + qwen bang intact) not yet substituted in plan text as runnable gate

---

# Unknowns / CONFLICTS (mandatory)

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

Judge owns: E-cursor-cred × E-cursor-stream split; canary replacement; whether H-N vs H-WN; unpark nothing that fires login this round.

---

# Keep-moves (text/gates only — no M02)

1. Treat claim above as M01 SYNTHESIS: grant unlocked; keys not; stream separate.  
2. Split E-cursor-path → **E-cursor-cred** (N-login / print-bearer) × **E-cursor-stream** (ConnectRPC vs W-if-getAuth). Drop R. Origin = Rosetta.  
3. Replace M02 shape canary with hash/length inequality + `expires > 1e11` + qwen `!` intact + whole-file `{accessToken,refreshToken}` ban (reviewer + connector text).  
4. Re-baseline freeze axis 4 (qwen pointer + no cursor key; prior oauth allowed). Amend M01 python assert.  
5. `env -u CURSOR_AUTH_TOKEN -u CURSOR_API_KEY` in `pi-tui.sh`; identity-split add cursor + origin-cli dirs; gitignore/`SECRETS` for `models.json` + `.xbgst/oauth-last-*`.  
6. Do **not** implement W/N/P; do **not** fire login; do **not** paste tokens; Hangar FIRST stays xask cursor/kimi-k3-max.

---

Duplicates collapsed: **18 peer findings → 1 claim + 8 rejected + 8 conflicts + axis table**.

**SYNTHESIS_READY**
