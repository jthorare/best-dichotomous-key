# Factory "software factory" checklist -> this repo (.NET + Blazor + SwiftUI)

Researched 2026-11-06.

## TL;DR

1. None of the 17 articles under the Software Factory topic (`factory.com/articles?topic=Software+Factory`, 2 pages) has a checklist. All of them are prose. The checklist Factory actually publishes is the **Agent Readiness Model**. Its articles sit under the Guides / Enterprise AI topics, and it's the thing their `/readiness-report` command scores.
2. The model has **81 criteria in 9 pillars**, scored pass / fail / skip and gated by **5 levels**: you need 80% of a level's criteria (and of every level below it) to unlock the next one. I pulled the 81 names from the JSON behind all 12 of Factory's published open-source reports. All 12 use the same 81.
3. Factory doesn't publish which level each criterion belongs to. It only gives example criteria per level, and I've marked those `L1`–`L4` below. Every other level assignment is unknown.
4. Target: Level 3 ("Standardized"). Factory calls it "the target. Most teams should aim here first." FastAPI is L3 at a 53% pass rate, so L3 does not mean passing all 81.
5. Watch out: `/readiness-report`'s docs list the languages it detects as JS/TS, Python, Rust, Go, Java, Ruby. **C# and Swift aren't on that list.** Microsoft Terminal (C++) still got scored, so it probably works, but nobody has shown how it scores a .NET + Xcode repo (unverified).

## Sources

| What | URL | Date |
|---|---|---|
| Software Factory topic listing (checked: 12 + 5 articles, no checklist) | https://factory.com/articles?topic=Software+Factory | — |
| "Inside the software factory, and what it takes to build one" (prose, no checklist) | https://factory.com/articles/what-is-a-software-factory | 2026-07-18 |
| "Software factory architecture and pattern, stage by stage" (7 stages in prose, no checklist) | https://factory.com/articles/what-is-a-software-factory-architecture | 2026-07-08 |
| **"How to measure agent readiness"** | https://factory.com/articles/measuring-agent-readiness | 2026-05-27 |
| **"Agent readiness: fix the repos slowing your rollout"** | https://factory.com/articles/agent-readiness-rollout | 2026-09-24 |
| "Agent readiness can cut repeated token work" | https://factory.com/articles/agent-readiness-token-efficiency | 2026-09-24 |
| "Introducing Agent Readiness" (launch post: level explorer, scoring rules) | https://factory.com/news/agent-readiness | 2026-01-20 |
| Docs: Agent Readiness overview (5 levels, 9 pillars, scoring) | https://docs.factory.com/agent-readiness/overview | — |
| Docs: Readiness Report command (`/readiness-report`, `/readiness-fix`) | https://docs.factory.com/agent-readiness/readiness-report | — |
| Published reports, where the 81 criterion IDs and pass/fail rationales came from | https://factory.com/agent-readiness (e.g. `/agent-readiness/fastapi_fastapi`, `/cockroachdb_cockroach`, `/microsoft_terminal`) | — |

Places Factory's own sources disagree:
- The launch post says "8 pillars" (it lists Code Quality and Security & Governance) and "60+ criteria". Today's docs say 9 pillars, and the reports show 81 criteria.
- The docs call the last pillar "Product & Experimentation". Reports call it "Product & Analytics", and in the reports `feature_flag_infrastructure` sits under Build System. The docs' example "experiment infrastructure" doesn't appear as its own criterion in any report.

## How scoring works (from the docs + launch post)

