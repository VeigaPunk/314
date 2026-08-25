# cursor-agent-recon — login grant / token land / API hosts

**Date:** 2026-08-25  
**Scout:** gx-scout-cursor-agent (Grok host, depth 1)  
**Version dir:** `~/.local/share/cursor-agent/versions/2026.08.11-e8db854/`  
**Binary:** `~/.local/bin/cursor-agent` → that dir's bash wrapper → bundled `node` + `index.js` (8.3M)  
**CLI `--version`:** `2026.08.11-e8db854`  
**Axes:** cursor-grant, method-unlock, no-kernel-copy  
**Freeze:** `.xbgst/r1-cursor-oauth-freeze.md` E-browser (no login fire), E-kernel-copy (no token copy into `~/.pi/agent/auth.json`)  
**Did not:** run `cursor-agent login`, `origin auth login`, `pi /login`; did not print token values; did not write pi auth.

---

## xask (mandatory first)

PATH `xask --provider cursor --model-id kimi-k3-max --gs` — **succeeded** (not dry). Native strings/grep of the live bundle is SSoT; consult agreed on token path, PKCE-flavored poll, and api2 vs origin split.

```raw_output
# Goal
cursor-agent token storage + login grant — mapped against live install `2026.08.11-e8db854` (obs, not doc-transcribed).

# Artifact: recon

**Token file** (obs, certain)
- Linux: `$XDG_CONFIG_HOME/cursor/auth.json` → **`~/.config/cursor/auth.json`**, mode `0600`, keys exactly `{accessToken, refreshToken}` (both 415-char strings). Live file verified schema-only.
- Path logic `getAuthFilePath("cursor")` in `index.js`: win32 → `%APPDATA%/Cursor/auth.json`; darwin → `~/.cursor/auth.json`; default → `$XDG_CONFIG_HOME/cursor/auth.json`.
- `~/.cursor/` is **not** the token dir — it holds `cli-config.json`, `argv.json`, `agent-cli-state.json` (UX only). (obs, certain — repo plan L27/L67 already flagged this trap)

**Grant: hosted browser login + PKCE-flavored poll** (obs, certain — de-minified `startLogin`/`waitForResult`)
1. CLI generates `verifier = b64url(randomBytes(32))`, `challenge = b64url(sha256(verifier))`, `uuid = randomUUID()`.
2. Browser opens `https://cursor.com/loginDeepControl?challenge=<sha256>&uuid=<uuid>&mode=login&redirectTarget=cli` (via `xdg-open`; suppressed by `NO_OPEN_BROWSER`, then manual paste).
3. CLI polls `GET https://api2.cursor.sh/auth/poll?uuid=<uuid>&verifier=<verifier>` — up to 150 tries, 1s interval; 404 = keep waiting, 403 = abort. Success returns the token pair.
```

---

## Grant classification (cursor-grant)

**Class: hosted authenticator + PKCE-flavored poll. Not RFC 8628 device-code. Not RFC 8252 loopback for CLI login.**

| Hypothesis | Verdict | Why |
|---|---|---|
| RFC 8628 device-code | **No** | `device_code` / `device-code` count **0** in `index.js`. No user-code, no `/device` URI. |
| PKCE auth-code + loopback | **No (CLI login)** | No `localhost` callback in `startLogin`. `code_challenge` / `grant_type:authorization_code` / `http://localhost:8787/callback` are **MCP OAuth** (`aiserver.v1.StoreMcpOAuthPendingState`, `anysphere.cursor-mcp/oauth/callback`). |
| Hosted authenticator | **Yes** | Browser hits Cursor website `loginDeepControl`; CLI never receives an auth-code redirect. |
| PKCE-flavored | **Yes (shape only)** | `verifier = b64url(randomBytes(32))`, `challenge = b64url(sha256(verifier))`. Challenge goes on the **website URL**; verifier is sent on **`/auth/poll`**, not to a token endpoint as `code_verifier`. Not RFC 6749 `authorization_code`. |

