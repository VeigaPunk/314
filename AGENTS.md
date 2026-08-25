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
| `prime-agent` | fnm global → `prime-agent/dist/bundle/cli.js` | `~/.prime/agent/` | optional L2-loop only; basename-guarded by `prime-agent-l2.sh`; never judge |
| `grok` / `grok-titanium` | livepatched Grok Build ELF | `~/.grok/` | L1 host (this grok xbgst); never cargo-patch |
| `codex-titanium` | sekhmet L3 | — | **L3 only** — banned from L2 and from pi |

## Hard rules

- **never exec host pi** as Prime Agent; never exec as prime-agent; never symlink `pi` → `prime-agent`.
- Codex Titanium is L3 only. Never exec `codex-titanium` from L2 or from pi. `gpt-5.3-codex-spark` is list-only, never pi `defaultModel`.
- Never copy auth across kernels: `~/.pi/agent/auth.json` ≠ `~/.prime/agent/auth.json` ≠ `~/.grok/auth.json`.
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
