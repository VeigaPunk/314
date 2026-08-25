# Plan — pi coding-agent CLI substrate (314)
**Session:** 0 | **Dispatched by:** the-judge | **Date:** 2026-08-25

**Spec:** judge handoff (Directive) — build/configure `@earendil-works/pi-coding-agent` 0.84.3 substrate in `/home/vgpnk/Projects/prime/314`; wire preferred models; port grok-titanium livepatch *philosophy* (patches 0001–0007 + host toml companions) onto pi settings/extensions/prompt-templates/skills; L1-orched split-pane interactive run; burnerchrome logins. Never confuse `pi` with `prime-agent`.
**Author:** wwkd posture, 2026-08-25 · gx-planner-phase0 (Grok host)
**Artifact:** `/home/vgpnk/Projects/prime/314/.xbgst/plan-r0-pi-substrate.md`
**xask mapping (complete stdout):** `/home/vgpnk/Projects/prime/314/.xbgst/xask-wwkd-mapping.stdout.txt` (also Appendix A, byte-for-byte)
**Planner-gate:** advisory. If the-judge does not respond in one dispatch cycle, executors may proceed with `[planner-gate: advisory, risks-open]`. Host has no live SendMessage/ACP fifo; JSONL under `.xbgst/mailbox/` plus `.xbgst/handoffs/` is the handoff log.
**Out of scope:** implementing during Phase 0; cargo-patching grok; vendoring prime-agent; symlink `pi` → `prime-agent`; exec host `pi` as Prime Agent; exec `codex-titanium` from L2/pi; cookie-copy logins; daily-browser OAuth; committing `auth.json`/secrets; `/xbgst-clone`; second judge; blocking on missing L2 or local `gemma4:26b`.

---

## Phase 0 — State map

### Exists
- Empty workspace dir `/home/vgpnk/Projects/prime/314` (created 2026-08-25; no `.git`, no files before this artifact). Sibling `~/Projects/prime/` holds only `314` plus parent `.xbgst` (prime-agent campaign, disjoint).
- Host `pi` = Omarchy wrapper `/home/vgpnk/.local/bin/pi` → `npx --package @earendil-works/pi-coding-agent` via `mise node@latest`. `pi --version` = **0.84.3**. Docs cache: `~/.npm/_npx/99fca8174466655b/node_modules/@earendil-works/pi-coding-agent/docs/`.
- Kernel `~/.pi/agent/`: `auth.json` = `{}` (0600, empty — **no usable tokens**), `models-store.json` = `{}`, extension `extensions/omarchy-system-theme.ts` only, skills are bailian + omarchy **symlinks**. No `settings.json`, no `models.json`, no sessions.
- `pi --list-models` → `No models available. Use /login` (expected until auth). Default provider per CLI help: **google**. `--mode rpc|json|text`, `-p` print, `--models` cycling, `--session`/`--continue`.
- Pi **has no built-in** MCP, sub-agents, permission popups, plan mode, to-dos, background bash (usage.md). Extensions can add them (`examples/extensions/subagent/`, `plan-mode/`, `permission-gate.ts`, `confirm-destructive.ts`) — those are **not** installed.
- `prime-agent` is a **separate** fnm global (`…/fnm_multishells/…/bin/prime-agent` → `prime-agent/dist/bundle/cli.js`). Kernel `~/.prime/agent/` (settings default `openai-codex/gpt-5.6-sol` — **do not copy into pi**). Wrapper `scripts/prime-agent-l2.sh` **basename-guards** `prime-agent` and refuses to exec `pi`.
- Livepatch philosophy source: `~/Projects/xbgst/grok-build-livepatch/patches` 0001–0007 + `docs/cli-config.toml` + host `~/.grok/config.toml` (`permission_mode=always-approve`, `cancel_subagents_on_turn_cancel=always_continue`, `workflows.enabled=false`, `subagents.max_concurrent=64`, GP/explore toggles false). Product name **grok-titanium** is a different binary.
- xask providers available: chatgpt, grok, token-plan, moonshot, cursor; **local gemma4:26b unavailable**. Preferred ids live in catalog (see mapping table).
- Token Plan key **files** exist at `~/.config/alibaba-token-plan/keys/{gmail,team}` (active slot `gmail`); PATH `token-plan-key` prints the active key. Pi supports auth.json `"key": "!command"`. **Do not commit or paste keys.**
- Host OAuth elsewhere (do not copy into pi as happy path): grok `~/.grok/auth.json` (xAI), `~/.codex/auth.json` (ChatGPT/Codex tokens present). Kimi CLI on PATH.
- Burnerchrome family on PATH: `musketeer-chrome`, `grok-web`, `chitchat`, `kimiraikkoner`, `almanack`. Isolated profile `~/.local/share/the-musketeer/chrome-profile`, CDP `127.0.0.1:9222`. **CDP is down today** (no listener). `grok-web --help` currently assumes Windows Chrome Dev — Linux path is `musketeer-chrome`.
- Tmux: session `0` window `4` pane `%6` cwd=`/home/vgpnk/Projects/prime/314` command=`grok` (this L1). tmux 3.7b. Split-pane orch stays this window. Operators `0`/`1` frozen by gx-teams rules.
- Host: `fnm 1.39.0`, `gx-teams` on PATH, spawn_method `fnm-multishell`, ceiling 64. BAN vanilla wave sizes **4 and 5 only**. `xbgst-mailbox` **not** on PATH; live DM is `gx-teams dm` → JSONL under `~/.gx-teams/<team>/inboxes/`.
- Git convention (sibling): `origin git@github.com:VeigaPunk/<repo>.git` over SSH. Local-first; push main after judged APPROVED. No fork/PR default.

