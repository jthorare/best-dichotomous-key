# Readiness map

Every criterion of **Factory's Agent Readiness model** (81, from the plan's `research/factory-checklist.md`) and of
**agentic-workflow's `aw-readiness`** (34, `readiness.yaml` scope `csharp-template`), with its status here and the
file or command that proves it. Self-assessed 2026-11-06 on the foundation (no commits, no GitHub remote settings yet).

Status: **met** (in the repo and exercised), **partial** (in place but incomplete, or not run on GitHub yet),
**n/a** (doesn't apply, reason given), **deferred** (wanted, not built now, reason given), **owner** (a GitHub setting
or account step only the owner can do). The iOS app isn't built (`apps/ios`, later): app-scoped Factory criteria are
judged for the web app; iOS halves are noted.

## Scores (self-assessed)

| Model | Level | Why |
|---|---|---|
| aw-readiness (target 3) | **3 (binary, target holds); 4 on criterion intent** | Intent: L1 5/5, L2 9/10 (SEC-1 owner), L3 9/11 (SEC-2, TD-2 owner) unlocks L4; L4 3/6. Binary (`dotnet run --project src/Readiness/Aw.Readiness.App -- check --root <this repo> --no-remote`, 2026-11-06): "Level 3 of 5; target 3: holds". It fails 4 checks hardcoded to agentic-workflow's own paths (OBS-1..3 look for `src/Aw.Kernel.Telemetry`, TS-3 for `AgenticWorkflow.slnx`) and TD-2's `ring:` label family; those keep it at 3 |
| Factory (target 3) | **3 likely** | Every L1-L3 key signal is met except branch protection (owner) and browser E2E (host-level integration tests only). 44 met, 15 partial, 5 n/a, 16 deferred, 1 owner of 81 (FastAPI is L3 at 53% pass). Unverified: Factory's scanner doesn't list C# as a detected language |

Three owner steps lift both: 1 - push to GitHub and add a ruleset on `main` (PR + **CI result** required, no force
push); 2 - turn on secret scanning + push protection; 3 - `scripts/sync-labels.sh`.

## Factory Agent Readiness (81)

### Style & Validation (13)

| Criterion | Status | Evidence |
|---|---|---|
| `lint_config` | met | `.editorconfig` (bulk `error`) + NetAnalyzers/Meziantou/Roslynator/BannedApi/PublicApi in `Directory.Packages.props`; `dotnet build -warnaserror` |
| `type_check` | met | `TreatWarningsAsErrors` in `Directory.Build.props`; CI build step |
| `strict_typing` | met | `<Nullable>enable</Nullable>` + warnings as errors |
| `formatter` | met | `dotnet format Fieldkey.slnx --verify-no-changes` (CI + `.githooks/pre-commit`) |
| `pre_commit_hooks` | met | `.githooks/pre-commit` (gitleaks, 750 KB cap, dotnet format); `scripts/dev-up` sets `core.hooksPath`. Factory may only look for `.pre-commit-config.yaml` |
| `naming_consistency` | met | `.editorconfig` `dotnet_naming_rule.*` (PascalCase consts, `_camel` fields) as errors (IDE1006) |
| `cyclomatic_complexity` | met | CA1502 error + `CodeMetricsConfig.txt` (10) |
| `dead_code_detection` | met | IDE0051/IDE0052/IDE0060/CA1823 errors |
| `duplicate_code_detection` | deferred | jscpd needs Node and has nothing to find in a skeleton; add `npx jscpd --threshold 3 src` to CI with the first features |
| `large_file_detection` | met | pre-commit blocks files > 750 KB; images/bundles go to R2 |
| `code_modularization` | met | One project per layer + `tests/Fieldkey.Architecture.Tests` (ARCH-DIR/PORT/SLICE/INFRA/NAME/REG) |
| `tech_debt_tracking` | met | TODO comments are a build error (MA0026): finish it or open an issue |
| `n_plus_one_detection` | n/a | No ORM: hand-written SQL per repository method, so there is no lazy loading to detect |

### Build System (19)

