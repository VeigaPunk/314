# pi OAuth map (SSoT) — 0.84.3

**Owner:** `gx-scout-oauth-map`  
**Date:** 2026-08-25  
**Campaign:** `.xbgst/plan-r0-cursor-oauth-pi.md` M01 · freeze `.xbgst/r1-cursor-oauth-freeze.md`  
**Gate:** `PI_OAUTH_MAP_OK`  
**Axes:** oauth-map ↑ · method-unlock ↑ · no-kernel-copy ↑  
**Scope:** read-only pi 0.84.3 package + this file. **No `/login`.** **No `cursor-agent login`.** **No `origin auth login`.** **No secrets pasted.** Client secrets absent from oauth tree (`rg client_secret` → none). Public `CLIENT_ID` constants named, values not copied.

**Package (live disk):**  
`~/.npm/_npx/99fca8174466655b/node_modules/@earendil-works/pi-coding-agent/` `@earendil-works/pi-coding-agent` **0.84.3**  
nested `node_modules/@earendil-works/pi-ai/dist/auth/oauth/` — seven loaders + helpers.

Citations below use that tree as `pi-ai/…` and the coding-agent tree as `pi/…`.

---

## xask (mandatory FIRST)

First pin: wrapper timeout (killed). Retry: PATH `xask --provider cursor --model-id kimi-k3-max --gs` **exit 0** (not dry). Native unbundled `pi-ai/dist/auth/oauth/*.js` is SSoT for file:line; consult used bundled `dist/bundle/chunks/*`. Consult matched grant split. Consult env name `$PI_AGENT_DIR` is **wrong** vs native `PI_CODING_AGENT_DIR` (`pi/dist/config.js:404-405`). Consult decoded public client_ids — **not copied here**.

<raw_output>
All seven are builtin providers in `dist/bundle/chunks/chunk-E5KXRMZK.js` via `createProvider({id, auth:{apiKey?, oauth: lazyOAuth({name, isSubscription, loginLabel?, load})}})`. `lazyOAuth` memoizes `load()` → `importOAuthModule("./<id>.ts")` → bundled chunk `dist/bundle/chunks/<id>.js` exporting `{name, login(interaction), refresh(credential, signal), toAuth(credential)}`.
</raw_output>

---

## Registry — seven bundled loaders; no cursor

`pi-ai/dist/auth/oauth/load.d.ts` `OAuthFlowLoaders` keys: `anthropic`, `openaiCodex`, `githubCopilot`, `openrouter`, `kimiCoding`, `xai`, `radius`.

`pi-ai/dist/auth/oauth/load.js:24-57` — `loadAnthropicOAuth` / `loadOpenAICodexOAuth` / `loadGitHubCopilotOAuth` / `loadOpenRouterOAuth` / `loadKimiCodingOAuth` / `loadXaiOAuth` / `loadRadiusOAuth`. Variable `importOAuthModule("./….ts")` so bundlers cannot follow Node `http`/`crypto` (`load.js:9-18`).

`lazyOAuth` (`pi-ai/dist/auth/helpers.js:38-51`) wraps those loaders so providers advertise oauth without importing Node-only flow until first `login`/`refresh`/`toAuth`.

`KnownProvider` (`pi-ai/dist/types.d.ts:19`) lists `anthropic` | `openai-codex` | `github-copilot` | `openrouter` | `kimi-coding` | `xai` | `radius` | `qwen-token-plan` | … — **no `"cursor"`**. `rg cursor types.d.ts` empty. `pi-ai/dist/env-api-keys.js` has no cursor env.

On-disk oauth JS: `anthropic.js` `openai-codex.js` `github-copilot.js` `openrouter.js` `kimi-coding.js` `xai.js` `radius.js` plus helpers `pkce.js` `device-code.js` `oauth-page.js` `load.js`. **No `google.js` / `cursor.js`.**

Shared PKCE: `pi-ai/dist/auth/oauth/pkce.js:19-29` S256 (`crypto.subtle.digest("SHA-256")`).  
Shared RFC 8628 poller: `pi-ai/dist/auth/oauth/device-code.js:26-68` (`interval` default 5 s, `slow_down` +5 s / server interval).

