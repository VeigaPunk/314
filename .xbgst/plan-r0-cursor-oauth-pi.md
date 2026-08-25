# Plan — Cursor OAuth on pi CLI (reverse-engineer pi + cursor-agent)
**Session:** 1 | **Dispatched by:** xbgst | **Date:** 2026-08-25

**Spec:** xbgst Directive — map how pi 0.84.3 handles OAuth of different CLIs; reverse-engineer both the pi CLI and the local cursor-agent CLI; first user-visible success = Cursor OAuth working **on pi CLI** (one model, one `pi -p` PONG). Overrides prior freeze E2 / AGENTS.md "Cursor Ultra is not a pi provider" **for this campaign's first goal only** — the-judge must supersede, planners do not edit AGENTS.md.
**Author:** wwkd posture, 2026-08-25 · gx-planner-cursor-oauth (Grok host)
**Artifact:** `/home/vgpnk/Projects/prime/314/.xbgst/plan-r0-cursor-oauth-pi.md`
**xask mapping (complete stdout):** `/home/vgpnk/Projects/prime/314/.xbgst/xask-wwkd-cursor-oauth.stdout.txt` (Appendix A, byte-for-byte)
**Planner-gate:** advisory. If the-judge does not respond in one dispatch cycle, M01 (map-only) may proceed with `[planner-gate: advisory, risks-open]`. **M02 implementation is blocked** until E-cursor-path / E-kernel-copy / E-agents-cursor land. Host has no live SendMessage/ACP fifo; JSONL under `.xbgst/mailbox/` plus `.xbgst/handoffs/` is the handoff log.
**Origin CLI (operator add-on, same L1):** Cursor Origin (`origin` / legacy `co`) is early-beta, more-exposed Cursor auth. Fold into M01. Public GitHub `anysphere/origin-cli-asdf`; installer `https://downloads.cursor.com/origin/install.sh`; `origin auth login`, `CURSOR_AUTH_TOKEN` Bearer, `CURSOR_API_KEY`. Distinct from cursor-agent. Round 1 may **install** Origin; must **not** fire `origin auth login` until E-browser.

**Out of scope (Phase 0 / Round 1):** implementing anything; editing AGENTS.md / `.pi/settings.json` / `auth.json`; copying tokens across kernels; firing `/login` or `cursor-agent login` or `origin auth login`; cookie-export; daily-browser OAuth; exec `codex-titanium` from pi; cargo-patch grok; spawning `general-purpose` / `explore`.

---

## Phase 0 — State map

Data-walk 2026-08-25 against live disk (not the spec). xask mapping (Appendix A) remapped the **prior** pi-substrate campaign (M04 native xai/codex/kimi still unfired). That map is true of 314's previous plan-of-record; **it is not this campaign's skeleton.** This campaign's SSoT is the walk below. Mapping consult used `"No prior context."` as required; do not treat Appendix A M04 as Cursor-on-pi.

