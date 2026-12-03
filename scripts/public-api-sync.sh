#!/usr/bin/env bash
# scripts/public-api-sync.sh — record new public symbols in each library's PublicAPI.Unshipped.txt.
#
# Reads build output on stdin (or builds itself), takes every RS0016 "Symbol '<line>' is not part of the declared
# public API" diagnostic and appends <line> to the PublicAPI.Unshipped.txt next to the file's project. Review the
# diff: every line is public surface you're promising to keep.
#
#   scripts/public-api-sync.sh                     # builds with dotnet (or scripts/dotnet-docker if no SDK)
#   dotnet build Fieldkey.slnx 2>&1 | scripts/public-api-sync.sh -
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [ "${1:-}" = "-" ]; then
  LOG="$(cat)"
else
  DOTNET=(dotnet)
  if ! dotnet --version 2>/dev/null | grep -qx "$(sed -n 's/.*"version": *"\([0-9.]*\)".*/\1/p' global.json | head -1)"; then
    DOTNET=(scripts/dotnet-docker)
  fi
  LOG="$("${DOTNET[@]}" build Fieldkey.slnx -c Release --no-incremental 2>&1 || true)"
fi

printf '%s\n' "$LOG" | python3 -c '
import os, re, sys
root = os.getcwd()
pat = re.compile(r"^\s*(?:/src/)?(\S+?\.cs)\(\d+,\d+\): error RS0016: Symbol \x27(.+)\x27 is not part of the declared public API")
added = {}
for line in sys.stdin:
    m = pat.match(line)
    if not m:
        continue
    path, symbol = m.group(1), m.group(2)
    if path.startswith("/src/"):
        path = path[5:]
    gen = re.match(r"artifacts/obj/([^/]+)/", path)
    if gen:  # source-generator output: map the obj folder name back to the project directory
        hits = [dp for dp, _, fs in os.walk(os.path.join(root, "src")) if gen.group(1) + ".csproj" in fs]
        path = os.path.join(os.path.relpath(hits[0], root), "x.cs") if hits else path
    d = os.path.dirname(os.path.join(root, path))
    while d.startswith(root) and not os.path.exists(os.path.join(d, "PublicAPI.Unshipped.txt")):
        d = os.path.dirname(d)
    target = os.path.join(d, "PublicAPI.Unshipped.txt")
    if not os.path.exists(target):
        print(f"no PublicAPI.Unshipped.txt above {path}", file=sys.stderr)
        continue
    added.setdefault(target, set()).add(symbol)
for target, symbols in added.items():
    existing = open(target).read().splitlines()
    lines = existing[:1] + sorted(set(existing[1:]) | symbols)
    open(target, "w").write("\n".join(lines) + "\n")
    print(f"{os.path.relpath(target, root)}: +{len(symbols - set(existing))}")
if not added:
    print("public-api-sync: no RS0016 diagnostics")
'