### Login mint (from `../cursor-config/dist/index.js` class `O`, `index.js` ~L3913697)

```
startLogin():
  verifier  = b64url(randomBytes(32))
  challenge = b64url(sha256(verifier))
  uuid      = randomUUID()
  loginUrl  = ${websiteUrl}/loginDeepControl?challenge=${challenge}&uuid=${uuid}&mode=login&redirectTarget=cli
  metadata  = {uuid, verifier}

waitForResult / poll:
  GET ${apiUrl}/auth/poll?uuid=&verifier=
  maxAttempts=150, baseDelay=1000ms, backoff 1.2, cap 10000ms, 3 consecutive errors → null
  404 → keep waiting
  403 + JSON.error === "sign_in_policy_violation" → SignInPolicyViolationError
  200 JSON with keys accessToken + refreshToken → persist
```

Website default `CURSOR_WEBSITE_URL` else `https://cursor.com`.  
API default `CURSOR_API_BASE_URL` else `https://api2.cursor.sh` (also `-e` / `CURSOR_API_ENDPOINT` via `service-urls.ts` prod table).

`handleLogin` (`7792.index.js` `./src/commands/login.ts`):

- Prints `Starting login process...` then `Waiting for browser authentication...`
- If `open-browser` can fire: `If your browser didn't open, use this link:\n${loginUrl}` and `xdg-open`
- Else (SSH / `NO_OPEN_BROWSER`): `Open a browser and navigate to this link: ${loginUrl}`
- TTY: `Press q to show a QR code to log in from another device.`
- On success: `setAuthentication(accessToken, refreshToken)` → `Authentication tokens stored securely.` then ConnectRPC `DashboardService/GetMe`

**No login was fired this walk.** Poll success schema inferred from the `accessToken in m && refreshToken in m` guard plus live file keys.

### API-key bypass (not the login grant)

`loginWithApiKey`: `POST ${apiUrl}/auth/exchange_user_api_key` with `Authorization: Bearer ${CURSOR_API_KEY}` and empty JSON body. Same token-pair shape. CLI `--api-key` / env `CURSOR_API_KEY`.

### Hidden direct token

`--auth-token <token>` (`.hideHelp()`) / `CURSOR_AUTH_TOKEN` — “Auth token to use directly”. Origin treats this as a Bearer and **does not** read `~/.config/cursor/auth.json`.

### Dev-only (gated)

`dev-login` → `GET ${endpoint}/auth/cursor_dev_session_token` (default `https://localhost:8000`). Not prod.

---

## Token storage (schema only — no values)

### Live Linux file

| Item | Value |
|---|---|
| Path | `~/.config/cursor/auth.json` |
| Mode | `0600` (stat `0o100600`) |
| Size | 875 |
| Keys | **exactly** `accessToken`, `refreshToken` (both `str`) |
| Lengths | 415 / 415 |
| Prefix class | JWT `eyJhbG…` (HS256) — **values not dumped** |

`writeAuthData` writes `JSON.stringify(e, null, 2)` with `mode: 384` (0600) then `chmod 0600`. `setAuthentication` may also persist optional `apiKey` + `bedrockCredentials`; **live file has neither**.

### `getAuthFilePath(domain)` — domain is `"cursor"`

```
win32:  %APPDATA%/Cursor/auth.json     (title-case of domain)
darwin: ~/.cursor/auth.json
else:   $XDG_CONFIG_HOME/cursor/auth.json  else ~/.config/cursor/auth.json
```

Factory (`cli-credentials` `function p`):

```
store = AGENT_CLI_CREDENTIAL_STORE || "default"
memory → in-memory
file   → FileStore(domain)
default + darwin → Keychain(domain)
default + linux  → FileStore(domain)
```

This host: `XDG_CONFIG_HOME=/home/vgpnk/.config` → file store → `~/.config/cursor/auth.json`. Matches live disk.

