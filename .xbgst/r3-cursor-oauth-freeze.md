# Round 3 freeze — park the auto-loaded skeleton

**Date:** 2026-08-25  
**After:** distiller r2 SYNTHESIS_READY

## Pareto

**Keep:** identity §3b, pi-tui CURSOR unsets, `tests/no-kernel-copy-ok.sh`, gitignore models.json/oauth-last-*, M01 map, Origin as Rosetta, Token Plan PONG.

**Reject as-is:** freeze item 5 placement of `.pi/extensions/cursor-oauth.ts`. Omitting it from settings does **not** unload it. Auto-discovery loads every `*.ts` under `.pi/extensions/` on trusted projects.

**Keep-moves this round (harm none if done in this order):**

1. **Move** the skeleton out of auto-discovery to `.xbgst/skeletons/cursor-oauth.ts`. Delete `.pi/extensions/cursor-oauth.ts`. Do not add `!` as the only fix (easy to regress).
2. Deny `cursor` / `cursor-agent` in `scripts/pi-login-oauth.sh` until E-browser unparks.
3. Tighten `tests/no-kernel-copy-ok.sh` Path P regex to match absolute `$HOME/.config/cursor` and `.config/cursor`.
4. Labrat: `pi --list-models` / explicit load must not register cursor from project auto-discovery; Token Plan PONG still green.

**Do not** unpark E-browser this round. **Do not** list the skeleton in settings. Stream still deferred.

## Axes

method-unlock ↑ actually-unloaded skeleton · pong-readiness hold PONG · no-kernel-copy ↑ abs Path P · identity-split hold · secrets-hygiene hold
