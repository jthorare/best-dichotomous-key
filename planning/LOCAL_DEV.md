# Local development

| Task | Command |
|---|---|
| Everything (Docker only) | `scripts/dev-up` (`--check` adds a smoke test) -> http://localhost:5080 |
| Database only | `scripts/dev-up --db-only` (Postgres on 127.0.0.1:5432, migrated, fixture loaded) |
| Web on the host | `dotnet run --project src/Fieldkey.Web.Host` (needs SDK 10.0.403) |
| Fixture | `scripts/load-fixture synthetic-solidago` / `scripts/load-fixture --down synthetic-solidago` |
| Any dotnet command without the SDK | `scripts/dotnet-docker <args>` |
| db-lane tests (real Postgres) | `scripts/test-db` |
| Heavy tests | `scripts/test-heavy` |
| Stop | `scripts/dev-up --down` (`docker compose down -v` also wipes the database) |
| Dev container (VS Code / Codespaces) | `.devcontainer/` (web side; Postgres from `docker-compose.yml`) |

Environment: every variable is in `.env.example` with a dev default; copy to `.env` to override. `scripts/dev-up`
also points git at `.githooks/` (format + secret scan) and makes a per-machine dev signing key in `.dev-keys/`.
