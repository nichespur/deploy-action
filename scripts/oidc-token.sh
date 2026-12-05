#!/usr/bin/env bash
# Prints a fresh GitHub Actions OIDC token (audience "nichespur") to stdout.
# Called by both the OIDC step and the report step, because the token is
# short-lived and a slow build could expire the first one.
set -euo pipefail

if [ -z "${ACTIONS_ID_TOKEN_REQUEST_URL:-}" ] || [ -z "${ACTIONS_ID_TOKEN_REQUEST_TOKEN:-}" ]; then
  echo "::error::OIDC token unavailable. The workflow needs 'permissions: id-token: write'." >&2
  exit 1
fi
resp=$(curl -fsS -H "Authorization: bearer $ACTIONS_ID_TOKEN_REQUEST_TOKEN" \
  "${ACTIONS_ID_TOKEN_REQUEST_URL}&audience=nichespur")
token=$(echo "$resp" | jq -r '.value // empty')
if [ -z "$token" ]; then
  echo "::error::Failed to obtain OIDC token" >&2
  exit 1
fi
echo "::add-mask::$token" >&2
echo "$token"