### Missing
- Everything in-repo: `.git`, `.gitignore`, `AGENTS.md`, `README.md`, `.pi/settings.json`, `.pi/extensions`, `.pi/prompts`, `.pi/skills`, `~/.pi/agent/settings.json` / `models.json`, wired catalogs, logins, split-pane orch scripts, mailbox extension, identity-split gate.
- Models in `pi --list-models` (auth empty).
- CDP 9222 / burner Chrome running.
- GitHub remote name for this dir (escalate: `314` vs `prime-314`).
- Pi settings that port titanium philosophy.
- Cursor Ultra as a **pi** provider (not built-in).

### Risk
- **RPC cannot drive the visible TUI** (docs: headless JSONL stdin/stdout). Watchable orch = `tmux send-keys` into interactive `pi`. RPC/`-p` is the L1 gate path, a **different process**. Sharing `--session` while both live is unproven (likely fight). Escalate if judge wants RPC-as-TUI.
- **Cursor Ultra (`kimi-k3-max`, `cursor-grok-4.6-high-fast`) is not a pi built-in.** Hangar FIRST stays L1 `xask --provider cursor --model-id kimi-k3-max --gs`. Do not block pi substrate on a cursor-agent custom provider.
- **`gpt-5.3-codex-spark` is in pi `openai-codex` catalog.** Must never be pi default. Spark/`codex-titanium` is L3 sekhmet only. Never exec titanium from L2 or from pi.
- Pi `/login` is **interactive TUI** (no RPC `login` command). Headless OAuth uses loopback callback or paste-redirect. Burnerchrome must own the browser; never daily-browser; never cookie-export happy path.
- `chitchat`/`grok-web` help text is Windows-CDP-oriented; Linux `musketeer-chrome` is the isolated profile. Labrat must prove Linux CDP before OAuth milestones.
- Google is pi CLI default with **no GEMINI_API_KEY** in this shell → empty model list. Changing `defaultProvider` is required; google may be wired later, never as the only model.
- `~/.pi/agent/auth.json` vs `~/.prime/agent/auth.json` vs `~/.grok/auth.json` — mixing kernels is a load-bearing failure mode.
- xask mapping consult (empty cwd, "No prior context") correctly reported **spec missing in-dir**. Judge handoff **is** the spec; this plan is the M0 landing. Not `xask dry` (consult succeeded).
- Token Plan `!token-plan-key` writes a command pointer into auth.json, not the secret; still never commit auth.json.
- `xbgst-mailbox` binary missing from PATH — pi mailbox extension must wrap `gx-teams`, not a missing crate binary.

---

