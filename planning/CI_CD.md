# CI/CD

`.github/workflows/ci.yml` (every PR, push to main, merge queue). Require only **CI result** in branch protection.

| Job | Does |
|---|---|
| `changes` | `scripts/ci/changed-areas.sh`: which areas a PR touches (`dotnet`, `docker`); unknown base = run all |
| `gate` | `sync-rules --check`, AGENTS.md ≤ 80 lines, `.env.example` complete, workflow lint, quarantine list, gitleaks (full history) |
| `dotnet` | SDK = `global.json`; locked + signature-verified restore; `dotnet format --verify-no-changes`; `build -warnaserror` (+ binlog, timing); tests without the heavy and db lanes (CTRF + coverage); lane cap; coverage floor |
| `db` | Postgres 17 service container; `db/roles` applied; `build -warnaserror`; `Lane=db` tests; lane cap |
| `docker` | Builds both images; `scripts/dev-up --check` (Postgres, migrate, fixture, `/readyz`, home page) |
| `ci-result` | Fails unless every job succeeded |

`.github/workflows/codeql.yml`: CodeQL for C# and the workflows (weekly + PRs). Dependabot: NuGet, Docker, Compose,
Actions; monthly, 14-day cooldown, grouped.

Rules: workflow `permissions: contents: read`; every action pinned to a commit SHA; no `pull_request_target` /
`workflow_run`; no secrets in CI (`scripts/ci/workflow-lint.sh`).

**CD (deferred):** a `deploy.yml` that pushes `fieldkey-web`/`fieldkey-worker` to GHCR tagged with the sha on main, and
a manual `workflow_dispatch` that SSHes to the VPS to set `FIELDKEY_IMAGE_TAG`. Until then deploys follow
`planning/DEPLOYMENT.md` by hand.
