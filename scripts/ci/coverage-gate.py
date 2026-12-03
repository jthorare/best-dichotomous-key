#!/usr/bin/env python3
"""scripts/ci/coverage-gate.py — fail when line coverage of Fieldkey code drops under the floor.

Usage: python3 scripts/ci/coverage-gate.py <dir with *.cobertura.xml> [min-percent]
The floor (default COVERAGE_MIN or 60) only ratchets up. Writes the per-package table to $GITHUB_STEP_SUMMARY.
"""
import glob
import os
import sys
import xml.etree.ElementTree as ET


def main(directory: str, minimum: float) -> int:
    covered = valid = 0
    rows = {}
    for path in glob.glob(os.path.join(directory, "**", "*.cobertura.xml"), recursive=True):
        for pkg in ET.parse(path).getroot().iter("package"):
            name = pkg.get("name", "")
            if not name.startswith("Fieldkey.") or name.endswith((".Tests", ".Testing")):
                continue
            lines = [ln for ln in pkg.iter("line")]
            hit = sum(1 for ln in lines if int(ln.get("hits", "0")) > 0)
            c, v = rows.get(name, (0, 0))
            rows[name] = (max(c, hit), max(v, len(lines)))
    for c, v in rows.values():
        covered += c
        valid += v
    if valid == 0:
        print(f"coverage-gate: no Fieldkey lines in {directory}", file=sys.stderr)
        return 2
    pct = 100.0 * covered / valid
    table = "| Package | Lines | Covered |\n|---|---|---|\n" + "".join(
        f"| {n} | {v} | {100.0 * c / v if v else 0:.0f}% |\n" for n, (c, v) in sorted(rows.items()))
    summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary:
        open(summary, "a").write(f"### Coverage {pct:.1f}% (floor {minimum:.0f}%)\n\n{table}\n")
    print(table)
    print(f"coverage-gate: {pct:.1f}% line coverage (floor {minimum:.0f}%)")
    return 0 if pct >= minimum else 1


if __name__ == "__main__":
    floor = float(sys.argv[2]) if len(sys.argv) > 2 else float(os.environ.get("COVERAGE_MIN", "60"))
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "TestResults", floor))
