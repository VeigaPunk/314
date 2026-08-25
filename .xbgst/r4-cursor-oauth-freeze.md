# Round 4 freeze — Path N bodies, still unloaded, still no login fire

**Date:** 2026-08-25  
**After:** distiller r3 SYNTHESIS_READY

## Pareto

Keep r3 park. Next keep-move: implement `loginCursor` / `refreshCursorToken` in `.xbgst/skeletons/cursor-oauth.ts` from the poll contract. **Default remains parked:** throw `E-browser not unparked` unless `PI_CURSOR_OAUTH_FIRE=1`. Rewrite the file header: settings-omit is **not** unload; file MUST live outside `.pi/extensions/`.

Do **not** copy the file back into `.pi/extensions/`. Do **not** list it in settings. Do **not** fire login. Stream still throws `E-cursor-stream deferred`.

## Contract (no secrets)

- verifier = base64url(randomBytes(32)); challenge = base64url(sha256(verifier)); uuid = randomUUID()
- `callbacks.onAuth({ url: https://cursor.com/loginDeepControl?challenge&uuid&mode=login&redirectTarget=cli })`
- poll GET `https://api2.cursor.sh/auth/poll?uuid=&verifier=` max 150, backoff min(1000*1.2^n, 10000), 404 wait, 403 sign_in_policy_violation abort, 200 requires accessToken AND refreshToken
- persist `{type:oauth, access, refresh, expires}` with expires = jwt.exp*1000 − 5*60*1000 (ms)
- refresh POST `https://api2.cursor.sh/oauth/token` JSON `{grant_type:refresh_token, refresh_token}` → access_token; expires ms
- never read `~/.config/cursor/auth.json`

## Dated next (not this round)

E-browser one-mint unpark is **r5+** after these bodies exist and auto-load stays red. Stream remains deferred.