## WWKD
1. **What:** A local-first git repo at `~/Projects/prime/314` that configures host `pi` 0.84.3 (not prime-agent, not grok-titanium) with preferred models, titanium *philosophy* as pi settings/extensions/prompts/skills, and L1-orched split-pane interactive runs + burnerchrome OAuth — success = identity gates stay green, one real `pi -p` PONG on a preferred model, operator-visible TUI pane driven by L1 without operator typing, no secrets in git.
2. **Why:** Operator triggered `/xbreed-team` in this empty dir to use **pi** as the coding-agent substrate. Host `pi --list-models` is empty; prime-agent is co-installed and historically confused with `pi`; grok-titanium philosophy must be ported without cargo-patching grok. Evidence: empty `auth.json`/`models-store.json`; `prime-agent-l2.sh` basename guard; livepatch 0001–0007 + host toml; xask catalog of liked models.
3. **Assumptions/Risks:** Token Plan `!token-plan-key` is the cheapest first login (no browser). Interactive `/login` needs burnerchrome CDP (down now). RPC ≠ visible TUI. Cursor stays on xask. Gemma local does not block. GitHub repo name unconfirmed. Never implement in Phase 0.
4. **How:** M01 identity+git skeleton (toy e2e) → M02 overfit one Token Plan PONG → M03 split-pane TUI send-keys → M04 one burnerchrome OAuth → M05 remaining catalogs (one axis) → M06 titanium philosophy port → M07 RPC probe (close the TUI unknown) → M08 secrets-safe git (push only after APPROVED) → M_final docs polish. Connector mandatory on every later PROPOSE round.
5. **Escalation points:** (E1) RPC-vs-TUI SSoT; (E2) skip native Cursor provider vs invent custom; (E3) GitHub repo name `VeigaPunk/314` vs `VeigaPunk/prime-314`; (E4) defaultProvider after first login (`qwen-token-plan/qwen3.8-max` vs `xai/grok-4.6`); (E5) Linux CDP failure → paste-redirect OAuth fallback vs block; (E6) whether spark id may appear in `--models` cycle (recommend omit). Judge arbitrates; executors do not guess.

---

## Milestones
| # | Title | Gate command | Expected output | Executor |
|---|---|---|---|---|
| M01 | Identity split + git skeleton + project trust/settings stub | See **M01 gate** below | `IDENTITY_SPLIT_OK`; `pi` 0.84.3; basename `pi` ≠ `prime-agent`; no symlink between them; `git` on `main`; `.gitignore` denies auth/secrets; `.pi/settings.json` exists with `defaultProjectTrust` inherited globally and google **not** the only wired default | `gx-executor-identity` (scout: `gx-scout-identity`; sentinel: `gx-sentinel-split`; mutation: `gx-mutation-tester-identity`) |
| M02 | Overfit one real model: Token Plan `qwen3.8-max` via `!token-plan-key` | See **M02 gate** below | `pi --list-models` contains `qwen-token-plan` / `qwen3.8-max`; `pi -p` one-shot replies with a line `PONG` (no secrets printed) | `gx-labrat-qwen38` then `gx-executor-models` |
| M03 | Split-pane interactive TUI in tmux `0:4` (`%6` sibling), L1 send-keys | See **M03 gate** below | New pane in window 4, cwd 314, command `pi` (TUI); L1 `tmux send-keys` delivers one prompt; session jsonl grows; operator types nothing | `gx-executor-orch` + `gx-labrat-tmux` |
| M04 | Burnerchrome CDP + one OAuth login (overfit **one** of xai / openai-codex / kimi-coding) | See **M04 gate** below | `127.0.0.1:9222` listen; isolated profile not daily-browser; `pi --list-models` shows that OAuth provider; no cookie-export path used | `gx-executor-login` + `gx-labrat-cdp` |
| M05 | Generalize catalogs: remaining preferred models (not gemma-local, not cursor-as-pi) | See **M05 gate** below | list-models hits: `xai/grok-4.6`, `openai-codex/gpt-5.6-sol`, `openai-codex/gpt-5.6-luna`, `kimi-coding/k3` (or `moonshotai/kimi-k3`), `qwen-token-plan/{qwen3.8-max,deepseek-v4-flash-0731,deepseek-v4-pro-0813}`; google optional; spark **not** default; gemma local not required | `gx-executor-catalog` |
| M06 | Port titanium philosophy onto pi (no cargo, no prime-agent vendor) | See **M06 gate** below | `TITANIUM_PORT_OK`: GP/explore banned in prompt+skill; no `plan-mode` package; no `~/.claude`/`~/.codex` skills in settings; `ask_question` excluded; no permission-gate/confirm-destructive; mailbox wraps `gx-teams`; no recap command; spawn cap 64 if any; telemetry off | `gx-executor-titanium` + `gx-critic-philosophy` + `gx-sentinel-split` |
| M07 | Close RPC-vs-visible-TUI unknown | See **M07 gate** below | Evidence file: RPC `get_state` works headless; attaching RPC to the **same** live TUI session fails or races; SSoT documented as send-keys for watchable orch, `-p`/`rpc` for gates | `gx-labrat-rpc` |
| M08 | Secrets-safe git (remote named, **no push** until APPROVED) | See **M08 gate** below | `git check-ignore` hits auth/env; `git ls-files` has zero `auth.json`/keys; remote URL only after E3; no commit of secrets | `gx-reviewer-secrets` + `gx-executor-git` |
| M_final | Polish README + AGENTS.md (after correctness gates) | `test -s README.md && test -s AGENTS.md && rg -n 'prime-agent|never exec host pi' AGENTS.md README.md` | docs name the binary split; no secrets; no polish of a red gate | `gx-scribe-docs` |