---

## Token land (`~/.pi/agent/auth.json`)

| Step | Citation |
|---|---|
| path | `getAgentDir()` = `$PI_CODING_AGENT_DIR` or `~/.pi/agent` (`pi/dist/config.js:402-405,420-437`). `getAuthPath()` = `join(getAgentDir(), "auth.json")`. |
| write | `FileAuthStorageBackend` `AUTH_FILE_WRITE_OPTIONS` mode `0o600` (`pi/dist/core/auth-storage.js:15,19,30`). Parent dir `0o700` (`:25`). `proper-lockfile` (`:7,39,85`). |
| oauth schema | `{type:"oauth", access:string, refresh:string, expires:number finite}` (`auth-storage.js:195-199`). Extra keys allowed (not stripped): live `openai-codex` has `accountId`. |
| api_key schema | `{type:"api_key", key?:string, env?:Record<string,string>}` (`:185-193`). `key` may be `"!command"` or `"$ENV"`. |
| persist after login | `Models.login` → `credentials.modify(providerId, async () => credential)` (`pi-ai/dist/models.js:292-313`). Interactive TUI only (`/login`); no RPC login. |
| docs | tokens after `/login` in `~/.pi/agent/auth.json` (`pi/docs/providers.md:26,185`). File `0600` (`:139`). Resolution: CLI `--api-key` → `auth.json` → env → `models.json` (`:310-317`). |

**Kernel split (no-kernel-copy):** this file is **not** `~/.config/cursor/auth.json`, **not** `~/.prime/agent/auth.json`, **not** `~/.grok/auth.json`. Freeze **E-kernel-copy: Forbidden** to copy Cursor tokens into pi, including `"key": "!…"` that prints a Cursor kernel secret.

**Host keys only (this walk, no values):** `~/.pi/agent/auth.json` mode `0600` top_keys `['kimi-coding','openai-codex','qwen-token-plan','xai']`. Types: `qwen-token-plan`=`api_key` inner `['key','type']` (`!` pointer); `openai-codex`/`xai`/`kimi-coding`=`oauth`. **No `cursor` / `openrouter` / `anthropic` / `github-copilot` / `radius`.** Plan Phase 0 said qwen-only; live M04 native oauth already landed (`gx-oauth-live.md`). **Do not copy Cursor into this file.**

---

## Refresh + print

`resolveStoredOAuth` (`pi-ai/dist/auth/resolve.js:62-107`):

- Default window `DEFAULT_OAUTH_MINIMUM_VALIDITY_MS = 5 * 60 * 1000` (`:62`).
- Refresh if `Date.now() + max(5m, minOAuthValidityMs??0) >= expires` (`:70-71`).
- Under `credentials.modify` lock; `oauth.refresh` with 15 s timeout (`:83-87`). Stored cred preserved on failure (`ModelsError("oauth", …)` — does not wipe).
- Then `oauth.toAuth(credential)` (`:110`).

`pi auth` (`pi/dist/cli/auth-command.js:20-25`, live `--help`):

```
pi auth print-api-key [--provider <provider>] [--model <model>]
pi auth print-bearer-token [--provider <provider>] [--model <model>] [--min-expiry <duration>]
pi auth check [--provider <provider>] [--model <model>] [--json] [--credentials] [--no-refresh]
```

`print-bearer-token` (`pi/dist/cli/credential-print.js:3,47-51`): **oauth-only** (`kind === "bearer_token" && type !== "oauth"` skip). Calls `ModelRuntime.getAuth` with `minOAuthValidityMs` default **30m** (`DEFAULT_BEARER_TOKEN_MIN_EXPIRY_MS = 30 * 60_000`). `print-api-key` **skips oauth**. Help example: `pi auth print-bearer-token --provider openai-codex` (`pi/dist/cli/args.js:321`).

`getAuthCredential` (`auth-command.js:97-101`): `auth.apiKey` else `Authorization: Bearer …` header (kimi-coding path).

`auth check` refreshes expired OAuth unless `--no-refresh`.

---