**Trap:** `CURSOR_CONFIG_DIR` helper `se()` is a **different** path: env override, else `$XDG_CONFIG_HOME/cursor`, else **`~/.cursor`** (no `.config`). Token land does **not** use `se()`. Naive “tokens in `~/.cursor`” is wrong on Linux.

`~/.cursor/` on this host: `cli-config.json`, `argv.json`, `agent-cli-state.json` (keys `version`, `hasShownAgentCommandTip`, `hasClearedLegacyStatsigFields`). **No tokens.**

### JWT claims (decoded payload keys only)

Both `accessToken` and `refreshToken` are HS256 JWTs, `typ=JWT`, claim set:

| Claim | Value (non-secret) |
|---|---|
| `iss` | `https://authentication.cursor.sh` |
| `aud` | `https://cursor.com` |
| `type` | `session` |
| `scope` | `openid profile email offline_access` |
| `exp` | `1792770820` = **2026-10-23T15:53:40Z** |
| `sub` | `github\|user_*` (matches `cli-config.json` `authInfo.authId`) |
| other keys | `time`, `randomness` (not printed) |

Expiring-soon check in bundle: `exp - now < 300` seconds.

### Refresh

| Path | cursor-agent 2026.08.11-e8db854 | Origin `2026.08.24-21-50-47-ef4ede3` |
|---|---|---|
| Session pair from login | **No `/oauth/token` call found** in agent login/refresh. `isTokenExpiringSoon` refresh closure **re-exchanges `CURSOR_API_KEY`** if present; otherwise keeps current JWT. | `refreshSessionToken`: `POST ${api2}/oauth/token` body `{grant_type:"refresh_token", refresh_token}` → `access_token` |
| API-key sessions | `POST /auth/exchange_user_api_key` | same |

`index.js` `/oauth/token` hit is MCP SDK URL classification, not the CLI login refresher. **Session refresh URL for a pi-owned Cursor oauth object is Origin's `https://api2.cursor.sh/oauth/token` (observed in Origin source, not exercised).**

---

## Env / flags (auth-relevant)

| Name | Role |
|---|---|
| `NO_OPEN_BROWSER` | Login skips `xdg-open`; prints URL. Also rejects programmatic open with `Browser opening disabled`. SSH session also skips open. |
| `CURSOR_API_KEY` / `--api-key` | Bypass OAuth; exchange at `/auth/exchange_user_api_key`. |
| `CURSOR_AUTH_TOKEN` / `--auth-token` | Hidden; use token directly as Bearer (Origin documents this; agent flag exists). |
| `AGENT_CLI_CREDENTIAL_STORE` | `file` \| `memory` \| unset=`default`. Wrapper skips Node `--use-system-ca` when `file`. |
| `CURSOR_API_ENDPOINT` / `-e` | Control-plane URL. Default `https://api2.cursor.sh`. |
| `CURSOR_API_BASE_URL` | Login poll/exchange base (cursor-config `N()`). Default `https://api2.cursor.sh`. |
| `CURSOR_WEBSITE_URL` / `--website-url` | Browser login host. Default `https://cursor.com`. |
| `CURSOR_CONFIG_DIR` | Config dir helper — **not** `getAuthFilePath`. |
| `CURSOR_DATA_DIR` | Data/worktrees; default `~/.cursor`. |
| `CURSOR_INVOKED_AS` | Set by wrapper to basename (`cursor-agent`). xask refuses argv0 `agent`. |
| `CURSOR_MDM_SIGN_IN_POLICY_JSON` | Optional MDM JSON; else `~/.cursor/policy.json`. Poll sends `x-cursor-mdm-signin-policy`. |
| `CURSOR_AGENT_CLI_AUTHLESS_MODE` | If not `"true"`, DNS-prewarm `api2.cursor.sh`. |
| `HTTPS_PROXY` / `https_proxy` | undici dispatcher for poll. |

Prod table (`./src/utils/service-urls.ts`):

