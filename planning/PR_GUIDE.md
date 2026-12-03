# PR guide

1. Branch from `main`; follow the slice recipe in `AGENTS.md` (red commit first).
2. Run the merge gate locally (`AGENTS.md` "Merge Gate"); `scripts/dev-up --check` when src/, db/ or Docker changed.
3. `gh pr create` and fill `.github/pull_request_template.md`: summary, decisions, evidence (raw command output;
   screenshots at 375 + 1440 px, light + dark, for pages), tests per lane.
4. Labels: one `type:`, one or more `area:`, a `size:`. A PR over `size:m` gets split.
5. CI's **CI result** must be green; CODEOWNERS review is required. Squash-merge with the PR title as the commit.

PR order for features: `docs/packet/tdd.html` and `docs/packet/prs/`.