## Built-in pi OAuth table (verified + file:line)

Client identifiers: constant **names** only. No `client_secret` in `pi-ai/dist/auth/oauth/`.

| Provider id | Other CLI / IdP | Grant | Browser / callback | Token land | Refresh / print |
|---|---|---|---|---|---|
| `anthropic` | Claude Pro/Max | PKCE auth-code S256 | loopback `PI_OAUTH_CALLBACK_HOST`\|\|`127.0.0.1` **:53692** `/callback`; redirect `http://localhost:53692/callback`; paste-redirect | `{type:oauth, access, refresh, expires}` under `anthropic`; expires skew −5m | `grant_type=refresh_token` → `platform.claude.com/v1/oauth/token`; `print-bearer-token --provider anthropic` |
| `openai-codex` | ChatGPT Codex | **picker:** PKCE browser **or** Codex deviceauth | browser: `127.0.0.1:1455/auth/callback` (`PI_OAUTH_CALLBACK_HOST`); device: user visits `https://auth.openai.com/codex/device` | oauth + extra `accountId` from JWT claim `https://api.openai.com/auth`.chatgpt_account_id | `refresh_token` → `auth.openai.com/oauth/token`; print-bearer (help example) |
| `github-copilot` | GitHub Copilot | RFC 8628 device (`urn:ietf:params:oauth:grant-type:device_code`) | **no** loopback; TUI shows server `verification_uri` (github.com → `/login/device`). **Does not** `openBrowser` | oauth; GitHub token in `refresh`, Copilot token in `access`; optional `enterpriseUrl`, `availableModelIds` | **no** refresh_token grant; GET `copilot_internal/v2/token` with GitHub Bearer; print-bearer if type=oauth |
| `openrouter` | OpenRouter | PKCE; **mints a user API key** (not a classic pair) | ephemeral `listen(0)` + path `/oauth/callback/<uuid>`; paste final redirect | `{type:oauth, access: body.key, refresh:"", expires: MAX_SAFE_INTEGER}` | `refresh` no-op returns credential; **`print-api-key`** also possible if stored as api_key; minted oauth still type=oauth so bearer print works on `access` |
| `kimi-coding` | Kimi Code / `auth.kimi.com` | RFC 8628 device | no loopback; notify `verification_uri_complete` | oauth; Bearer to `https://api.kimi.com/coding` | `refresh_token` → `{host}/api/oauth/token` (≤3 retries); print-bearer |
| `xai` | grok / X subscription | RFC 8628 device | no loopback; `https://auth.x.ai/oauth2/device/code`; TUI `verification_uri(_complete)` https-only | oauth; skew −5m; default lifetime 3600s | `refresh_token` → `auth.x.ai/oauth2/token`; keeps old refresh if omitted; `/login xai` then "Use a subscription"; API key still `XAI_API_KEY` |
| `radius` | pi-messages gateway | **picker:** PKCE loopback **and** device-code | loopback **hardcoded** `127.0.0.1:1456/oauth/callback` (**no** `PI_OAUTH_CALLBACK_HOST`); device `GET/POST` on gateway | oauth; catalog `models-store.json` | `refresh_token` → `{gateway}/v1/oauth/token`; models.json `"oauth":"radius"` only dynamic OAuth type |
| `qwen-token-plan` | Token Plan CLI pointer | **not OAuth** | none | `{type:api_key, key:"!token-plan-key"}` | `print-api-key --provider qwen-token-plan`; **not** bearer |
| `cursor` | cursor-agent 2026.08.11-e8db854 | **not in pi** | stub below | **not in pi today** | cannot `print-bearer-token --provider cursor` |
| Origin CLI | `origin` 2026.08.24-21-50-47-ef4ede3 | **not in pi** | stub below | Origin kernel `~/.config/origin-cli/` (channel only on this host) | peers: `origin-cli-auth.md` |

Custom: extension `oauth.{login, refreshToken, getApiKey}` (gitlab-duo). JSON `models.json` cannot declare a generic PKCE provider — only `oauth: "radius"` plus api_key/`!command` (`pi/docs/models.md:139`).