**Later rounds (not this table):** `gx-connector-r1` is **mandatory on every PROPOSE** after Round 0. `gx-simplifier-*` only if surface bloats. `gx-the-revenger-*` only Exception E2 (OAuth RE), stock `codex exec -m gpt-5.6-luna`, never titanium. Do not spawn `general-purpose` or `explore`. Do not use wave sizes 4 or 5.

### M01 gate (runnable today for the identity half)
```bash
test "$(pi --version)" = "0.84.3"
test "$(basename "$(command -v pi)")" = "pi"
test "$(basename "$(command -v prime-agent)")" = "prime-agent"
test "$(readlink -f "$(command -v pi)")" != "$(readlink -f "$(command -v prime-agent)")"
# after executor lands repo files:
test -d /home/vgpnk/Projects/prime/314/.git
git -C /home/vgpnk/Projects/prime/314 rev-parse --abbrev-ref HEAD   # expect: main
git -C /home/vgpnk/Projects/prime/314 check-ignore -q -- .pi/auth.json \
  || git -C /home/vgpnk/Projects/prime/314 check-ignore -q -- auth.json
test -f /home/vgpnk/Projects/prime/314/.pi/settings.json
rg -n 'defaultProvider' /home/vgpnk/Projects/prime/314/.pi/settings.json
# expect defaultProvider not solely google, or enabledModels listing preferred pins
echo IDENTITY_SPLIT_OK
```
**Does:** `git init -b main`; `.gitignore` (`auth.json`, `.env`, `**/*token*`, `**/*secret*`, never ignore `.pi/settings.json`); project `.pi/settings.json` (`enableInstallTelemetry: false`, `defaultProjectTrust` via global `always` for this folder, `enabledModels` stub, `defaultTools` without extra confirm UX); `AGENTS.md` one-pager binary split; **do not** write secrets. Global `~/.pi/agent/settings.json` may set `defaultProvider` away from google once M02 lands (E4).
**Touches:** repo root files only + optional `~/.pi/agent/settings.json` (not auth.json body).
**Out-of-scope:** logins, TUI pane, livepatch cargo, prime-agent kernel.

### M02 gate (overfit one instance)
```bash
# auth.json may use command pointer only — never cat the key
python3 -c "import json; d=json.load(open('$HOME/.pi/agent/auth.json')); assert 'qwen-token-plan' in d or 'qwen-token-plan-individual' in d"
pi --list-models qwen3.8-max
# expect a line containing qwen-token-plan and qwen3.8-max
pi --provider qwen-token-plan --model qwen3.8-max --thinking off -p --no-session -- "Reply with exactly PONG and nothing else."
# expect stdout contains PONG; exit 0
```
**Does:** Store Token Plan credential as `"key": "!token-plan-key"` (or equivalent `!` wrapper) under `qwen-token-plan` — **not** a literal key in git. One real completion. This is the capacity smoke test; later model wiring assumes this pipeline works.
**Out-of-scope:** OAuth, split-pane, other providers.

### M03 gate
```bash
# from L1, same tmux session 0 window 4 — do not clone, do not spawn a second judge
tmux list-panes -t 0:4 -F '#{pane_id} #{pane_current_command} #{pane_current_path}'
# expect: original %6 grok .../prime/314  AND a sibling pane command=pi (or node/pi-coding-agent) cwd=.../prime/314
# send-keys overfit (labrat):
#   tmux send-keys -t <pi-pane-id> -- "Reply with exactly PONG" Enter
# then:
test -n "$(find "$HOME/.pi/agent" -name 'session*.jsonl' -o -path '*sessions*' -name '*.jsonl' 2>/dev/null | head)"
echo SPLIT_PANE_OK
```
**Does:** `tmux split-window` from `%6` (horizontal), `cd` 314, start interactive `pi` with `--approve` so project `.pi` loads. L1 orchs via `tmux send-keys`. Operator watches. Do not wait on the operator.
**Out-of-scope:** RPC as the watchable UI (that is M07).

