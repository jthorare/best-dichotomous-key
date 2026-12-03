# Code style

C# style is enforced by the build, not by taste: `.editorconfig` (every analyzer diagnostic is an error unless a line
says otherwise, with the one owner per overlapping rule named), `dotnet format --verify-no-changes`, and the rule files:

- `.agents/rules/csharp.md`: package shape, slices, ids and errors, data access, DI, JSON, telemetry, limits.
- `.agents/rules/csharp-testing.md`: test naming, lanes, fakes, builders.
- `.agents/rules/design.md`: DESIGN_ETHOS precedence, tokens to CSS, accessibility.

House style in brief: file-scoped namespaces, `var`, primary constructors, `internal sealed` by default, `_camel`
private fields, expression bodies on one line, braces always, no TODOs, one type per file, ≤ 40-line methods,
complexity ≤ 10, XML docs on public API.