### Exists
- **Repo / prior campaign.** git `main`; plan `.xbgst/plan-r0-pi-substrate.md`; freeze `.xbgst/r1-judge-freeze.md` E1–E6. E2 currently: "no Cursor-as-pi provider (hangar FIRST stays L1 `xask --provider cursor --model-id kimi-k3-max --gs`)". Identity + Token Plan PONG + secrets oracles green. Host `~/.pi/agent/auth.json` keys **only** `qwen-token-plan` `{type: api_key, key: !command}` mode `0600` size 83. `pi --list-models` lists 17 Token Plan rows; enabledModels OAuth pins (`xai/grok-4.6`, `openai-codex/gpt-5.6-sol`, `openai-codex/gpt-5.6-luna`, `kimi-coding/k3`) warn unmatched. CDP `127.0.0.1:9222` listen (prior M04 launcher half). No `~/.pi/agent/models.json`.
- **pi 0.84.3 OAuth machinery (built-in, no cursor).** Package `@earendil-works/pi-coding-agent` cache `~/.npm/_npx/99fca8174466655b/…`. Docs: `docs/providers.md`, `docs/custom-provider.md`, `docs/models.md`. CLI: `pi auth print-api-key | print-bearer-token | check`. `print-bearer-token` calls `ModelRuntime.getAuth()` with `minOAuthValidityMs` default **30m** and **skips non-oauth** credentials (`dist/cli/credential-print.js`). `pi auth check --provider qwen-token-plan --json --no-refresh` → `{"status":"ready","provider":"qwen-token-plan","authType":"api_key"}`.
- **Bundled OAuth loaders** (`pi-ai/dist/auth/oauth/load.d.ts`): `anthropic`, `openaiCodex`, `githubCopilot`, `openrouter`, `kimiCoding`, `xai`, `radius`. **`cursor` is absent** from `KnownProvider` (`pi-ai/dist/types.d.ts`).
- **auth.json schema (no secrets).** One object per provider id. `api_key`: `{type, key?, env?}`. `oauth`: `{type, access: string, refresh: string, expires: number}` (`dist/core/auth-storage.js`). `key` may be `"!command"` (process-lifetime cache) or `"$ENV"`. File lock via `proper-lockfile`. Writes `0600`. Resolution order (docs): CLI `--api-key` → `auth.json` → env → `models.json`.
- **How `/login` reaches tokens.** Interactive TUI only (no RPC `login`). Provider-owned `oauth.login(callbacks)` → persist via `Models.login` → `CredentialStore.modify`. Refresh on request inside `getAuth` (oauth code `"oauth"` on failure; stored cred preserved). Extension adapter `adaptOAuth` in `dist/core/provider-composer.js` maps `onAuth` / `onDeviceCode` / `onPrompt` / `onSelect` / paste-redirect `onManualCodeInput`.
- **Established custom-OAuth pattern.** `examples/extensions/custom-provider-gitlab-duo/index.ts`: PKCE + paste callback URL + `registerProvider(..., { oauth: { login, refreshToken, getApiKey }, streamSimple })`. `models.json` `"oauth": "radius"` is the only **dynamic OAuth type** in JSON (not a generic OAuth DSL).
- **cursor-agent (the local CLI to RE).** `~/.local/bin/cursor-agent` → `~/.local/share/cursor-agent/versions/2026.08.11-e8db854/cursor-agent` (bash wrapper → bundled `node` + `index.js`). Version dir name `2026.08.11-e8db854`. Help: `login` ("Set NO_OPEN_BROWSER to disable browser opening"), `logout`, `status|whoami --format json|text`, `models`, `--list-models`, `--api-key`/`CURSOR_API_KEY`, `-e --endpoint` default `https://api2.cursor.sh`, `-p --print`, `--mode ask|plan`, `--trust`. **Already authenticated:** `status --format json` → `isAuthenticated: true`, `hasAccessToken: true`, `hasRefreshToken: true` (email redacted). `--list-models` ~206 ids including **`kimi-k3-max`**, `cursor-grok-4.6-high-fast`, `composer-2.5`. No `print-bearer-token` analog.
- **Cursor token file (schema only).** `~/.config/cursor/auth.json` mode `0600` size 875, keys **`accessToken`, `refreshToken`** only. This is **not** `~/.cursor/` and **not** `~/.pi/agent/auth.json`. `~/.cursor/cli-config.json` is UX (approvalMode, sandbox) — no tokens. `AGENT_CLI_CREDENTIAL_STORE=file` is a cursor-agent wrapper env for file store.
- **xask cursor transport (working today).** `/home/vgpnk/.local/bin/xask` lane `cursor`: `resolve_cursor_agent` refuses argv0 `agent`; exec `cursor-agent -p --mode ask --trust --output-format text --model <cli-id> --workspace $XASK_CURSOR_WORKSPACE|$PWD`. Never `--yolo`/`-f`. Hangar FIRST id `kimi-k3-max`. Catalog: `~/.local/share/xbreed/xask-models.json` provider `cursor` label "Cursor Ultra (cursor-agent)", default `cursor-grok-4.6-high-fast`.
- **Burnerchrome.** `scripts/start-musketeer-chrome.sh`; loopback CDP only. Prior campaign never fired `/login`.
- **Origin CLI (not installed at Phase 0 walk; Round 1 may install).** Cursor's code-forge CLI, early beta, **separate** from cursor-agent. Install: `curl -fsSL https://downloads.cursor.com/origin/install.sh | sh` → `~/.local/bin/origin` + `~/.local/share/cursor/origin/<version>/`. GitHub-exposed layer: `anysphere/origin-cli-asdf` (mise/asdf plugin extracted from `packages/origin-cli/mise-asdf-plugin` in private `anysphere/everysphere`; does not vendor source). Documented auth: `origin auth login` (browser; `--api-key` / `CURSOR_API_KEY` skips browser; `--auth-token` / `CURSOR_AUTH_TOKEN` used as Bearer); `origin auth status|logout|setup-git`; `origin api` user-authenticated REST to `https://api.cursor.com/v1/origin`. Origin Apps: GitHub-App-style OAuth install + EdDSA JWTs + `oit_` installation tokens; OIDC `https://api.cursor.com/v1/origin/.well-known/openid-configuration`. This is the **more-exposed** Cursor credential surface for Path N.

### Missing
- A written **pi OAuth map** artifact (this campaign M01) — provider × grant × token-land × refresh command.
- Any pi `cursor` / `cursor-agent` catalog entry (`KnownProvider`, `models.json`, or extension).
- A pi-owned Cursor credential that is **not** a copy of `~/.config/cursor/auth.json`.
- Judge freeze superseding E2 and AGENTS.md line 36 for this campaign.
- Full RE of cursor-agent login grant (minified webpack; `NO_OPEN_BROWSER` present in `6295.index.js`; no `device_code` / `PKCE` string hit in that chunk; login URL host not extracted this walk).
- `pi auth print-bearer-token --provider <cursor>` (cannot exist until an oauth credential exists under a pi provider id).
- Implementation of wrap vs native stream (blocked until map + E-cursor-path).