### M04 gate
```bash
musketeer-chrome --help >/dev/null  # or start daemon per script
ss -ltn | rg '127\.0\.0\.1:9222'    # expect a listen
# after one interactive /login completed in the TUI pane via burnerchrome (not daily browser):
pi --list-models | rg -n 'xai/grok-4.6|openai-codex/gpt-5.6-sol|kimi-coding/k3|moonshotai/kimi-k3'
echo OAUTH_ONE_OK
```
**Does:** Launch **Linux** isolated Chrome for Testing (`musketeer-chrome`), CDP loopback only. Overfit **one** OAuth provider. `/login xai` | `/login` ChatGPT Codex | kimi-coding. Paste-redirect allowed if loopback callback fails. **Never** copy cookies as happy path. Sequential fires only (burnerchrome policy).
**Out-of-scope:** wiring all providers (M05); Windows Chrome Dev.

### M05 gate
```bash
pi --list-models | tee /tmp/pi-models.txt
rg -n 'grok-4.6' /tmp/pi-models.txt
rg -n 'gpt-5.6-sol' /tmp/pi-models.txt
rg -n 'gpt-5.6-luna' /tmp/pi-models.txt
rg -n 'qwen3.8-max' /tmp/pi-models.txt
rg -n 'deepseek-v4-flash-0731' /tmp/pi-models.txt
rg -n 'deepseek-v4-pro-0813' /tmp/pi-models.txt
rg -n 'k3|kimi-k3' /tmp/pi-models.txt
# google optional: do not fail if missing
# cursor-grok / kimi-k3-max as pi ids: must NOT be required
# gpt-5.3-codex-spark must not be defaultProvider/defaultModel
python3 -c "import json,pathlib; p=pathlib.Path.home()/'.pi/agent/settings.json'; d=json.loads(p.read_text()) if p.exists() else json.loads(pathlib.Path('/home/vgpnk/Projects/prime/314/.pi/settings.json').read_text()); dm=str(d.get('defaultModel','')); assert 'spark' not in dm.lower(); print('DEFAULT_OK', d.get('defaultProvider'), d.get('defaultModel'))"
echo CATALOG_OK
```
**Does:** Enable `--models` cycle for liked **pi-native** ids. `deepseek-v4-*` via **qwen-token-plan** catalog (same `!token-plan-key`), not a second DeepSeek key unless already present. Google `/login` or key only if cheap. Cursor Ultra remains xask. Local gemma does not block (pi google catalog has `gemma-4-26b-a4b-it` as a *Google* id — do not treat as HVM `gemma4:26b`).
**Out-of-scope:** custom cursor-agent provider unless judge E2 says invent.

### M06 gate
```bash
# settings / prompts / skills / extensions under repo .pi and/or ~/.pi/agent
rg -n 'general-purpose|explore' /home/vgpnk/Projects/prime/314/.pi /home/vgpnk/.pi/agent --glob '!**/bailian**' --glob '!**/omarchy**' | rg -n 'BAN|never spawn|hard-ban' 
test -f /home/vgpnk/Projects/prime/314/.pi/skills/titanium-ban/SKILL.md
test -f /home/vgpnk/Projects/prime/314/.pi/prompts/titanium.md
# must NOT install example plan-mode or generic subagent as default:
test ! -e /home/vgpnk/Projects/prime/314/.pi/extensions/plan-mode
test ! -e /home/vgpnk/.pi/agent/extensions/plan-mode
# no foreign harness skill paths:
! rg -n '"~/.claude|"~/.codex|"~/.cursor' /home/vgpnk/Projects/prime/314/.pi/settings.json /home/vgpnk/.pi/agent/settings.json
# always-approve analogue: exclude ask_question; no permission-gate
python3 -c "import json,pathlib; s=json.loads(pathlib.Path('/home/vgpnk/Projects/prime/314/.pi/settings.json').read_text()); print(s)"
pi --help | rg -n 'exclude-tools'
echo TITANIUM_PORT_OK
```
**Does:** Port **philosophy**, not patches: append-system-prompt + skill `titanium-ban` (0001/0005); do not install workflows/plan-mode (0002); do not load Claude/Cursor/Codex skill trees (0003); if any spawn/mailbox fan-out, cap 64 and never wave 4/5 (0004); `gx-teams` mailbox tool extension (0006; JSONL is a log); no `/recap` skill (0007). Settings: `enableInstallTelemetry: false`, exclude `ask_question`, do not add `permission-gate`/`confirm-destructive`. `defaultProjectTrust=always` globally so `-p`/`rpc` load `.pi`. Compaction may stay (not recap).
**Out-of-scope:** editing grok-build-livepatch; editing `~/.grok/config.toml`; editing prime-agent-l2.sh.

