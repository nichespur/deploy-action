# deploy-action

Composite action used by every NicheSpur site. Source lives in the monorepo at `actions/deploy/`; it is published as `<owner>/deploy-action` (our own organization is `nichespur`).

Inputs: `mode` (`production` | `preview`), `alias` (preview only), `cloudflare-api-token`, `cloudflare-account-id`, `github-token`, `engine-url` (required).

`engine-url` has no default. The template workflows pass `${{ vars.NICHESPUR_URL }}`, a repository Actions variable the engine writes (its `APP_URL`) while creating the site, so staging and production sites each talk to their own engine. When the repository is configured but `engine-url` is empty, the action prints a Chinese error and fails before the gate: it never falls back to a guessed URL.

A cancelled run (for example a preview superseded by a newer push) is not reported to the engine.

Production mode first asks the engine (`POST /api/gate/check`, GitHub OIDC token with audience `nichespur`) whether the commit may ship, then runs `wrangler deploy`. Preview mode runs `wrangler versions upload --preview-alias` and comments the URL on the PR. Both report to `/api/deployments/report`.

## Preconditions and limits

- `wrangler versions upload --preview-alias` needs the Worker to already exist. The engine performs the first production deploy when the site is created; until that succeeds, preview runs fail (the action prints a Chinese hint).
- Fork PRs get neither repository secrets nor an OIDC token, so previews do not run for forks.
- The OIDC token is re-fetched in the report step, because long builds can outlive the first token.
- Gate contract: `POST /api/gate/check` returns `{allowed, failures: [{id, reason}]}`.

## Publishing

Run `pnpm platform:publish-templates --owner <org-or-user>` from the repository root (see `templates/PUBLISHING.md`). It pushes this directory as the root of `<owner>/deploy-action` (public) and moves the `v1` tag to the new commit, so fixes ship to every site under `v1`; then it publishes the site template pointing at `<owner>/deploy-action@v1`.

When the repository's wrangler config still names the worker `__WORKER_NAME__` (the template's "Initial commit", pushed seconds before NicheSpur commits the real name and dispatches the first deploy itself), the action prints a Chinese notice, sets the output `skipped=true` and ends successfully: nothing is deployed and nothing is reported to NicheSpur. Detection is `scripts/placeholder-name.sh` (only the `"name"` key counts, not comments).
