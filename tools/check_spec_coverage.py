#!/usr/bin/env python3
"""Check that every Gherkin scenario has a matching GdUnit4 test.

Convention:
  features/<name>.feature  ->  tests/features/test_<name>.gd
  Scenario: "Ink uses one charge"  ->  func test_ink_uses_one_charge(

A Scenario Outline maps to one parameterized test with the same naming rule.

Usage:
  python3 tools/check_spec_coverage.py            # report only
  python3 tools/check_spec_coverage.py --strict   # exit 1 if anything is untested
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FEATURES_DIR = ROOT / "features"
TESTS_DIR = ROOT / "tests" / "features"

SCENARIO_RE = re.compile(r"^\s*Scenario(?: Outline| Template)?:\s*(.+?)\s*$")
TEST_FUNC_RE = re.compile(r"^\s*func\s+(test_\w+)\s*\(", re.MULTILINE)


def test_name_for(scenario: str) -> str:
    slug = re.sub(r"[^a-z0-9]+", "_", scenario.lower()).strip("_")
    return f"test_{slug}"


def scenarios_in(feature: Path) -> list[str]:
    names = []
    for line in feature.read_text(encoding="utf-8").splitlines():
        match = SCENARIO_RE.match(line)
        if match:
            names.append(match.group(1))
    return names


def tests_in(test_file: Path) -> set[str]:
    if not test_file.exists():
        return set()
    return set(TEST_FUNC_RE.findall(test_file.read_text(encoding="utf-8")))


def main() -> int:
    strict = "--strict" in sys.argv[1:]
    total = covered = 0
    problems = False

    for feature in sorted(FEATURES_DIR.glob("*.feature")):
        test_file = TESTS_DIR / f"test_{feature.stem}.gd"
        scenarios = scenarios_in(feature)
        tests = tests_in(test_file)
        expected = {test_name_for(s): s for s in scenarios}

        duplicates = {n for n in expected if list(map(test_name_for, scenarios)).count(n) > 1}
        missing = [s for s in scenarios if test_name_for(s) not in tests]
        orphans = sorted(tests - expected.keys())

        total += len(scenarios)
        covered += len(scenarios) - len(missing)

        print(f"\n{feature.name}: {len(scenarios) - len(missing)}/{len(scenarios)} scenarios tested")
        for s in missing:
            print(f"  [ ] {s}   ->  {test_name_for(s)}")
        for name in sorted(duplicates):
            print(f"  [!] two scenarios map to the same test name: {name}")
            problems = True
        for name in orphans:
            print(f"  [?] {test_file.name} has {name}, which matches no scenario")
            problems = True

    percent = (100 * covered // total) if total else 100
    print(f"\nTotal: {covered}/{total} scenarios tested ({percent}%)")

    if problems or (strict and covered < total):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
