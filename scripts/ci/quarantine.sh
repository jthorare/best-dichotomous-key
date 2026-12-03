#!/usr/bin/env bash
# scripts/ci/quarantine.sh — the quarantine list. A skipped test is quarantined: it must carry a Skip reason AND the
# `#pragma warning disable xUnit1004 // quarantine: ...` line (xUnit1004 is an error otherwise). This lists every one
# in the job summary and fails if the count passes QUARANTINE_MAX, so quarantine can't silently grow.
# Policy (Sindri TS-5): a test flaky twice in 7 days goes in; it comes out after 20 green runs or gets deleted.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
MAX="${QUARANTINE_MAX:-3}"
list="$(grep -rn --include='*.cs' -A1 'xUnit1004 // quarantine:' "$ROOT/tests" | grep -E 'Skip = ' | sed -E "s#^$ROOT/##" || true)"
count="$(printf '%s' "$list" | grep -c . || true)"
{
  echo "### Quarantined tests ($count, max $MAX)"
  echo
  printf '%s\n' "$list" | sed -E 's/^/- /'
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
if [ "$count" -gt "$MAX" ]; then
  echo "quarantine: $count quarantined tests > $MAX; fix or delete some" >&2
  exit 1
fi
