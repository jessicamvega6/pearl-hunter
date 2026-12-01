# Pearl Hunter

A squid escapes a fishing net and dives through 10 levels of ocean, collecting pearls and dodging predators on its way to the underwater cave.

- **Engine:** Godot 4.7 (GDScript), GL Compatibility renderer
- **Platforms:** iOS and Android (landscape), plus a web demo
- **Built with spec-driven development:** the Gherkin files in `features/` are the source of truth
- **Build plan:** [PLAN.md](PLAN.md) has the phases, branch order and code layout

## Project layout

| Folder | What's in it |
|---|---|
| `features/` | The Gherkin spec, one `.feature` file per area of the game |
| `src/rules/` | Pure game rules (no nodes or scenes), so they can be tested quickly |
| `src/services/` | Autoloads such as `InputRouter`, the only place that reads gameplay input |
| `scenes/` | Godot scenes |
| `assets/` | Art and audio |
| `tests/features/` | GdUnit4 tests, one file per feature file |
| `tests/rules/`, `tests/services/` | Unit tests for building blocks that don't map to a single scenario |
| `tests/support/` | Test helpers, such as `LevelHarness` for driving a real level with fake input and time |
| `tools/` | Test runner and the spec coverage check |
| `addons/gdUnit4/` | The GdUnit4 testing tool (v6.2.3) |

## How specs map to tests

Every scenario gets a test with the same name:

```
features/defenses.feature                 ->  tests/features/test_defenses.gd
Scenario: The first defense in a level is ink  ->  func test_the_first_defense_in_a_level_is_ink()
```

A Scenario Outline becomes one parameterized test, with its Examples table as `test_parameters`.

## Running the tests

```sh
tools/run_tests.sh            # run all tests, then list scenarios that don't have tests yet
tools/run_tests.sh --strict   # also fail if any scenario has no test
python3 tools/check_spec_coverage.py   # coverage report only
```

The coverage check also fails when a test matches no scenario, for example after a scenario is renamed.

### Manual scenarios

Some scenarios can't be automated, such as launching on a real phone or an ad network's consent prompt. Tag them `@manual`:

```gherkin
    @manual
    Scenario: Development builds show test ads
```

The tag also works on a `Rule:` or `Feature:` and then covers every scenario under it. Manual scenarios are left out of the total and printed as a checklist to verify by hand before each release. A `@manual` scenario must not also have a test.