---

## Per-loader citations

### `anthropic` — PKCE loopback

Wiring: `pi-ai/dist/providers/anthropic.js:41-50` `id:"anthropic"` `lazyOAuth({load: loadAnthropicOAuth})` + apiKey.  
Constants (`anthropic.js:13-20`): `AUTHORIZE_URL=https://claude.ai/oauth/authorize`; `TOKEN_URL=https://platform.claude.com/v1/oauth/token`; `CALLBACK_PORT=53692`; `CALLBACK_PATH=/callback`; `CLIENT_ID` identifier (base64-obfuscated; **not** a secret).  
Login (`:201-219,262`): `grant_type=authorization_code` + PKCE S256; `notify type:auth_url`; raced with `manual_code` paste of redirect URL/code.  
Refresh (`:273-279`): `grant_type=refresh_token`. Export `anthropicOAuth` (`:299-307`) `toAuth` → `{apiKey: access}`. Skew −5m (`:185`).

**Policy:** titanium skip Claude `/login` (freeze / mailbox deny). Capability exists; do **not** fire.

### `openai-codex` — PKCE **or** Codex deviceauth

Wiring: `providers/openai-codex.js:6-16` **oauth-only** (no apiKey method); `baseUrl=https://chatgpt.com/backend-api`.  
Constants (`openai-codex.js:22-37`): `AUTH_BASE_URL=https://auth.openai.com`; `CLIENT_ID` identifier `app_EMoamEEZ73f0CkXaXp7hrann` (public app id); `REDIRECT_URI=http://localhost:1455/auth/callback`; `DEVICE_VERIFICATION_URI=…/codex/device`; `DEVICE_REDIRECT_URI=…/deviceauth/callback`. Callback host env `PI_OAUTH_CALLBACK_HOST` (`:36-37`); listen **1455** (`:294`).  
Picker (`:430-447`): `"Select OpenAI Codex login method:"` → `"Browser login (default)"` / `"Device code login (headless)"`.  
Browser: PKCE S256 (`:229-243`) `originator=pi`. Token POST form `grant_type=authorization_code` (`:113-121`).  
Device: **not** RFC 8628 urn. `POST /api/accounts/deviceauth/usercode` JSON `{client_id}` (`:147-150`); poll `deviceauth/token` `{device_auth_id, user_code}` (`:182-188`); then **authorization_code** exchange with `DEVICE_REDIRECT_URI`.  
Persist extras: `accountId` required (`:320-337`). Refresh form `grant_type=refresh_token` (`:127-136`).

### `github-copilot` — RFC 8628 then Copilot mint

Wiring: `providers/github-copilot.js:8-16` apiKey `COPILOT_GITHUB_TOKEN` + oauth.  
URLs (`github-copilot.js:28-32`): `https://{domain}/login/device/code`, `…/login/oauth/access_token`, `https://api.{domain}/copilot_internal/v2/token`.  
Device POST `client_id` + `scope=read:user` (`:164-165`). Poll grant `urn:ietf:params:oauth:grant-type:device_code` (`:220-222`).  
Enterprise prompt (`:339-348`) blank → `github.com`. `showDeviceCode` does **not** open a browser (peer `gx-scout-oauth-google-gh.md`). User URI is server `verification_uri` (`/login/device`), **not** POST `/login/device/code`.  
Refresh (`:244-267`): Bearer **stored GitHub token** (`refresh` field) → Copilot token in `access`; skew −5m. `toAuth` (`:379-390`) `apiKey=access` + `baseUrl` from token `proxy-ep` (`getBaseUrlFromToken`).

### `openrouter` — PKCE minted key

Header (`openrouter.js:1-8`): exchanges code for a **permanent user-controlled API key**.  
`AUTHORIZE_URL=https://openrouter.ai/auth`; `TOKEN_URL=https://openrouter.ai/api/v1/auth/keys` (`:17-18`).  
Callback: `listen(0, callbackHost)` (`:180`); path `/oauth/callback/${crypto.randomUUID()}` (`:211`). Host `PI_OAUTH_CALLBACK_HOST` (`:21-22`). Paste-redirect raced (`:236`). Exchange JSON `{code, code_verifier, code_challenge_method:"S256"}` (`:72`). Result `{type:oauth, access:body.key, refresh:"", expires:MAX_SAFE_INTEGER}` (`:100-107`). `refresh` identity (`:270`). Docs (`providers.md:47-52,26`).

