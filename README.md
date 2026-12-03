# Fieldkey

A free, nonprofit, national US dichotomous plant key: get from "what is this plant?" to a confirmed name through a
couplet key, in the field, offline, with the reasoning visible. The public product is a native iOS app (SwiftUI,
`apps/ios`, later); iOS only for now (D-32). This repo (ASP.NET Core) is the backend behind it: key generation, signed
region bundles, the API the app calls, and a team-only web console (Blazor, `/team`) for reviewers and staff. A public
web key is Later (D-32). Working name.

This repo is the **foundation**: build, tests, CI, local dev, deploy shape and agent docs. Product features come next,
in the PR order of the design packet (`docs/packet/tdd.html`).

## Quick start

Needs Docker. Nothing else (no .NET SDK required).

```bash
scripts/dev-up --check      # Postgres + migrations + web + worker + the synthetic Solidago fixture
open http://localhost:5080  # the placeholder page; API: /openapi/v1.json, health: /healthz, /readyz
scripts/dev-up --down
```

With the .NET 10.0.403 SDK (`global.json`) installed you can work on the host instead; without it, prefix any dotnet
command with `scripts/dotnet-docker`:

```bash
dotnet build Fieldkey.slnx -c Release -warnaserror
dotnet test --solution Fieldkey.slnx --filter-not-trait "Lane=heavy" --filter-not-trait "Lane=db" --ignore-exit-code 8
scripts/dev-up --db-only && dotnet run --project src/Fieldkey.Web.Host   # http://localhost:5080
```

## Layout

| Path | What |
|---|---|
| `src/Fieldkey.Web.Host` | Minimal-API JSON endpoints for the iOS app + the team-only Blazor console (`/team`) + health + OpenTelemetry |
| `src/Fieldkey.Worker` | Background worker; `migrate` applies `db/migrations` |
| `src/Fieldkey.Keying` | The keying package: `Core` (ids, ports, errors), `Features/<Slice>/`, `Infrastructure` |
| `src/Fieldkey.Kernel*` | `Result`/`Error`/`IService`; Npgsql connection factory and migration runner |
| `tests/` | Unit, integration, db and heavy lanes; architecture rules |
| `db/migrations`, `fixtures/` | Plain-SQL migrations; synthetic / public-domain fixtures (each with `SOURCE.md`) |
| `deploy/` | One-VPS production: Compose + Caddy; R2 / B2 / KMS notes |
| `docs/packet/` | The design packet (product, TDD, design language) |
| `planning/` | Short engineering guides; `docs/READINESS.md` maps every readiness criterion to evidence |

## Working here

Read `AGENTS.md` (commands, merge gate, slice recipe) and `DESIGN_ETHOS.md` (the text rule) first. Commits:
`type: short description`. PRs and issues through the `gh` CLI. Security reports: `SECURITY.md`.

Fonts: Atkinson Hyperlegible Next and Literata, SIL Open Font License 1.1 (`src/Fieldkey.Web.Host/wwwroot/fonts/OFL.md`).
