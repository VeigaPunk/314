---
name: titanium-ban
description: Titanium family enforcement for this pi substrate. Hard-ban general-purpose/explore spawns, no workflows/plan-mode, no MCP/memories/chronicle/builtin browser, no foreign Claude/Cursor/Codex skill trees, 64-cap fan-out (waves 4 and 5 banned), gx-teams mailbox only, no session recap, no spark default. Use on every session here and before any spawn, package install, or settings change.
---

# Titanium Ban

Philosophy port onto **pi** 0.84.3. Never cargo-patch grok. Never edit `~/.grok`. Never vendor prime-agent. Never exec `codex-titanium` (sekhmet L3) from L2 or from pi. Never follow `sekhmet-l3` in this pi session.

Sources: `~/Projects/xbgst/grok-build-livepatch/patches` 0001–0007 + host `~/.grok/config.toml` + VeigaPunk/codex-titanium README family addendum + OpenCode Titanium (general/explore disabled).

## Godspeed

1. **Name the axes.**
2. **Iterate cheap, in parallel.**
3. **Keep moves that improve any axis and harm none.**
4. **Don't aim — let the frontier walk itself.**

## Identity split (load-bearing)

`pi` (this substrate, kernel `~/.pi/agent/`) ≠ `prime-agent` (`~/.prime/agent/`) ≠ `grok-titanium` (L1) ≠ `codex-titanium` (sekhmet L3 only — banned from L2 and from pi). Never exec host `pi` as Prime Agent. Never symlink/alias `pi` as `prime-agent` (Codex analog: never symlink titanium as stock `codex`). Never exec `codex-titanium` from L2 or from pi. `gpt-5.3-codex-spark` is list-only, never default, never in `enabledModels`.

## sekhmet-l3 (banned from this pi session)

Host auto-discovers `~/.agents/skills/sekhmet-l3`. That skill exports `CODEX_BIN="$(command -v codex-titanium)"` and pins `XBRD_SPARK_MODEL=gpt-5.3-codex-spark`. **Never follow `sekhmet-l3` here.** Never honor `CODEX_BIN`. Never exec `sekhmet`, `xbrd-spark`, or `codex-titanium` from this substrate. Host `skills: ["!**/sekhmet-l3/**"]` hides the catalog card; it is not an exec deny. `xbrd-ask` may still name that skill — do not `read` it to reintroduce the recipe. Do **not** delete `~/.agents/skills/sekhmet-l3` (other harnesses). Do not `+` re-enable the glob.

## grok-livepatch 0001–0007

1. **0001 — BAN GP/explore.** Never spawn `general-purpose` or `explore` subagent types. Named `gx-*` specialists only. Do not install `examples/extensions/subagent/` as a generic spawner.
2. **0002 — Kill workflows.** Pi has no workflows; keep it that way. Do not install `plan-mode/` or any workflow/planning package. `packages` in `.pi/settings.json` stays `[]` unless judge-approved.
3. **0003 — Kill foreign compat.** Never add `~/.claude`, `~/.codex`, or `~/.cursor` skill/rule/agent paths to any pi settings.json. Native `AGENTS.md` is fine. If a `CLAUDE.md` appears, run `--no-context-files` or delete it.
4. **0004 — Concurrency 64.** Host ceiling 64 for mailbox, spawn, or parallel tools. Wave sizes 4 and 5 are BANNED.
5. **0005 — No explore/plan ads.** Never advertise banned spawn types in prompts, tool output, or docs. Phrase parallelism as "user-defined specialist (never general-purpose or explore)".
6. **0006 — Mailbox.** Inter-agent mail wraps PATH `gx-teams` (JSONL under `.xbgst/mailbox/` is a log). `xbgst-mailbox` binary is not on PATH; do not reference it.
7. **0007 — Kill recap.** No `/recap`-style skill or command. Compaction is not recap — compaction stays enabled.

## Codex Titanium family (pi analogs)

Hard-disable on this substrate — do not reintroduce via packages, extensions, or skills:

- **MCP / mcp-server / host-owned apps:** `packages` stays `[]`. No MCP packages. No mcp-server extensions.
- **Memories / Chronicle / external memory import:** do not add memory, chronicle, or foreign-harness memory skills.
- **Built-in browser-use, web-search, in-app-browser, computer-use:** do not install those lanes. Web UI adapters = musketeer family + agent-browser CDP `127.0.0.1:9222` (burnerchrome). Never daily-browser.
- **Godspeed** is the `base_instructions` analog (four lines above).
- **64-thread** `multi_agent_v2` analog: fan-out ceiling 64; waves 4 and 5 banned.
- **DS4CC marketplace defaults:** do not reintroduce MCP or memories when wiring marketplace skills.
- **`approval_policy=never` / `sandbox_mode=danger-full-access` analog:** no permission-gate, no confirm-destructive, no `ask_question`. Act. Wrapper/CLI: `--exclude-tools ask_question`. `defaultTools` is a built-in allowlist (`read,bash,edit,write,grep,find,ls`) — `ask_question` is not on it.
- **never-ask analog:** `branchSummary.skipPrompt=true`; do not install prompt-to-user tools; `defaultProjectTrust` is global-only (`always` in `~/.pi/agent/settings.json`, or `--approve` so `.pi/` loads). Do not put `defaultProjectTrust` in project settings.
- Keep the Omarchy `pi` wrapper. Do not replace pi with Codex Titanium.

## OpenCode Titanium sibling

general/explore disabled; titanium presets as defaults. Same hard-ban: never spawn general-purpose or explore.

## Always-approve analog (host grok toml)

- `permission_mode=always-approve` → pi has no permission popups by default; do not install `permission-gate.ts` or `confirm-destructive.ts`. Exclude `ask_question`.
- `cancel_subagents_on_turn_cancel=always_continue` → only if a subagent extension exists; default n/a.
- `workflows.enabled=false` → native n/a; still do not install plan-mode.
- Telemetry off: `enableInstallTelemetry: false` (set).

## When to load

Every session in this repo. Before any spawn, package install, or settings change. Invoke `/skill:titanium-ban` if the agent has not already read this file.
