# Commit strategy

- Format: `type: short description` with `feat`, `fix`, `refactor`, `test`, `docs`, `chore`. Imperative, ≤ 72 chars.
- One logical change per commit. A slice is at least two commits: the red commit (failing test + stubs, compiles)
  and the green commit(s).
- Lock files, `PublicAPI.Unshipped.txt` lines and migrations travel in the commit that needs them.
- Agent-authored commits keep their `Co-Authored-By:` trailer.
- Never commit `.env`, dev keys, build output or a file over 750 KB (the pre-commit hook blocks them).
