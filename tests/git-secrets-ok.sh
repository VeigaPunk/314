#!/usr/bin/env bash
# GIT_SECRETS_OK — freeze axis 6 / M08 in-tree oracle.
# Copies repo .gitignore into a throwaway git; dummy secrets must be ignored
# at any depth; .pi/settings.json and .xbgst/** must stay trackable.
# Never reads host ~/.pi/agent/auth.json.
set -euo pipefail

REPO="$(git rev-parse --show-toplevel)"
TMP="$(mktemp -d /tmp/git-secrets-ok-XXXXXX)"
trap 'rm -rf "$TMP"' EXIT
fail() { echo "GIT_SECRETS_FAIL: $*" >&2; exit 1; }

# 1. tracked-tree scan (M08 gate line 1)
if git -C "$REPO" ls-files | grep -iE 'auth\.json|\.env$|token-plan/keys|id_rsa|models\.json|oauth-last'; then
  fail "tracked secret in git ls-files"
fi

[[ -s "$REPO/.gitignore" ]] || fail "repo .gitignore missing or empty"

# Never ignore directory .pi/ — !.pi/settings.json cannot resurrect it.
if grep -E '^[[:space:]]*(\*\*/)?\.pi/?[[:space:]]*$' "$REPO/.gitignore"; then
  fail "directory .pi/ is ignored (settings cannot be resurrected)"
fi

# 2. throwaway-repo oracle
cp "$REPO/.gitignore" "$TMP/.gitignore" || fail "repo .gitignore missing"
git -C "$TMP" init -q -b main
git -C "$TMP" config user.email "git-secrets-ok@test.invalid"
git -C "$TMP" config user.name "git-secrets-ok"

SECRETS=(
  auth.json
  nested/auth.json
  .pi/agent/auth.json
  .pi/auth.json
  .env
  .env.local
  dummy.key
  dummy.pem
  id_rsa
  id_ed25519
  mytoken.txt
  app-secret.txt
  models-store.json
  nested/models-store.json
  models.json
  nested/models.json
  .pi/agent/models.json
  oauth-last-code.txt
  .xbgst/oauth-last-code.txt
  .xbgst/oauth-last-uri.txt
  op/config
  .config/op/config
  keys/gmail
  keys/team
  alibaba-token-plan/keys/gmail
  token-plan/keys/team
  1password.sqlite
)

TRACKABLES=(
  .pi/settings.json
  .xbgst/evidence/gx-scout-token-plan.md
  .xbgst/evidence/gx-sentinel-secrets.md
  .xbgst/mailbox/gx-reviewer-secrets.jsonl
  tests/git-secrets-ok.sh
)

for f in "${SECRETS[@]}" "${TRACKABLES[@]}"; do
  mkdir -p "$TMP/$(dirname "$f")"
done
for f in "${SECRETS[@]}"; do
  printf '{"dummy":"NOT_A_REAL_KEY"}\n' > "$TMP/$f"
done
for f in "${TRACKABLES[@]}"; do
  printf 'fixture\n' > "$TMP/$f"
done

for f in "${SECRETS[@]}"; do
  git -C "$TMP" check-ignore -q -- "$f" || fail "not ignored: $f"
done
for f in "${TRACKABLES[@]}"; do
  if git -C "$TMP" check-ignore -q -- "$f"; then
    fail "trackable ignored: $f"
  fi
done

git -C "$TMP" add -A
STAGED="$(git -C "$TMP" ls-files)"
if grep -iE 'auth\.json|\.env$|\.key$|\.pem$|id_rsa|id_ed25519|models-store|models\.json|oauth-last|op/config|1password|keys/gmail|keys/team' <<<"$STAGED"; then
  fail "secret staged after add -A"
fi
if grep -iE 'token|secret' <<<"$STAGED" | grep -vE '^\.xbgst/|^tests/'; then
  fail "secret staged after add -A (outside .xbgst/tests)"
fi
grep -q '^\.pi/settings\.json$' <<<"$STAGED" || fail ".pi/settings.json not tracked"
grep -q '^\.xbgst/evidence/gx-scout-token-plan\.md$' <<<"$STAGED" || fail "!.xbgst/** negation dead"
grep -q '^tests/git-secrets-ok\.sh$' <<<"$STAGED" || fail "tests/git-secrets-ok.sh ignored by *secret*"

echo GIT_SECRETS_OK