### Risk
- **E2 collision (blocking for M02).** Prior freeze + AGENTS.md say Cursor stays on xask. This Directive overrides the first goal. Executors must not edit AGENTS.md or wire a provider until the-judge names E-agents-cursor.
- **Kernel-copy trap (blocking for M02).** Reading `~/.config/cursor/auth.json` into `~/.pi/agent/auth.json` is a kernel-copy (FORBIDDEN). A `"key": "!cat ~/.config/cursor/auth.json"` pointer still **exfiltrates** the cursor kernel secret into pi's request path. Judge owns E-kernel-copy.
- **Wrap vs speak-API (blocking for M02).** `api2.cursor.sh` is Cursor's agent endpoint (ConnectRPC/proto in the CLI tree), **not** `openai-completions`. A `models.json` `baseUrl` + Bearer is unlikely to work. Cheapest e2e is wrapping `cursor-agent -p` (Path W). That does **not** unlock "how pi OAuth works". Path N (extension `oauth.login` + custom `streamSimple`) unlocks the method and is the Directive's spirit. Planner does not pick.
- **Grant-type unknown for Cursor login.** Browser-open is documented; device-code not observed in help. Do not guess PKCE vs loopback vs hosted authenticator — that is M01/M02 RE (`gx-the-revenger-cursor-cli`).
- **Conflating prior M04 with this campaign.** Appendix A says fire `/login` for xai/codex/kimi. That is a **different** OAuth (built-in). Do not fire it as a substitute for Cursor-on-pi. Do not let spark-latent E6 get wired by a "practice" openai-codex login during this campaign unless judge says so.
- **xask mapping mismatch.** Consult returned the previous campaign's remaining-red (M04 unfired, M06 gate text). Use it as adjacent-state, not as this plan's milestones.
- Secrets hygiene: never paste tokens, never commit `auth.json`, never cookie-export, never daily-browser.

---

## Data Walk (wwkd)

Looked at, not transcribed from docs alone:

| Surface | Finding |
|---|---|
| `pi-ai/dist/auth/oauth/*.js` | Seven bundled flows. Grant split: **device-code** (xai, kimi-coding, github-copilot, openai-codex option, radius option) vs **PKCE loopback** (anthropic :53692, openai-codex :1455, openrouter ephemeral, radius :1456) vs **minted API key** (openrouter). |
| `pi auth` + `credential-print.js` | Bearer print = oauth-only + refresh-if-expiry-lt-min. API-key print skips oauth. |
| `~/.pi/agent/auth.json` | Only Token Plan `!` pointer. No oauth objects. |
| cursor-agent `--help` / `login --help` / `status --format json` / `--list-models` | Login is a first-class command; account already live; `kimi-k3-max` listed. |
| `~/.config/cursor/auth.json` | `{accessToken, refreshToken}` — Cursor CLI kernel, not `~/.cursor`. |
| xask cursor lane | Process wrap of cursor-agent; does not speak `api2.cursor.sh` from xask itself. |
| gitlab-duo example | The in-tree reference for "add OAuth of another CLI" via extension. |
| AGENTS.md L36 + r1 E2 | Explicitly park Cursor off pi. This Directive overrides; judge must freeze. |

Surprise: Cursor tokens live under **`~/.config/cursor/`**, not `~/.cursor/`. A naive "don't copy `~/.cursor`" rule would miss the real file.

---

## WWKD
1. **What:** A reverse-engineered map of pi's OAuth integration (which CLIs, which grant, where tokens land, how `pi auth print-bearer-token` refreshes) **plus** one working Cursor-backed `pi -p` that replies `PONG` on **one** model id (`kimi-k3-max`) without copying auth.json across kernels. Success boundary: map file exists and its dry gate is green; then one PONG via a pi provider id that is Cursor-OAuth-backed per judge-chosen path. Not: wiring every Cursor model; not: firing built-in xai/codex/kimi `/login` as a decoy.
2. **Why:** Operator `/xbreed-team`: map how pi handles OAuth of different CLIs; RE both CLIs; first goal unlock Cursor OAuth **on pi** so the method is understood. Evidence: no `cursor` in `KnownProvider`; xask already wraps cursor-agent; prior E2 parked Cursor; `pi auth` already knows oauth vs api_key; gitlab-duo is the established extension pattern.
3. **Assumptions/Risks:** Cursor-agent login already succeeded (reuse vs independent pi `/login` is E-browser). `api2.cursor.sh` is not OpenAI-compatible (custom stream or wrap required). Kernel-copy forbidden. Judge must supersede E2 before implementation. CDP is up if a browser loop is required (musketeer only). Token Plan PONG pipeline stays green (do not break M02-substrate).
4. **How:** M01 skeleton = cheapest e2e **map** (no login fire) → judge E-cursor-* → M02 overfit **one** Cursor PONG on pi → M03 write the RE method so a second CLI can follow the same skeleton → M04 harden secrets/identity (no copy, git-secrets still green, kernels named) → M05 optional generalize (second CLI OAuth **or** remaining pi native OAuth, one axis, only after M02) → M_final polish AGENTS.md Cursor sentence **after** judge freeze. Connector mandatory on later PROPOSE. Do not assign implementation until M01 map exists.
5. **Escalation points (the-judge owns — do not guess):**
   - **E-cursor-path:** May a pi custom provider **wrap** `cursor-agent -p` (Path W), **speak** Cursor OAuth/API directly (Path N), use a **refresh-pointer** `!command` (Path P), or **reuse** the existing cursor-agent login without copying the file (Path R)?
   - **E-kernel-copy:** Is reading `~/.config/cursor/auth.json` into `~/.pi/agent/auth.json` forbidden (yes, load-bearing)? Is a documented `!` pointer that prints the Cursor access token allowed, or still a kernel-copy?
   - **E-agents-cursor:** Is AGENTS.md "Cursor Ultra is not a pi provider" superseded for this campaign? If yes, who edits it (M_final scribe, not M02)?
   - **E-browser:** Browser (burnerchrome CDP 9222) vs device-code vs `NO_OPEN_BROWSER` + paste vs **reuse existing cursor-agent login** (already authenticated)? Never daily-browser; never cookie-export.
   - **E-prior-M04:** Keep prior-campaign native `/login` (xai/codex/kimi) parked during this campaign, or allow it as a parallel axis? Planner recommendation: **park** — different grant, spark-latent risk, not the overfit instance.