### `kimi-coding` — RFC 8628

Wiring: `providers/kimi-coding.js:7-18` `baseUrl=https://api.kimi.com/coding`; apiKey `KIMI_API_KEY` + oauth.  
`CLIENT_ID` identifier UUID constant (`kimi-coding.js:11`). Host `KIMI_CODE_OAUTH_HOST` \|\| `KIMI_OAUTH_HOST` \|\| `https://auth.kimi.com` (`:12-19`).  
Device: `POST {host}/api/oauth/device_authorization` (`:51`). Poll `{host}/api/oauth/token` grant `urn:ietf:params:oauth:grant-type:device_code` (`:118-127`). Notify `verificationUriComplete` (`:226`).  
`toAuth` → `{headers:{Authorization: Bearer ${access}}}` (`:243-245`). Refresh `grant_type=refresh_token` with retries (`:175-195`).

### `xai` — RFC 8628

Wiring: `providers/xai.js:6-18` `baseUrl=https://api.x.ai/v1`; apiKey `XAI_API_KEY`; loginLabel `"Sign in with SuperGrok or X Premium"`.  
`XAI_DEVICE_CODE_URL=https://auth.x.ai/oauth2/device/code`; `XAI_TOKEN_URL=https://auth.x.ai/oauth2/token` (`xai.js:5-8`). `CLIENT_ID` identifier UUID constant. Device POST `referrer:"pi"` (`:115-118`). Token poll `urn:ietf:params:oauth:grant-type:device_code` (`:132-135`). Verification URI **https-only** (`:28-39`). Refresh `grant_type=refresh_token`; keep previous refresh if omitted (`:100-105,169-173`). Docs: `/login xai` then **Use a subscription** (`providers.md:42-45`).

### `radius` — PKCE **and** device; only JSON OAuth type

Wiring: `providers/radius.js:6-18` `loadRadiusOAuth({name, gateway})`; apiKey `RADIUS_API_KEY`. Default gateway `https://radius.pi.dev` (`radius-config.js:1`).  
Callback hardcoded `127.0.0.1:1456/oauth/callback` (`radius.js:22-25`) — **no** `PI_OAUTH_CALLBACK_HOST`. `OAUTH_CLIENT_ID="pi-gateway"` (`:29`).  
Discovery `GET {gateway}/v1/oauth` (`:32-33`). Token `POST {gateway}/v1/oauth/token` (`:76`). Device `POST {gateway}/v1/oauth/device` (`:210-213`).  
Picker (`:288-297`): browser vs `"device-code"`. Browser PKCE (`generatePKCE` import `:21`) + `grant_type=authorization_code` (`:199-201`). Device RFC 8628 (`:31,257`). Refresh `grant_type=refresh_token` (`:308-314`). Docs (`providers.md:54-56`); models.json `"oauth":"radius"` (`models.md:139`).

---

## How `/login` reaches tokens (pi)

1. TUI `/login` → auth-type selector when both apiKey+oauth exist (`Sign in with an account` first).  
2. `loginProvider` → `session.modelRuntime.login(providerId, "oauth", {prompt, notify, signal})`.  
3. `Models.login` (`models.js:292-313`) runs `provider.auth.oauth.login(interaction)` then `credentials.modify`.  
4. Extension adapters: `adaptOAuth` (`pi/dist/core/provider-composer.js:136-154`) maps `onAuth`→`auth_url`, `onDeviceCode`→`device_code`, `onPrompt`/`onSelect`/`onManualCodeInput` (`"Paste the authorization code"`).  
5. `showAuth` → `openBrowser` → Linux `xdg-open` (pane PATH shadow → burner CDP 9222; peer `gx-sentinel-oauth-xdg.md`). **`showDeviceCode` does not open a browser.**

---