| env | `apiUrl` | `websiteUrl` | `metricsUrl` |
|---|---|---|---|
| prod | `https://api2.cursor.sh` | `https://cursor.com` | `https://api3.cursor.sh` |
| playground | `https://api.playground.cursor.sh` | `https://playground.cursor.com` | — |
| staging | `https://staging.cursor.sh` | `https://staging.cursor.sh` | — |
| dev-staging | `https://dev-staging.cursor.sh` | same | — |
| localhost | `https://localhost:8000` | same | — |

Help also lists `--header`, `--agent-endpoint`, `--base-url` / `CURSOR_LOCAL_AGENT_BASE_URL` (local OpenAI/Anthropic provider — not Cursor OAuth).

---

## How the agent uses the Bearer on `api2.cursor.sh`

ConnectRPC (`@connectrpc/connect-node`, HTTP/1.1) interceptor:

```
credentialManager.getAccessToken() → header "authorization" = `Bearer ${token}`
baseUrl = endpoint (default https://api2.cursor.sh)
```

Not OpenAI `/v1/chat/completions` (count **0**). Agent RPC includes `agent.v1.AgentService` (`Run` bidi, `RunSSE`, `RunPoll`) plus `aiserver.v1.DashboardService/GetMe`. A `models.json` `baseUrl` + Bearer against an OpenAI-compat stub will not speak this protocol.

Cached runtime (schema, `~/.config/cursor/cli-config.json`, **not tokens**):

- `autoReviewAvailabilityCache.backendUrl` / `serverConfigCache.backendUrl`: `https://api2.cursor.sh`
- `serverConfigCache.agentUrlConfig.agentUrl`: `https://agentn.global.api5.cursor.sh`
- `authInfo` keys: `email`, `displayName`, `userId`, `authId` (UX copy of GetMe; not the JWT)

`status --format json` (redacted identifiers as schema):

```json
{
  "status": "authenticated",
  "isAuthenticated": true,
  "hasAccessToken": true,
  "hasRefreshToken": true,
  "userInfo": { "email": "<redacted>", "userId": "<int>", "firstName": "…", "lastName": "…", "createdAt": "ISO-8601" }
}
```

Already authenticated; login was **not** re-fired.

---

## `api2.cursor.sh` vs `origin.cursor.com` vs Origin CLI

| Host | Role |
|---|---|
| `https://api2.cursor.sh` | **Agent + login poll + API-key exchange + Origin GetMe + Origin `/oauth/token`.** cursor-agent `-e` default. Origin `DEFAULT_API_BASE_URL` / `DEFAULT_AUTH_ENDPOINT`. |
| `https://cursor.com` | Hosted login pages (`/loginDeepControl`). |
| `https://authentication.cursor.sh` | JWT `iss` only (no login URL in CLI). |
| `origin.cursor.com` / `api.origin.cursor.com` | Origin **code-forge / git** (`DEFAULT_ENDPOINT`). cursor-agent allowlist `["origin.cursor.com"]` + regex `^origin(-[a-z0-9]+)?\.cursor\.com$` next to `Authorization: Basic x-access-token:…` git-credential helper. **Not** the agent login/token endpoint. |
| `https://api.cursor.com` | Origin public REST (`origin api` → `/v1/origin`). Distinct product surface. |
| `https://api3.cursor.sh` | metrics. |
| `https://agentn.global.api5.cursor.sh` | cached agent URL in cli-config (runtime, not login). |

### Origin CLI (installed, **not logged in**)

