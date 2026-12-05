#!/usr/bin/env bash
# Usage: placeholder-name.sh [repo-dir]
# Exits 0 when the repository's wrangler config still names the worker "__WORKER_NAME__", the
# placeholder NicheSpur replaces right after generating the repo from a template; 1 otherwise.
# Reads the config wrangler would use (wrangler.json, then .jsonc, then .toml). Only the "name"
# key counts: a comment that merely mentions the placeholder (site-starter has one) does not,
# and a "name" inside a // comment line does not either.
set -euo pipefail

dir="${1:-.}"
PLACEHOLDER='__WORKER_NAME__'
for file in wrangler.json wrangler.jsonc wrangler.toml; do
  [ -f "$dir/$file" ] || continue
  case "$file" in
    *.toml) pattern="^[[:space:]]*name[[:space:]]*=[[:space:]]*[\"']${PLACEHOLDER}[\"']" ;;
    # Start of a line or right after `{` / `,` (one-line JSON); never after `//`.
    *) pattern="(^|[{,])[[:space:]]*\"name\"[[:space:]]*:[[:space:]]*\"${PLACEHOLDER}\"" ;;
  esac
  grep -qE "$pattern" "$dir/$file" && exit 0
  exit 1
done
exit 1
