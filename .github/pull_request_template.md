<!--
Title: `type: short description` (feat, fix, refactor, test, docs, chore). One logical change per PR.
Never paste a secret, a token, a connection string with a password, or personal data.
-->

## Summary
<!-- What changed and why. Link the issue or the packet section (docs/packet/). -->

## Key decisions
| decision | why |
|---|---|
<!-- One row per decision, or `None.` -->

## Evidence
<!-- The proof itself, not just a link: commands with their raw output; for a page change, screenshots at 375 px and
     1440 px, light and dark, and a note that it follows DESIGN_ETHOS.md (no text an icon could carry). -->

## Tests
<!-- Lanes run (unit, integration, db, heavy) and pass/fail counts. A red-first slice: link the red commit. -->

## Merge gate
- [ ] Every item of the AGENTS.md Merge Gate passes
- [ ] New env vars are in `.env.example`; new public API is in `PublicAPI.Unshipped.txt`
- [ ] Migrations are new files (never an edit to one that has run) and keep the previous release working