## Custom-OAuth pattern (Path N reference)

`pi/examples/extensions/custom-provider-gitlab-duo/index.ts`:

- PKCE S256 (`:218-231`)
- authorize `https://gitlab.com/oauth/authorize` (`:245`); **paste** callback URL (`:246`) — redirect `http://127.0.0.1:8080/callback` (`:38`) **no** loopback server in the example
- token `POST …/oauth/token` `grant_type=authorization_code` (`:250-259`)
- `refreshToken` `grant_type=refresh_token` (`:277-285`)
- `registerProvider("gitlab-duo", { oauth:{ login, refreshToken, getApiKey: cred => cred.access }, streamSimple })` (`:382-404`)

Docs contract (`custom-provider.md:287-328,687-693`): `oauth.login` / `refreshToken` / `getApiKey`. This is the in-tree "add OAuth of another CLI" pattern.

---

## cursor-agent stub (tokens schema only; login not fired)

**Peers fill grant URL host:** `gx-the-revenger-cursor-cli` → `cursor-agent-recon.md`. This row is observe-only.

| Surface | Finding | Source |
|---|---|---|
| binary | `~/.local/bin/cursor-agent` → `~/.local/share/cursor-agent/versions/2026.08.11-e8db854/cursor-agent` | disk + `--version` |
| `login --help` | "Authenticate with Cursor. Set **NO_OPEN_BROWSER** to disable browser opening." No device-code flag | CLI help (not fired) |
| grant class (observe) | **Hosted browser login poller**, not pi PKCE loopback, not RFC 8628. `startLogin()` → `loginUrl` from `websiteUrl` → optional `xdg-open` unless `NO_OPEN_BROWSER` → `waitForResult` → `setAuthentication(accessToken, refreshToken)` | `…/7792.index.js` `startLogin`/`waitForResult`; `index.js` `process.env.NO_OPEN_BROWSER` early-return in open-browser. `6295.index.js`: `device_code=0`, `code_challenge=0`, `PKCE=0` |
| env | `CURSOR_API_KEY` (`--api-key`); `CURSOR_API_ENDPOINT` (`-e`, default `https://api2.cursor.sh`); `CURSOR_WEBSITE_URL` (hidden `--website-url`); `AGENT_CLI_CREDENTIAL_STORE`=`file`\|`memory`\|`default`; `NO_OPEN_BROWSER`; `CURSOR_AUTH_TOKEN` present in `5727.index.js` api-command-auth | `--help` + bundle strings |
| token file | `~/.config/cursor/auth.json` mode `0600` **keys `accessToken`, `refreshToken` only** (values not printed; nonempty strings). **Not** `~/.cursor/`. **Not** pi auth.json | python keys-only this walk; labrat `gx-labrat-cursor-status.md` |
| status (no login) | `status --format json` keys `hasAccessToken`, `hasRefreshToken`, `isAuthenticated`, `status`, `userInfo` — **no token values**. Authenticated on this host | labrat + this walk (email redacted elsewhere) |
| models | `--list-models` includes `kimi-k3-max` | labrat |
| pi | **no** KnownProvider, **no** print-bearer for cursor | `types.d.ts:19` |

`api2.cursor.sh` is Cursor's agent endpoint (ConnectRPC in the CLI tree), **not** openai-completions. A `models.json` `baseUrl` + Bearer is unlikely to speak it (plan Path N vs W).

---

## Origin CLI stub (more-exposed Cursor auth; peers fill)

**Peers:** `gx-labrat-origin-install.md` (install/help). Full auth RE → `origin-cli-auth.md`. This row is stub + live `--help` / strings. **Login not fired.** `origin auth status` this walk: `Not logged in. Run origin auth login to sign in.` (exit 1).

