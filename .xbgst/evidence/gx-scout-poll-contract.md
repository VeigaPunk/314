# gx-scout-poll-contract — `/auth/poll` + refresh POST (strings only)

**Date:** 2026-08-25  
**Role:** gx-scout-poll-contract (scout, xbgst-mode, PATH `xask` FIRST, not dry)  
**Axes:** `cursor-grant`, `method-unlock`  
**Scope:** tighten the poll/refresh **HTTP contract** from cursor-agent + Origin binaries. Skeleton comments / later login.  
**Forbidden (honored):** `cursor-agent login`, `origin auth login`, `pi /login`, live `GET /auth/poll`, live `POST /oauth/token`, token-value dump, kernel-copy.  
**Binaries:**
- cursor-agent `2026.08.11-e8db854` `~/.local/share/cursor-agent/versions/2026.08.11-e8db854/index.js` class `O` `startLogin`/`waitForResult` (~offset 3913697) + `7792.index.js` `handleLogin`
- Origin ELF `2026.08.24-21-50-47-ef4ede3` `src/auth.ts` `generateLoginParams` / `pollForLogin` / `refreshSessionToken` (file offsets ~103214053 / 103214516 / 103211067)
**Freeze:** `.xbgst/r2-cursor-oauth-freeze.md` E-browser (no login fire), E-origin (Rosetta refresh invent), E-cursor-cred (`redirectTarget=cli`, expires **ms**).

Did not fire login. Did not hit `api2.cursor.sh/auth/poll` or `/oauth/token`. Did not print JWT values.

---

## xask (mandatory FIRST)

```
xask --provider cursor --model-id kimi-k3-max --gs 'Cursor loginDeepControl poll contract: query params, status codes, refresh token POST, expires handling. No login.'
```

exit 0. Not `[xask dry]`. Native strings are SSoT; consult matched GET `uuid`+`verifier`, 150 tries, 404 wait, 403 `sign_in_policy_violation`, 200 camelCase pair, Origin JSON refresh `{grant_type, refresh_token}` → `access_token`.

<raw_output>
GET {apiBase}/auth/poll?uuid=<uuid>&verifier=<verifier>
```

- `apiBase`: `CURSOR_API_BASE_URL` / `CURSOR_API_ENDPOINT` (`-e`) else `https://api2.cursor.sh`.
- Loop: max 150 attempts; backoff `min(1000 * 1.2^n, 10000)` ms; 3 consecutive errors → `null` (timeout).
- Status codes:
  - `404` → keep waiting; resets consecutive-error counter
  - `403` + JSON `error === "sign_in_policy_violation"` → throw `SignInPolicyViolationError` (abort)
  - other non-OK → error counter; 3 in a row aborts
  - `200` → success **only if** JSON object has both `accessToken` and `refreshToken` keys (guard `accessToken in m && refreshToken in m`)
</raw_output>

Consult gap that native **closes for Origin only:** refresh POST body/response live in Origin ELF (`refreshSessionToken`). cursor-agent 2026.08.11 still has **no** `grant_type=refresh_token` caller.

---

# Contract (skeleton-ready)

Plane for Path N: **`redirectTarget=cli`**. Do not invent a third target. Origin hard-codes `origin` (forge, not agent).

## 0. Mint URL (browser; not the poll)

```
GET {website}/loginDeepControl?challenge={b64url(sha256(verifier))}&uuid={uuid}&mode=login&redirectTarget=cli
```

| Piece | Value |
|---|---|
| `website` | `CURSOR_WEBSITE_URL` else `https://cursor.com` (Origin `DEFAULT_WEBSITE_URL`; agent `Q()`) |
| `verifier` | `base64url(randomBytes(32))` — `+/`→`-_`, `=` stripped |
| `challenge` | `base64url(sha256(verifier))` S256 **shape only** — never sent as `code_verifier` |
| `uuid` | `randomUUID()` |
| `mode` | hardcoded `login` |
| `redirectTarget` | agent default `"cli"`; Origin hardcoded `"origin"` |

Verifier travels on the **poll query**, not on this URL. Challenge never appears on `/auth/poll`.