- Each criterion is binary: pass or fail. It can also be **skipped** when it doesn't apply (for example, "library without database"), and a skip doesn't count against you. Most checks just look for a file or parse a config. A few call the GitHub API (branch protection, secret scanning, CI timing). Without admin access to the repo those get skipped.
- Scope: some criteria are checked once per repo (CODEOWNERS, branch protection). Others are checked once per app (lint, unit tests). For us the apps are probably `web` (ASP.NET Core + Blazor) and `ios` (SwiftUI). An app-scoped criterion shows `1/2` when only one of them passes.
- Levels: L1 Functional -> L2 Documented -> L3 Standardized -> L4 Optimized -> L5 Autonomous. To unlock a level you need 80% of its criteria plus all earlier levels.
- Factory's per-level "key signals" (launch-post explorer, verbatim):
  - L1: README exists, Linter configured, Type checker active, Unit tests present.
  - L2: AGENTS.md exists, Reproducible dev env, Pre-commit hooks, Branch protection.
  - L3: E2E tests exist, Docs maintained, Security scanning, Observability.
  - L4: Sub-minute validation, Full observability, Canary deploys, Build optimization.
  - L5: Task decomposition, Multi-service orchestration, Self-healing, Auto-remediation.
- Factory's own warning (rollout article): "It should not become a reason to add empty configuration files or tests that do not exercise behavior."

## The checklist (81 criteria)

**Requirement column:** what the check looks for, based on the pass/fail rationales in Factory's 12 published reports (paraphrased).
**`[Lx]`:** Factory names this as an example criterion for level x.
**"pass n/12":** how many of the 12 published repos pass it, to show how hard it is.
**Repo paths below are proposed.** None of them exist yet; the repo has only docs and mockups.

### 1. Style & Validation (13)

| Category | Item | Requirement | How we satisfy it here | Evidence file / command |
|---|---|---|---|---|
| Style & Validation | `lint_config` [L1] (12/12) | Linter configured per app | .NET: `.editorconfig` severities + `<AnalysisLevel>latest-recommended</AnalysisLevel>` + `<EnforceCodeStyleInBuild>true</EnforceCodeStyleInBuild>` in `Directory.Build.props`. iOS: SwiftLint | `.editorconfig`, `Directory.Build.props`, `apps/ios/.swiftlint.yml`; `dotnet build -warnaserror`, `swiftlint --strict` |
| Style & Validation | `type_check` [L1] (11/12) | Type checker runs | The compiler is the type checker in both languages: `dotnet build` and `xcodebuild build`. Make it fail on warnings | `Directory.Build.props` `<TreatWarningsAsErrors>true`; Xcode `SWIFT_TREAT_WARNINGS_AS_ERRORS=YES` |
| Style & Validation | `strict_typing` (11/12) | Strict mode on (mypy strict / TS `strict:true` equivalent) | `<Nullable>enable</Nullable>` + nullable warnings as errors. Swift 6 language mode / `SWIFT_STRICT_CONCURRENCY=complete` | `Directory.Build.props`; `Package.swift` `swiftLanguageModes: [.v6]` or xcconfig |
| Style & Validation | `formatter` (12/12) | Code formatter configured | `dotnet format` (reads `.editorconfig`). `swift-format` or SwiftFormat for iOS | `dotnet format --verify-no-changes`; `apps/ios/.swift-format`; `swift format lint -r apps/ios` |
| Style & Validation | `pre_commit_hooks` [L2] (6/12) | `.pre-commit-config.yaml` or Husky running lint/format | One polyglot hook runner (pre-commit or lefthook) running `dotnet format --verify-no-changes`, `swiftlint`, gitleaks, large-file check | `.pre-commit-config.yaml` (or `lefthook.yml`); `pre-commit run --all-files` |
| Style & Validation | `naming_consistency` (12/12) | Linter enforces naming rules | `.editorconfig` `dotnet_naming_rule.*` (+ IDE1006 as error). SwiftLint `identifier_name`, `type_name` | `.editorconfig`, `.swiftlint.yml` |
| Style & Validation | `cyclomatic_complexity` (5/12) | A complexity analyzer is configured | Roslyn CA1502 with `CodeMetricsConfig.txt` threshold. SwiftLint `cyclomatic_complexity` | `CodeMetricsConfig.txt` (AdditionalFiles), `.swiftlint.yml` |
| Style & Validation | `dead_code_detection` (5/12) | Unused-code detection | IDE0051/IDE0052/IDE0060 as errors in `.editorconfig`. Periphery for Swift (`periphery scan`) | `.editorconfig`, `apps/ios/.periphery.yml`; CI step `periphery scan --strict` |
| Style & Validation | `duplicate_code_detection` (3/12) | jscpd / PMD CPD / SonarQube | jscpd handles both C# and Swift. Run it in CI with a threshold | `.jscpd.json`; `npx jscpd --threshold 3 src apps` |
| Style & Validation | `large_file_detection` (4/12) | Hook / CI blocks big files, or LFS configured | pre-commit `check-added-large-files --maxkb=750`. Put images in `.gitattributes` LFS or keep them out of git (region image packs live in object storage anyway) | `.pre-commit-config.yaml`, `.gitattributes` |
| Style & Validation | `code_modularization` (4/12) | Module boundaries enforced by a tool (import-linter, Nx, Go `internal/`) | Separate `.csproj` projects (Domain / Api / Web / Infrastructure) + NetArchTest rules in a test project. SPM local packages on iOS | `tests/Architecture.Tests/LayerRules.cs`; `apps/ios/Packages/*/Package.swift` |
| Style & Validation | `tech_debt_tracking` (2/12) | TODO/FIXME tracked (godox, SonarQube, workflow) | SwiftLint `todo` rule + a CI step that fails on a `TODO` with no issue link (`TODO(#123)` pattern) | `.github/workflows/ci.yml` step `scripts/check-todos.sh` |
| Style & Validation | `n_plus_one_detection` (0/12, usually skipped) | N+1 query detection for apps that use an ORM | **Doesn't map cleanly.** .NET has no "bullet". Closest: EF Core `ConfigureWarnings` throwing on `MultipleCollectionIncludeWarning` / lazy-load warnings, no lazy-loading proxies, plus a test that asserts the query count per endpoint | `src/Infrastructure/AppDbContext.cs` `ConfigureWarnings(...)`; `tests/Api.Tests/QueryCountTests.cs` |