| Criterion | Status | Evidence |
|---|---|---|
| `build_cmd_doc` | met | `AGENTS.md` Commands, `README.md` |
| `deps_pinned` | met | `Directory.Packages.props` `[x.y.z]`, 13 `packages.lock.json`, `global.json` (rollForward disable), locked restore in CI |
| `vcs_cli_tools` | met | `gh` documented in `AGENTS.md`; `.devcontainer` github-cli feature |
| `single_command_setup` | met | `scripts/dev-up --check` (verified: exit 0, `/readyz` Healthy, fixture loaded) |
| `release_automation` | deferred | CI builds both images but doesn't push; GHCR push + VPS deploy workflow waits for the VPS (`planning/CI_CD.md`) |
| `release_notes_automation` | partial | `.github/release.yml` (generated notes by label); no release cut yet |
| `fast_ci_feedback` | partial | `scripts/ci/changed-areas.sh` no-ops untouched jobs; never timed on GitHub yet (local: build+test ≈ 1 min) |
| `deployment_frequency` | deferred | No deployments yet |
| `build_performance_tracking` | partial | setup-dotnet NuGet cache; build seconds to the job summary; binlog written (not uploaded) |
| `feature_flag_infrastructure` | partial | `feature_flag` table (`db/migrations/0001_infra.sql`); no code reads it yet |
| `dead_feature_flag_detection` | deferred | No flags exist; add the hygiene test with the first flag |
| `progressive_rollout` | n/a | One instance, no canary; a percentage flag is the stand-in when flags are read |
| `rollback_automation` | partial | Immutable sha tags + `docs/runbooks/rollback.md`; one manual command, not automated |
| `monorepo_tooling` | met | One `Fieldkey.slnx` + path-filtered CI (Factory skips this for single-app repos) |
| `version_drift_detection` | met | Central Package Management: one version per package across all projects |
| `unused_dependencies_detection` | deferred | ReferenceTrimmer not added (another analyzer package to vet); review covers it for 7 projects |
| `heavy_dependency_detection` | n/a | No WebAssembly or JS bundle: static SSR |
| `automated_pr_review` | deferred | Needs an API key secret and the owner's pick of reviewer (Claude Code Action vs Copilot) |
| `agentic_development` | met | `AGENTS.md`, `.agents/rules/`, `.claude/rules` + `.cursor/rules` links, `CLAUDE.md`, `.agentic-workflow/evidence.json` |

### Testing (8)

| Criterion | Status | Evidence |
|---|---|---|
| `unit_tests_exist` | met | `tests/Fieldkey.{Keying,Kernel.Data,Web,Worker}.Tests` unit lane (bUnit included); iOS later |
| `unit_tests_runnable` | met | `dotnet test --solution Fieldkey.slnx --filter-trait "Lane=unit" --ignore-exit-code 8` |
| `integration_tests_exist` | met | `WebApplicationFactory` tests (`tests/Fieldkey.Web.Tests/Endpoints`), heavy Postgres migration test; Playwright E2E deferred to the first real page |
| `test_coverage_thresholds` | met | `--coverage` in CI + `scripts/ci/coverage-gate.py` floor 55% (measured 57.8%) |
| `test_isolation` | met | xUnit parallel classes, no shared fixtures, heavy tests create a throwaway database |
| `test_naming_conventions` | met | `*.Tests`/`*.Testing`, `Behavior_in_words` names, `.agents/rules/csharp-testing.md` |
| `test_performance_tracking` | met | `scripts/ci/lane-cap.py`: per-test budgets + 10 slowest in the job summary |
| `flaky_test_detection` | partial | Quarantine = Skip + `xUnit1004 // quarantine:` pragma, listed and capped by `scripts/ci/quarantine.sh`; no automatic rerun tracker |

### Documentation (8)

| Criterion | Status | Evidence |
|---|---|---|
| `readme` | met | `README.md` |
| `agents_md` | met | `AGENTS.md` (79 lines) + `CLAUDE.md` link |
| `agents_md_validation` | partial | CI: `sync-rules.sh --check` + ≤ 80 lines; AGENTS.md commands run as CI steps but aren't parsed from the file |
| `documentation_freshness` | met | All docs written 2026-11-06; rules index regenerated by `scripts/sync-rules.sh` |
| `service_flow_documented` | met | `planning/ARCHITECTURE.md` (mermaid), `deploy/README.md` diagram |
| `api_schema_docs` | partial | `/openapi/v1.json` served and tested (`OpenApi_document_lists_the_version_endpoint`); not committed + drift-checked yet (do it before the Swift client is generated) |
| `automated_doc_generation` | partial | OpenAPI generated by the host; no CI docs job |
| `skills` | deferred | No repo-local skills yet; the owner's toolkit skills (`/new-slice`, `/design-*`) cover it |

