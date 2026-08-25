# Round 2 freeze — Cursor OAuth on pi

**Date:** 2026-08-25  
**After:** `.xbgst/r1-cursor-oauth-freeze.md` + distiller `.xbgst/evidence/gx-distiller-r1-cursor-oauth.md` **SYNTHESIS_READY**

## Pareto (Round 1 survivors)

Keep (improve ≥1 axis, harm none):

- M01 map artifacts (`pi-oauth-map.md`, `cursor-agent-recon.md`, `origin-cli-auth.md`)
- Origin CLI install as grant Rosetta (not a token source)
- Grant classification: hosted `loginDeepControl` + `GET api2.cursor.sh/auth/poll`
- ACH: split cred × stream; reject wrap-as-OAuth, Path P, Path R, Origin Apps `oit_`, gitlab-duo paste-PKCE as Cursor login
- Kernel-copy threat model (remap-copy + `!` pointer + ambient `CURSOR_AUTH_TOKEN`)

Drop: fused `CURSOR_OAUTH_PONG_OK` as the method gate; Origin-as-key-dispenser; copying gitlab-duo paste UX.

## Escalations (updated)

| Id | Decision |
|---|---|
| **E-cursor-cred** | **N-login, independent mint.** Pi generates its own challenge/verifier/uuid. URL uses known-good `redirectTarget=cli`. Persist pi-owned `{type:oauth, access, refresh, expires}` with **expires in epoch ms**. Never slurp `~/.config/cursor/auth.json` or Origin `credentials.json`. Method gate = `pi auth check --json` `authType=oauth` + `print-bearer-token` (stdout discarded). |
| **E-cursor-stream** | **Deferred.** ConnectRPC `api2.cursor.sh` vs wrap-if-getAuth-driven. Do not green M02 on wrap PONG. |
| **E-origin** | **Rosetta only.** Refresh invent from Origin `POST api2.cursor.sh/oauth/token` `{grant_type:refresh_token}`. Do not store Origin tokens in pi. Do not fire `origin auth login` this round. |
| **E-kernel-copy** | **Forbidden** including reshape-copy into pi oauth shape and Path P / ambient `CURSOR_*`. |
| **E-browser** | **Still no login fire this round.** Skeleton extension may exist but must not be listed in `.pi/settings.json` until a later freeze. |
| **E-prior-M04** | Host already has `openai-codex` / `xai` / `kimi-coding` oauth (not this campaign's work). **Do not reverse.** Park further native `/login`. Axis-4 "only qwen" is stale. |
| **E-agents-cursor** | Unchanged: pi MAY grow a provider; AGENTS.md at M_final. Hangar FIRST stays xask cursor. |

## Round 2 scope (hardening + skeleton)

Implement only harm-none keep-moves. **Do not** load a cursor extension into settings. **Do not** fire any login. **Do not** break Token Plan PONG.

1. Identity-split names `~/.config/cursor` and `~/.config/origin-cli` as extra kernels (no symlink / samefile with `~/.pi`)
2. `scripts/pi-tui.sh` `env -u CURSOR_AUTH_TOKEN -u CURSOR_API_KEY` (same pattern as `CODEX_BIN`)
3. New oracle `tests/no-kernel-copy-ok.sh` (hash/shape: no cursor slot that equals `{accessToken,refreshToken}`; qwen `!token-plan-key` still present; expires if present must look like ms)
4. gitignore host `models.json` / `oauth-last-*` if currently trackable
5. Tracked skeleton `.pi/extensions/cursor-oauth.ts` (or `.ts` matching repo) — `registerProvider` shape, login stub throws "E-browser not unparked", **not** referenced from settings

## Axes (same eight)

oauth-map hold · cursor-grant hold · origin-exposed hold · no-kernel-copy ↑ canary · method-unlock ↑ skeleton-not-loaded · identity-split ↑ named kernels · secrets-hygiene ↑ ignore holes · pong-readiness hold Token Plan still PONG