### 2. Build System (19)

| Category | Item | Requirement | How we satisfy it here | Evidence file / command |
|---|---|---|---|---|
| Build System | `build_cmd_doc` (12/12) | Build/test commands documented (README / AGENTS.md / Makefile) | Root `Makefile` (or `justfile`) with `build`, `test`, `lint`, `dev`, `ios-test`. AGENTS.md lists the same commands | `Makefile`, `AGENTS.md` |
| Build System | `deps_pinned` (12/12) | Lockfiles / pinned versions | Central Package Management (`Directory.Packages.props`) + `RestorePackagesWithLockFile` + `dotnet restore --locked-mode` in CI. `global.json` pins the SDK. Commit SPM `Package.resolved` | `Directory.Packages.props`, `packages.lock.json`, `global.json`, `Package.resolved` |
| Build System | `vcs_cli_tools` (12/12) | `gh` installed + authenticated | This is a check on the agent's machine, not a repo file. Install `gh` in the devcontainer and list it in AGENTS.md | `.devcontainer/devcontainer.json` feature `ghcr.io/devcontainers/features/github-cli`; `gh auth status` |
| Build System | `single_command_setup` (10/12) | One documented command from clone to running | `make dev`: starts Postgres via compose, applies migrations, loads seed fixture, runs `dotnet watch` on the web app | `Makefile`, `scripts/dev-up.sh`; README "Quick start" |
| Build System | `release_automation` (11/12) | CD pipeline / tag-triggered release | GH Actions: on `main` build a container and deploy to the one cheap host. iOS: fastlane `beta` lane or Xcode Cloud -> TestFlight | `.github/workflows/deploy-web.yml`, `apps/ios/fastlane/Fastfile` (or Xcode Cloud workflow) |
| Build System | `release_notes_automation` (11/12) | Changelog / release notes generated | release-please (conventional commits) or GitHub generated notes | `release-please-config.json` or `.github/release.yml` |
| Build System | `fast_ci_feedback` [L4] (6/12) | PR checks finish fast (a 6–8 min run passed; L4 signal is "sub-minute validation") | Split CI: fast job (format + build + unit, target < 5 min, NuGet + SPM cache) and a slow job (Playwright, XCUITest) running in parallel. Exact threshold unpublished (unverified) | `.github/workflows/ci.yml`; `gh pr checks` timings |
| Build System | `deployment_frequency` [L4] (8/12) | Releases / deploys several times a week (failing rationale: "monthly … not multiple times per week") | Continuous deploy of web on every `main` merge. TestFlight build at least weekly | `gh release list`, deploy workflow run history |
| Build System | `build_performance_tracking` (1/12) | Build cache + build timing tracked | `actions/cache` for `~/.nuget/packages` and SPM / DerivedData. Write build durations to the job summary. `dotnet build -bl` binlog uploaded as an artifact | `ci.yml` cache + `$GITHUB_STEP_SUMMARY` step |
| Build System | `feature_flag_infrastructure` (3/12) | Feature flag system (LaunchDarkly, Unleash, custom) | `Microsoft.FeatureManagement.AspNetCore` with flags in config/DB. Flags sent to iOS in the manifest | `src/Web/Program.cs` `AddFeatureManagement()`; `appsettings.json` `FeatureManagement` |
| Build System | `dead_feature_flag_detection` (0/12) | Tool that finds stale flags | **No off-the-shelf tool for .NET or Swift.** Write a test that lists the defined flags and fails if one is never referenced in code, or is older than N days with no owner | `tests/Web.Tests/FeatureFlagHygieneTests.cs` |
| Build System | `progressive_rollout` (0/12, usually skipped) | Canary / percentage rollouts | **Doesn't map cleanly to one cheap instance.** Web: a FeatureManagement `Percentage` filter is a cheap stand-in. iOS: App Store phased release (7-day) | `appsettings.json` filter config; App Store Connect phased release setting |
| Build System | `rollback_automation` (0/12, usually skipped) | Automated or documented rollback | Deploy immutable image tags; `make rollback TAG=…` redeploys the previous one. Migrations stay backward-compatible for one release. iOS can't roll back (expedite a fix build instead) | `scripts/rollback.sh`, `docs/runbooks/rollback.md` |
| Build System | `monorepo_tooling` (3/12, skipped for single-app repos) | Lerna / Nx / Bazel / workspaces | No Nx equivalent across .NET + Xcode. One `.slnx` for all C# projects, plus path-filtered CI jobs (`dorny/paths-filter`) so a Swift-only change skips .NET jobs | `BestDKey.slnx`, `ci.yml` `paths` filters |
| Build System | `version_drift_detection` (0/12, monorepos only) | syncpack / manypkg-style version consistency | Central Package Management makes drift impossible inside .NET. **Doesn't apply across .NET and Swift** (different ecosystems). Pin shared contract versions (the OpenAPI doc) instead | `Directory.Packages.props` |
| Build System | `unused_dependencies_detection` (6/12) | depcheck / deptry / `go mod tidy` | ReferenceTrimmer (MSBuild package) flags unused PackageReference/ProjectReference. **Swift: no standard tool**. Review `Package.swift` by hand | `Directory.Build.props` `<PackageReference Include="ReferenceTrimmer">` |
| Build System | `heavy_dependency_detection` (0/12, skipped unless bundled JS) | Bundle-size analysis | **JS-bundle check, doesn't map cleanly.** Only matters if we ship Blazor WebAssembly (watch `_framework` size). Server-rendered Blazor: skip. iOS: App Store Connect app-size report | CI step printing `du -sh publish/wwwroot/_framework` (only if WASM) |
| Build System | `automated_pr_review` (5/12) | Bot generates PR review comments (danger, droid exec, AI reviewer) | Claude Code GitHub Action or Copilot code review on PRs | `.github/workflows/ai-review.yml` |
| Build System | `agentic_development` (4/12) | Evidence agents work here: `Co-authored-by` agent trailers, agent CI, agent config dirs | Already happens: commits carry `Co-Authored-By: Claude …`. Commit `.claude/` or `.factory/` config | `git log --grep Co-Authored-By`; `.claude/` |