### Dev Environment (5)

| Criterion | Status | Evidence |
|---|---|---|
| `devcontainer` | met | `.devcontainer/devcontainer.json` + `compose.devcontainer.yml` (web side; iOS needs macOS) |
| `devcontainer_runnable` | deferred | Not built here (no devcontainers CLI run); add a `devcontainers/ci` job |
| `env_template` | met | `.env.example` (every variable, commented) + `scripts/check-env-example.sh` in CI |
| `local_services_setup` | met | `docker-compose.yml` (Postgres, migrate, app, worker) |
| `database_schema` | met | `db/migrations/0001_infra.sql`, `0002_couplet.sql` + `fixtures/synthetic-solidago` |

### Debugging & Observability (11)

| Criterion | Status | Evidence |
|---|---|---|
| `structured_logging` | met | `AddJsonConsole` + `[LoggerMessage]` in both hosts (verified: JSON lines in `docker compose logs`) |
| `distributed_tracing` | met | OpenTelemetry tracing: ASP.NET Core, HttpClient, Npgsql, `Fieldkey.*` sources; OTLP when configured |
| `metrics_collection` | met | OpenTelemetry metrics: ASP.NET Core, HttpClient, runtime, Npgsql, `Fieldkey.*` meters |
| `error_tracking_contextualized` | deferred | No Sentry (owner call); errors go to OTLP logs with trace ids |
| `health_checks` | met | `/healthz` (live), `/readyz` (Postgres); Caddy probes `/readyz` |
| `circuit_breakers` | n/a | No outbound HTTP client yet; `Microsoft.Extensions.Http.Resilience` comes with the first (R2, GBIF) |
| `profiling_instrumentation` | deferred | Runtime metrics only; a `dotnet-counters`/`dotnet-trace` runbook comes with real load |
| `alerting_configured` | deferred | Uptime check on `/readyz` described in `deploy/README.md`; no alert rules until there's a VPS |
| `deployment_observability` | partial | `deploy/README.md` Monitoring; no dashboards to link yet |
| `runbooks_documented` | partial | `docs/runbooks/rollback.md`; DB restore runbook comes with the backup job |
| `code_quality_metrics` | met | Coverage table + floor in the CI job summary; analyzers |

### Security (11)

