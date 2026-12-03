#!/usr/bin/env python3
"""scripts/ci/lane-cap.py — per-test lane cap over xUnit's CTRF reports (the .NET CI job runs it after dotnet test).

Usage: python3 scripts/ci/lane-cap.py <results-dir>

LANE-TEST-001  a test took longer than its lane's budget (unit 10 s, integration 60 s, db 60 s; heavy never runs in CI)
LANE-TEST-002  a test has no Lane trait, more than one, or an unknown one
Exit 0 pass, 1 a violation, 2 no report / no tests found. Also writes the 10 slowest tests to $GITHUB_STEP_SUMMARY.
"""
import glob
import json
import os
import sys

BUDGET_MS = {"unit": 10_000, "integration": 60_000, "db": 60_000, "heavy": None}


def main(results_dir: str) -> int:
    reports = glob.glob(os.path.join(results_dir, "*.ctrf"))
    tests = [t for path in reports for t in json.load(open(path))["results"]["tests"]]
    if not tests:
        print(f"lane-cap: no tests in any *.ctrf under {results_dir}", file=sys.stderr)
        return 2
    failures = []
    for t in tests:
        lanes = t.get("labels", {}).get("Lane")
        lanes = lanes if isinstance(lanes, list) else ([lanes] if lanes else [])
        if len(lanes) != 1 or lanes[0] not in BUDGET_MS:
            failures.append(f"LANE-TEST-002 {t['name']}: Lane traits {lanes or 'none'}; give it exactly one of {list(BUDGET_MS)}")
            continue
        budget = BUDGET_MS[lanes[0]]
        if budget is not None and t.get("status") != "skipped" and t["duration"] > budget:
            failures.append(f"LANE-TEST-001 {t['name']}: {t['duration'] / 1000:.1f} s > {budget / 1000:.0f} s ({lanes[0]}); "
                            "make it faster or move it to a slower lane")
    slowest = sorted(tests, key=lambda t: t["duration"], reverse=True)[:10]
    summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary:
        with open(summary, "a") as out:
            out.write("### Slowest tests\n\n| Test | Lane | ms |\n|---|---|---|\n")
            for t in slowest:
                out.write(f"| `{t['name']}` | {t.get('labels', {}).get('Lane', '?')} | {t['duration']} |\n")
    for f in failures:
        print(f, file=sys.stderr)
    print(f"lane-cap: {len(tests)} tests in {len(reports)} reports, {len(failures)} violations")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "TestResults"))
