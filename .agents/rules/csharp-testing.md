---
description: C# tests — red first, lanes and budgets, fakes not mocks, builders in A.cs, FakeTimeProvider, bUnit, architecture tests
globs:
  - "tests/**"
  - "**/*Tests.cs"
  - "**/*.Tests.csproj"
  - "**/*.Testing.csproj"
paths:
  - "tests/**"
  - "**/*Tests.cs"
  - "**/*.Tests.csproj"
  - "**/*.Testing.csproj"
alwaysApply: false
---

# C# Testing Rules

xUnit v3 on Microsoft.Testing.Platform (`global.json` test runner). Pattern: agentic-workflow's testing rules.

## Red first

- Every slice starts with a failing test that names the behavior: `GetCouplet_returns_both_leads`.
- The red commit compiles with zero warnings: the test, the request/response records, and a service stub with **no
  constructor parameters** whose `Handle` throws `NotSupportedException` (`NotImplementedException` is `MA0025`).
  The ports arrive in the implement step.
- A red placeholder assertion is `Assert.Fail("red: <what to assert>")`, never a TODO (`MA0026`).
- The red state lives in the red commit of the slice's branch; main stays green. **Quarantine** is the only way a
  red or flaky test sits on main: `[Fact(Skip = "<reason>")]` wrapped in
  `#pragma warning disable xUnit1004 // quarantine: <why>` (xUnit1004 is an error otherwise). `scripts/ci/quarantine.sh`
  lists them in CI and fails above 3. Today's one: `GetCouplet_returns_both_leads`, the example slice's red test,
  kept skipped because this foundation has no commit history yet; the first feature PR unskips it.

## Lanes

Every test class (or test) carries exactly one `[Trait("Lane", "...")]`. `scripts/ci/lane-cap.py` fails a test with
none, several or an unknown lane (`LANE-TEST-002`) or one over its budget (`LANE-TEST-001`).

| Lane | What | Budget per test |
|---|---|---|
| `unit` | Core logic and services with in-memory fakes; bUnit components; DI validation. No I/O | 10 s |
| `integration` | The real host through `WebApplicationFactory` (no database); architecture tests | 60 s |
| `db` | Real Postgres: migrations, Postgres port implementations, service roles. CI `db` job (Postgres service container); locally `scripts/test-db` | 60 s |
| `heavy` | Browsers, containers, anything slow. **Never in CI**: by hand, `scripts/test-heavy` | none |

```bash
dotnet test --solution Fieldkey.slnx --filter-trait "Lane=unit" --ignore-exit-code 8
dotnet test --solution Fieldkey.slnx --filter-not-trait "Lane=heavy" --filter-not-trait "Lane=db" --ignore-exit-code 8
scripts/test-db      # Lane=db against the compose Postgres (roles + migrations applied first)
```

Exit code 8 (no test matched in a project) is fine only for filtered runs.

## Organization

- Tests by **feature**, not layer: `tests/Fieldkey.Keying.Tests/GetCouplet/GetCoupletTests.cs`.
- Per package: `tests/Fieldkey.<Pkg>.Tests/` and `tests/Fieldkey.<Pkg>.Testing/` (fakes, builders, contract bases);
  only test projects reference a `*.Testing` project. Test classes `public sealed`, names with underscores.
- Internals through `InternalsVisibleTo` (Core/Features/Infrastructure -> `.Tests` + `.Testing`; hosts -> `.Tests`).
- `tests/.editorconfig` relaxes only what tests need (CA1707, CA2007, CA1515, RS0016/17/36/37, CS1591, CA2000/2213/2100,
  CA1508). Everything else from the root `.editorconfig` holds.

## Fakes, not mocks

- No mocking libraries (Moq, NSubstitute, FakeItEasy): not in `Directory.Packages.props`; review rejects them.
- One in-memory fake per port in `Fieldkey.<Pkg>.Testing`, plus a **contract-test base** that runs the same tests
  against the fake (`unit`) and the Postgres implementation (`db`), in the same PR as the port.

## Test data and time

- Builders with defaults in `A.cs`: `A.GetCoupletRequest().WithCouplet("solidago-2").Build()` (one type per file: the
  builder classes sit next to `A.cs`).
- `FakeTimeProvider`, never the wall clock, `Guid.NewGuid` or `Thread.Sleep` (`BannedSymbols.Tests.txt`).
- No shared mutable fixtures; each test builds its own state. db-lane tests make their own throwaway database.
- Fixtures are synthetic or public domain only, each with a `SOURCE.md` (`fixtures/`).

## Hosts and components

- Every host has a DI validation test over its real `Compose(...)`: `ValidateOnBuild` + `ValidateScopes`, then
  resolve every registered `IService<,>` in a scope (`tests/Fieldkey.Web.Tests/HostTests.cs`).
- Razor components: bUnit (`BunitContext`, `Render<T>()`), asserting what a person sees and its accessible names.
- Pages through the real pipeline: `WebApplicationFactory<Program>` in the `integration` lane.
- Architecture rules: `tests/Fieldkey.Architecture.Tests` (ArchUnitNET model, `integration` lane); each failure names
  the rule id, the type, the dependency and the fix.
