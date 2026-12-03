---
description: C# build — package shape, dependency rules, slices, types and errors, DI, data access, JSON, telemetry, analyzers
globs:
  - "src/**"
  - "**/*.cs"
  - "**/*.razor"
  - "**/*.csproj"
  - "**/*.slnx"
  - "global.json"
  - "Directory.Build.props"
  - "Directory.Build.targets"
  - "Directory.Packages.props"
  - "nuget.config"
  - "BannedSymbols*.txt"
  - "**/.editorconfig"
  - "CodeMetricsConfig.txt"
  - "**/PublicAPI.*.txt"
  - "**/packages.lock.json"
  - "db/migrations/**"
paths:
  - "src/**"
  - "**/*.cs"
  - "**/*.razor"
  - "**/*.csproj"
  - "**/*.slnx"
  - "global.json"
  - "Directory.Build.props"
  - "Directory.Build.targets"
  - "Directory.Packages.props"
  - "nuget.config"
  - "BannedSymbols*.txt"
  - "**/.editorconfig"
  - "CodeMetricsConfig.txt"
  - "**/PublicAPI.*.txt"
  - "**/packages.lock.json"
  - "db/migrations/**"
alwaysApply: false
---

# C# Rules

.NET 10 (SDK pinned in `global.json`). These are agentic-workflow's (Sindri's) C# rules, adapted: same shape, same
analyzers, same bans; its in-repo `Aw.Analyzers` checks (AW1001-AW1009) aren't here yet, so review covers them.

## Package shape

```
Host ──► Features ──► Core ◄── Infrastructure        (+ tier 0: Fieldkey.Kernel, Fieldkey.Kernel.Data)
```

| Project | Holds | May reference |
|---|---|---|
| `Fieldkey.<Pkg>.Core` | Domain types, Vogen typed ids, pure logic, **port interfaces**, `Error` catalogue | `Fieldkey.Kernel`, DI abstractions, Vogen |
| `Fieldkey.<Pkg>.Features` | One folder per use case (slice): request/response records, `…Service`, validator | `Core`, `Fieldkey.Kernel` |
| `Fieldkey.<Pkg>.Infrastructure` | Repositories (ADO.NET + `IRowMapper<T>`), adapters, its own settings read from the env func | `Core`, `Fieldkey.Kernel`, `Fieldkey.Kernel.Data` |
| `Fieldkey.Web.Host`, `Fieldkey.Worker` | Composition root, endpoints (`Endpoints/`), Razor components, JSON context, telemetry | everything |

| Rule | Check |
|---|---|
| Direction above; no slice uses another slice (a second use moves logic into Core) | Project references + `tests/Fieldkey.Architecture.Tests` (`ARCH-DIR-001..003`, `ARCH-SLICE-001`) |
| No technology type (Npgsql, System.Data, HttpClient, ASP.NET) in Core or Features | `ARCH-PORT-001` |
| Only `*ServiceCollectionExtensions` is public in Infrastructure; rows/DTOs internal | `ARCH-INFRA-001` |
| Core has no I/O, clock, env or random ids: take `TimeProvider` and ports | `BannedSymbols.txt` -> RS0030 (every `*.Core` + `Fieldkey.Kernel`) |
| No `Common`/`Shared`/`Utils`/`Helpers` namespaces | `ARCH-NAME-001` |
| A new production project is registered | `ARCH-REG-001/002` (`tests/Fieldkey.Architecture.Tests/Packages.cs`) |

## Slices and services

- A use case is `IService<TRequest, TResponse>` (`Fieldkey.Kernel.Services`), one per slice, returning `Result<T>`.
  No "manager" services; > 5 constructor dependencies is a split signal, > 7 is wrong.
- Validation, logging, transactions are decorators (`ValidatingService<,>`) registered in the owning project's
  `Add…()` method via a factory lambda that only resolves and constructs.
- Endpoints live in the Host (`Endpoints/`): bind, call **one** service, map the `Result` to `TypedResults` /
  ProblemDetails. No branching on domain state. Group with `MapGroup("/api/...")`.