---

## Built-in pi OAuth table (Phase 0 observation — M01 must verify + file)

| Provider id | Other CLI / IdP | Grant | Browser / callback | Token land (`~/.pi/agent/auth.json`) | Refresh / print |
|---|---|---|---|---|---|
| `anthropic` | Claude Pro/Max | PKCE auth-code | loopback `127.0.0.1:53692/callback` (`PI_OAUTH_CALLBACK_HOST`); paste-redirect supported | `{type: oauth, access, refresh, expires}` | `getAuth` auto-refresh; `pi auth print-bearer-token --provider anthropic` |
| `openai-codex` | ChatGPT Codex | PKCE **or** device_code | `http://localhost:1455/auth/callback`; device `https://auth.openai.com/codex/device` | oauth | `print-bearer-token --provider openai-codex` (help example) |
| `github-copilot` | GitHub Copilot | GitHub device-code → `copilot_internal/v2/token` | `https://{domain}/login/device/code` | oauth; API host from token `proxy-ep` | refresh copilot token; bearer print if type=oauth |
| `openrouter` | OpenRouter | PKCE; **mints a user-controlled API key** (does not expire like oauth pair) | ephemeral loopback + paste final redirect | stored as login result (docs: API key) | `print-api-key` likely; not a classic refresh pair |
| `kimi-coding` | Kimi Code CLI / `auth.kimi.com` | RFC 8628 device | verification URI from IdP | oauth; Bearer to `https://api.kimi.com/coding` | `print-bearer-token` once type=oauth |
| `xai` | grok / X subscription | RFC 8628 device | `https://auth.x.ai/oauth2/device/code` | oauth | `/login xai` then "Use a subscription"; API key still `XAI_API_KEY` |
| `radius` | pi-messages gateway | PKCE loopback **and** device-code option | `127.0.0.1:1456/oauth/callback` | oauth; catalog in `models-store.json` | `"oauth": "radius"` in models.json for custom gateways |
| `qwen-token-plan` | Token Plan CLI pointer | **not OAuth** — `api_key` + `"key": "!token-plan-key"` | none | `{type: api_key, key: !command}` | `print-api-key --provider qwen-token-plan`; **not** bearer |
| `cursor` | cursor-agent 2026.08.11-e8db854 | **not in pi** | cursor-agent `login` (browser unless `NO_OPEN_BROWSER`); tokens in `~/.config/cursor/auth.json` | **not in pi today** | xask wraps CLI; pi cannot print |

Custom: extension `oauth.{login, refreshToken, getApiKey}` (gitlab-duo). JSON `models.json` cannot declare a generic PKCE provider — only `oauth: "radius"` plus api_key/`!command`.

---

## Path options for M02 (judge picks one)

| Path | Mechanism | Touches pi auth.json? | Unlocks OAuth method? | Kernel-copy? |
|---|---|---|---|---|
| **W wrap** | Extension `streamSimple` execs `cursor-agent -p --mode ask --trust --model kimi-k3-max` (same argv as xask). Dummy/local api_key so `/model` lists. | placeholder only | **no** (process wrap) | no if tokens stay in `~/.config/cursor` |
| **P pointer** | `models.json` or auth `"key": "!<print-cursor-token>"` + OpenAI-compat baseUrl | command pointer, not literal | weak (no `/login cursor`) | **risk** — printing cursor kernel secret into pi |
| **N native** | Extension: `oauth.login` (burnerchrome / device / paste) stores **pi-owned** `{type:oauth}` under a new provider id; `streamSimple` speaks Cursor HTTP | yes, **new** oauth object | **yes** | no if tokens are independently obtained |
| **R reuse** | Do not copy file; pi `/login cursor` **or** refresh using Cursor's token endpoint after a pi-owned login; existing cursor-agent session is evidence that login works, not a source file to slurp | yes, pi-owned | yes | no |

Planner recommendation (non-binding): M01 map → judge **N or W**. If the Directive's "unlock the method" is load-bearing, prefer **N** with burnerchrome/`NO_OPEN_BROWSER` paste, never Path P as happy path. Path W is the cheapest PONG if judge values skeleton-over-purity.

Overfit instance (fixed): provider-id TBD (`cursor` recommended), model **`kimi-k3-max`**, prompt `Reply with exactly PONG and nothing else.`, via `pi -p --no-session`.

---

