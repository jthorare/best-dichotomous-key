# Architecture

Short map of the code. The full system design (data model, bundle pipeline, review flow, PR order) is the design
packet: `docs/packet/tdd.html`.

```mermaid
flowchart LR
  subgraph VPS["One VPS (Docker Compose)"]
    caddy[Caddy :443] --> web[Fieldkey.Web.Host<br/>/v1 API + /team console]
    web --> pg[(Postgres 17)]
    worker[Fieldkey.Worker<br/>jobs + migrate] --> pg
    worker -. later .-> signer[signer<br/>AWS KMS Ed25519]
  end
  cf[Cloudflare] --> caddy
  worker -. bundles, images .-> r2[(R2)]
  pg -. dumps .-> b2[(B2)]
  ios[iOS app, later: the public product] --> cf
  ios -. signed bundles .-> r2
```

## Projects

```
Host ──► Features ──► Core ◄── Infrastructure        tier 0: Fieldkey.Kernel, Fieldkey.Kernel.Data
```

| Project | Role |
|---|---|
| `Fieldkey.Web.Host` | Composition root (`Composition.Compose`), framework wiring (`WebApp`), endpoints (`Endpoints/`), Razor components (`Components/`), `FieldkeyJsonContext`, health (`/healthz` live, `/readyz` + Postgres) |
| `Fieldkey.Worker` | Generic-host worker (`Heartbeat` today); `migrate [dir]` one-shot command |
| `Fieldkey.Keying.Core` | `CoupletId` (Vogen), `KeyingErrors`, ports (as slices need them) |
| `Fieldkey.Keying.Features` | Slices; `GetCouplet/` is the red-first example |
| `Fieldkey.Keying.Infrastructure` | Settings from env, Postgres adapters |
| `Fieldkey.Kernel` | `Result<T>`, `Error`, `IService<,>`, `IValidator<>`, `ValidatingService<,>`, `ITypedId`, `StringIdJsonConverter` |
| `Fieldkey.Kernel.Data` | `IDbConnectionFactory` / `NpgsqlConnectionFactory`, `IRowMapper<T>`, `MigrationPlan`, `MigrationRunner` |

## Request flow

HTTP -> endpoint in `Web.Host/Endpoints/` (bind) -> one `IService<TReq,TRes>` (decorated: validation first) ->
Core logic + ports -> Infrastructure adapter (ADO.NET) -> `Result<T>` -> `TypedResults` / ProblemDetails.
Pages: the only planned pages are the team-only console under `/team` (flag queue, editor, review queue), Razor
components with `@rendermode InteractiveServer`; the shell renders statically. No WebAssembly. The public product is
the iOS app, which calls the `/v1` API and reads signed bundles from R2; public web keying pages (static SSR keying,
species pages, glossary, web photo help) are Later (D-32).

Rules and their checks: `.agents/rules/csharp.md`; enforced by `tests/Fieldkey.Architecture.Tests`.
