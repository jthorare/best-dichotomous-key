#!/usr/bin/env bash
# scripts/ci/workflow-lint.sh — public-repo rules for .github/workflows (TR-28 in the design packet):
#   - no pull_request_target, no workflow_run (they run with secrets on untrusted code)
#   - every `uses:` is pinned to a full 40-char commit SHA (tag in a trailing comment)
#   - a top-level `permissions:` block in every workflow
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
fail=0
for wf in "$ROOT"/.github/workflows/*.yml; do
  rel="${wf#"$ROOT"/}"
  if grep -nE '^\s*(pull_request_target|workflow_run)\s*:' "$wf"; then
    echo "workflow-lint: $rel uses pull_request_target/workflow_run" >&2; fail=1
  fi
  while IFS= read -r line; do
    echo "workflow-lint: $rel: action not pinned to a commit SHA: $line" >&2; fail=1
  done < <(grep -nE '^\s*-?\s*uses:\s*' "$wf" | grep -vE 'uses:\s*\./' | grep -vE '@[0-9a-f]{40}(\s|$)' || true)
  if ! grep -qE '^permissions:' "$wf"; then
    echo "workflow-lint: $rel has no top-level permissions: block" >&2; fail=1
  fi
done
[ "$fail" = 0 ] && echo "workflow-lint: ok"
exit "$fail"