### 3. Testing (8)

| Category | Item | Requirement | How we satisfy it here | Evidence file / command |
|---|---|---|---|---|
| Testing | `unit_tests_exist` [L1] (12/12) | Unit tests present per app | xUnit test projects per C# project + bUnit for Blazor components. Swift Testing / XCTest target for iOS | `tests/*.Tests/*.csproj`; `apps/ios/FieldkeyTests/` |
| Testing | `unit_tests_runnable` (10/12) | Tests run locally with a documented command | `dotnet test` from the root. `make ios-test` wraps `xcodebuild test -scheme … -destination 'platform=iOS Simulator,name=iPhone 16'` | `Makefile`, AGENTS.md "Test" section |
| Testing | `integration_tests_exist` [L3] (10/12) | Integration / E2E tests (Playwright, Cypress, functional) | `WebApplicationFactory` + Testcontainers Postgres for API. Playwright for .NET for Blazor flows. XCUITest for iOS | `tests/Api.IntegrationTests/`, `tests/Web.E2E/`, `apps/ios/FieldkeyUITests/` |
| Testing | `test_coverage_thresholds` (9/12) | Coverage measured **and** a minimum enforced (Codecov without a threshold fails) | coverlet (`/p:Threshold=80 /p:ThresholdType=line`) or ReportGenerator + a gate step. iOS: `-enableCodeCoverage YES` + `xccov` script failing below N% | `coverlet.runsettings`, `scripts/ios-coverage-gate.sh` |
| Testing | `test_isolation` (10/12) | Tests run parallel / randomized | xUnit parallelizes collections by default (leave it on; each Testcontainers DB per collection). Xcode test plan: parallel + "Randomize execution order" | `xunit.runner.json`, `apps/ios/Fieldkey.xctestplan` |
| Testing | `test_naming_conventions` (12/12) | Test file / name patterns configured | `*.Tests` project suffix, `Method_State_Expected` names. Swift `*Tests.swift`. Write the rule in AGENTS.md | AGENTS.md, project layout |
| Testing | `test_performance_tracking` (6/12) | Slow-test reporting (`--durations`, benchmarks) | `dotnet test --logger "trx"` + a step that lists the 10 slowest tests in the job summary. `xcresulttool` for iOS durations | `ci.yml` summary step |
| Testing | `flaky_test_detection` [L4] (2/12) | Retry config or a flaky-test tracker | Xcode test plan "Retry on failure" (counts reported). Weekly workflow runs the suite 5× and opens an issue for any test that fails sometimes | `.github/workflows/flaky-report.yml`, `.xctestplan` |

