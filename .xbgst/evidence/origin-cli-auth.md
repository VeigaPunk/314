# origin-cli-auth — Cursor Origin CLI as the more-exposed Cursor auth layer

**Date:** 2026-08-25  
**Role:** gx-scout-origin-cli (xbgst-mode; PATH `xask` FIRST, not dry)  
**Axes:** `origin-exposed`, `method-unlock`, `cursor-grant`  
**Host:** grok (fnm-multishell)  
**Did not:** `origin auth login`, `cursor-agent login`, `pi /login`, daily-browser, cookie-export, token paste, kernel-copy.

Round 1 freeze E-browser / E-origin: **install + help/status-without-login allowed**. Login fire gated.

Origin is Cursor's **code-forge CLI** (early beta). It is **not** cursor-agent (`agent`). It is **not** [opsworks-co/origin-cli](https://github.com/opsworks-co/origin-cli) (unrelated AI-attribution CLI).

---

## xask (mandatory FIRST)

```
xask --provider cursor --model-id kimi-k3-max --gs 'Map Cursor Origin CLI auth: origin auth login, CURSOR_AUTH_TOKEN, CURSOR_API_KEY, origin api Bearer, relationship to cursor-agent login and ~/.config/cursor/auth.json. Origin is early beta code-forge CLI, not cursor-agent.'
```

exit 0. Not `[xask dry]`. Native walk below is SSoT where the consult predated install.

<raw_output>
obs: `origin` absent — not on PATH, no `~/.local/bin/origin`, no `~/.local/share/cursor/origin/`, no `~/.config/origin-cli/` [certain]
obs: cursor-agent authenticated — `status --format json` → `isAuthenticated: true, hasAccessToken: true, hasRefreshToken: true` [certain]
obs: `~/.config/cursor/auth.json` mode `0600`, keys exactly `{accessToken, refreshToken}` (both strings len 415; values unread) [certain]
inf: `origin auth login` browser OAuth; `--api-key` / `CURSOR_API_KEY` skips browser; `--auth-token` / `CURSOR_AUTH_TOKEN` consumed as Bearer [strong]
inf: `origin api` = user-authenticated REST to `https://api.cursor.com/v1/origin`; OIDC discovery `…/.well-known/openid-configuration`; Origin Apps use EdDSA JWTs + `oit_` installation tokens [strong]
</raw_output>

Consult was pre-install. This walk **installed** the public binary (no login) and captured `--help`, `auth status`, env-only status, and strings. Consult claim "`CURSOR_AUTH_TOKEN` not honored" on cursor-agent is **stale**: agent hides `--auth-token` (`hideHelp()`).

---

## Binary names

| Name | Role |
|---|---|
| `origin` | current public command |
| `co` | legacy alias; hard-linked next to `origin` inside the version dir |

