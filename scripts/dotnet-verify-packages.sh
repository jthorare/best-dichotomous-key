#!/usr/bin/env bash
# scripts/dotnet-verify-packages.sh — the NuGet supply-chain check (CI's .NET job; pattern: agentic-workflow).
#   1. every project in Fieldkey.slnx has a packages.lock.json
#   2. a locked, signature-verified restore (CI=true -> RestoreLockedMode) leaves every lock file unchanged
#      (one retry: NU1900, advisory feed unreachable, is usually transient)
#   3. `dotnet nuget verify` passes for every restored package (nuget.config trustedSigners)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
export CI=true DOTNET_NUGET_SIGNATURE_VERIFICATION=true
HASH="$(command -v sha256sum || echo "shasum -a 256")"

missing=0
while IFS= read -r proj; do
  dir="$(dirname "$proj")"
  [ -f "$dir/packages.lock.json" ] || { echo "verify-packages: no lock file next to $proj" >&2; missing=1; }
done < <(sed -n 's/.*Path="\([^"]*\.csproj\)".*/\1/p' Fieldkey.slnx)
[ "$missing" = 0 ] || exit 1

before="$(git ls-files -s -- '*packages.lock.json' 2>/dev/null; find . -name packages.lock.json -not -path './artifacts/*' -exec $HASH {} + | sort)"
dotnet restore Fieldkey.slnx --locked-mode || { echo "verify-packages: restore failed; retrying once" >&2; sleep 10; dotnet restore Fieldkey.slnx --locked-mode; }
after="$(git ls-files -s -- '*packages.lock.json' 2>/dev/null; find . -name packages.lock.json -not -path './artifacts/*' -exec $HASH {} + | sort)"
if [ "$before" != "$after" ]; then
  echo "verify-packages: restore changed a packages.lock.json; run dotnet restore locally and commit the lock files" >&2
  exit 1
fi

packages="${NUGET_PACKAGES:-$HOME/.nuget/packages}"
mapfile -t nupkgs < <(find "$packages" -name '*.nupkg')
dotnet nuget verify --all --configfile nuget.config -v q "${nupkgs[@]}" >/dev/null \
  || { echo "verify-packages: a package failed signature verification (rerun without -v q to see which)" >&2; exit 1; }
echo "verify-packages: lock files unchanged; ${#nupkgs[@]} packages signature-verified"