### M07 gate
```bash
printf '%s\n' '{"id":"t1","type":"get_state"}' '{"id":"t2","type":"get_available_models"}' \
  | timeout 20 pi --mode rpc --no-session --offline 2>/dev/null | head
# evidence write-up: whether a second rpc process can bind the TUI session file
echo RPC_PROBE_DONE
```
**Does:** One cheap RPC probe + written evidence. If RPC cannot drive the visible TUI (expected), lock send-keys as watchable SSoT and keep `-p`/`rpc` for gates. Escalate only if judge insists on a single-process dual UI.

### M08 gate
```bash
git -C /home/vgpnk/Projects/prime/314 ls-files | rg -i 'auth\.json|\.env$|token-plan/keys|id_rsa' && exit 1 || true
git -C /home/vgpnk/Projects/prime/314 check-ignore -v -- auth.json .env || true
# remote only after E3; push only after judged APPROVED
echo GIT_SECRETS_OK
```

---

## Dependencies
```
M01 → M02 → M05
M01 → M03 → M04 → M05
M03 → M07
M01 → M06
M01 → M08
M02 + M03 + M05 + M06 + M07 → M_final
M08 push → judge APPROVED (not executor)
```
None of M02–M_final may break M01 identity. Missing L2 prime-agent never blocks. Missing gemma local never blocks. Missing Cursor-as-pi never blocks.

---

## Data walk (in-session; after xask mapping)

### Binary split (load-bearing)
| Binary | Path | Kernel | Role here |
|---|---|---|---|
| `pi` | `~/.local/bin/pi` (bash npx wrapper, package `@earendil-works/pi-coding-agent`) | `~/.pi/agent/` | **this substrate** |
| `prime-agent` | fnm global `prime-agent/dist/bundle/cli.js` | `~/.prime/agent/` | optional L2 only; basename-guarded; never judge |
| `grok` / `grok-titanium` | livepatched Grok Build ELF | `~/.grok/` | L1 host (this session); do not cargo-patch |
| `codex-titanium` | sekhmet L3 | — | **banned** from L2 and from pi |

`prime-agent-l2.sh` prepends fnm default bin, **does not prepend `~/.local/bin`** (where host `pi` lives), and `basename` must equal `prime-agent`.

### Pi surfaces to use (not invent)
- Settings: `~/.pi/agent/settings.json` global + `.pi/settings.json` project. Nested merge. Non-interactive trust via `defaultProjectTrust` / `--approve`.
- Models: built-in catalogs in `pi-ai` `providers/data/*.json`; custom via `~/.pi/agent/models.json` or `registerProvider` extensions.
- Auth: `~/.pi/agent/auth.json` (0600). Resolution: `--api-key` > auth.json > env > models.json. `"key": "!cmd"` supported.
- Login: interactive `/login` / `/login xai` / Codex / OpenRouter PKCE. RPC has **no** login command (`docs/rpc.md`).
- Orch: interactive TUI (watchable); `-p` text; `--mode json`; `--mode rpc` JSONL. tmux docs: extended-keys csi-u (tmux 3.7b OK).
- Skills/prompts: `.pi/skills`, `.pi/prompts`, `~/.pi/agent/skills` (already has bailian/omarchy symlinks — do not delete; do not add Claude/Codex trees).
- Tools: built-ins `read,bash,edit,write` (+ optional `grep,find,ls`). `--exclude-tools ask_question`.