Public installer (`install.sh`) **symlinks only `origin`** onto `~/.local/bin`. Dual-name CDN tarball still ships `origin`+`co` as the same inode. mise/asdf plugin [anysphere/origin-cli-asdf](https://github.com/anysphere/origin-cli-asdf) installs **both** names; tool slug stays `co` (`mise use co@…`).

Live host (this walk):

```
~/.local/bin/origin -> ~/.local/share/cursor/origin/2026.08.24-21-50-47-ef4ede3/origin
inode 2712834  origin  AND  co   (hard link, 104409033 bytes)
file: ELF 64-bit LSB executable, x86-64, dynamically linked, **not stripped**
runtime: Bun 1.3.9 standalone (JSC); yargs CLI
version: 2026.08.24-21-50-47-ef4ede3   (installer channel **stable**)
```

`co` is **not** on PATH via the public installer.

---

## Install path

Documented one-liner: [`https://downloads.cursor.com/origin/install.sh`](https://downloads.cursor.com/origin/install.sh)

```bash
curl -fsSL https://downloads.cursor.com/origin/install.sh | sh
```

Docs: [Install the CLI](https://cursor.com/docs/origin/cli). Distinct from cursor-agent install `https://cursor.com/install`.

| Piece | Path / URL |
|---|---|
| public entry | `https://downloads.cursor.com/origin/install.sh` |
| CDN prefix (legacy name kept) | `https://downloads.cursor.com/co/<version>/<platform>/co.tar.gz` |
| channel heads | `https://downloads.cursor.com/co/channels/{latest,stable}/manifest.json` |
| per-version manifest | `https://downloads.cursor.com/co/<version>/manifest.json` |
| versioned dir | `~/.local/share/cursor/origin/<version>/` (override `ORIGIN_INSTALL_DIR` / legacy `CO_INSTALL_DIR`) |
| PATH symlink | `~/.local/bin/origin` (`ORIGIN_BIN_DIR` / `CO_BIN_DIR`) |
| config | `~/.config/origin-cli/config.json` |

Installer (fetched this turn): SHA256-verify before extract; glibc Linux only (musl refused); platforms `darwin-arm64`, `darwin-x64`, `linux-arm64`, `linux-x64`. Channel manifests **also** list `windows-x64`; public `install.sh` does not. Idempotent swap into `$INSTALL_DIR/$version`. Fresh default config is noclobber + `umask 077`:

```json
{ "channel": "stable", "channelExplicit": false }
```

Live channel pointers (2026-08-25):

| Channel | version | linux-x64 tarball sha256 |
|---|---|---|
| stable (installed) | `2026.08.24-21-50-47-ef4ede3` | `61a330ec8161a1f04f34da75d3cd9723d869a347ea3fa60db2ac43daa92a405d` |
| latest | `2026.08.25-00-51-43-a8b13bc` | `f3484841601ab45c0e102bb06a44201d0e9102f1850ca108ef21ecd4dec00b2a` |

Public GitHub layer: [anysphere/origin-cli-asdf](https://github.com/anysphere/origin-cli-asdf) — Apache-2.0, Shell, created 2026-07-09, last push 2026-07-22, 6 commits. **Does not vendor Origin source.** Provenance (README): extracted from `packages/origin-cli/mise-asdf-plugin` in private `anysphere/everysphere`. Plugin README still says “stable isn't published yet” — **stale** vs live CDN `stable` head.

---

## Auth subcommands (live `--help`, no login)

```
origin auth
  login      Log in via browser
             --api-key <key>   API key instead of browser (also CURSOR_API_KEY)
             --local           git credential helper in this repo, not global
  setup-git  Configure git to use origin-cli for authentication
             --host <host>     default derived from CURSOR_ORIGIN_ENDPOINT
             --global / --local
  status     Show current auth status
  logout     Clear stored credentials
```

Other groups: `repo`, `pr`, `ruleset` (`rs`), `ssh-key`, `api <endpoint>` (gh-api-like to `api.cursor.com/v1/origin`), `update`, `config` (`get-channel` / `set-channel`), `completion`.

Docs ([command reference](https://cursor.com/docs/origin/cli/reference/commands)) claim **global** `--auth-token` / `--endpoint`. Live **stable** yargs:

- `origin auth status --auth-token …` → `Unknown arguments: auth-token, authToken`
- `origin --auth-token … config get-channel` → same
- `origin --endpoint … auth status` → `Unknown argument: endpoint`

**Env vars work; the documented flags do not on this stable binary.** Strings still map `"--auth-token": "CURSOR_AUTH_TOKEN"` and `"--endpoint": "CURSOR_ORIGIN_ENDPOINT"` — docs/source ahead of wired yargs.

`origin auth status` with **no** env (this host, cursor-agent already logged in):

```
Not logged in. Run `origin auth login` to sign in.
exit=1
```

Stores are **not shared**.

---

## Env vars

| Variable | Live behavior (stable `origin`) | Docs |
|---|---|---|
| `CURSOR_API_KEY` | `origin auth login` skips browser; ambient env makes `auth status` report `api-key`. Exchange hits `https://api2.cursor.sh/auth/exchange_user_api_key`. | [commands](https://cursor.com/docs/origin/cli/reference/commands) |
| `CURSOR_AUTH_TOKEN` | Treated as **accessToken Bearer**. Ambient env makes `auth status` report `auth-token` against `https://api.origin.cursor.com`. Flag not wired. | same; “same value as `--auth-token`” |
| `CURSOR_ORIGIN_ENDPOINT` | default API endpoint (`--endpoint` in docs; default binary `https://api.origin.cursor.com`) | same |
| `CURSOR_WEBSITE_URL` | login page host; default `https://cursor.com` | undocumented; in binary |
| `ORIGIN_REPO` | `{owner}/{repo}` for `origin api` | docs |
| `NO_COLOR` | color off | docs |
| `CO_FLAGS_REFRESH_TOKEN` | feature-flag refresh | undocumented |
| `ORIGIN_INSTALL_CHANNEL` / `CO_INSTALL_CHANNEL` | installer `latest`\|`stable` | install.sh |
| `NO_OPEN_BROWSER` | **absent** in origin binary | cursor-agent only |

cursor-agent (hidden, `hideHelp()` in `index.js`): `--auth-token <token>` “Auth token to use directly (can also use `CURSOR_AUTH_TOKEN` env var)”. Official [parameters](https://cursor.com/docs/cli/reference/parameters) omit it; [ACP](https://cursor.com/docs/cli/acp) lists it. Agent `--api-key` / `CURSOR_API_KEY` and `-e` / `CURSOR_API_ENDPOINT` (default `https://api2.cursor.sh`) are public.

---

## API hosts

| Host | Role |
|---|---|
| `https://cursor.com` | website / `loginDeepControl` (`CURSOR_WEBSITE_URL`) |
| `https://cursor.com/codebase` | Origin UI |
| `https://cursor.com/codebase/apps/install` | Origin Apps GitHub-App-style install |
| `https://cursor.com/docs/origin` | product docs |
| `https://origin.cursor.com` | git HTTPS (`https://origin.cursor.com/{owner}/{repo}.git`) |
| `https://api.origin.cursor.com` | Origin CLI default **Connect** endpoint (`DEFAULT_ENDPOINT`) |
| `https://api.cursor.com` | public REST (`PRODUCTION_PUBLIC_API_ENDPOINT`); `origin api` → `/v1/origin/…` |
| `https://api.cursor.com/v1/origin` | Origin REST base ([docs](https://cursor.com/docs/api/origin), [OpenAPI](https://cursor.com/docs/api/origin/openapi.yaml) `v1alpha1`) |
| `https://api.cursor.com/v1/origin/.well-known/openid-configuration` | OIDC discovery (fetched live) |
| `https://api.cursor.com/v1/origin/keys` | Ed25519 JWKS (fetched live; `kty=OKP`, `alg=EdDSA`) |
| `https://api2.cursor.sh` | **same host as cursor-agent**. Origin: `DEFAULT_AUTH_ENDPOINT`, API-key exchange, session refresh `/oauth/token`, login poll `/auth/poll` |

Live OIDC (unauthenticated GET):

```json
{
  "issuer": "https://api.cursor.com/v1/origin",
  "jwks_uri": "https://api.cursor.com/v1/origin/keys",
  "response_types_supported": ["id_token"],
  "subject_types_supported": ["public"],
  "id_token_signing_alg_values_supported": ["EdDSA"]
}
```

User REST: after CLI login, `origin api` “resolves the user's credential and sends it as a **Bearer** token” ([Origin API](https://cursor.com/docs/api/origin#user-authenticated-cli-requests)). Apps must **not** use user login: EdDSA app JWT (`iss`/`kid` = app id, `aud` = `origin-apps`, ~5 min) then `POST /v1/origin/app/installations/{id}/access_tokens` → `oit_…` (≤15 min). Git HTTPS for apps: Basic `x-access-token` / `oit_…` (Bearer rejected on git).

---

## Credential stores (schema only — no values)

| Kernel | Path | Live schema | Notes |
|---|---|---|---|
| cursor-agent | `~/.config/cursor/auth.json` mode `0600` | keys **`accessToken`, `refreshToken`** (strings; lens unread here) | Linux XDG; `AGENT_CLI_CREDENTIAL_STORE=file` forces file store |
| origin (Linux file) | `~/.config/origin-cli/credentials.json` | **absent** until login | strings: `{accessToken, refreshToken, authMethod, endpoint, …}` |
| origin (macOS) | keychain service `origin-cli-credentials` account `origin-cli-user` | not used on this Linux host | `isMacKeychainAvailable()`; else file |
| origin config | `~/.config/origin-cli/config.json` mode `0600` size 54 | `{channel: "stable", channelExplicit: false}` | installer; **no tokens** |
| origin later files (not present) | `feature-flags.json`, `gh-mirrors.json`, `update-check.json` | — | under same dir |
| pi | `~/.pi/agent/auth.json` | **do not copy either Cursor store here** (E-kernel-copy) | |

Git: `origin auth login` / `setup-git` installs a credential helper so `git push`/`pull` against `origin.cursor.com` send `password=${fresh.accessToken}`. **Not configured** on this host (no global origin/cursor git keys; only `gh auth git-credential` for GitHub).

---

## cursor-grant (classified without firing login)

Origin and cursor-agent share one hosted login family.

**Grant:** Cursor **Deep Control** (not RFC 8628 `device_code`, not loopback callback). Strings in origin ELF + cursor-agent `index.js` (`2026.08.11-e8db854`):

1. CLI makes `verifier = randomBytes(32)` (base64url), `challenge = sha256(verifier)` (base64url), `uuid = randomUUID()`.
2. Browser URL:

```
${CURSOR_WEBSITE_URL|https://cursor.com}/loginDeepControl
  ?challenge=<sha256(verifier)>
  &uuid=<uuid>
  &mode=login
  &redirectTarget=<origin|cli>
```

   Origin hard-codes `redirectTarget=origin`. Agent class default `redirectTarget="cli"`.

3. CLI polls `GET ${api2.cursor.sh}/auth/poll?uuid=…&verifier=…` (agent: 150 attempts, backoff). Success JSON **must** contain `accessToken` **and** `refreshToken`.
4. Refresh: `POST ${api2.cursor.sh}/oauth/token` with `grant_type=refresh_token`.
5. API key: `POST ${api2.cursor.sh}/auth/exchange_user_api_key` with `Authorization: Bearer <CURSOR_API_KEY>` → same pair.

Headless (origin): `isHeadlessEnvironment()` (Linux: no `DISPLAY`/`WAYLAND_DISPLAY`) prints URL instead of opening a browser. **No** `NO_OPEN_BROWSER` in origin. Agent documents `NO_OPEN_BROWSER=1`.

No `device_code` / `PKCE` / `code_challenge` **string** in origin (challenge+verifier is PKCE-shaped anyway). No WorkOS/Clerk/Auth0 hosts.

Ambient `CURSOR_AUTH_TOKEN` is mapped `{ accessToken: authToken, source: "auth-token" }`. `auth status` “Token: valid” is a **local** `!isTokenExpired(accessToken)` check, not a live grant. Do not treat env presence as proof the bytes match `~/.config/cursor/auth.json`.

---

## Why Origin is MORE EXPOSED than cursor-agent

| Surface | origin (`co`) | cursor-agent (`agent`) |
|---|---|---|
| Public GitHub | [anysphere/origin-cli-asdf](https://github.com/anysphere/origin-cli-asdf) install glue + CDN contract | no public CLI source |
| Installer | SHA256 + baked versions + comments naming private `packages/origin-cli/` | `cursor.com/install` |
| Binary | **not stripped** Bun ELF; strings yield login URL, poll, refresh, stores | minified webpack `index.js`; same grant, harder to find |
| Auth flags | docs list `CURSOR_AUTH_TOKEN` as first-class; `--api-key` on `auth login` | `--auth-token` **hidden**; `--api-key` public |
| HTTP API | documented REST + OpenAPI + OIDC + JWKS + app JWT cookbook | ConnectRPC `api2.cursor.sh`; no public OpenAPI for agent chat |
| `origin api` | user Bearer to `api.cursor.com/v1/origin` like `gh api` | no analog |
| Login grant | `redirectTarget=origin` on the **same** `/loginDeepControl` | default `redirectTarget=cli` (hidden in bundle) |
| Store | own `origin-cli` dir / mac keychain | `~/.config/cursor/auth.json` |
| Product | forge (repos/PRs/git) | agent chat (`kimi-k3-max` etc.) |

Rosetta: Origin **documents** Bearer + env names; the unstripped binary **names** the grant cursor-agent already uses. Same pair shape (`accessToken`+`refreshToken`), same poll host (`api2.cursor.sh`), different `redirectTarget` and **different files**.

---

## Path N vs Path W (pi Cursor OAuth — no implementation this round)

Freeze: E-cursor-path deferred; E-kernel-copy **forbidden**; E-browser **no login fire**.

| Path | Origin implication |
|---|---|
| **W wrap** | Cheapest `pi -p` PONG is still wrap **`cursor-agent -p`**, not `origin`. Origin has no models / no agent prompt. Wrapping `origin` cannot satisfy `kimi-k3-max` PONG. Origin does not unlock W. |
| **N native** | Origin **unlocks the method**: Deep Control challenge+poll, refresh_token at `api2.cursor.sh/oauth/token`, Bearer `accessToken`. A pi extension `oauth.login` can implement that grant **independently** (new `{type:oauth, access, refresh, expires}` under a pi provider id) with burnerchrome / headless printed URL. Prefer a **pi-owned** login (own uuid/challenge), not slurping either Cursor store. `redirectTarget` for a pi client is unknown (not `origin` / `cli` unless Cursor accepts an undocumented value — do not guess). Agent chat still needs **ConnectRPC `api2.cursor.sh`**, not Origin REST. Origin REST PONG ≠ campaign PONG. |
| **P pointer** | `"key": "!…"` that prints origin keychain, `credentials.json`, or `~/.config/cursor/auth.json` is **kernel-copy**. Rejected (E-kernel-copy). Ambient `CURSOR_AUTH_TOKEN` copied from those files is the same sin. |
| **R reuse** | Existing cursor-agent session proves Deep Control works. Origin `auth status` is **logged out** on the same host — reuse is not “read the other file”. A pi-owned login that hits the same `/auth/poll` is R-shaped N, still gated on E-browser. |

**Do not** put Origin `oit_` app tokens or EdDSA app JWTs on the pi chat path. Those are forge-app principals (rate-limit 3k/6k pts/min), not user agent sessions (user/API-key budget 600 pts/min on Origin REST — different product).

---

## Local config schema (this host, post-install, no login)

`~/.config/origin-cli/config.json` mode `0600`:

```json
{ "channel": "stable", "channelExplicit": false }
```

No `credentials.json`. No git helper. `origin config get-channel` → `stable (default)`.

`~/.config/cursor/auth.json` still `{accessToken, refreshToken}` only (values unread). cursor-agent `status --format json` keys: `hasAccessToken`, `hasRefreshToken`, `isAuthenticated`, `status`, `userInfo` (PII omitted).

---

# State

- obs: Origin public installer + asdf plugin + CDN manifests + command reference + Origin REST/OIDC are the **documented** Cursor auth layer; cursor-agent hides the same Deep Control grant and `--auth-token` [certain] — source: [install.sh](https://downloads.cursor.com/origin/install.sh), [origin-cli-asdf](https://github.com/anysphere/origin-cli-asdf), [commands](https://cursor.com/docs/origin/cli/reference/commands), [api/origin](https://cursor.com/docs/api/origin), live ELF strings, `cursor-agent` `index.js` — axis: origin-exposed
- obs: Installed `origin` `2026.08.24-21-50-47-ef4ede3` at `~/.local/bin/origin` → versioned ELF; `origin auth status` **Not logged in** while cursor-agent is authenticated — **separate stores** [certain] — source: this host — axis: origin-exposed
- obs: Grant = `https://cursor.com/loginDeepControl?challenge&uuid&mode=login&redirectTarget=origin|cli` + poll `https://api2.cursor.sh/auth/poll` + refresh `grant_type=refresh_token` at `/oauth/token`; API key via `/auth/exchange_user_api_key` [certain] — source: origin strings; agent `index.js` ~offset 3914103 — axis: cursor-grant
- obs: `CURSOR_AUTH_TOKEN` env honored by origin as Bearer accessToken; `--auth-token` flag **not** wired on stable yargs; agent honors the same env via hidden `--auth-token` [certain] — source: `origin auth status` with env; agent `hideHelp()` option text — axis: method-unlock
- obs: Origin REST (`api.cursor.com/v1/origin`) ≠ agent chat (`api2.cursor.sh`). Path W stays wrap-agent. Path N can copy the **grant**, not the Origin product API, for a pi-owned oauth object [certain] — source: docs + binary `DEFAULT_*` — axis: method-unlock
- inf: `CURSOR_AUTH_TOKEN` **bytes** vs `~/.config/cursor/auth.json` `accessToken` still uncompared (would be a kernel read of a secret). Shape is the same field name; stores differ [moderate] — source: mapping `{ accessToken: authToken }` vs cursor file keys — axis: cursor-grant
- gap: live `/loginDeepControl` HTML / whether burner CDP 9222 can complete it — blocked on E-browser

# Unknowns

- `CURSOR_AUTH_TOKEN` == cursor `accessToken` bytes: not compared — affects: whether env injection of the agent token would drive `origin api` (do not test by copying)
- Whether Cursor accepts a pi-specific `redirectTarget` — affects: Path N URL construction
- Linux `credentials.json` exact JSON keys after a real login — affects: schema of origin kernel post-login (file absent now)
- Whether `latest` channel wires `--auth-token` / `--endpoint` yargs flags — affects: docs-vs-binary drift
- Agent chat ConnectRPC methods after a Deep Control pair is in pi `auth.json` — affects: Path N streamSimple (out of this brief)

## Verdict

Origin CLI is the **Rosetta stone** for Cursor user OAuth: public installer, public asdf plugin, public REST/OIDC, unstripped binary, first-class `CURSOR_AUTH_TOKEN` / `CURSOR_API_KEY`. It is **not** a wrap target for the campaign PONG. Path N should implement Deep Control **into pi**, never copy `~/.config/cursor/auth.json` or `~/.config/origin-cli/credentials.json`. Path W ignores Origin. Do not fire `origin auth login` until E-browser.
