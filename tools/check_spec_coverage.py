#!/usr/bin/env python3
"""Check that every Gherkin scenario has a matching GdUnit4 test.

Convention:
  features/<name>.feature  ->  tests/features/test_<name>.gd
  Scenario: "Ink uses one charge"  ->  func test_ink_uses_one_charge(

A Scenario Outline maps to one parameterized test with the same naming rule.

Scenarios tagged @manual (on the scenario, its Rule, or the Feature) can't be
automated, such as launching on a real phone or an ad network's consent
prompt. They are listed as a manual checklist and left out of the total, so
--strict can pass. A @manual scenario must not also have a test.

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
KEYWORD_RE = re.compile(r"^\s*(Feature|Rule|Background|Examples|Scenarios):")
MANUAL_TAG = "@manual"


def test_name_for(scenario: str) -> str:
    slug = re.sub(r"[^a-z0-9]+", "_", scenario.lower()).strip("_")
    return f"test_{slug}"


def scenarios_in(feature: Path) -> list[tuple[str, bool]]:
    """Returns (scenario name, is manual) for every scenario in the file."""
    scenarios = []
    pending: set[str] = set()
    feature_tags: set[str] = set()
    rule_tags: set[str] = set()

    for line in feature.read_text(encoding="utf-8").splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        if stripped.startswith("@"):
            pending |= {word for word in stripped.split() if word.startswith("@")}
            continue

        match = SCENARIO_RE.match(line)
        keyword = KEYWORD_RE.match(line)
        if match:
            tags = pending | rule_tags | feature_tags
            scenarios.append((match.group(1), MANUAL_TAG in tags))
        elif keyword and keyword.group(1) == "Feature":
            feature_tags = pending
        elif keyword and keyword.group(1) == "Rule":
            rule_tags = pending
        pending = set()
    return scenarios


def tests_in(test_file: Path) -> set[str]:
    if not test_file.exists():
        return set()
    return set(TEST_FUNC_RE.findall(test_file.read_text(encoding="utf-8")))


def main() -> int:
    strict = "--strict" in sys.argv[1:]
    total = covered = manual_total = 0
    problems = False
    manual_checklist: list[str] = []

    for feature in sorted(FEATURES_DIR.glob("*.feature")):
        test_file = TESTS_DIR / f"test_{feature.stem}.gd"
        all_scenarios = scenarios_in(feature)
        scenarios = [name for name, manual in all_scenarios if not manual]
        manual = [name for name, is_manual in all_scenarios if is_manual]
        tests = tests_in(test_file)
        expected = {test_name_for(s): s for s in scenarios}
        manual_names = {test_name_for(s): s for s in manual}

        all_names = [test_name_for(name) for name, _ in all_scenarios]
        duplicates = {n for n in all_names if all_names.count(n) > 1}
        missing = [s for s in scenarios if test_name_for(s) not in tests]
        tested_manual = sorted(tests & manual_names.keys())
        orphans = sorted(tests - expected.keys() - manual_names.keys())

        manual_total += len(manual)
        manual_checklist += [f"{feature.name}: {s}" for s in manual]

        total += len(scenarios)
        covered += len(scenarios) - len(missing)

        manual_note = f" (+{len(manual)} manual)" if manual else ""
        print(f"\n{feature.name}: {len(scenarios) - len(missing)}/{len(scenarios)} scenarios tested{manual_note}")
        for s in missing:
            print(f"  [ ] {s}   ->  {test_name_for(s)}")
        for name in sorted(duplicates):
            print(f"  [!] two scenarios map to the same test name: {name}")
            problems = True
        for name in orphans:
            print(f"  [?] {test_file.name} has {name}, which matches no scenario")
            problems = True
        for name in tested_manual:
            print(f"  [!] {name} has a test, but its scenario is tagged {MANUAL_TAG}")
            problems = True

    percent = (100 * covered // total) if total else 100
    if manual_checklist:
        print(f"\nManual checklist ({manual_total} scenarios, verify by hand before release):")
        for item in manual_checklist:
            print(f"  [ ] {item}")

    print(f"\nTotal: {covered}/{total} scenarios tested ({percent}%), {manual_total} manual")

    if problems or (strict and covered < total):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
