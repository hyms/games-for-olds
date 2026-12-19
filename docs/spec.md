# General Specification — Clásicos Mente Activa 2D

> **Global product SDD.** Vision, cross-cutting requirements, persistence,
> accessibility, architecture and platform behavior for the clean branch
> `migration/gdscript-clean`.
>
> **Engine:** standard **Godot 4.8** · strictly typed **GDScript** (no `.NET`/Mono).
> Game-specific rules live in `docs/<game>/spec.md` (see
> [`docs/word_search/spec.md`](word_search/spec.md)).
>
> **Language rule:** `.md` docs are in English; every in-game label, menu,
> modal, button and gameplay string is in Spanish.

---

## 1. Product Vision

**Clásicos Mente Activa 2D** is a collection of classic mental agility minigames
for adults 40+, prioritizing users 60+ and people with low digital literacy.

**Value proposition:** familiar games, highly legible, no time punishment, no
mandatory registration or connection. The player can open the app, adjust
accessibility, choose a minigame and start playing in under 30 seconds.

---

## 2. Technical Architecture (Godot 4.8 · typed GDScript)

### 2.1 Principles

1. **Single Responsibility:** pure rules (`RefCounted`/`Resource`) do not know
   `Node`, `SceneTree` or `get_node`; UI scenes present and forward signals;
   `GameHost` owns orchestrations and services.
2. **Open/Closed:** difficulties and themes are data (`.tres` resources), and
   board placement uses configurable direction vectors rather than hardcoded
   level branches.
3. **Composition over inheritance:** scenes compose shared components instead
   of duplicating style/button/modal logic. `WordSearchMain` is the only
   minigame node directly extending `MinigameBase`.
4. **Strict typing:** explicit types on vars, parameters and returns;
   `Array[T]` collections; seeded `RandomNumberGenerator` for deterministic
   behavior and reference parity.
5. **Zero global mutable session state:** per-game state lives in
   `WordSearchRun`; `GameHost` clears references and pauses on exit.

### 2.2 Autoloads and Patterns

| Autoload | Responsibility |
|----------|----------------|
| `Palette` (`autoloads/Palette.gd`) | Sole color source: global tokens + Word Search `WS-*` scope + semantic helpers |
| `SaveManager` (`core/SaveManager.gd`) | JSON v1 persistence, settings, per-game stats, `register_result` |
| `ThemeManager` (`core/ThemeManager.gd`) | Runtime `Theme` from `style_factory.gd`, theme/text-size signals |
| `AudioManager` (`core/AudioManager.gd`) | BGM/SFX bus control |
| `SceneManager` (`autoloads/SceneManager.gd`) | Route navigation, transition curtain, pending game config handoff |

Patterns: **Factory** (`style_factory.gd`, `WordBank`), **Strategy**
(`WordSearchGenerator` with configurable directions), **Observer** (Godot
signals: `finished`, `paused_requested`, `action_selected`, `word_selected`),
**Data-driven resources** (`DifficultyConfig`, `WordSearchTheme`).

### 2.3 Minigame Contract and Container

- `core/minigame_base.gd` (`class_name MinigameBase extends Control`) defines:
  - signals `finished(result: Dictionary)`, `paused_requested()`,
    `back_requested()`
  - methods `setup(config: Dictionary) -> void`,
    `start_game() -> void`, `set_paused(active: bool) -> void`
- `finished` carries `game_id`, `level_id`, `won`, `time_seconds`, `score`,
  `progress` (plain data only; no nodes or Godot objects).
- Minigames emit; `GameHost` decides. Minigames never call `/root/...` services
  or host nodes.
- `GameHost` (`core/game_host.gd`, `scenes/game/GameHost.tscn`): entry
  (`setup` + `start_game`), real pause (`get_tree().paused = true` +
  `set_paused(true)` + `ResultModal` with `PROCESS_MODE_WHEN_PAUSED`), resume in
  reverse order, validated `SaveManager.register_result` + `save_to_file`,
  victory/defeat `ResultModal`, retry, and cleanup (`queue_free`, disconnect
  signals, clear refs, unpause, navigate via `SceneManager`).

### 2.4 Shared Visual Components