### Preferred model mapping (xask lane → pi)
| Operator like | xask | pi provider/id | How to wire | Notes |
|---|---|---|---|---|
| grok-4.6 | grok | `xai/grok-4.6` | `/login xai` (subscription) or `XAI_API_KEY` | catalog also has grok-4.5, grok-build-0.1 |
| kimi-k3-max | cursor hangar FIRST | **not in pi** | keep L1 `xask --provider cursor --model-id kimi-k3-max --gs` | do not block |
| cursor-grok-4.6-high-fast | cursor | **not in pi** | same | optional pool pin on xask only |
| qwen3.8-max (xhigh) | token-plan / qwen38 | `qwen-token-plan/qwen3.8-max` | `auth.json` `"key":"!token-plan-key"` | `thinkingFormat: qwen`; baseUrl token-plan.ap-southeast-1 |
| ds-flash (low) | token-plan | `qwen-token-plan/deepseek-v4-flash-0731` | same key | |
| ds-pro (medium) | token-plan | `qwen-token-plan/deepseek-v4-pro-0813` | same key | |
| kimi-k3 native OAuth | moonshot / kimi | `kimi-coding/k3` (api.kimi.com/coding, anthropic-messages) or `moonshotai/kimi-k3` | `/login` kimi-coding / API `KIMI_API_KEY` / `MOONSHOT_API_KEY` | kimiraikkoner for live OAuth in burner |
| gpt-5.6-sol | chatgpt | `openai-codex/gpt-5.6-sol` | `/login` Codex OAuth in burnerchrome | also gpt-5.6-terra |
| gpt-5.6-luna | chatgpt | `openai-codex/gpt-5.6-luna` | same | E2 revenger stays stock `codex exec`, not pi |
| gpt-5.3-codex-spark | chatgpt L3 | `openai-codex/gpt-5.3-codex-spark` | **list-only / omit from `--models`** | never default; never exec `codex-titanium` from pi |
| google default | (pi CLI default) | `google/*` (gemini-3.x, gemma-4-31b-it, …) | `/login` google or `GEMINI_API_KEY` | include if cheap; **not** the only wired model |
| gemma4:26b local | local **unavailable** | do not block | — | Google catalog `gemma-4-26b-a4b-it` is **not** the HVM bridge |

### Titanium philosophy → pi (do not cargo-patch grok)
| Patch / toml | Grok meaning | Pi port |
|---|---|---|
| 0001 ban GP/explore | spawn hard-ban | skill + `--append-system-prompt`; do **not** install `examples/extensions/subagent/` as generic GP/explore; if a spawn tool is written, named `gx-*` types only |
| 0002 kill workflows | `resolve_workflows()=false`; no nproc clamp | pi has no workflows; do not install `plan-mode/` |
| 0003 kill foreign compat | cursor/claude/codex cells false | do not add `~/.claude/skills` or `~/.codex/skills`; AGENTS.md native OK; optional `--no-context-files` if CLAUDE.md appears |
| 0004 concurrency 64 | ignore remote 4-slot | host ceiling 64; BAN waves 4 and 5; mailbox/spawn cap 64 |
| 0005 no explore/plan ads | don't advertise banned types | prompt template; no plan-mode package |
| 0006 mailbox | gx-teams/xbgst-mailbox tools | extension `registerTool` wrapping PATH `gx-teams`; JSONL still a log; `xbgst-mailbox` binary currently **missing** from PATH |
| 0007 kill recap | `/recap` off | pi has no `/recap`; do not add one; compaction ≠ recap (keep) |
| `permission_mode=always-approve` | no permission popups | pi default is already no popups; `--exclude-tools ask_question`; do not install permission-gate/confirm-destructive |
| `cancel_subagents_on_turn_cancel=always_continue` | children keep going | only if a subagent extension exists; default n/a |
| `workflows.enabled=false` | — | n/a native |

### Interactive orch (this L1)
- We **are** tmux `0:4 %6` cwd 314. Split **this** window. Same-cwd work stays this L1. Child orchs evidence-only. No second judge. No `/xbgst-clone` (same git toplevel once M01 inits).
- Watchable: interactive `pi` in the new pane. L1: `tmux send-keys -t <pane>`.
- Gates/automation: `pi -p` and/or `pi --mode rpc` from L1 (headless).
- Do not wait on the operator.

### Burnerchrome
- Launch `musketeer-chrome` (Linux Chrome for Testing, isolated `--user-data-dir`, CDP 127.0.0.1:9222). Sequential fires.
- Family: grok-web (grok.com), chitchat (chatgpt.com), kimiraikkoner (kimi.ai), almanack (NotebookLM).
- Never daily-browser. Never cookie export as happy path.

### Git
- `git init -b main`. Remote `git@github.com:VeigaPunk/<name>.git` after E3. Commit+push main over SSH only after judged **APPROVED**. No fork/PR default. Never commit `auth.json` or secrets.

---

## Executor assignments (cold-start)
- `gx-executor-identity` — M01 files + git init
- `gx-scout-identity` — confirm pi vs prime-agent vs grok-titanium paths (read-only)
- `gx-sentinel-split` — adversarial: can any script still exec `pi` as prime-agent?
- `gx-mutation-tester-identity` — mutate identity script, expect fail, revert
- `gx-labrat-qwen38` — M02 PONG hypothesis
- `gx-executor-models` — persist `!token-plan-key` auth pointer + enabledModels
- `gx-executor-orch` / `gx-labrat-tmux` — M03 split pane
- `gx-executor-login` / `gx-labrat-cdp` — M04
- `gx-executor-catalog` — M05
- `gx-executor-titanium` / `gx-critic-philosophy` — M06
- `gx-labrat-rpc` — M07
- `gx-reviewer-secrets` / `gx-executor-git` — M08
- `gx-scribe-docs` — M_final
- `gx-connector-r1` — **mandatory** on PROPOSE after this Round 0 (not a Phase 0 implementer)