- PATH: `~/.local/bin/origin` → `~/.local/share/cursor/origin/2026.08.24-21-50-47-ef4ede3/origin` (`2026.08.24-21-50-47-ef4ede3`)
- `origin auth status`: `Not logged in. Run origin auth login to sign in.`
- Token land: `~/.config/origin-cli/credentials.json` (mode 0600) **or** macOS keychain service `origin-cli-credentials` / account `origin-cli-user`. **Does not read `~/.config/cursor/auth.json`.** Live dir has only `config.json` keys `{channel, channelExplicit}` — no credentials file.
- **Same grant as cursor-agent**, `redirectTarget=origin` instead of `cli`. Same poll URL/params/limits. Same `{accessToken, refreshToken}` success guard.
- Extra stored keys after login (from source, not live): `authMethod: "login"|"api-key"`, `endpoint`, optional `apiKey`, `publicUserId`.
- `CURSOR_AUTH_TOKEN` wins over stored creds (`source: "auth-token"`).
- GetMe: `POST https://api2.cursor.sh/aiserver.v1.DashboardService/GetMe` with `Authorization: Bearer ${accessToken}` + `Connect-Protocol-Version: 1`.

### Does `api2.cursor.sh` accept the same Bearer Origin uses?

**Method-level: yes for the session JWT minted by `/auth/poll`.** Both CLIs persist that pair and send it as `Authorization: Bearer` to `api2.cursor.sh` ConnectRPC (`GetMe` observed in Origin; agent interceptors do the same). JWT `aud` is `https://cursor.com`, not an Origin-specific audience.

**Not verified live** (would require sending a secret). **Not** the same as Origin git Basic-auth to `origin.cursor.com`, and **not** proven for `api.cursor.com/v1/origin` installation tokens (`oit_`) / EdDSA app JWTs.

Kernel-copy implication: slurping `~/.config/cursor/auth.json` into pi **or** pointing `"key": "!jq … accessToken"` is still E-kernel-copy. Origin `credentials.json` is a **third** Cursor kernel (`~/.config/origin-cli/`), currently empty.

---

## Wrapper / xask (process wrap — Path W)

`cursor-agent` bash wrapper (`versions/…/cursor-agent`):

- `CURSOR_INVOKED_AS=$(basename "$0")`
- `NODE_COMPILE_CACHE` → `~/.cache/cursor-compile-cache`
- If `AGENT_CLI_CREDENTIAL_STORE=file`, skip `--use-system-ca`
- `exec` bundled `node` + `index.js`

xask cursor lane (`/home/vgpnk/.local/bin/xask`): `resolve_cursor_agent` refuses argv0 `agent`; exec

```
cursor-agent -p --mode ask --trust --output-format text --model <cli-id> --workspace $XASK_CURSOR_WORKSPACE|$PWD -- <prompt>
```

Never `--yolo`/`-f`. xask does **not** speak `api2.cursor.sh` itself.

---

## Method-unlock for a future pi provider (observe only — no implement)

| Path | How | Unlocks grant? | Kernel-copy? |
|---|---|---|---|
| **W wrap** | Extension `streamSimple` execs the xask argv. Tokens stay in `~/.config/cursor/auth.json`. | **No** | No if file unread |
| **P pointer** | `"key": "!…"` that prints Cursor `accessToken` | Weak | **Yes — forbidden** |
| **N native** | Pi-owned `oauth.login`: open `loginDeepControl?redirectTarget=cli` (burnerchrome / `NO_OPEN_BROWSER` paste), poll `GET api2.cursor.sh/auth/poll`, store `{type:oauth, access, refresh, expires}` under a **new** pi provider id; `streamSimple` = ConnectRPC `agent.v1.AgentService` with Bearer. Refresh via Origin's `POST /oauth/token`. | **Yes** | No if independently minted |
| **R reuse** | Same mint as N; do not slurp the existing file | Yes | No |
| Origin-as-Rosetta | `origin auth login` then `CURSOR_AUTH_TOKEN` / Origin `getAuth` | Same poll grant | Origin kernel ≠ pi kernel; still do not copy files |

Overfit later (not this scout): model `kimi-k3-max`, prompt PONG, `pi -p --no-session`. Hangar FIRST stays L1 `xask --provider cursor --model-id kimi-k3-max --gs` until M_final AGENTS.md.

---