- `TopHud.tscn` — title, subtitle/difficulty, timer, counter, Back/Pause.
- `PixelButton.tscn` — single pixel button role system, minimum 56×56 targets.
- `ResultModal.tscn` — pause / victory / defeat modal via `setup()`, emits
  `action_selected(id)`.
- All color literals live only in `autoloads/Palette.gd`; `style_factory.gd`
  builds all `StyleBoxFlat` and the runtime `Theme`. See
  [`art_direction.md`](art_direction.md).

---

## 3. UI/UX and Accessibility (Pixel Art)

- **Viewport:** 360×640 portrait, `canvas_items`, `expand`, Nearest filtering.
- **Safe area:** root `MarginContainer` with top ≥ 32 px and side/bottom margins
  ≥ 8 px (scene base 12–16 px); no HUD/footer clipped at notches.
- **Touch targets:** ≥ 56×56 px logical for buttons in all text sizes.
- **Text sizes:** Normal 20 px, Large 24 px, Extra large 28 px; viewport and
  touch targets do not shrink.
- **Colors:** canonical tokens are implemented in `autoloads/Palette.gd` and
  documented in [`art_direction.md`](art_direction.md) §4. Word Search uses its
  additive warm `WS-*` scope (wood/cream/coral) from
  [`word_search/art_direction.md`](word_search/art_direction.md) §2.2. Cold
  surfaces (`Placa`, `HeaderBannerColor`, `Turquesa`) are not used inside Word
  Search.
- **Non-color cues:** selection/found/hint states always add border width or
  shape changes, not color alone.
- **Spanish UI:** every visible string is in Spanish. `.md` docs stay English.
- **No ads in gameplay:** the clean branch has no ad provider and Word Search
  has no ads or rewarded hints (3 fixed hints per game).

---

## 4. Repository Structure

```text
res://
├── autoloads/                      # Palette.gd, SceneManager.gd
├── core/                           # Services, theme factory, MinigameBase, GameHost, UI scripts
├── assets/                         # Fonts and icons
├── minigames/word_search/          # Pure rules, board/main scenes, data catalogs
├── resources/                      # Difficulties and theme word-bank resources
├── scenes/                         # Boot, GameHost and shared UI component scenes
├── ui/                             # Main menu, difficulty selector, stats, settings
├── tests/                          # Headless unit/parity runner, fixtures, integration smoke
├── docs/                           # SDD specs, plans, tests, art direction, references
└── README.md
```

---

## 5. Screens and Navigation

1. **Boot (`scenes/boot/Boot.tscn`)** — splash + progress, threaded preload of
   `MainMenu`, transition curtain owned by `SceneManager`.
2. **Main menu (`ui/main_menu/MainMenu.tscn`)** — Word Search card active;
   Tangram/Blocks locked with padlock + "Próximamente"; Stats, Settings, Quit.
3. **Difficulty selector (`ui/difficulty_selector/DifficultySelector.tscn`)** —
   four levels (Fácil 8×8/5, Medio 10×10/8, Difícil 12×12/12, Maestro 15×15/20);
   launches `GameHost` with the chosen `difficulty_id`.
4. **Game (`GameHost.tscn` + `WordSearchMain.tscn`)** — HUD, board, footer,
   hints, pause modal, victory/defeat modal; returns to menu or difficulty
   selector through `SceneManager`.
5. **Stats/Settings** — localized Spanish screens backed by `SaveManager` and
   `ThemeManager`.

---

## 6. Persistence and Stats

- Save file `user://save_data.json` (versioned v1, backup `.bak`, temp write +
  rename).
- Per-game stats: `CurrentLevelId`, `Plays`, `Wins`, `BestTimeSeconds`,
  `BestScore`.
- `register_result` increments plays/wins, updates best time/score and unlocks
  the next level after 20 wins in the current level (logged in Spanish).
- Save is written on every registered result/settings change.

---

## 7. Platform, Performance and Offline

- Portrait-only target, works fully offline, no network dependency.
- 15×15 board generation < 0.5 s; 60 fps target on low-end devices.
- Scene transitions and repeated game sessions must leave no paused tree,
  pending config or orphan nodes.