### 4. Documentation (8)

| Category | Item | Requirement | How we satisfy it here | Evidence file / command |
|---|---|---|---|---|
| Documentation | `readme` [L1] (12/12) | README with setup + usage | Root `README.md`: what it is, quick start (`make dev`), layout | `README.md` |
| Documentation | `agents_md` [L2] (5/12) | `AGENTS.md` at repo root (CLAUDE.md counted too) | Root `AGENTS.md`: commands, layout, rules, gotchas. `CLAUDE.md` -> symlink or `@AGENTS.md` | `AGENTS.md` |
| Documentation | `agents_md_validation` (0/12) | CI checks AGENTS.md commands / consistency | CI job that runs every command in AGENTS.md's fenced `sh` blocks tagged `<!-- verify -->` and checks that every path it mentions exists | `.github/workflows/agents-md.yml`, `scripts/verify-agents-md.sh` |
| Documentation | `documentation_freshness` (12/12) | Key docs modified in the last 180 days | Comes for free if AGENTS.md / README change with real work. `syncDocs` after ships | `git log -1 --format=%cd AGENTS.md` |
| Documentation | `service_flow_documented` (5/12) | Architecture diagrams (`*.mermaid`, `*.puml`, `docs/architecture*`) | `docs/architecture.md` with mermaid: web/API/Postgres/object storage/iOS bundle flow | `docs/architecture.md` |
| Documentation | `api_schema_docs` (4/12) | OpenAPI / protobuf schema | `Microsoft.AspNetCore.OpenApi` (`AddOpenApi()` / `MapOpenApi()`). Commit `openapi.json` and drift-check it, since the Swift client is generated from it | `src/Api/openapi.json`; CI `diff` step |
| Documentation | `automated_doc_generation` (8/12) | Docs generated in CI (Sphinx, OpenAPI, doc workflows) | OpenAPI build-time generation (`Microsoft.Extensions.ApiDescription.Server`) + DocC for Swift packages | `ci.yml` doc job; `swift package generate-documentation` |
| Documentation | `skills` (1/12) | Agent skills dir (`.factory/skills/`, `.skills/`, `.claude/skills/`) | Commit repo skills (e.g. `run-app`, `add-migration`, `new-couplet-fixture`) with YAML frontmatter | `.claude/skills/*/SKILL.md` |

