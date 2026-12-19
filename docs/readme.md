# Documentation Index — Clásicos Mente Activa 2D

> Project docs index for the clean standard-Godot branch
> `migration/gdscript-clean`: **Godot 4.8 · typed GDScript**, no `.NET`/Mono.
> All `.md` docs are in English; all in-game UI and copy stay in Spanish.

## Stack and Architecture

- **Engine:** standard Godot 4.8, viewport 360×640 portrait (`canvas_items`,
  `expand`), Nearest texture filtering.
- **Language:** strictly typed GDScript (`RefCounted`/`Resource` pure rules,
  explicit types, `Array[T]`, seeded `RandomNumberGenerator`).
- **Autoloads:** `Palette`, `SaveManager`, `ThemeManager`, `AudioManager`,
  `SceneManager`.
- **Visual source of truth:** `autoloads/Palette.gd` owns every color literal;
  `core/theme/style_factory.gd` builds all `StyleBoxFlat` and the single runtime
  `Theme` via `ThemeManager`; scenes only use theme type variations.
- **Shared components:** `scenes/ui/components/TopHud.tscn`,
  `PixelButton.tscn`, `ResultModal.tscn`.
- **Minigame contract:** `core/minigame_base.gd` (`MinigameBase`) emits
  `finished(result: Dictionary)`, `paused_requested()` and `back_requested()`;
  `core/game_host.gd` + `scenes/game/GameHost.tscn` own real tree pause,
  `SaveManager.register_result`, `ResultModal`, retry and cleanup/navigation.
- **Word Search:** `minigames/word_search/` holds pure rules (`WordPath`,
  `DragSelection`, `WordSelection`, `WordSearchGenerator`, `HintSystem`,
  `ShuffleBagSystem`, `WordSearchRun`, catalogs) plus `WordSearchMain.gd/.tscn`
  and `WordSearchBoard.gd`.

## Repository Tree

```text
res://
├── autoloads/
│   ├── Palette.gd                  # Sole color source: global tokens + WS-* scope
│   └── SceneManager.gd             # Scene routing, transition curtain, game config handoff
├── core/
│   ├── minigame_base.gd            # MinigameBase contract
│   ├── game_host.gd                # GameHost: pause, save, modal, cleanup
│   ├── SaveManager.gd              # JSON persistence and per-game stats
│   ├── ThemeManager.gd             # Runtime Theme + text-size accessibility
│   ├── AudioManager.gd             # BGM/SFX buses
│   ├── Utils.gd                    # Seeded RNG helpers (pure)
│   ├── theme/style_factory.gd      # StyleBoxFlat and Theme factory
│   └── ui/{pixel_button,result_modal,top_hud}.gd
├── scenes/
│   ├── boot/Boot.tscn              # Splash/loading main scene
│   ├── game/GameHost.tscn
│   └── ui/components/{TopHud,PixelButton,ResultModal}.tscn
├── minigames/word_search/
│   ├── WordSearchMain.gd/.tscn     # extends MinigameBase; UI wiring
│   ├── WordSearchBoard.gd          # Board rendering, drag, hints, zoom
│   ├── WordPath.gd / DragSelection.gd / WordSelection.gd
│   ├── WordSearchGenerator.gd / WordPlacement.gd / GenerationResult.gd
│   ├── HintSystem.gd / ShuffleBagSystem.gd
│   ├── DifficultyCatalog.gd / DifficultyConfig.gd / WordSearchRun.gd
│   └── README.md
├── resources/
│   ├── difficulties/*.tres
│   └── themes/{WordBank.gd,WordSearchTheme.gd,themes/*.tres}
├── ui/
│   ├── main_menu/                  # MainMenu, GameCard
│   ├── difficulty_selector/        # DifficultySelector
│   ├── stats/                      # StatsScreen
│   └── settings/                   # SettingsScreen
├── tests/
│   ├── run_tests.gd                # Headless pure/parity runner
│   ├── unit/*Test.gd
│   ├── integration/GameHostLoopSmoke.gd
│   └── fixtures/step4_parity.json
├── docs/
│   ├── spec.md / plan.md / test.md / art_direction.md / readme.md
│   ├── audit_and_plan.md
│   ├── images/menu-main.jpeg       # Immutable reference assets
│   └── word_search/{spec,plan,test,art_direction}.md + images/*.jpeg
├── README.md
└── project.godot
```

## Verification Commands

```bash
GODOT_BIN=/home/helier/projects/Godot_v4.8-stable_linux.x86_64
"$GODOT_BIN" --headless --path . --check-only --quit
"$GODOT_BIN" --headless --path . -s res://tests/run_tests.gd
"$GODOT_BIN" --headless --path . -s res://tests/integration/GameHostLoopSmoke.gd
rg -n "\.cs|\.csproj|dotnet|C#" --glob '!docs/**' --glob '!.git/**' --glob '!.agents/**' .
```

## Canonical Docs

- [Audit and migration plan](audit_and_plan.md)
- [Global specification](spec.md)
- [Global plan](plan.md)
- [Global test plan](test.md)
- [Global art direction](art_direction.md)
- [Word Search spec](word_search/spec.md)
- [Word Search plan](word_search/plan.md)
- [Word Search tests](word_search/test.md)
- [Word Search art direction](word_search/art_direction.md)
- [Tests runner notes](../tests/README.md)
