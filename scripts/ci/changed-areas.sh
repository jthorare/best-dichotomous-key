#!/usr/bin/env bash
# scripts/ci/changed-areas.sh — the CI path filter (pattern: agentic-workflow).
#
# Usage: changed-areas.sh <event-name> <base-sha> <base-ref> <default-branch>
# Prints GitHub step outputs naming which areas a change touches:
#   dotnet=true|false   the .NET solution needs build + tests
#   docker=true|false   the images and the compose stack need a build + smoke
# Anything other than a pull_request into the default branch with a known base runs everything: a filter that
# can't tell must not skip a check. CI and script changes run everything too.
set -euo pipefail

print_all() { printf 'dotnet=true\ndocker=true\n'; }

EVENT="${1:-}" BASE_SHA="${2:-}" BASE_REF="${3:-}" DEFAULT="${4:-}"
if [ "$EVENT" != "pull_request" ] || [ -z "$BASE_SHA" ] || [ "$BASE_REF" != "$DEFAULT" ]; then
  print_all
  exit 0
fi

dotnet=false docker=false
while IFS= read -r -d '' file; do
  case "$file" in
    .github/*|scripts/ci/*) print_all; cat >/dev/null; exit 0 ;;
  esac
  case "$file" in
    src/*|tests/*|*.cs|*.csproj|*.razor|*.props|*.targets|*.slnx|global.json|nuget.config|.editorconfig|BannedSymbols*.txt|CodeMetricsConfig.txt|*packages.lock.json)
      dotnet=true ;;
  esac
  case "$file" in
    src/*|db/*|fixtures/*|Dockerfile|.dockerignore|docker-compose.yml|deploy/*|scripts/dev-up|scripts/load-fixture|global.json|Directory.*|nuget.config)
      docker=true ;;
  esac
done < <(git diff -z --name-only "$BASE_SHA"...HEAD)

printf 'dotnet=%s\ndocker=%s\n' "$dotnet" "$docker"