### 5. Dev Environment (5)

| Category | Item | Requirement | How we satisfy it here | Evidence file / command |
|---|---|---|---|---|
| Dev Environment | `devcontainer` [L2] (3/12) | `.devcontainer/devcontainer.json` | `mcr.microsoft.com/devcontainers/dotnet` image + Postgres via compose + `gh` feature. **iOS can't build in a Linux devcontainer** (Xcode is macOS-only), so the iOS app gets scored on everything else | `.devcontainer/devcontainer.json`, `.devcontainer/compose.yml` |
| Dev Environment | `devcontainer_runnable` (0/12, scanner usually skips) | Devcontainer actually builds | CI job `devcontainers/ci` builds it and runs `dotnet test` inside | `.github/workflows/devcontainer.yml` |
| Dev Environment | `env_template` (1/12) | `.env.example` / documented env vars | `.env.example` listing every variable (DB conn string, storage bucket, Sentry DSN) with dev defaults. Real secrets go in `dotnet user-secrets`. iOS: `Config.xcconfig.example` | `.env.example`, `apps/ios/Config.example.xcconfig` |
| Dev Environment | `local_services_setup` (4/12) | docker-compose for deps (Postgres, Redis …) | `compose.yml` with Postgres (+ MinIO if we need S3-compatible storage locally) | `compose.yml`; `docker compose up -d` |
| Dev Environment | `database_schema` (3/12) | Schema definitions / migrations present | EF Core migrations folder + `dotnet ef migrations script` output checked in. Seed fixture loaded by `make seed` | `src/Infrastructure/Migrations/`, `db/schema.sql`, `fixtures/` |

### 6. Debugging & Observability (11)

| Category | Item | Requirement | How we satisfy it here | Evidence file / command |
|---|---|---|---|---|
| Debugging & Observability | `structured_logging` (11/12) | Logging library with structured output | `Microsoft.Extensions.Logging` JSON console (`AddJsonConsole`) or Serilog. iOS: `os.Logger` with categories | `src/Web/Program.cs`; `apps/ios/.../Log.swift` |
| Debugging & Observability | `distributed_tracing` [L3] (8/12) | OpenTelemetry / request IDs propagated | `OpenTelemetry.Extensions.Hosting` + AspNetCore/HttpClient/EF Core instrumentation. iOS sends `traceparent` header | `Program.cs` `AddOpenTelemetry().WithTracing(...)` |
| Debugging & Observability | `metrics_collection` [L3] (7/12) | Prometheus / StatsD / OTel metrics | OTel metrics (`WithMetrics`, ASP.NET Core meters) exported over OTLP to a free tier (Grafana Cloud) or `/metrics` Prometheus endpoint | `Program.cs`; `OTEL_EXPORTER_OTLP_ENDPOINT` in `.env.example` |
| Debugging & Observability | `error_tracking_contextualized` (2/12) | Sentry / Bugsnag / Rollbar with context | `Sentry.AspNetCore` + `sentry-cocoa` (free dev tier). Attach region / bundle version tags | `Program.cs` `UseSentry()`, iOS `SentrySDK.start` |
| Debugging & Observability | `health_checks` (3/12) | Health endpoints | `AddHealthChecks().AddNpgSql(...)`, `MapHealthChecks("/healthz")` and `/readyz`. The host's probe uses them | `Program.cs`; `curl localhost:5000/healthz` |
| Debugging & Observability | `circuit_breakers` (1/12) | Circuit breaker library in use | `Microsoft.Extensions.Http.Resilience` `AddStandardResilienceHandler()` on outbound HttpClients (object storage, email, identify API) | `Program.cs` HttpClient registrations |
| Debugging & Observability | `profiling_instrumentation` (4/12) | Profiling / APM | `dotnet-counters` / `dotnet-trace` documented in a runbook. Sentry performance / profiling. iOS: MetricKit + Instruments notes | `docs/runbooks/profiling.md` |
| Debugging & Observability | `alerting_configured` (2/12) | Alerting (PagerDuty, Alertmanager, Slack) | Sentry alert rules + an uptime check (free tier, e.g. UptimeRobot / Grafana synthetic) on `/healthz`, sending email/Slack | `docs/runbooks/alerts.md` (alert rules live in the SaaS; document them) |
| Debugging & Observability | `deployment_observability` (2/12) | Docs link to monitoring dashboards (Grafana/Datadog) | `docs/observability.md` links the Grafana/Sentry dashboards + Sentry release markers on deploy | `docs/observability.md`; `sentry-cli releases` in deploy job |
| Debugging & Observability | `runbooks_documented` (1/12) | Runbooks dir / incident docs | `docs/runbooks/` for DB restore, rollback, bundle re-sign, host down | `docs/runbooks/*.md` |
| Debugging & Observability | `code_quality_metrics` (8/12) | Coverage / quality metrics tracked (Codecov badge, coverage workflow) | Upload coverage to Codecov (free for public repos) or post the ReportGenerator summary in the job summary | `codecov.yml` or `ci.yml` summary step |

