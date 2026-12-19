# Tests — Headless GDScript Runner

Test layout and commands for branch `migration/gdscript-clean`. Requirement IDs
live in [`docs/test.md`](../docs/test.md) and
[`docs/word_search/test.md`](../docs/word_search/test.md).

## Structure

| Folder | Content | Convention |
|--------|---------|------------|
| `tests/unit/` | Pure rule and resource tests | `*Test.gd`, no scene tree dependencies |
| `tests/integration/` | Scene-level smoke test | `GameHostLoopSmoke.gd`, headless loop checks |
| `tests/run_tests.gd` | Headless entry point (Step 4) | Exits non-zero on failure |
| `tests/fixtures/` | Reference parity vectors | `step4_parity.json` |

Pure rules use deterministic seeded `RandomNumberGenerator` instances and
per-game `WordSearchRun` state. Tests never rely on mutable global state.

## Execution

From the project root with standard Godot 4.8:

```bash
GODOT_BIN=/home/helier/projects/Godot_v4.8-stable_linux.x86_64
"$GODOT_BIN" --headless --path . --check-only --quit
"$GODOT_BIN" --headless --path . -s res://tests/run_tests.gd
"$GODOT_BIN" --headless --path . -s res://tests/integration/GameHostLoopSmoke.gd
```

The headless runner exits with a non-zero status when any test fails.
`tests/` is excluded from exported builds.
