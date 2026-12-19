# Clásicos Mente Activa 2D

![Tech Stack](https://img.shields.io/badge/tech-Godot%204.8%20%7C%20typed%20GDScript-478cbf)
![Viewport](https://img.shields.io/badge/viewport-360x640%20portrait-blue)

Collection of mental agility minigames for adults (40+), focused on accessibility,
legibility and a frustration-free experience. The main implemented module is
**Sopa de Letras (Word Search)**, designed for portrait mobile view and aligned
with the specification and art direction docs.

- **Target viewport:** 360×640 (portrait, `canvas_items`, `expand`)
- **Stack:** standard Godot 4.8 · typed GDScript (branch `migration/gdscript-clean`)
- **Architecture:** autoload services (`Palette`, `SaveManager`, `ThemeManager`,
  `AudioManager`, `SceneManager`), runtime theme via `core/theme/style_factory.gd`,
  palette source in `autoloads/Palette.gd`
- **Source docs (SoT):** [`docs/spec.md`](docs/spec.md),
  [`docs/art_direction.md`](docs/art_direction.md),
  [`docs/audit_and_plan.md`](docs/audit_and_plan.md),
  [`docs/word_search/`](docs/word_search/)

## Folder Layout

| Path | Purpose |
|------|---------|
| `autoloads/` | Global autoload scripts (`Palette.gd`, `SceneManager.gd`) |
| `core/` | Persistence, audio, theme and shared UI foundations |
| `core/theme/` | Runtime style factory and theme builders |
| `core/ui/` | Shared UI foundations |
| `minigames/` | Per-game modules and data |
| `ui/` | Menu, selector, settings and stats screens |
| `scenes/boot/` | Startup scene area |
| `tests/` | Headless GDScript test runner and suites |
| `docs/` | Specifications, plans and visual references (ignored by Godot) |

## Quick Start

1. Open the project with standard **Godot 4.8**:
   `/home/helier/projects/Godot_v4.8-stable_linux.x86_64`
2. Run the main scene (portrait base **360×640**).
3. Keep all player-facing labels/messages in Spanish; keep `.md` documentation in English.

## Verification (clean branch V2)

```bash
GODOT_BIN=/home/helier/projects/Godot_v4.8-stable_linux.x86_64
"$GODOT_BIN" --headless --path . --check-only
"$GODOT_BIN" --headless --path . -s res://tests/run_tests.gd
```

Also run the zero-legacy-code `rg` gate from `docs/audit_and_plan.md` §4.2;
it must return no matches outside documentation and agent notes.

## Documentation

- [Architecture audit and migration plan](docs/audit_and_plan.md)
- [Global specification](docs/spec.md)
- [Global art direction](docs/art_direction.md)
- [Word Search documentation](docs/word_search/)
- [Tests](tests/README.md)

## License

MIT.
