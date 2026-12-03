# Testing

Full rules: `.agents/rules/csharp-testing.md`.

| Lane | Runs where | What | Budget/test |
|---|---|---|---|
| `unit` | CI + local | Core/services with fakes, bUnit components, DI validation | 10 s |
| `integration` | CI + local | `WebApplicationFactory` host tests, ArchUnitNET rules | 60 s |
| `db` | CI `db` job (Postgres service container) + local `scripts/test-db` | Real Postgres: migrations, repository contract tests, service roles | 60 s |
| `heavy` | by hand (`scripts/test-heavy`) | Browsers, containers, anything slow | none |

- Red first: a slice starts with a failing, named test (`GetCouplet_returns_both_leads`). Quarantine (Skip + the
  `xUnit1004 // quarantine:` pragma) is the only way a red test sits on main; CI lists and caps them.
- Fakes, not mocks: one fake per port in `tests/Fieldkey.<Pkg>.Testing`, with a contract base shared with the
  Postgres implementation.
- Builders in `A.cs`; `FakeTimeProvider`; no wall clock / `Guid.NewGuid` / `Thread.Sleep` (banned in tests).
- Coverage: collected in CI (`--coverage`, cobertura); floor in `scripts/ci/coverage-gate.py` (55% today, only
  ratchets up). Slowest tests and lane violations: `scripts/ci/lane-cap.py`, in the job summary.
- Parallelism: xUnit runs test classes in parallel; tests share no mutable state, db-lane tests make their own database.