| Criterion | Status | Evidence |
|---|---|---|
| `branch_protection` | owner | Ruleset on `main`: PR required, **CI result** required, no force push |
| `codeowners` | met | `.github/CODEOWNERS` |
| `secret_scanning` | partial | gitleaks in the pre-commit hook and CI (`.gitleaks.toml`, clean run); GitHub secret scanning + push protection is an owner setting |
| `secrets_management` | met | `.env` git-ignored; prod secrets only in the VPS `.env`; no CI secrets (`deploy/README.md` table) |
| `gitignore_comprehensive` | met | `.gitignore` (build output, `.env*`, dev keys, IDE/OS, Xcode) |
| `dependency_update_automation` | met | `.github/dependabot.yml` (NuGet, Docker, Compose, Actions; 14-day cooldown) |
| `automated_security_review` | partial | `.github/workflows/codeql.yml` (C# + Actions); not run on GitHub yet |
| `dast_scanning` | deferred | ZAP baseline needs a staging URL |
| `log_scrubbing` | deferred | Rule: never log secrets or PII (`.agents/rules/csharp.md`); `Microsoft.Extensions.Compliance.Redaction` comes with team accounts (keyers have none, D-29) |
| `pii_handling` | deferred | No personal data stored yet; keyers never will be (D-29). Team-member emails: classification + redaction test ship with the team accounts PR |
| `privacy_compliance` | deferred | Privacy policy says nothing is collected from keyers (no accounts, D-29; the iOS app is the only public product and has no sign-in, D-32; photos and location are checked on the phone and never sent, D-30; web photo help is Later, D-32); team-member export / delete ships with team accounts on the team web console (plan Q-8, TR-49) |

### Task Discovery (4)

| Criterion | Status | Evidence |
|---|---|---|
| `issue_templates` | met | `.github/ISSUE_TEMPLATE/{bug,feature,key-data-error}.yml` + `config.yml` |
| `pr_templates` | met | `.github/pull_request_template.md` |
| `issue_labeling_system` | partial | `.github/labels.yml` (type/area/size/priority) + `scripts/sync-labels.sh`; owner applies it |
| `backlog_health` | n/a | No issues yet |

### Product & Analytics (2)

| Criterion | Status | Evidence |
|---|---|---|
| `product_analytics_instrumentation` | partial | First-party only (no third-party SDKs, by rule): ASP.NET request metrics by route via OTel; keying counters come with keying |
| `error_to_insight_pipeline` | deferred | Needs an error tracker first |

## aw-readiness (34)

| Id | Level | Criterion | Status | Evidence |
|---|---|---|---|---|
| SV-1 | 1 | Linter configured | met | Analyzer packages + `.editorconfig` |
| SV-2 | 1 | Type checker strict | met | Nullable + TreatWarningsAsErrors |
| SV-3 | 1 | Code formatter | met | `dotnet format --verify-no-changes` |
| TS-1 | 1 | Unit tests exist | met | `[Trait("Lane", "unit")]` in 7 test files |
| DOC-2 | 1 | README | met | `README.md` |
| DE-1 | 2 | Devcontainer | met | `.devcontainer/devcontainer.json` |
| DE-2 | 2 | Environment template | met | `.env.example` |
| DE-3 | 2 | Local services setup | met | `docker-compose.yml`; root `setup.sh` -> `scripts/dev-up` |
| SEC-1 | 2 | Branch protection | owner | GitHub ruleset on `main` |
| SV-4 | 2 | Pre-commit hooks (tracked) | met | `.githooks/pre-commit` |
| BS-1 | 2 | Build command documented | met | `AGENTS.md`: `dotnet build Fieldkey.slnx -c Release -warnaserror` |
| BS-2 | 2 | Dependencies pinned | met | CPM + 13 lock files |
| BS-3 | 2 | VCS CLI documented | met | `AGENTS.md` (`gh pr create`, `gh issue list`) |
| BS-5 | 2 | Runtime pinned | met | `global.json` 10.0.403, `rollForward: disable` |
| DOC-1 | 2 | AGENTS.md covers the C# build | met | `AGENTS.md` Commands |
| OBS-1 | 3 | Structured logging | met | JSON console logging in both hosts |
| OBS-2 | 3 | Distributed tracing | met | `.AddSource("Fieldkey.*", "Npgsql")` |
| OBS-3 | 3 | Metrics collection | met | `.AddMeter("Fieldkey.*", "Npgsql")` |
| SEC-2 | 3 | Secret scanning + push protection | partial | gitleaks (repo side); GitHub setting is owner |
| SEC-3 | 3 | CODEOWNERS | met | `.github/CODEOWNERS` |
| SEC-4 | 3 | Dependency bot covers C# | met | `dependabot.yml` `nuget` |
| TD-1 | 3 | Issue templates | met | `.github/ISSUE_TEMPLATE/` |
| TD-2 | 3 | Labels (scheme + applied) | partial | `labels.yml`; owner runs `scripts/sync-labels.sh` |
| TD-3 | 3 | PR template | met | `.github/pull_request_template.md` |
| TS-2 | 3 | Integration tests | met | `[Trait("Lane", "integration")]` (web host, architecture) |
| TS-3 | 3 | Tests runnable locally (one command) | met | `dotnet test --solution Fieldkey.slnx ...` |
| PE-1 | 4 | Product analytics | deferred | Comes with keying counters (first-party OTel) |
| PE-2 | 4 | Experiment infrastructure | deferred | Feature-flag variants once flags are read |
| BS-4 | 4 | ≥ 3 releases in 90 days | deferred | No releases yet |
| TS-4 | 4 | Fast CI feedback | met | `ci.yml` on `pull_request`, changed-area detection, lane cap |
| TS-5 | 4 | Flaky test quarantine | partial | Quarantine job in `ci.yml`; in/out policy applied by hand |
| DOC-3 | 4 | Doc freshness checked | met | `scripts/sync-rules.sh --check` in CI |
| TD-4 | 5 | Parallel decomposition | n/a | Not reproducible yet (aw-readiness itself reports unknown) |
| PE-3 | 5 | Self-improving systems | n/a | Not reproducible yet (aw-readiness itself reports unknown) |

## What would move the levels

- aw-readiness L4 -> L5 needs 80% of L4: releases (BS-4), product signals (PE-1, PE-2). Comes with the first deploys
  and keying features, not with more config.
- Factory: the owner steps above, then `release_automation` (GHCR + deploy workflow), committed OpenAPI with a drift
  check, and Playwright E2E with the first real page.