## Milestones
| # | Title | Gate command | Expected output | Executor |
|---|---|---|---|---|
| M01 | Skeleton: pi OAuth map (no login fire) | See **M01 gate** | `PI_OAUTH_MAP_OK`; evidence file names all seven bundled flows + cursor-agent row; dry commands list providers without `/login` | `gx-scout-oauth-map` + `gx-the-revenger-pi-oauth` (observe-map) + `gx-labrat-pi-auth-dry` |
| M02 | Overfit one: Cursor on pi, `kimi-k3-max` PONG | See **M02 gate** | `CURSOR_OAUTH_PONG_OK`; `pi --list-models` shows the chosen provider/model; stdout contains `PONG`; **no** cursor token values in git; auth.json does not contain a byte-copy of `~/.config/cursor/auth.json` | `gx-the-revenger-cursor-cli` (RE login/API) + `gx-labrat-cursor-pong` (empirical) + `gx-executor-cursor-provider` (**only after** M01 + E-cursor-path) |
| M03 | Regularize: write the RE method | See **M03 gate** | `RE_METHOD_OK`; a second-CLI checklist that does not mention Cursor-only endpoints as required | `gx-scribe-re-method` + `gx-critic-oauth-method` |
| M04 | Harden secrets / identity split | See **M04 gate** | `GIT_SECRETS_OK` still green; four kernels named; no auth.json in git; pointer-vs-copy documented | `gx-sentinel-secrets` + `gx-reviewer-identity` |
| M05 | Optional: generalize one axis (second CLI **or** one built-in pi OAuth) | See **M05 gate** | one additional provider listed; Cursor PONG still green; spark not default | `gx-executor-oauth-next` (only if judge unparks) |
| M_final | Polish AGENTS.md Cursor sentence | `rg -n 'Cursor Ultra' AGENTS.md` after E-agents-cursor | docs match freeze; no polish of a red M02 | `gx-scribe-docs` |

**Do not spawn** `general-purpose` / `explore`. **Do not use wave sizes 4 or 5.** Connector mandatory on later PROPOSE. `gx-the-revenger-*` is observe-map-reproduce; labrat is empirical probes; executor implements **after** the map.

### M01 gate (runnable today — map only)
```bash
# never /login, never cat secrets
test "$(pi --version)" = "0.84.3"
pi auth --help | rg -n 'print-bearer-token|print-api-key|auth check'
test -d "$HOME/.npm/_npx/99fca8174466655b/node_modules/@earendil-works/pi-coding-agent/node_modules/@earendil-works/pi-ai/dist/auth/oauth"
ls "$HOME/.npm/_npx/99fca8174466655b/node_modules/@earendil-works/pi-coding-agent/node_modules/@earendil-works/pi-ai/dist/auth/oauth" \
  | rg -n 'anthropic|openai-codex|github-copilot|openrouter|kimi-coding|xai|radius|pkce|device-code'
# KnownProvider has no cursor:
! rg -n '"cursor"' "$HOME/.npm/_npx/99fca8174466655b/node_modules/@earendil-works/pi-coding-agent/node_modules/@earendil-works/pi-ai/dist/types.d.ts"
pi --list-models >/tmp/pi-models-m01.txt
# expect qwen-token-plan rows; unmatched-pattern warnings for unwired OAuth pins OK
rg -n 'qwen-token-plan' /tmp/pi-models-m01.txt
python3 -c "import json; d=json.load(open('$HOME/.pi/agent/auth.json')); print(sorted(d)); assert list(d)==['qwen-token-plan']"
# cursor-agent dry (no login):
cursor-agent status --format json | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('isAuthenticated'), sorted(d)); assert 'accessToken' not in d"
test -f "$HOME/.config/cursor/auth.json"
# evidence:
test -s /home/vgpnk/Projects/prime/314/.xbgst/evidence/pi-oauth-map.md
rg -n 'anthropic|openai-codex|github-copilot|openrouter|kimi-coding|xai|radius|cursor-agent' \
  /home/vgpnk/Projects/prime/314/.xbgst/evidence/pi-oauth-map.md
echo PI_OAUTH_MAP_OK
```
**Does:** Write `.xbgst/evidence/pi-oauth-map.md` expanding the table above with file:line citations into pi-ai oauth js (grant, callback port, token URL host — **no client secrets pasted even if they are bundled**). RE cursor-agent login **observe-only**: which env (`NO_OPEN_BROWSER`, `CURSOR_API_KEY`, `CURSOR_API_ENDPOINT`, `AGENT_CLI_CREDENTIAL_STORE`), which file (`~/.config/cursor/auth.json` schema keys), whether login is loopback vs hosted vs device. Do not fire `cursor-agent login`. Do not implement a pi provider.
**Touches:** `.xbgst/evidence/pi-oauth-map.md` only (+ optional mailbox JSONL).
**Out-of-scope:** AGENTS.md, settings, auth.json mutation, `/login`, wrapping cursor-agent.