Spawn_method for later specialists: `fnm-multishell` (tmux-pane optional). Host ceiling 64. BAN wave sizes 4 and 5.

---

## Status
Phase 0 plan written. **Do not implement in this turn.** `[planner-gate: advisory, risks-open]`

evidence: none — planning artifact

---

## Appendix A — xask WWKD mapping stdout (byte-for-byte)

Consult: `xask --provider cursor --model-id kimi-k3-max --gs -- "WWKD mapping. …" "No prior context." wwkd`

The consult saw an empty directory and no in-dir spec (correct). Judge handoff is the spec used above. Not an xask-dry fallback.

````text
# Goal
WWKD mapping of `/home/vgpnk/Projects/prime/314` — Phase 0 state map + plan artifact.

# State

**Phase 0 — Data Walk (obs):**

| Item | Status | Detail |
|---|---|---|
| Workspace dir | Exists | `/home/vgpnk/Projects/prime/314`, created 2026-08-25 01:25 (obs, certain) |
| Files in workspace | Missing | 0 files. No spec, no README, no code, no data, no `.git` (obs, certain — `ls -la` empty, glob `**/*` → 0 hits) |
| Sibling projects | Missing | `~/Projects/prime/` contains only `314` — no reference implementation nearby (obs, certain) |
| Spec | Missing | No document anywhere in scope describing what "314" is (obs, certain) |
| External APIs / data inputs | Unknown | Nothing to probe; no manifests, no env files (obs, certain) |

**Spec/reality divergence (risk, certain):** the dispatch assumes a project exists to map. The directory is an empty shell created 5 minutes before this consult. WWKD refuses to plan against a fiction — Phase 0 is the mapping, and the map says: there is nothing here yet.

# Unknowns

**Blocker:** No spec. WWKD's remit starts where an approved spec exists ("wwkd assumes the spec exists; spec in flux → route to brainstorming/heuer-planning first"). The name `314` is the only signal (inf, speculative: pi-related? sequence number? — not plannable).

Cannot determine: problem domain, inputs, outputs, success criteria, constraints. Any milestone sequence written now would be invented architecture against an unstated problem — the exact fast-and-furious anti-pattern this skill exists to refuse.

# Artifact: wwkd-plan (conditional skeleton — activates on spec landing)

```markdown
# Plan — 314 (BLOCKED: awaiting spec)
**Spec:** MISSING  **Author:** wwkd posture, 2026-08-25

## Data Walk
- Workspace empty (obs). No spec, no code, no data, no git history.
- No sibling reference implementations in ~/Projects/prime/ (obs).
- Divergence: dispatch scope says "entire project"; project does not exist yet.

## Milestones (template — populate after Phase 0 on real spec)

### M0 — Spec landing (prerequisite, not a build step)
**Does:** Drop approved spec into repo (SPEC.md or equivalent).
**Gate:** `test -s SPEC.md && wc -l SPEC.md` → non-zero line count; spec names
inputs, outputs, success criterion.
**Executor:** human / heuer-planning lane.

### M1 — Skeleton (end-to-end, toy)
**Does:** Smallest runnable slice: one input → one transformation → one output,
hard-coded where non-essential, toy data.
**Gate:** `<run command>` → expected toy output, diff-able.
**Executor:** TBD by spec.

### M2 — Overfit one real instance
**Does:** Solve exactly one real instance bit-for-bit.
**Gate:** `<run command> | diff - expected/` → empty diff.
**Executor:** TBD.

### M3..Mn — Generalize one axis per milestone
**Does:** Widen exactly one axis (more inputs / more range / more endpoints) per
milestone; never two at once.
**Gate:** per-milestone command + expected output; breaking any earlier gate
blocks widening.

### M_final — Polish
**Does:** Formatting, reporting, ergonomics. Only after all correctness gates pass.
```

# Action
Route back to dispatch with one request: **supply the spec (or a one-paragraph problem statement) for `314`.** On receipt, Phase 0 re-runs against the real inputs and this skeleton populates into a full milestone plan with concrete gates. No clarification loop needed beyond that single artifact — everything else this consult can derive, it already has.

````