- **No MediatR, no AutoMapper, no EF Core, no Dapper.** Mapping is hand-written.
- Recipe (red first): AGENTS.md "Slice recipe" and `.agents/rules/csharp-testing.md`.

## Types and errors

- Ids and constrained primitives are Vogen value objects (`CoupletId`): every assembly with ids carries the
  `VogenDefaults` block (`src/Fieldkey.Keying/Fieldkey.Keying.Core/VogenDefaults.cs`), each id implements
  `ITypedId<TSelf, TValue>` and names `[JsonConverter(typeof(StringIdJsonConverter<…>))]`, and has a JSON
  round-trip test. No raw `string`/`Guid` ids in public Core/Features signatures.
- Expected failures are `Error(Code, Kind, Message)` with a stable code (`KEY-001`) in `Result<T>`. Exceptions are for
  bugs only. No `catch (Exception)` outside Host/Infrastructure boundaries (`CA1031`).
- Classes `internal sealed` by default. Libraries track public API in `PublicAPI.Unshipped.txt`
  (`scripts/public-api-sync.sh` records the RS0016 lines; review each one). Every public member has `///` docs.
- Nullable on; a `!` needs a `// why:` comment. `required` members, primary constructors, immutable records.

## Data access (Postgres)

- ADO.NET over Npgsql through `IDbConnectionFactory` (`Fieldkey.Kernel.Data`, one `NpgsqlDataSource` per process);
  SQL in `const string` fields, values in parameters (`CA2100`), one `IRowMapper<T>` per row type.
- Migrations: plain SQL `db/migrations/NNNN[a-z]_snake_name.sql`, applied in file-name order by
  `Fieldkey.Worker migrate` (one transaction each, recorded with SHA-256 in `schema_migration`). Never edit one that
  has run anywhere; keep the previous release working (add nullable, drop later).
- Repositories return Core types; one interface per aggregate, named by intent (`Get`, `ListForRegion`).

## DI, config, JSON, telemetry

- Each project owns one public `Add…()` method; only a host calls them, from its `Compose(services, environment,
  clock)` (the DI validation test calls the same method). No assembly scanning, no service locator outside hosts.
- Infrastructure reads its own settings from the `Func<string, string?>` env the host passes. Every variable is in
  `.env.example` (`scripts/check-env-example.sh`).
- System.Text.Json source generation only: one `JsonSerializerContext` per host (`FieldkeyJsonContext`).
- Logs: `[LoggerMessage]` methods (`CA1848`), JSON lines on stdout. Traces/metrics: OpenTelemetry, `ActivitySource` /
  `Meter` names under `Fieldkey.`; export only when `OTEL_EXPORTER_OTLP_ENDPOINT` is set. Never log a secret or PII.
- No third-party analytics or ad SDKs; product counters are first-party OTel metrics.

## Build settings and analyzers

- `Directory.Build.props`: nullable, warnings as errors, code style in build, NuGet audit (high/critical fail),
  lock files (locked restore in CI). Roles by name: `*.Tests`/`*.Testing` tests, `*.Host`/`*.Worker` hosts, the rest
  libraries (`IsAotCompatible`, public API tracked). Test projects live under `tests/` (`FK0002`).
- `Directory.Packages.props`: central versions pinned `[x.y.z]`, each ≥ 14 days old on nuget.org, nuget.org only
  (`nuget.config`, signature-verified in CI). Analyzers: NetAnalyzers, Meziantou, Roslynator (opt-in), BannedApi,
  PublicApi. Severity lives in `.editorconfig` (bulk `error`); never add `AnalysisLevel`.
- Limits: method ≤ 40 lines (`MA0051`), complexity ≤ 10 (`CA1502`), file ≤ 300 lines and ≤ 5 parameters (review).
- No TODO comments (`MA0026`); one type per file named after it (`MA0048`); fix a warning, don't suppress it. A
  `#pragma warning disable` needs a reason on the same line.