| Surface | Finding | Source |
|---|---|---|
| binary | `~/.local/bin/origin` → `~/.local/share/cursor/origin/2026.08.24-21-50-47-ef4ede3/origin` (legacy hardlink `co` in version dir, **not** on PATH) | install labrat + `origin --version` |
| `origin auth` | `login` / `setup-git` / `status` / `logout` | `origin auth --help` |
| `origin auth login --help` | "Log in via browser". Flags: `--api-key`, `--local`. **`--auth-token` not listed in help** | CLI help |
| env / flags (binary) | `CURSOR_API_KEY` (login `--api-key`; Bearer). `CURSOR_AUTH_TOKEN` mapped `"--auth-token": "CURSOR_AUTH_TOKEN"`; code `accessToken: authToken, source: "auth-token"`; status `env:CURSOR_AUTH_TOKEN`. `CURSOR_ORIGIN_ENDPOINT` (setup-git `--host`) | ELF `strings` (identifiers only) |
| API | `origin api` → authenticated REST `https://api.cursor.com/v1/origin` | `origin api --help` |
| config | `~/.config/origin-cli/config.json` mode `0600` keys **`channel`, `channelExplicit` only** — no tokens | python keys-only |
| vs cursor-agent | Distinct binary, distinct config dir, Origin **not** logged in while cursor-agent **is**. Same-account? **unknown** | freeze E-origin; this walk |
| freeze | E-origin fold; E-browser no login fire Round 1; install allowed | `r1-cursor-oauth-freeze.md` |

Public: GitHub `anysphere/origin-cli-asdf`; installer `https://downloads.cursor.com/origin/install.sh`. Not opsworks-co/origin-cli.

---

## Method-unlock (no implementation this round)

| Path | Mechanism | Unlocks OAuth method? | Kernel-copy? | Round 1 |
|---|---|---|---|---|
| **W wrap** | Extension `streamSimple` execs `cursor-agent -p --mode ask --trust --model kimi-k3-max` (xask argv). Dummy api_key so `/model` lists | **no** | no if tokens stay in `~/.config/cursor` | not implemented |
| **P pointer** | `"key": "!<print-cursor-token>"` | weak | **yes — rejected E-kernel-copy** | banned |
| **N native** | Extension `oauth.login` like gitlab-duo; pi-owned `{type:oauth}` under new provider id; `streamSimple` speaks Cursor HTTP | **yes** | no if independently obtained | not implemented |
| **R reuse** | do not copy file; pi-owned login/refresh; existing cursor-agent session is evidence login works, not a source to slurp | yes | no | not implemented |
| **Origin-as-Rosetta** | documented Cursor auth layer (`origin auth login`, `CURSOR_AUTH_TOKEN` Bearer, `CURSOR_API_KEY`). Distinct CLI | maybe (exposed surface) | no if Origin-owned creds stay out of pi copy | map only; Origin not logged in |

Freeze **E-cursor-path deferred** until after this map. **E-prior-M04 park** native xai/codex/kimi `/login` as *new* fire this campaign (already live on host from prior wave — do not treat as Cursor-on-pi).

---

## Dry commands (map-only — never `/login`)

```bash
test "$(pi --version)" = "0.84.3"
pi auth --help | rg -n 'print-bearer-token|print-api-key|auth check'
test -d "$HOME/.npm/_npx/99fca8174466655b/node_modules/@earendil-works/pi-coding-agent/node_modules/@earendil-works/pi-ai/dist/auth/oauth"
ls "$HOME/.npm/_npx/99fca8174466655b/node_modules/@earendil-works/pi-coding-agent/node_modules/@earendil-works/pi-ai/dist/auth/oauth" \
  | rg -n 'anthropic|openai-codex|github-copilot|openrouter|kimi-coding|xai|radius|pkce|device-code'
! rg -n '"cursor"' "$HOME/.npm/_npx/99fca8174466655b/node_modules/@earendil-works/pi-coding-agent/node_modules/@earendil-works/pi-ai/dist/types.d.ts"
python3 -c "import json; d=json.load(open('$HOME/.pi/agent/auth.json')); print(sorted(d)); assert 'cursor' not in d"
test -f "$HOME/.config/cursor/auth.json"
python3 -c "import json,pathlib; d=json.loads(pathlib.Path.home().joinpath('.config/cursor/auth.json').read_text()); print(sorted(d)); assert set(d)=={'accessToken','refreshToken'}"
cursor-agent status --format json | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('isAuthenticated'), sorted(d)); assert 'accessToken' not in d"
origin --version
origin auth status; true  # expected not-logged-in
test -s /home/vgpnk/Projects/prime/314/.xbgst/evidence/pi-oauth-map.md
rg -n 'anthropic|openai-codex|github-copilot|openrouter|kimi-coding|xai|radius|cursor-agent' \
  /home/vgpnk/Projects/prime/314/.xbgst/evidence/pi-oauth-map.md
echo PI_OAUTH_MAP_OK
```

