# 314 — pi coding-agent substrate

Host **`pi`** 0.84.3 (`@earendil-works/pi-coding-agent`) is the coding agent in this repo.
Not `prime-agent`. Not grok-titanium. Codex Titanium is L3 only. L1 is this grok xbgst.

**never exec host pi** as Prime Agent. Never symlink `pi` → `prime-agent`. Never commit `auth.json` or keys.

## Run pi here

```bash
cd /home/vgpnk/Projects/prime/314
pi --version          # expect 0.84.3
pi --approve          # interactive TUI; loads project .pi/
pi --approve -p --no-session -- "Reply with exactly PONG and nothing else."
```

`--approve` inherits project trust so `.pi/settings.json` loads. Gates use `-p` / `--mode rpc`. Watchable orch uses tmux send-keys into the TUI pane — RPC is not the visible UI.

## Models

Preferred cycle (wired after M02/M05; google is never the only default; spark is never default):

| Provider | Ids |
|---|---|
| `qwen-token-plan` | `qwen3.8-max`, `deepseek-v4-flash-0731`, `deepseek-v4-pro-0813` |
| `xai` | `grok-4.6` |
| `openai-codex` | `gpt-5.6-sol`, `gpt-5.6-luna` (omit `gpt-5.3-codex-spark`) |
| `kimi-coding` / moonshot | `k3` / `kimi-k3` |

Token Plan first: auth pointer `"key": "!token-plan-key"` in host `~/.pi/agent/auth.json` (out of tree). Cursor Ultra stays L1 `xask --provider cursor`, not a pi provider. Local gemma does not block.

## Split-pane orch

tmux session `0` window `4` pane `%6` is this L1 (cwd 314). Split **this** window; do not clone the session.

```bash
# sibling pane: interactive pi, same cwd
tmux split-window -t 0:4 -h -c /home/vgpnk/Projects/prime/314 -- pi --approve
tmux send-keys -t 0:4.<pi-pane> -- "Reply with exactly PONG" Enter
```

Operator watches. L1 types nothing into the TUI. Scripts: `scripts/tmux-split-pi.sh`, `scripts/pi-send.sh` (orch executor).

## Godspeed

1. Name the axes. 2. Iterate cheap, in parallel. 3. Keep moves that improve any axis and harm none. 4. Don't aim — let the frontier walk itself.

See `AGENTS.md` for the binary split.
