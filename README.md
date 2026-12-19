# Clásicos Mente Activa 2D

![Tech Stack](https://img.shields.io/badge/tech-Godot%204.8%20%7C%20typed%20GDScript-478cbf)
![Viewport](https://img.shields.io/badge/viewport-360x640%20portrait-blue)

Collection of mental agility minigames for adults (40+), focused on accessibility,
legibility and a frustration-free experience. The implemented module is
**Sopa de Letras (Word Search)**. All player-facing UI and copy are strictly in
Spanish; `.md` documentation is in English.

- **Target viewport:** 360×640 portrait (`canvas_items`, `expand`)
- **Stack:** standard Godot 4.8 · typed GDScript (`migration/gdscript-clean`)
- **Architecture:** autoload services (`Palette`, `SaveManager`, `ThemeManager`,
  `AudioManager`, `SceneManager`); `MinigameBase` contract; `GameHost` container
  for pause, persistence, `ResultModal` and navigation; runtime theme built by
  `core/theme/style_factory.gd` from tokens in `autoloads/Palette.gd`
- **Word Search:** drag selection, 8/10/12/15 boards, 3 hints with 3 s full-word
  highlight, Spanish footer, 20-win progression, no ads
- **Source docs (SoT):** [`docs/spec.md`](docs/spec.md),
  [`docs/art_direction.md`](docs/art_direction.md),
  [`docs/audit_and_plan.md`](docs/audit_and_plan.md),
  [`docs/word_search/`](docs/word_search/)

## Folder Layout

| Path | Purpose |
|------|---------|
| `autoloads/` | Global autoload scripts (`Palette.gd`, `SceneManager.gd`) |
| `core/` | Persistence, audio, theme, shared UI, `minigame_base.gd`, `game_host.gd` |
| `core/theme/` | `style_factory.gd` runtime style factory and theme builder |
| `core/ui/` | `TopHud`, `PixelButton`, `ResultModal` scripts |
| `minigames/word_search/` | Word Search rules, board UI, main scene and data configs |
| `resources/` | Difficulty and theme `.tres` resources, `WordBank` |
| `ui/` | Main menu, difficulty selector, settings and stats screens |
| `scenes/` | Boot, shared components and `game/GameHost.tscn` |
| `tests/` | Headless GDScript unit/parity runner and integration smoke |
| `docs/` | Specifications, plans, art direction and visual references |

## Quick Start

1. Open the project with standard **Godot 4.8**:
   `/home/helier/projects/Godot_v4.8-stable_linux.x86_64`
2. Run the main scene (portrait base **360×640**).
3. Keep all in-game labels/messages in Spanish; keep `.md` docs in English.

## Verification (clean branch V2)

```bash
GODOT_BIN=/home/helier/projects/Godot_v4.8-stable_linux.x86_64
"$GODOT_BIN" --headless --path . --check-only --quit
"$GODOT_BIN" --headless --path . -s res://tests/run_tests.gd
"$GODOT_BIN" --headless --path . -s res://tests/integration/GameHostLoopSmoke.gd
```

Also run the zero-legacy-code `rg` gate documented in
[`docs/test.md`](docs/test.md) §1.3; it must return no matches outside
documentation and agent notes. The pure/parity runner currently passes `2307`
assertions; the 20-cycle `GameHostLoopSmoke` passes `591` checks with `0`
orphan nodes.

## Documentation

- [Architecture audit and migration plan](docs/audit_and_plan.md)
- [Global specification](docs/spec.md)
- [Global plan](docs/plan.md)
- [Global test plan](docs/test.md)
- [Global art direction](docs/art_direction.md)
- [Word Search documentation](docs/word_search/)
- [Tests](tests/README.md)

## License

MIT.