Did **not** run `print-bearer-token` / `print-api-key` / `--credentials` (would emit secrets). Did **not** `cat` token files.

---

# State

- obs: seven bundled OAuth loaders registered in `load.js` / `load.d.ts`; **no cursor** in `KnownProvider` [certain] — source: `pi-ai/dist/auth/oauth/load.js:24-57`; `pi-ai/dist/types.d.ts:19` — axis: oauth-map
- obs: grant split = PKCE loopback (anthropic :53692, openai-codex :1455, openrouter ephemeral, radius :1456) vs RFC 8628 device (github-copilot, kimi-coding, xai, radius option) vs Codex custom deviceauth (openai-codex option) vs minted key (openrouter) [certain] — source: each `pi-ai/dist/auth/oauth/*.js` as cited — axis: oauth-map
- obs: token land `~/.pi/agent/auth.json` `{type,access,refresh,expires}` mode 0600 lockfile; `Models.login` persist; `getAuth` refresh at 5m; `print-bearer-token` oauth-only 30m min validity [certain] — source: `auth-storage.js:15,195-199`; `models.js:292-313`; `resolve.js:62-107`; `credential-print.js:3,47-51` — axis: oauth-map
- obs: `models.json` dynamic oauth type is **only** `"radius"`; gitlab-duo is the extension Path N pattern [certain] — source: `docs/models.md:139`; `examples/extensions/custom-provider-gitlab-duo/index.ts:382-404` — axis: method-unlock
- obs: cursor-agent login is hosted `startLogin`/`waitForResult` browser (NO_OPEN_BROWSER disables open); tokens `~/.config/cursor/auth.json` keys `accessToken`,`refreshToken` only; not a pi provider [certain] — source: cursor-agent `--help`; `7792.index.js`; python keys-only — axis: oauth-map / no-kernel-copy
- obs: Origin CLI installed, **not logged in**; `--api-key`/`CURSOR_API_KEY`; `CURSOR_AUTH_TOKEN` in binary (`--auth-token` mapping) but **absent from login --help**; config channel-only [certain] — source: `origin auth login --help`; ELF strings; `~/.config/origin-cli/config.json` — axis: oauth-map
- obs: pi auth.json has **no cursor key**; shape ≠ `{accessToken,refreshToken}` [certain] — source: host keys-only this walk — axis: no-kernel-copy
- inf: openai-codex deviceauth is Codex-specific JSON, not RFC 8628 urn [strong] — source: `openai-codex.js:147-188` vs `xai.js:133`
- gap: cursor-agent `loginUrl` **host** not extracted (websiteUrl from endpoint env; `--website-url` hidden). Do not guess PKCE vs loopback vs hosted authenticator hostname — revenger owns `cursor-agent-recon.md`
- gap: whether Origin tokens (once logged in) are the same Cursor account as cursor-agent — unknown; Origin currently logged out

# Unknowns

- **cursor-agent grant URL host:** `startLogin()` builds `loginUrl` from `websiteUrl` / `CURSOR_WEBSITE_URL` / endpoint environment; exact host not pinned this walk — affects: Path N callback design / E-browser
- **Origin ↔ cursor-agent account identity:** Origin `auth status` unauthenticated; cursor-agent authenticated — affects: reuse vs independent login
- **cursor-agent `AGENT_CLI_CREDENTIAL_STORE=file` path internals:** file exists at `~/.config/cursor/auth.json`; store implementation not fully RE — affects: Path R
- **xask `$PI_AGENT_DIR`:** consult name wrong; native `PI_CODING_AGENT_DIR` — does not affect map if citations stay native