### 7. Security (11)

| Category | Item | Requirement | How we satisfy it here | Evidence file / command |
|---|---|---|---|---|
| Security | `branch_protection` [L2] (6/12, skipped without admin API) | Rulesets / branch protection active | GitHub ruleset on `main`: PR required, CI checks required, no force-push. Scanner needs admin `gh` auth to see it | `gh api repos/jthorare/best-dichotomous-key/rulesets` |
| Security | `codeowners` (8/12) | `.github/CODEOWNERS` | `* @jthorare` + stricter owners on `.github/`, migrations, signing code | `.github/CODEOWNERS` |
| Security | `secret_scanning` [L3] (1/12, often skipped) | GitHub secret scanning enabled or gitleaks in CI | Turn on GitHub secret scanning + push protection (free for public repos). Add gitleaks to pre-commit + CI | Repo Settings > Code security; `.gitleaks.toml`; `gh api repos/…/secret-scanning/alerts` |
| Security | `secrets_management` (9/12) | Secrets via `secrets.*` / secret manager, `.env` gitignored | GH Actions secrets / OIDC for deploy. Host's secret store in prod. `dotnet user-secrets` locally. `.env` gitignored | `.gitignore`, workflow `secrets.*` usage |
| Security | `gitignore_comprehensive` (11/12) | `.gitignore` covers `.env`, build output, IDE, OS files | `dotnet new gitignore` + Xcode entries (`DerivedData/`, `xcuserdata/`, `*.xcuserstate`) + `.env`, `.DS_Store` | `.gitignore` |
| Security | `dependency_update_automation` (9/12) | Dependabot / Renovate configured | Dependabot ecosystems: `nuget`, `swift`, `github-actions`, `docker` (all supported) | `.github/dependabot.yml` |
| Security | `automated_security_review` (6/12, needs API) | SAST on PRs (CodeQL etc.) | CodeQL default setup: C# + Swift + Actions (Swift needs a macOS runner, which costs more minutes; free on public repos) | `.github/workflows/codeql.yml` |
| Security | `dast_scanning` (0/12, skipped unless web service) | OWASP ZAP / Burp in CI | ZAP baseline action against the PR preview or staging URL, nightly | `.github/workflows/zap.yml` |
| Security | `log_scrubbing` (1/12) | Logs redact sensitive values | `Microsoft.Extensions.Compliance.Redaction` + data-classification attributes on PII fields. Drop IPs from logs (the plan already says 7 days) | `Program.cs` `AddRedaction()`; `src/Domain/DataClassifications.cs` |
| Security | `pii_handling` (1/12, skipped if no user data) | PII marked/handled (redact system, Presidio) | Same classification attributes + a test that logs a classified object and asserts the output is redacted. The app has accounts (email) and under-13 rules, so this applies | `tests/Web.Tests/RedactionTests.cs` |
| Security | `privacy_compliance` (0/12, skipped if no end-user data) | Consent / GDPR infrastructure | Privacy policy + data-export/delete endpoints + age gate (plan Q-8). iOS `PrivacyInfo.xcprivacy` manifest | `apps/ios/.../PrivacyInfo.xcprivacy`, `docs/privacy.md` |

