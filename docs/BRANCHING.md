# Branching

## Long-lived branches

Only four branches live for good:

- `main`: production. Nobody pushes to it directly.
- `dev`: integration. Everything lands here first.
- `deploy/app`: build branch for the web app (`app.heymey.app`).
- `deploy/desk`: build branch for Desk (`desk.heymey.app`).

## Short-lived branches

Cut every feature or fix branch from `dev` and open the PR back into `dev`. Name it `<type>/<short-name>` or
`agent/<name>/<bolt-id>`.

- Use conventional commits (`feat:`, `fix:`, `chore:`, `docs:` and so on).
- One bolt per PR.
- Delete the branch once the PR merges. The repository setting `delete_branch_on_merge` is on, so GitHub does this
  automatically. If the setting is off, turn it on under Settings, General, Pull Requests.

## Releases

A release is one PR from `dev` into `main`, merged only after CI is green. Production migrations also need a fresh
backup (`CLAUDE.md` section 11). Never push to `main` directly.