Not RFC 8628 (`device_code` count 0 in both binaries). Not loopback auth-code. Public docs ([authentication](https://cursor.com/docs/cli/reference/authentication)) only say `agent login` / `NO_OPEN_BROWSER` / `CURSOR_API_KEY` — poll unpublished.

## 1. Poll — `GET /auth/poll`

```
GET {apiBase}/auth/poll?uuid={uuid}&verifier={verifier}
```

**No body. No `method:` in either client → HTTP GET.** Query is raw template interpolation (no `encodeURIComponent`); safe because uuid + base64url have no reserved chars. Param **order:** `uuid` then `verifier`. No `challenge`, `mode`, `redirectTarget`, `client_id`.

| | agent `waitForResult` | Origin `pollForLogin` |
|---|---|---|
| `apiBase` | `N()` = arg else `CURSOR_API_BASE_URL` else `https://api2.cursor.sh`. CLI `-e` / `CURSOR_API_ENDPOINT` feeds the service-urls table (`prod.apiUrl` same host) | `endpoint ?? DEFAULT_API_BASE_URL` = `"https://api2.cursor.sh"` |
| max attempts | **150** (`for n=0; n<150`) | `maxAttempts = 150` |
| backoff | `min(1000 * 1.2^n, 10000)` ms | `baseDelay=1000`, `backoffMultiplier=1.2`, `maxDelay=1e4` — identical |
| consecutive errors | `u>=3` → `null` | `maxConsecutiveErrors=3` → `null` |
| 404 | reset counter, sleep, continue | same |
| 403 + `{error:"sign_in_policy_violation"}` | throw `SignInPolicyViolationError` | **no special case** (falls into `!ok` consecutive-error) |
| other `!ok` (incl. non-policy 403) | increment; 3 → `null` | same |
| 200 object with **both** `"accessToken"` **and** `"refreshToken"` `in` | return the JSON object | return the JSON object |
| 200 missing either key | **`return null` immediately** (do **not** keep waiting) | same |
| network throw | consecutive-error path (except policy throw) | same |
| abort signal | `null` | n/a |
| exhausted 150 | `null` | `null` |

Wall-clock if every attempt 404s: ~23.6 min (`sum_{n=0..12} 1000*1.2^n` ≈ 48.5 s + 137×10 s).

### Headers (poll)

```
Content-Type: application/json
```

Optional **agent only** (Origin sends Content-Type only):

- `x-cursor-mdm-signin-policy: v1.<base64url(json)>` from `CURSOR_MDM_SIGN_IN_POLICY_JSON` else `~/.cursor/policy.json` (30s cache). JSON `{enforced, allowedOrganizationIds, allowedTeamIds, allowedLoginEmails, allowedLoginDomains}`. Empty policy → header omitted.
- `local-cli-mode: true` if `CURSOR_AGENT_CLI_LOCAL_MODE=true`.

**Do not send** `Authorization`, `x-cursor-client-type` (ConnectRPC interceptor, not poll), cookies, or a body.

Fetch: agent `undici` (+ `HTTPS_PROXY` dispatcher); Origin `fetch`.

Proto leftover: `aiserver.v1.PollLoginRequest` fields `[]` — **not** the live transport.

### Success JSON (poll 200)

Guard is **key presence**, not value type:

```
typeof m === "object" && m !== null && "accessToken" in m && "refreshToken" in m
```

Required keys (camelCase):

| key | used as |
|---|---|
| `accessToken` | Bearer; pi `access` |
| `refreshToken` | later Origin-style refresh; pi `refresh` |

Both clients then **copy only those two** into store (`setAuthentication(accessToken, refreshToken)`; Origin `loginWithBrowser` same + `authMethod:"login"` + `endpoint`). Extra 200 keys, if any, are dropped. Full extra-key set is a **gap** (E-browser: no live 200).

Timeout UX: agent `Login failed or timed out. Please try again.` + exit 1; Origin `Login timed out or failed. Please try again.`

Policy abort message (agent): `"Sign-in on this device is restricted by your organization's device policy. Sign in with an allowed account to continue."` `name=SignInPolicyViolationError`. JSON error **code** is the snake string `sign_in_policy_violation`.

## 2. Refresh POST — Origin Rosetta (invent in pi; do not clone agent)

cursor-agent **2026.08.11-e8db854 does not POST** `grant_type=refresh_token` for browser-login sessions. Its `/oauth/token` string is MCP HTTP tracing (`url includes /oauth/token`). Session refresh closure re-exchanges `CURSOR_API_KEY` via `/auth/exchange_user_api_key` or keeps the JWT. Freeze E-origin: invent Origin's POST inside the pi extension.

```
POST {apiBase}/oauth/token
Content-Type: application/json

{"grant_type":"refresh_token","refresh_token":"<pi refresh>"}
```

**JSON body, not form-urlencoded.** No `client_id`, `client_secret`, `scope`, `redirect_uri`.

Response guard (Origin `refreshSessionToken`):

```
response.ok
&& typeof data === "object" && data !== null
&& "access_token" in data
&& !(("shouldLogout" in data) && data.shouldLogout)
→ return data.access_token   // snake_case
```

`!ok` or `shouldLogout` → `null` (no throw). Origin then `{...stored, accessToken}` — **keeps the old `refreshToken`**. Unknown whether the server also returns a new `refresh_token` (not read).

### Case trap (load-bearing for skeleton comments)

| hop | keys |
|---|---|
| poll 200 / api-key exchange 200 / CLI files | **camelCase** `accessToken`, `refreshToken` |
| refresh 200 | **snake_case** `access_token` (+ optional `shouldLogout`) |
| pi `auth.json` oauth slot | `access`, `refresh`, `expires` (epoch **ms**) |

A refresh parser that looks for `accessToken` will always fail. A persist that writes poll keys as-is is a kernel-shaped blob (reviewer: loud on `ReadOnlyAuthStorage`, silent poison on TUI `AuthStorage`).

## 3. API-key bypass (not the login grant; same pair shape)

```
POST {apiBase}/auth/exchange_user_api_key
Authorization: Bearer <CURSOR_API_KEY>
Content-Type: application/json
{}
```

Success: same camelCase `accessToken`+`refreshToken` `in` guard. Agent 403+policy throws; ≥500 throws `AuthNetworkError`; other `!ok` → `null`. Origin: any `!ok` → `null`. **Do not** point pi `apiKey` at another kernel's file (E-kernel-copy / Path P).

## 4. Expires handling

Grant JSON has **no** `expires` / `expires_in`. Both tokens are HS256 JWTs (`typ=JWT`, no `kid`). Claims on this host's cursor-agent session (**values unread**; claim names + non-PII):

| claim | access + refresh |
|---|---|
| `iss` | `https://authentication.cursor.sh` |
| `aud` | `https://cursor.com` |
| `type` | `session` |
| `scope` | `openid profile email offline_access` |
| `originSessionScopes` | **absent** (Origin forge gate) |
| `exp` | integer **seconds**; remaining ≈ 59.4 days this walk |
| `expires` / `expires_in` | **absent** from JWT and from poll JSON |

Agent `V(token)`: decode payload, `exp - now_s < 300` → expiring soon; parse error → **treat expired**.  
Origin `isTokenExpired`: `jwtExpiry(token)*1000`; `Date.now() + TOKEN_EXPIRY_BUFFER_MS >= expiresAtMs` with `TOKEN_EXPIRY_BUFFER_MS = 5*60*1000`. Missing `exp` → **not** expired (dummy ambient `CURSOR_AUTH_TOKEN` reports valid). Same 300 s skew, opposite parse-error/missing-exp behavior.

pi `resolveStoredOAuth` (`pi-ai/dist/auth/resolve.js`): `DEFAULT_OAUTH_MINIMUM_VALIDITY_MS = 5*60*1000`; `expiresSoon = Date.now() + min >= credential.expires`. **`expires` is epoch ms.** Storing JWT `exp` seconds (~1.79e9) makes `expiresSoon` always true → refresh on every request. Persist:

```
expires = jwt.exp * 1000
```

Live cursor-agent file: `~/.config/cursor/auth.json` mode `0600`, keys **exactly** `{accessToken, refreshToken}`, both length 415. **Do not copy into pi.**

---

## Skeleton comments (paste into `.pi/extensions/cursor-oauth.ts` later)

Login stub stays `throw "E-browser not unparked"` until a later freeze. Comments below are the contract, not an implementation, and must not be listed from `.pi/settings.json` this round.

```
// Path N grant (do not fire): hosted authenticator, not device_code, not loopback PKCE.
// Mint: verifier=b64url(rand 32), challenge=b64url(sha256(verifier)), uuid=randomUUID()
// URL:  {CURSOR_WEBSITE_URL||https://cursor.com}/loginDeepControl
//         ?challenge&uuid&mode=login&redirectTarget=cli     // agent plane; do not invent targets
// Poll: GET {CURSOR_API_BASE_URL||https://api2.cursor.sh}/auth/poll?uuid&verifier
//         max 150; backoff min(1000*1.2^n, 10000) ms; 3 consecutive errors → fail
//         404 = wait (reset error counter)
//         403 JSON.error === "sign_in_policy_violation" → abort (agent; Origin has no special case)
//         200 requires keys accessToken AND refreshToken (camelCase). Missing key = fail, not wait.
//         extra 200 fields unknown / drop. Proto PollLoginRequest is empty leftover.
// Persist pi oauth: {type:"oauth", access: accessToken, refresh: refreshToken,
//                    expires: jwt_exp_seconds * 1000}   // ms; seconds-as-expires → always expiresSoon
// Refresh invent from Origin (agent 2026.08.11 does not POST this):
//   POST {api2}/oauth/token  Content-Type: application/json
//   {"grant_type":"refresh_token","refresh_token": cred.refresh}
//   → JSON access_token (SNAKE). Skip if !ok or shouldLogout. Keep old refresh unless proven otherwise.
// API-key alt: POST /auth/exchange_user_api_key  Authorization: Bearer <pi-owned key>  body {}
//   → camelCase pair. Never !cat ~/.config/cursor/auth.json (E-kernel-copy).
```

---

## Third-party (not SSoT)

[U-Pool 0.8.0 design](https://github.com/U-C4N/U-Pool/blob/main/docs/superpowers/specs/2026-08-05-upool-0.8.0-design.md) (2026-08-05) claims a live mint:

`GET cursor.com/loginDeepControl?challenge&uuid&mode=login` → `POST cursor.com/api/auth/loginDeepCallbackControl {uuid, challenge}` → `GET api2.cursor.sh/auth/poll?uuid&verifier` → `{accessToken (session), refreshToken}`.

`loginDeepCallbackControl` count **0** in both our CLIs (website-side). Their URL omits `redirectTarget`. Cookie/`state.vscdb` switching is **out of scope** (no cookie-export; E-browser). Useful only as independent corroboration of poll camelCase pair + JWT `type=session`.

---

# State

- obs: poll is `GET {api2}/auth/poll?uuid&verifier` (no body, no challenge on query); max 150; backoff `min(1000*1.2^n,10000)`; 404 wait+reset; 3 consecutive errors → null; 200 success iff `"accessToken" in` **and** `"refreshToken" in` [certain] — source: agent `index.js` `waitForResult` ~3914287; Origin ELF `pollForLogin` @103214516 — axis: cursor-grant
- obs: 200 missing either key **aborts** (`return null`), does not keep polling [certain] — source: same two functions — axis: cursor-grant
- obs: agent 403 + JSON `error === "sign_in_policy_violation"` throws `SignInPolicyViolationError`; Origin has **zero** `sign_in_policy` strings and treats 403 as generic `!ok` [certain] — source: agent const `h` @3909691; Origin `strings` miss — axis: cursor-grant
- obs: poll headers = `Content-Type: application/json` (+ agent optional MDM `v1.` + `local-cli-mode`). No `Authorization` / `x-cursor-client-type` on poll [certain] — source: agent `waitForResult` + `I()` @3910475; Origin fetch headers object — axis: cursor-grant
- obs: mint URL query is `challenge`, `uuid`, `mode=login`, `redirectTarget` (`cli` default / `origin` hard-coded). Verifier is S256-shaped but **not** RFC 6749 `code_verifier` [certain] — source: agent `startLogin` @3913895; Origin `generateLoginParams` @103214053 — axis: cursor-grant
- obs: Origin refresh is `POST {api2}/oauth/token` JSON `{grant_type:"refresh_token", refresh_token}` → snake `access_token`, skip if `shouldLogout`; old refresh kept. Agent 2026.08.11 has no such caller [certain] — source: Origin `refreshSessionToken` @103211067; agent `/oauth/token` only @5118890 MCP trace — axis: method-unlock
- obs: persist remap is camel poll → pi `{access,refresh,expires: exp*1000}`. JWT `exp` is seconds (~59 d remaining this walk); pi `expiresSoon` is ms vs `Date.now()` [certain] — source: live cursor JWT claims (no values); `resolve.js` L62–71; Origin `TOKEN_EXPIRY_BUFFER_MS` — axis: method-unlock
- obs: public Cursor CLI auth docs do **not** document `/auth/poll` or refresh JSON [certain] — source: [cursor.com/docs/cli/reference/authentication](https://cursor.com/docs/cli/reference/authentication) — axis: cursor-grant
- inf: website completes login via `POST /api/auth/loginDeepCallbackControl` (U-Pool); absent from CLI strings — burner must load `loginDeepControl` HTML, not POST that itself [moderate] — source: U-Pool design §11; CLI count 0 — axis: method-unlock
- gap: live poll-200 extra keys / refresh-200 extra keys (`refresh_token` rotation?) — blocked on E-browser / no token POST
- gap: whether a non-`cli`/`origin` `redirectTarget` is accepted — do not invent (freeze E-cursor-cred)

# Unknowns

- full `/auth/poll` 200 field set beyond `{accessToken, refreshToken}` — affects: persist extras
- `/oauth/token` 200 field set beyond `access_token` + `shouldLogout` — affects: whether pi must rotate `refresh`
- `redirectTarget` values besides `cli`/`origin` — affects: Path N URL
- whether cursor-agent will add Origin's refresh POST in a later bundle — affects: comments only; pi still invents Origin's POST
- live `loginDeepControl` HTML / CDP completability — E-browser

## Verdict

Skeleton (later, not loaded): print `loginDeepControl?…&redirectTarget=cli`, poll GET `api2.cursor.sh/auth/poll?uuid&verifier` with the table above, map camel pair → pi oauth with **ms** expires, refresh via Origin JSON POST reading **snake** `access_token`. No login this round.