### 8. Task Discovery (4)

| Category | Item | Requirement | How we satisfy it here | Evidence file / command |
|---|---|---|---|---|
| Task Discovery | `issue_templates` (11/12) | `.github/ISSUE_TEMPLATE/` structured templates | Issue forms: `bug.yml`, `feature.yml`, `key-data-error.yml` (wrong couplet / taxon) | `.github/ISSUE_TEMPLATE/*.yml` |
| Task Discovery | `pr_templates` (8/12) | `.github/PULL_REQUEST_TEMPLATE.md` | Sections: what / why / how tested / screenshots (web + iOS) | `.github/PULL_REQUEST_TEMPLATE.md` |
| Task Discovery | `issue_labeling_system` (10/12) | Consistent labels in use | Labels as code: `type:*`, `area:web|ios|api|data`, `priority:*`, synced by an action | `.github/labels.yml` + label-sync workflow; `gh label list` |
| Task Discovery | `backlog_health` (8/12) | Recent issues have descriptive titles (>10 chars) and labels | A habit, not a file. Issue forms set default labels. An agent triage job labels unlabeled issues | `gh issue list --json title,labels` |

### 9. Product & Analytics (2)

| Category | Item | Requirement | How we satisfy it here | Evidence file / command |
|---|---|---|---|---|
| Product & Analytics | `product_analytics_instrumentation` (1/12) | Mixpanel / Amplitude / PostHog or custom usage metrics | The plan rules out third-party analytics SDKs. Use **first-party aggregate counters** (OTel metrics: keys started, couplets answered, keys finished) and say so in AGENTS.md so the scanner credits it. Scanner may still fail it (unverified) | `src/Web/Telemetry/KeyMetrics.cs` |
| Product & Analytics | `error_to_insight_pipeline` (0/12) | Errors auto-create issues | Sentry -> GitHub issue integration (free), or a nightly agent job turning new Sentry issues into GitHub issues | Sentry integration settings; `docs/observability.md` |
| (docs only) | "experiment infrastructure" | Named in the docs as an example, but **in no published report** (unverified whether it's scored) | `Microsoft.FeatureManagement` variants if we ever A/B test | — |

## Doesn't map cleanly to .NET + SwiftUI (cheap hosting)

- `devcontainer` / `devcontainer_runnable`: these only cover the web app. You can't build the iOS app in a Linux container.
- `heavy_dependency_detection`: this is a JS-bundle check. It only applies if we ship Blazor WebAssembly.
- `n_plus_one_detection`: .NET has no standard tool for this. The workaround is EF Core warnings plus query-count tests.
- `dead_feature_flag_detection`: no off-the-shelf tool for either language, so it's a custom test.
- `unused_dependencies_detection`: ReferenceTrimmer covers .NET. Nothing covers Swift.
- `version_drift_detection` / `monorepo_tooling`: these are aimed at JS workspaces and don't fit a repo split across .NET and Xcode. Central Package Management plus path-filtered CI is our closest equivalent.
- `progressive_rollout` / `rollback_automation`: one cheap instance has no canary. Use a percentage feature flag. iOS can do a phased release but can't roll back.
- `product_analytics_instrumentation`: the plan rules out third-party SDKs, so first-party counters may not get credit.
- Scanner coverage: C# and Swift aren't on the documented language list (see TL;DR 5).
