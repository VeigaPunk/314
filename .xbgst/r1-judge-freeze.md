# Round 1 judge freeze — pi substrate
**Date:** 2026-08-25  
**Plan:** `.xbgst/plan-r0-pi-substrate.md`  
**Operator addendum:** Codex Titanium is in the titanium family and extends philosophy breadth.

## Binary split (load-bearing)
| Binary | Role |
|---|---|
| `pi` `@earendil-works/pi-coding-agent` 0.84.3 | **this substrate** · kernel `~/.pi/agent/` |
| `prime-agent` 0.7.4 | optional L2 only · kernel `~/.prime/agent/` · never judge |
| `grok` / `grok-titanium` | this L1 · livepatch 0001–0007 |
| `codex-titanium` `0.146.0-alpha.10.1+titanium.1` | sekhmet L3 only |

Never exec host `pi` as Prime Agent. Never exec `codex-titanium` from L2 or from pi. Never symlink/alias those identities.

## Axes (direction + observable)
1. **identity-split** ↑ `IDENTITY_SPLIT_OK`
2. **model-wire** ↑ `PONG` + preferred ids in `pi --list-models`
3. **watchable-orch** ↑ `SPLIT_PANE_OK` tmux session `0` window `4` send-keys
4. **burner-login** ↑ `OAUTH_ONE_OK` CDP `127.0.0.1:9222`
5. **titanium-family-port** ↑ `TITANIUM_PORT_OK` grok-livepatch 0001–0007 **plus** Codex Titanium breadth **plus** OpenCode Titanium defaults
6. **secrets-hygiene** ↑ `GIT_SECRETS_OK` (never commit `auth.json` / keys)
7. **rpc-vs-tui** ↑ `RPC_PROBE_DONE` — watchable SSoT = send-keys; gates = `pi -p` / `--mode rpc`
8. **fail-closed-l2** ↑ no pi↔prime-agent mix; spark not default

## Escalations (frozen)
- E1 send-keys for watchable TUI; `-p`/`rpc` for gates
- E2 no Cursor-as-pi provider (hangar FIRST stays L1 `xask --provider cursor --model-id kimi-k3-max --gs`)
- E3 GitHub `VeigaPunk/314` (neither `314` nor `prime-314` exists yet)
- E4 `defaultProvider=qwen-token-plan` `defaultModel=qwen3.8-max` after M02
- E5 Token Plan first without CDP; OAuth via `musketeer-chrome`; paste-redirect if CDP fails
- E6 omit `gpt-5.3-codex-spark` from `enabledModels`

## Titanium family to port onto pi (philosophy, not cargo)
### grok-build-livepatch
0001 ban GP/explore · 0002 kill workflows · 0003 kill foreign Cursor/Claude/Codex compat · 0004 concurrency 64 · 0005 no explore/plan ads · 0006 gx-teams mailbox · 0007 kill recap  
toml: always-approve, always_continue, workflows false

### Codex Titanium (VeigaPunk/codex-titanium — operator: part of the family)
- Hard-disable MCP / mcp-server / host-owned apps
- Hard-disable agent memories, external memory import, Chronicle
- Default exec skips git-repo check
- Godspeed `base_instructions`
- 64-thread multi_agent_v2
- DS4CC marketplace defaults (do not reintroduce MCP/memories)
- `approval_policy=never` + `sandbox_mode=danger-full-access`
- Disable built-in browser-use, web-search, in-app-browser, computer-use
- Web UI adapters = musketeer family + agent-browser CDP 9222 (burnerchrome)
- Never symlink titanium as stock `codex` → pi analog: never alias `pi` as `prime-agent`
- README already names Pi as a sibling in the FNM/Bun toolchain — keep Omarchy wrapper, do not replace

### OpenCode Titanium (config-builder sibling)
general/explore disabled; titanium presets as defaults

## Disjoint writes this wave
| Owner | Paths |
|---|---|
| gx-executor-identity | `git init -b main`, `.gitignore`, `AGENTS.md`, `README.md` |
| gx-executor-pi-config | `.pi/settings.json`, `.pi/skills/titanium-ban/SKILL.md`, `.pi/prompts/titanium.md` |
| gx-executor-host-auth | `~/.pi/agent/settings.json`, `~/.pi/agent/auth.json` command-pointer only (`"!token-plan-key"`) — never git |
| gx-executor-orch | `scripts/tmux-split-pi.sh`, `scripts/pi-send.sh` |
| gx-executor-mailbox | `.pi/extensions/gx-teams-mailbox.ts` |
| gx-executor-login | `scripts/start-musketeer-chrome.sh` |

Do not cat `token-plan-key`, `auth.json` values, or API keys. Do not print secrets.

## Wave
BAN spawn sizes 4 and 5. Host ceiling 64. Connector mandatory. No `general-purpose` / `explore`.
