#!/usr/bin/env bash
# Runs every GdUnit4 test, then reports which Gherkin scenarios still need tests.
# Usage: tools/run_tests.sh [--strict]
set -u
cd "$(dirname "$0")/.."

export GODOT_BIN="${GODOT_BIN:-$(command -v godot)}"

bash addons/gdUnit4/runtest.sh --headless --ignoreHeadlessMode -a res://tests
tests_exit=$?

python3 tools/check_spec_coverage.py "$@"
coverage_exit=$?

exit $(( tests_exit != 0 ? tests_exit : coverage_exit ))