### M02 gate (blocked on M01 + E-cursor-path / E-kernel-copy / E-browser)
```bash
# after judge freeze; provider id = <CURSOR_PI_ID> (recommend "cursor")
pi --list-models | rg -n 'kimi-k3-max'
# expect a row whose provider is the chosen pi id
pi --provider cursor --model kimi-k3-max --thinking off -p --no-session -- \
  "Reply with exactly PONG and nothing else."
# expect stdout contains PONG; exit 0
# secrets: pi auth.json must not be a copy of cursor's file
python3 - <<'PY'
import json, pathlib
pi=json.loads(pathlib.Path.home().joinpath(".pi/agent/auth.json").read_text())
cur=json.loads(pathlib.Path.home().joinpath(".config/cursor/auth.json").read_text())
# never print values
assert pi is not cur
# if a cursor provider entry exists, it must not equal {accessToken,refreshToken} shape copy
c=pi.get("cursor") or pi.get("cursor-agent")
if c:
    assert set(c) != {"accessToken","refreshToken"}
    if c.get("type")=="oauth":
        assert "access" in c and "refresh" in c and "expires" in c
print("NO_KERNEL_COPY_SHAPE_OK")
PY
# git must not track auth
git -C /home/vgpnk/Projects/prime/314 ls-files | rg -i 'auth\.json' && exit 1 || true
echo CURSOR_OAUTH_PONG_OK
```
**Does:** One provider, one model (`kimi-k3-max`), one PONG. Implementation follows **judge path**. If Path N: pi extension under repo `.pi/extensions/` (tracked, no secrets) + `/login cursor` via burnerchrome or `NO_OPEN_BROWSER` paste — never daily-browser, never cookie-export. If Path W: extension streamSimple wrap of `cursor-agent` with the xask argv contract (`-p --mode ask --trust`, never `--yolo`). If Path P rejected by E-kernel-copy, do not ship it.
**Touches:** `.pi/extensions/*cursor*` and/or `~/.pi/agent/models.json` (untracked) and/or `~/.pi/agent/auth.json` (untracked, pi-owned oauth only).
**Out-of-scope:** other Cursor model ids; built-in xai/codex/kimi `/login`; AGENTS.md rewrite (M_final); copying `~/.config/cursor/auth.json`.

### M03 gate
```bash
test -s /home/vgpnk/Projects/prime/314/.xbgst/evidence/oauth-re-method.md
rg -n 'data-walk|grant type|token land|refresh|extension oauth|no kernel-copy' \
  /home/vgpnk/Projects/prime/314/.xbgst/evidence/oauth-re-method.md
echo RE_METHOD_OK
```
**Does:** Compress M01+M02 into a repeatable RE checklist: (1) list bundled loaders, (2) classify grant, (3) find other-CLI token file **schema-only**, (4) decide wrap vs native vs pointer with the same escalations, (5) overfit one PONG, (6) never copy kernels. Name gitlab-duo as the reference implementation for Path N.
**Out-of-scope:** implementing a second CLI.

### M04 gate
```bash
bash /home/vgpnk/Projects/prime/314/tests/git-secrets-ok.sh
bash /home/vgpnk/Projects/prime/314/tests/identity-split-ok.sh
# four kernels still distinct
python3 -c "import json,pathlib; p=pathlib.Path.home();
print('pi_keys', sorted(json.loads((p/'.pi/agent/auth.json').read_text())));
print('cursor_auth_exists', (p/'.config/cursor/auth.json').exists());
print('prime_exists', (p/'.prime/agent/auth.json').exists());
print('grok_exists', (p/'.grok/auth.json').exists())"
git -C /home/vgpnk/Projects/prime/314 ls-files | rg -i 'auth\.json|\.env$' && exit 1 || true
echo SECRETS_IDENTITY_OK
```
**Does:** Confirm no kernel mix; document in evidence that Cursor kernel is `~/.config/cursor/` **and** `~/.cursor/` is not the token dir. Do not cat values.

### M05 gate (optional — judge unpark)
```bash
# either: one built-in pi OAuth now listed, OR a second custom CLI provider
# Cursor PONG still works (re-run M02 command)
# spark not default
python3 -c "import json,pathlib; d=json.loads(pathlib.Path('/home/vgpnk/Projects/prime/314/.pi/settings.json').read_text()); assert 'spark' not in str(d.get('defaultModel','')).lower(); print('DEFAULT_OK')"
echo OAUTH_GENERALIZE_OK
```
**Does:** Widen **one** axis after M02 is green. Do not batch remaining CLIs.

### M_final gate
```bash
test -s /home/vgpnk/Projects/prime/314/AGENTS.md
# after E-agents-cursor: the Cursor sentence must match freeze (still xask hangar FIRST, and/or pi provider named)
rg -n 'Cursor Ultra|cursor-agent|kimi-k3-max' /home/vgpnk/Projects/prime/314/AGENTS.md
echo DOCS_CURSOR_OK
```
**Does:** Docs polish only after M02 green + judge freeze. Do not polish a red PONG.

---

## Dependencies
```
M01 → (judge E-cursor-path, E-kernel-copy, E-browser, E-agents-cursor) → M02 → M03
M02 → M04
M02 → M05 (optional)
M02 + M03 + M04 + E-agents-cursor → M_final
prior-campaign M04 (xai/codex/kimi /login) ⟂ this campaign  (parked unless E-prior-M04 unparks)
```

M01 is the only milestone that may start under `[planner-gate: advisory, risks-open]` without a new judge freeze. M02+ require the escalations.

---

## Assignments (cold-start)

