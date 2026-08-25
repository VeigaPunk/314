# Round 6 freeze — automatable Path N recipe (cap)

**Date:** 2026-08-25  
**Cap:** hard 6-round stop.

## Pareto

Keep: abort-signal wire (`pollForTokens(..., callbacks.signal)`); `pi-tui.sh` `-u PI_CURSOR_OAUTH_FIRE` (and endpoint unsets). Park holds. Oracles green. Token Plan PONG green.

**Saturated for automatable work.** Remaining:

- **Human:** one pi-owned Deep Control mint (`PI_CURSOR_OAUTH_FIRE=1` + explicit `-e .xbgst/skeletons/cursor-oauth.ts`, never re-drop into `.pi/extensions/`)
- **Later:** ConnectRPC `streamSimple` (E-cursor-stream) so `pi -p --provider cursor --model kimi-k3-max` can PONG

Do not treat Hangar `xask --provider cursor` as Cursor-on-pi. Origin CLI remains grant Rosetta, not a token source.
