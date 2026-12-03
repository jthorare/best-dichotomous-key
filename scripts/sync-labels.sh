#!/usr/bin/env bash
# scripts/sync-labels.sh — apply .github/labels.yml to the GitHub repo (creates or updates; never deletes).
# Needs `gh auth status` with admin on the repo. Usage: scripts/sync-labels.sh [owner/repo]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPO="${1:-$(gh repo view --json nameWithOwner -q .nameWithOwner)}"
python3 - "$ROOT/.github/labels.yml" <<'PY' | while IFS=$'\t' read -r name color desc; do
import re, sys
name = color = None
for line in open(sys.argv[1]):
    m = re.match(r'\s*-\s*name:\s*"?([^"]+)"?\s*$', line)
    if m:
        name = m.group(1)
        continue
    m = re.match(r'\s*color:\s*(\w+)', line)
    if m:
        color = m.group(1)
        continue
    m = re.match(r'\s*description:\s*(.+)$', line)
    if m and name:
        print(f"{name}\t{color}\t{m.group(1).strip()}")
        name = None
PY
  gh label create "$name" --repo "$REPO" --color "$color" --description "$desc" --force >/dev/null
  echo "label: $name"
done