| Role | Milestone | May start now? |
|---|---|---|
| `gx-scout-oauth-map` | M01 table + citations | yes (read-only) |
| `gx-the-revenger-pi-oauth` | M01 RE of pi-ai oauth/* (observe-map, no exploits) | yes |
| `gx-labrat-pi-auth-dry` | M01 dry commands | yes |
| `gx-the-revenger-cursor-cli` | M01 remainder + M02 RE of cursor-agent login/API (observe-map-reproduce) | map yes; login fire only after E-browser |
| `gx-labrat-cursor-pong` | M02 empirical PONG | after E-cursor-path |
| `gx-executor-cursor-provider` | M02 implementation | after M01 map **and** E-cursor-path |
| `gx-scribe-re-method` / `gx-critic-oauth-method` | M03 | after M02 |
| `gx-sentinel-secrets` / `gx-reviewer-identity` | M04 | after M02 (can pre-check git-secrets anytime) |
| `gx-executor-oauth-next` | M05 | only if judge unparks |
| `gx-scribe-docs` | M_final | after freeze + M02 |
| `gx-connector-*` | later PROPOSE rounds | after Round 0 |

---

## Appendix A — xask WWKD mapping stdout (byte-for-byte)

SSoT file: `.xbgst/xask-wwkd-cursor-oauth.stdout.txt`

```
# Goal
WWKD re-mapping of `/home/vgpnk/Projects/prime/314` — Phase 0 state map + milestone table against **current** disk/live state. Supersedes the empty-dir consult in `.xbgst/xask-wwkd-mapping.stdout.txt` (that map was correct at 01:37; the project now exists and is four rounds in).

# State

**Phase 0 — Data Walk (probed this turn, not transcribed from spec):**

### Exists
| Item | Status | Detail |
|---|---|---|
| Repo + plan of record | Exists | git `main` HEAD `da41698`; `.xbgst/plan-r0-pi-substrate.md` (M01–M08+M_final); `r1-judge-freeze.md` (axes, E1–E6 frozen) (obs, certain) |
| Product in git | Exists | `da41698` tracks `.pi/` (settings, APPEND_SYSTEM, titanium.md, titanium-ban, mailbox ext), `scripts/*.sh` ×4, `tests/*.sh` ×2 — connector-r4 Pattern 4 **closed** (obs, certain — `git ls-files`) |
| Identity gate | Exists, green | `tests/identity-split-ok.sh` 34 PASS / 1 SKIP (hardlink cross-fs) / 0 FAIL; `tests/git-secrets-ok.sh` exit 0 (obs, certain — r3 labrat + r4 connector re-runs) |
| Model-wire (Token Plan) | Exists, green | M02 `PONG` exact via wrapper; auth.json key `!token-plan-key` pointer only; project+host `enabledModels` = freeze-seven, spark omitted (E6) (obs, certain) |
| Watchable orch | Exists, green | tmux `0:4`: `%6` grok (L1) + `%12` pid 672029, start_command `exec env -u CODEX_BIN '…/scripts/pi-tui.sh'`; `[Context] .pi/APPEND_SYSTEM.md, AGENTS.md` — discovery, not flag (obs, certain — live `tmux list-panes` + reviewer-r4) |
| Wrapper | Exists, current | `pi-tui.sh`: identity pin (realpath/package/ELF/node-shebang/0.84.3 deny), `env -u XBRD_SPARK_MODEL -u XBRD_SPARK_FALLBACK_MODEL -u CODEX_BIN`, `-xt ask_question`, `--models` freeze-seven, **no `--append-system-prompt`** (obs, certain — read this turn) |
| CDP burner | Exists | `127.0.0.1:9222` LISTEN (obs, certain — `ss` this turn) |
| RPC-vs-TUI | Resolved | send-keys = watchable SSoT; `-p`/rpc = gates (r1 lock, held) (obs, certain) |

### Missing
| Item | Detail |
|---|---|
| `OAUTH_ONE_OK` | M04 unfired — no `/login` into `%12`; auth keys = `['qwen-token-plan']` only; 4 OAuth ids warn-unmatched in `--list-models` (obs, certain) |
| `TITANIUM_PORT_OK` print | M06 gate text unamended (judge-owned, still grok-only, still names the dropped flag); do not print against it (obs, certain) |
| `gx_spawn` argv0 deny | mailbox ext `:277-284` still pass-through `params.cmd` (obs, certain) |
| `reuse()` fingerprint | `tmux-split-pi.sh` reuses on `cmd==pi` only; no start_command/environ check (obs, certain) |
| Bailian skill bans | host `skills` lacks `!**/bailian-web-search/**`, `!**/bailian-managed-agent/**`; titanium-ban doesn't name them (obs, certain) |
| Remote | E3 `VeigaPunk/314` uncreated; `git remote` empty; push judge-gated (obs, certain) |
| `.xbgst/` campaign tree in git | evidence/handoffs/mailbox untracked (gitignore-negated, trackable) (obs, certain) |

### Risk
- **M04 ownership ambiguity** (risk, moderate): connector-r4 says "M04 still operator-owned — do not fire `/login`"; distiller-r3 gap says "fire `/login` into the wrapper pane." Judge must arbitrate before any executor fires.
- **Gate/theorem drift** (risk, moderate): both in-tree oracles are green on neither polarity of the append flag — zero hits for `APPEND_SYSTEM`/`reuse`/`pi-tui` in `tests/`. A flag re-add "to match plan M06" would false-green.
- **Stale-evidence citation** (risk, moderate): pre-r4 evidence names `%9`/`%10` and the dropped flag; live is `%12` + discovery. Any plan step citing `%9`/`%10` as live is planning against a fiction.
- **Spark latent** (risk, weak): `gpt-5.3-codex-spark` enters the pi catalog the moment Codex OAuth lands (M04/M05); E6 omit-from-enabledModels must survive that wiring.

# Unknowns
None blocking. Two judge-owned arbitrations: (1) M04 fire authority (operator vs executor); (2) M06 gate amendment (CT1–CT12 / PACKAGES_EMPTY / APPEND_SYSTEM content / host keys / spawn deny). Neither blocks the disk-side frontier moves below.

# Artifact: wwkd-plan (current-state mapping)

**What:** Finish the pi-substrate campaign: one OAuth login, catalog generalization, spawn/send hardening, secrets-safe push — with every gate already named in plan-r0.
**Why:** M01/M02/M03/M07/M08 oracles are green and tracked; the remaining red is concentrated in M04 (unfired), M06 (gate-text), and three small hardening gaps.
**Assumptions:** CDP stays up; Token Plan key remains the only auth until M04; judge arbitrates the two unknowns; no wave sizes 4/5; connector mandatory on PROPOSE.
**How (frontier order, least-disruption):** hardening moves that need no OAuth first (parallelizable, harm-none) → M04 single login → M05 catalog → M06 amendment → commit `.xbgst/` → push after APPROVED.
**Escalation:** E3 remote name (frozen: `VeigaPunk/314`, still uncreated); M04 fire authority; M06 gate text; E6 re-check after Codex OAuth.

| M | Title | Gate command | Expected output | Executor | Status |
|---|---|---|---|---|---|
| M01 | identity split + git skeleton | `bash tests/identity-split-ok.sh` | last line `IDENTITY_SPLIT_OK`, exit 0 | gx-executor-identity | **GREEN, tracked** |
| M02 | overfit one: Token Plan PONG | `pi --provider qwen-token-plan --model qwen3.8-max --thinking off -p --no-session -- "Reply with exactly PONG and nothing else."` | stdout contains `PONG`, exit 0 | gx-labrat-qwen38 | **GREEN** |
| M03 | split-pane watchable TUI | `tmux list-panes -t 0:4 -F '#{pane_id} #{pane_start_command}'` | `%6` grok + sibling via `scripts/pi-tui.sh`; `[Context]` = `APPEND_SYSTEM.md, AGENTS.md` | gx-executor-orch | **GREEN live `%12`** |
| M04 | one burnerchrome OAuth | `ss -ltn \| rg 127.0.0.1:9222` then `pi --list-models \| rg 'xai/grok-4.6\|openai-codex/gpt-5.6-sol\|kimi-coding/k3'` | CDP listen + one OAuth provider listed; `OAUTH_ONE_OK` | gx-executor-login + gx-labrat-cdp | **OPEN — next load-bearing; fire authority = judge** |
| M05 | generalize catalog | plan-r0 M05 block (`rg` each of 7 ids over `pi --list-models`; spark-not-default assert) | `CATALOG_OK`; google optional; cursor-as-pi not required | gx-executor-catalog | PARTIAL — pins landed, OAuth ids warn until M04 |
| M06 | titanium port | amended gate (judge-owned): PACKAGES_EMPTY + APPEND_SYSTEM content + host keys + `! rg -- --append-system-prompt scripts/` + spawn-deny | `TITANIUM_PORT_OK` against **amended** text only | gx-executor-titanium + judge | OPEN — disk port landed, gate text stale |
| M07 | RPC-vs-TUI probe | plan-r0 M07 block | `RPC_PROBE_DONE`; send-keys SSoT documented | gx-labrat-rpc | **GREEN (r1 lock)** |
| M08 | secrets-safe git | `bash tests/git-secrets-ok.sh` + `git ls-files \| rg -i 'auth\.json\|\.env$' && exit 1` | `GIT_SECRETS_OK`; zero secret paths tracked | gx-reviewer-secrets | **GREEN oracle; remote/push pending E3+APPROVED** |
| M_final | docs polish | `test -s README.md && test -s AGENTS.md && rg -n 'prime-agent\|never exec host pi' AGENTS.md README.md` | docs name binary split + family | gx-scribe-docs | **GREEN, held** |

**Hardening moves (harm-none, parallel, pre-M04):** (a) `gx_spawn` argv0 deny {pi, prime-agent, codex, codex-titanium} + realpath samefile — mailbox owner; (b) `reuse()` fingerprint on `pane_start_command ~ pi-tui.sh` + `env -u CODEX_BIN` — never live `/proc/cmdline`; (c) host `skills += !**/bailian-web-search/** !**/bailian-managed-agent/**` + name both in titanium-ban; (d) tests += flag-absent / APPEND_SYSTEM-content / TRACKABLES asserts; (e) optional `[ -f .pi/APPEND_SYSTEM.md ]` fail-closed in `pi-tui.sh`; (f) commit `.xbgst/` campaign tree.

# Action
Frontier walks itself: (a)–(f) land in parallel now; M04 fires on judge arbitration; M05/M06-amend/commit-set follow; push only after judged APPROVED. No clarification loop — the two unknowns are judge-owned, not operator-blocking.
```
