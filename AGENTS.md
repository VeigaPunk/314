# AGENTS.md — 314 (pi substrate)

This repo configures host **`pi`** 0.84.3 as the coding-agent substrate.
L1 is this grok xbgst session. Four binaries look alike. They are not
interchangeable. Mixing kernels is a load-bearing failure mode.

## Godspeed

1. **Name the axes.**
2. **Iterate cheap, in parallel.**
3. **Keep moves that improve any axis and harm none.**
4. **Don't aim — let the frontier walk itself.**

## Binary split

| Binary | Path | Kernel | Role |
|---|---|---|---|
| `pi` | `~/.local/bin/pi` (npx wrapper → `@earendil-works/pi-coding-agent` 0.84.3) | `~/.pi/agent/` | **this substrate** — the coding agent here |
| `prime-agent` 0.7.4 | fnm global → `prime-agent/dist/bundle/cli.js` | `~/.prime/agent/` | optional L2-loop only; basename-guarded by `prime-agent-l2.sh`; never judge |
| `grok` / `grok-titanium` | livepatched Grok Build ELF (patches 0001–0007) | `~/.grok/` | L1 host (this grok xbgst); never cargo-patch |
| `codex-titanium` `0.146.0-alpha.10.1+titanium.1` | sekhmet L3 | `~/.codex/` (shared with stock `codex`) | **L3 only** — banned from L2 and from pi; never symlink as stock `codex` |

## Titanium family

Three siblings share one stance; this repo ports the stance, never the code. Titanium family (philosophy, not cargo): grok-livepatch 0001–0007 **plus** Codex Titanium `0.146.0-alpha.10.1+titanium.1` (hard-disable MCP/memories/Chronicle, `approval_policy=never`, 64-thread `multi_agent_v2`, no browser-use/web-search/computer-use, musketeer CDP `127.0.0.1:9222`, **never symlink titanium as stock `codex`**) **plus** OpenCode Titanium (`agent.general`/`agent.explore` disabled). `codex-titanium` kernel is shared `~/.codex/` — never exec stock `codex` against it. Pin `prime-agent` 0.7.4. E6: omit `gpt-5.3-codex-spark` from `enabledModels` (not "list-only").

**grok-titanium** is the livepatched Grok Build ELF (0001–0007 + `~/.grok/config.toml`) — the L1 host, never cargo-patched here. **Codex Titanium** is sekhmet **L3 only** — never exec from L2 or from pi. **OpenCode Titanium** (`~/.config/opencode/opencode.json`) disables `agent.general`/`agent.explore`. One rule, three spellings: no generic `general-purpose`/`explore` spawns (named `gx-*` types only, depth 1); no permission UX (always-approve / `approval_policy=never` / `* allow` → pi `--exclude-tools ask_question`); host concurrency ceiling 64, wave sizes 4 and 5 banned; no workflows, plan-mode, or recap (compaction stays); no foreign `~/.claude`/`~/.codex`/`~/.cursor` skill trees; no MCP, memories, Chronicle, built-in browser, or computer-use (web = musketeer burnerchrome on CDP `127.0.0.1:9222`, external only). On pi the port is mostly **absence-preservation**. Where the siblings disagree — the config-builder OpenCode `titanium` preset enables scout/plan_mode, the Codex brew formula symlinks `codex` — the freeze wins: port the disable, not the marketing preset.

## Hard rules

- **never exec host pi** as Prime Agent; never exec as prime-agent; never symlink `pi` → `prime-agent`.
- Codex Titanium is L3 only. Never exec `codex-titanium` from L2 or from pi. Never symlink titanium as stock `codex`. E6: omit `gpt-5.3-codex-spark` from `enabledModels` (not list-only; never pi `defaultModel`).
- Never copy auth across kernels: `~/.pi/agent/auth.json` ≠ `~/.prime/agent/auth.json` ≠ `~/.grok/auth.json`. Never exec stock `codex` against shared `~/.codex/`.
- Never commit `auth.json`, `.env`, keys, or tokens (see `.gitignore`). Token Plan uses the `"key": "!token-plan-key"` command pointer, never a literal key.
- Titanium philosophy is **ported** to pi settings/prompts/skills/extensions (M06) — grok itself is never patched here.
- Cursor Ultra (`kimi-k3-max`, `cursor-grok-4.6-high-fast`) is not a pi provider; it stays on L1 `xask --provider cursor`.
- Google must not be the only wired default provider.

## Repo layout

| Path | Role |
|---|---|
| `.pi/settings.json` | project pi settings (tracked; telemetry off) |
| `.pi/skills/`, `.pi/prompts/`, `.pi/extensions/` | titanium-port targets |
| `.xbgst/` | campaign plan + mailbox handoff log (JSONL) |

Plan of record: `.xbgst/plan-r0-pi-substrate.md` (M01–M08, M_final).
Cursor-on-pi later work (Path N mint + ConnectRPC stream): `.xbgst/handoffs/cursor-oauth-later.md`.
