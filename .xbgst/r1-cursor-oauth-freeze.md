# Round 1 freeze — Cursor OAuth on pi (plus Origin CLI)

**Date:** 2026-08-25  
**Plan:** `.xbgst/plan-r0-cursor-oauth-pi.md`  
**Judge:** xbgst L1 (this session)  
**Operator add-on (same L1, not a fork):** Cursor Origin CLI (early beta) is a more-exposed Cursor auth surface. Fold into M01. Do not spawn a second judge.

## Axes (direction + observable)

| # | Axis | Dir | Observable |
|---|---|---|---|
| 1 | oauth-map | ↑ | `.xbgst/evidence/pi-oauth-map.md` exists; `PI_OAUTH_MAP_OK` dry gate runnable; seven bundled loaders + cursor-agent + origin rows cited |
| 2 | cursor-grant | ↑ | cursor-agent login grant classified (loopback / device / PKCE / hosted) **without** firing `login`; evidence `cursor-agent-recon.md` |
| 3 | origin-exposed | ↑ | Origin CLI binary on PATH or versioned under `~/.local/share/cursor/origin/`; `origin auth --help` captured; `CURSOR_AUTH_TOKEN` / `CURSOR_API_KEY` / `origin auth login` mapped; evidence `origin-cli-auth.md` |
| 4 | no-kernel-copy | ↑ | `~/.pi/agent/auth.json` still only `qwen-token-plan`; no byte-copy of `~/.config/cursor/auth.json`; evidence never pastes token values |
| 5 | method-unlock | ↑ | wrap (W) vs native (N) vs pointer (P) vs reuse (R) vs Origin-as-Rosetta distinguished with citations; **no implementation this round** |
| 6 | identity-split | ↑ | `tests/identity-split-ok.sh` still exit 0; four kernels named (`~/.pi`, `~/.config/cursor`, `~/.prime`, `~/.grok`) |
| 7 | secrets-hygiene | ↑ | `tests/git-secrets-ok.sh` exit 0; `git ls-files` has zero `auth.json` |
| 8 | pong-readiness | → | M02 **blocked** this round; collect facts only for E-cursor-path |

## Escalations (judge freeze)

| Id | Decision |
|---|---|
| **E-agents-cursor** | **Superseded for this campaign's first goal.** Pi MAY grow a Cursor-backed provider. Hangar FIRST stays `xask --provider cursor --model-id kimi-k3-max --gs`. Do **not** edit AGENTS.md until M_final. |
| **E-kernel-copy** | **Forbidden.** Copying `~/.config/cursor/auth.json` into `~/.pi/agent/auth.json` is a kernel-copy. Path P (`"key": "!…"` that prints a Cursor kernel secret) is also a kernel-copy. **Rejected.** |
| **E-prior-M04** | **Park.** Native pi `/login` for xai / openai-codex / kimi-coding is a different axis (spark-latent). Do not fire it this campaign unless a later freeze unparks. |
| **E-cursor-path** | **Deferred to after M01 evidence.** Research priority: Origin CLI is the documented Cursor auth layer (`origin auth login`, `--auth-token` / `CURSOR_AUTH_TOKEN` Bearer, `--api-key` / `CURSOR_API_KEY`). Path N unlocks the method; Path W is cheapest PONG and does **not** unlock the method. Implement neither this round. |
| **E-browser** | **No login fire in Round 1.** Do not run `pi /login`, `cursor-agent login`, or `origin auth login`. Origin **install** (binary only) is allowed as data-walk. Burnerchrome CDP 9222 may be observed; never daily-browser; never cookie-export. |
| **E-origin** | **Fold.** Cursor Origin CLI (early beta, Cursor's code-forge, binary `origin` / legacy `co`) is M01 parallel RE surface. Public GitHub: `anysphere/origin-cli-asdf`. Installer: `https://downloads.cursor.com/origin/install.sh`. CDN: `https://downloads.cursor.com/co/<version>/<platform>/co.tar.gz`. Config: `~/.config/origin-cli/config.json`. Distinct from cursor-agent (`agent`). Not opsworks-co/origin-cli. |

## Round 1 scope

**M01 map only** + Origin install/help/status-without-login.  
**Out:** M02 provider implementation, wrapping cursor-agent into pi, writing auth.json, firing any login, editing AGENTS.md / `.pi/settings.json`.

## Roster (one freeze wave — not size 4 or 5)

See dispatch. Connector mandatory. the-revenger via `spawn_subagent` gx-revenger-* fallback (this repo forbids stock `codex` against shared `~/.codex/`; never `codex-titanium`).
