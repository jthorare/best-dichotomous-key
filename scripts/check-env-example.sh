#!/usr/bin/env bash
# scripts/check-env-example.sh — every environment variable the code or the compose/deploy files read is listed in
# .env.example. Exit 0 when complete, 1 naming each missing variable.
#
# Scanned: environment("X") / GetEnvironmentVariable("X") / const string ...Variable = "X" in src/**/*.cs,
# ${X} / ${X:-...} in docker-compose.yml and deploy/*, and {$X} in deploy/Caddyfile.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

used="$(
  {
    grep -rhoE '(environment|GetEnvironmentVariable)\("[A-Z][A-Z0-9_]+"\)' src --include='*.cs' | sed -E 's/.*\("([A-Z0-9_]+)"\)/\1/'
    grep -rhoE 'Variable = "[A-Z][A-Z0-9_]+"' src --include='*.cs' | sed -E 's/.*"([A-Z0-9_]+)"/\1/'
    grep -hoE '\$\{[A-Za-z_][A-Za-z0-9_]*' docker-compose.yml deploy/*.yml 2>/dev/null | sed 's/^\${//'
    grep -hoE '\{\$[A-Za-z_][A-Za-z0-9_]*' deploy/Caddyfile 2>/dev/null | sed 's/^{\$//'
  } | sort -u
)"
listed="$(grep -oE '^[A-Za-z_][A-Za-z0-9_]*=' .env.example | tr -d '=' | sort -u)"

missing="$(comm -23 <(printf '%s\n' "$used") <(printf '%s\n' "$listed"))"
if [ -n "$missing" ]; then
  echo "check-env-example: not in .env.example (add each with a comment and a safe default):" >&2
  printf '  %s\n' $missing >&2
  exit 1
fi
echo "check-env-example: $(printf '%s\n' "$used" | grep -c .) variables used, all listed"