## Status vs `~/.pi/agent/auth.json` (no-kernel-copy)

Pi auth keys this walk (types only): `qwen-token-plan` (`api_key`), `openai-codex` (`oauth`), `xai` (`oauth`), `kimi-coding` (`oauth`). **No `cursor` key.** Cursor tokens were not copied.

---

# State

- obs: Linux token file `~/.config/cursor/auth.json` mode 0600 keys `{accessToken, refreshToken}` only [certain] — source: live stat + `getAuthFilePath` in `~/.local/share/cursor-agent/versions/2026.08.11-e8db854/index.js` — axis: no-kernel-copy
- obs: `~/.cursor/` is UX (`cli-config.json`, `argv.json`, `agent-cli-state.json`), not token land [certain] — source: listing + `getAuthFilePath` linux branch — axis: no-kernel-copy
- obs: login grant = hosted `https://cursor.com/loginDeepControl?challenge&uuid&mode=login&redirectTarget=cli` + poll `GET https://api2.cursor.sh/auth/poll?uuid&verifier` (150×, 404 wait, 403 `sign_in_policy_violation`) [certain] — source: `index.js` class `O` `startLogin`/`waitForResult`; `7792.index.js` `handleLogin` — axis: cursor-grant
- obs: not device-code (`device_code` count 0); not CLI loopback; MCP PKCE/loopback is a different flow [certain] — source: `index.js` string counts + `localhost:8787` MCP callback — axis: cursor-grant
- obs: API-key path `POST /auth/exchange_user_api_key` Bearer API key → same token pair [certain] — source: `loginWithApiKey` — axis: method-unlock
- obs: JWT `iss=https://authentication.cursor.sh` `aud=https://cursor.com` `type=session` `exp=2026-10-23T15:53:40Z` [certain] — source: decoded claim keys only — axis: method-unlock
- obs: agent traffic is ConnectRPC Bearer to `api2.cursor.sh`, not OpenAI chat completions [certain] — source: interceptors + `agent.v1.AgentService`; `chat/completions` count 0 — axis: method-unlock
- obs: Origin uses the **same poll grant** (`redirectTarget=origin`), stores `~/.config/origin-cli/credentials.json`, refreshes via `POST api2.cursor.sh/oauth/token` [certain] — source: Origin ELF strings at `generateLoginParams`/`pollForLogin`/`refreshSessionToken` — axis: cursor-grant
- obs: `origin.cursor.com` is git/code-forge allowlist, not login [certain] — source: agent `Xl=["origin.cursor.com"]`; Origin `DEFAULT_ENDPOINT=https://api.origin.cursor.com` — axis: method-unlock
- inf: session JWT minted by `/auth/poll` is accepted as Bearer on `api2.cursor.sh` GetMe/agent RPCs for both CLIs [moderate] — source: shared mint + Origin GetMe + agent interceptor; **not live-probed** — axis: method-unlock
- gap: cursor-agent itself does not call `/oauth/token` for session refresh; long-lived JWT (~2 months on this file). Pi native refresh should copy Origin's POST, not the agent's API-key-only refresher.
- gap: `/auth/poll` extra JSON fields beyond `{accessToken, refreshToken}` not observed (login not fired).
- gap: whether `api.cursor.com/v1/origin` accepts the agent session JWT (Origin public REST) — unverified.

# Unknowns

- poll-success-extra-fields: full `/auth/poll` JSON — affects: pi oauth persist shape (`expires` must be derived from JWT `exp`)
- agent-session-refresh: does cursor-agent ever rotate the login pair without an API key? — affects: Path N refresh implementation
- api-cursor-com-bearer: session JWT vs Origin `oit_` tokens — affects: wrongly targeting `api.cursor.com` from a pi provider
- live-bearer-probe: not run (E-browser / secrets) — affects: “same Bearer” claim stays method-level not e2e

Login was not fired. Tokens were not copied. Hangar FIRST remains xask.
