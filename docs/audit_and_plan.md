# Audit and Migration Plan — Clásicos Mente Activa 2D

> **Working document for project resumption.**
> Covers C#/.NET 10 code audit, UI/modals, minigames, singletons, `plans`, `sdd`,
> `test.md`, `/docs`, and visual references, plus the typed-GDScript migration
> plan for standard Godot.
>
> **Audited base:** historical `main` · Godot 4.7.2 project (.NET 10 / Mono);
> this legacy stack is frozen as reference only and superseded by the clean
> branch target (D9).
> **Status:** audit complete; document consolidated (Phases 1–4 + Final); **Steps 0–7 complete**.
> **Baseline:** V1 historical C# reference on `main` — build `0 Warning(s), 0 Error(s)`; tests `122 passed / 0 failed / 122 total`. V2 clean branch `migration/gdscript-clean` has no `.NET` code and **Steps 3–7 complete**.
> **Godot binaries:** Mono `4.7.2` `/home/helier/Downloads/Godot_v4.7.2-stable_mono_linux_x86_64/Godot_v4.7.2-stable_mono_linux.x86_64` for `.NET` tests; standard `4.8` `/home/helier/projects/Godot_v4.8-stable_linux.x86_64` for GDScript `--check-only` / migration.
> **Active source of truth:** `docs/` + this document.
>
> **Language rule:** English applies only to this `.md` documentation/plan file.
> All in-game UI, menus, modals, buttons, labels, word-search content, and
> player-facing strings remain strictly in Spanish.

## Phase status

| Phase | Content | Status |
|-------|---------|--------|
| 1 | Startup loading screen root cause + core findings and backlog | [x] |
| 2 | Principles/architectures + .NET pure vs UI/Godot inventory + typed GDScript migration blueprint | [x] |
| 3 | Strict palette Singleton + off-palette mapping + `plans`/`sdd`/`test.md`/`docs` cross-check | [x] |
| 4 | Recommended skills + ordered implementation and verification steps | [x] |
| Final | Refinement, glossary, de-duplication, locked checklist, English translation | [x] |

## Glossary and canonical terms

| Canonical term | Meaning / use | Replaces |
|----------------|---------------|----------|
| `MinigameBase` | GDScript minigame base contract (`core/minigame_base.gd`) with `finished(result)`, `paused_requested()`, `setup()`, `start_game()`, `set_paused()` | current `BaseMinigame.cs` (C# historical context only) |
| `GameHost` | Container that instantiates the minigame, handles pause/save/result modal, and returns to menu | "Main", "container root" |
| `Palette.gd` | `Palette` autoload (`autoloads/Palette.gd`), sole color source of truth | `ThemeData`/`PixelStyles` as hex source |
| `ThemeManager` | Autoload building the single runtime `Theme` from `Palette` | themes with duplicated hex |
| `TopHud`, `PixelButton`, `ResultModal` | The 3 reusable pixel-art UI scenes | `BigButton`, `CompletionModal`, ad-hoc `%WinModal` |
| `migration/gdscript-clean` | Clean standard-Godot branch with no C#/.NET | hybrid project |
| `plans` | Active plans: `docs/plan.md` + `docs/word_search/plan.md` (no external plans archive exists) | — |
| `sdd` | Active SDD docs in `docs/` (`spec.md`, `plan.md`, `test.md`, `art_direction.md`) | — |
| `test.md` | `docs/test.md` and `docs/word_search/test.md` | — |
| `/docs` | Versioned project docs; `docs/images/` and `docs/<game>/images/` are immutable references | — |
| Step N | Locked checklist stages in §4.2/§4.3 | implementation "Phase N" |

---

## Phase 1 — Startup loading screen and core findings

### 1.1 Root cause: why no loading screen appears

**There is no loading screen in the project.** It is not a path or visibility
bug; the mechanism was never implemented. Evidence:

1. `project.godot` declares `application/run/main_scene="res://ui/main_menu/MainMenu.tscn"`.
   Godot instantiates `MainMenu` directly at startup.
2. `project.godot` has `boot_splash/show_image=false` and no `boot_splash/image`
   or `boot_splash/bg_color`: the boot splash is off.
3. Repo-wide search (`.cs`, `.tscn`, `.godot`, `.md`): no `Loading.tscn`,
   `Boot.tscn`, or loading autoload exists. The only load reference is
   `boot_splash/show_image=false`.
4. `autoloads/SceneManager.cs` → `GoTo()` calls synchronous
   `tree.ChangeSceneToFile(path)` after one `ProcessFrame`. No
   `ResourceLoader.load_threaded_request`, progress bar, or transition curtain.
5. `MainMenu._Ready()` does heavy main-thread work (icon `GD.Load`, button style
   construction, deferred carousel setup). On low-end Android the first frame
   can stall with no visual feedback because splash is off.

**Consequence:** cold start shows a blank/black screen until `MainMenu._Ready()`
finishes. No progress signal or scene transition exists.

**Proposed fix (details in §2.3.3 and Step 3):**
- Enable `boot_splash/show_image=true` with a pixel-art icon and `Palette.gd`
  background color (zero cost, covers native startup).
- Create `scenes/boot/Boot.tscn` as `main_scene`, preloading `MainMenu` with
  `ResourceLoader.load_threaded_request`, showing a minimal progress bar; then
  `ChangeSceneToPacked`.
- Add a reusable transition curtain in `SceneManager` for every `GoTo`, using
  the existing `SceneChanging`/`SceneChanged` signals.
- Immediate C# mitigation while migration is pending: enable boot splash and
  move `MainMenu._Ready()` loads to `_EnterTree`/preload or defer them.

**Related `SceneManager` bug:** `SceneChanged` fires after `ChangeSceneToFile`,
when the previous scene is already freed; origin-scene listeners no longer
exist. Only autoloads or the destination scene can usefully listen.

### 1.2 Build and test baseline

- `dotnet build ClasicosMenteActiva2D.sln --nologo -v q`: **OK, 0 Warning(s), 0 Error(s)**.
- `DOTNET_ROLL_FORWARD=Major GODOT_BIN=... dotnet test --no-build --nologo -v q`:
  **116 passed / 6 failed / 122 total** (9 s). Current failures:
  1. `PixelStylesTest.BordeLegibleSobreCadaFamiliaYSobreFondo`
  2. `PixelStylesTest.BordesDelTableroCumplenTresContraRellenoYFondo`
  3. `PixelStylesTest.CelebrationRedEsUnTokenAditivoDePixelArt`
  4. `ThemeManagerTest.CelebrationRedExisteEnLosTemasYEsAditivo`
  5. `WordSearchGeneratorExtraTest.GenerationResultExponeMetadatosYLecturas`
  6. `WordSearchZoomConfettiTest.ConfetiSoloEnVictoriaYModalTrasTrescientosMilisegundos`

  Visible causes: contrast `borde 477987ff vs arena = 2.47` (expected ≥ 3:1);
  color format `"#b45252"` vs `"b45252"`; stray-space text (`" Z"`); counter
  `'5'` vs `'4'`. Baseline is not green; parity work must fix/pin this first.

  **Resolved in Step 0:** all 6 failures fixed; V1 now reports **0 Warning(s),
  0 Error(s)** and **122 passed / 0 failed / 122 total**. Fixes: canonical
  `PixelStyles` border/tinta `#4E6077` and `Arena #B0C2CC` (contrast ≥ 3:1);
  hex assertions use `Color.ToHtml(false)` format without `#`; out-of-bounds
  `GenerationResult.ReadPath` returns empty; `WinModal` script property fixed in
  `WordSearchMain.tscn` so `CompletionModal` attaches and victory modal/confetti
  work.

### 1.3 Core findings and prioritized backlog

#### P0 — Blockers (all closed)

| ID | Area | Finding | Resolution | Status |
|----|------|---------|------------|--------|
| P0-1 | Startup | No loading screen or splash (§1.1) | `scenes/boot/Boot.tscn` + boot splash + threaded `MainMenu` preload; Step 7 boot smoke reached `MainMenu` cleanly | **Closed** (Step 3, verified Step 7) |
| P0-2 | Baseline | 6 failing V1 tests | Fixed in Step 0: canonical border/arena hex, hex format, out-of-bounds path, counter, modal script binding; V1 now `0 Warning(s), 0 Error(s)` and `122 passed / 0 failed / 122 total` | **Closed** (Step 0, re-verified Step 7) |
| P0-3 | Word Search | Drag selection incomplete and validation inoperative | `WordSearchMain` extends `MinigameBase`; drag/validation/hints/victory/save wired through `GameHost`; 20-cycle smoke passes `591` checks with `0` failures | **Closed** (Step 5, re-verified Step 7) |

#### P1 — Important (all closed)

| ID | Area | Finding | Resolution | Status |
|----|------|---------|------------|--------|
| P1-1 | Pause modal | Pause did not stop tree; gameplay kept processing | `GameHost` uses real `get_tree().paused`, `MinigameBase.set_paused(true)` and `paused_requested`; pause modal runs `PROCESS_MODE_WHEN_PAUSED`; smoke verifies paused/resumed tree | **Closed** (Step 5, verified Step 7) |
| P1-2 | Result modal | Ambiguous `%WinModal`/`CompletionModal` contract | Unified shared `ResultModal` with `action_selected(id)`; pause/victory/defeat flows verified by smoke | **Closed** (Steps 3/5, verified Step 7) |
| P1-3 | Signals | No `finished`/`paused_requested` contract; direct node-path coupling | `MinigameBase` defines `finished(result: Dictionary)`, `paused_requested()`, `setup`, `start_game`, `set_paused`; `WordSearchMain` emits only | **Closed** (Step 5, verified Step 7) |
| P1-4 | Theme | `ThemeData` ignored; `dark_contrast` did not change runtime theme | `ThemeManager` builds and applies the runtime `Theme` from `Palette.gd` + `style_factory.gd`; Step 7 smoke persisted `dark_contrast` and `large` text size | **Closed** (Steps 1/3, verified Step 7) |
| P1-5 | Leaks | Theme event subscription retained freed nodes | `ThemeManager` clears root theme in `_exit_tree`; `GameHost` disconnects minigame/modal signals and cleans up; 20-cycle smoke reports `orphans_baseline=0 orphans_max=0` | **Closed** (Steps 3/5, verified Step 7) |
| P1-6 | Palette | Duplicated palette/style literals and ad-hoc `StyleBoxFlat` | `Palette.gd` is sole color source; `style_factory.gd` builds all boxes/theme; grep finds zero color literals outside `Palette.gd` | **Closed** (Step 1, verified Step 7) |
| P1-7 | Menu UI | Duplicate `ApplyVisuals()` call in menu startup | Rebuilt `MainMenu.gd` calls `_configure_cards` once; no duplicate visual setup | **Closed** (Step 3, verified Step 7) |
| P1-8 | Menu UI | Tangram/Blocks cards navigable but unimplemented | Cards are `disabled`, show padlock + `Próximamente`, and are skipped by focus navigation; Step 7 smoke checks both disabled | **Closed** (Step 3, verified Step 7) |
| P1-9 | Accessibility | 48 px height on Stats/Settings controls | All actionable buttons use `PixelButton` ≥ 56×56 and explicit `custom_minimum_size.y >= 56`; Step 7 smoke checks Stats/Settings targets | **Closed** (Step 3, verified Step 7) |
| P1-10 | Components | Duplicated component layers (`BigButton`, legacy cells/buttons) | Single component set (`TopHud`, `PixelButton`, `ResultModal` + theme variations); legacy files/classes removed | **Closed** (Steps 2/3, verified Step 7) |
| P1-11 | Menu UI | Icon loads unguarded; broken path could be silent null | All referenced `assets/icons/*.png` exist and load in headless boot/menu; resource-path audit reports `0` missing `res://` references | **Closed** (Step 3, verified Step 7) |

#### P2 — Improvements

| ID | Area | Finding | Action |
|----|------|---------|--------|
| P2-1 | Transitions | No fade/curtain between scenes (plan 3.6 pending) | Integrate in `SceneManager` |
| P2-2 | Settings | `SettingsMenu` only `GD.Print`s on text/theme change; no visible persistence | Wire to `SaveManager`/`ThemeManager` |
| P2-3 | Stats | `StatsScreen` no no-op banner or reset confirmation verified in code | Check against `docs/test.md` STAT-01..07 |
| P2-4 | Tests | `tests/` depends on C# GdUnit4Net; migration needs headless equivalent | Headless GDScript runner (§2.3.4, Step 4) |
| P2-5 | Code | XML comments mention nonexistent `.gd` equivalents (`PixelStyles.gd`, `SceneManager.gd`) | Clean up during migration |
| P2-6 | Menu | `MainMenu._Process` compensates scroll every frame even with no change | Optional micro-optimization |

### 1.4 Phase 1 closure summary

- Loading screen: absent by current design (direct main scene + splash off +
  synchronous `ChangeSceneToFile`). Needs boot splash + `scenes/boot/Boot.tscn`.
- Build green (0 W / 0 E); 6 pre-existing test failures.
- P0/P1/P2 backlog logged above; C# base has contract debt (modals, signals,
  pause, theme, palette duplication) resolved by `MinigameBase` + `GameHost` +
  `Palette.gd` on `migration/gdscript-clean` (Steps 1–5).

---

## Phase 2 — Principles, architectures, and typed GDScript migration blueprint

### 2.1 Principles and architectures inventory

Visual references audited: `docs/images/menu-main.jpeg` (768×1365),
`docs/word_search/images/wathersoup.jpeg` (768×1366),
`docs/word_search/images/sub-manu.jpeg` (768×1366), and
`docs/word_search/images/modals.jpeg` (768×1365). All are 360×640 mockups
scaled ~2.13×, crisp pixel art with no antialiasing.

#### Principles

| Principle | Applied in | Violated / missing in | Evidence |
|-----------|------------|-----------------------|----------|
| **SRP** | `ThemeData` (data), `PixelStyles`/`PixelReliefPainter` (visual factory), `CompletionModal` (modal only), `SaveManager` (persistence) | `BaseMinigame` mixes presentation, clock, modals, services, `%` node lookup; `MainMenu` mixes carousel, styling, routing, `_Process`; `WordSearchMain` (447 lines) orchestrates HUD, board, input, hints, victory | `BaseMinigame.cs:15-178`, `MainMenu.cs:36-109`, `WordSearchMain.cs` |
| **DRY** | Tokens nominally centralized in `PixelStyles`/`ThemeData` | Palette duplicated in `ThemeManager.ClassicTheme()`/`DarkContrastTheme()`; two button systems (`scenes/ui/components/PixelButton.cs` and `ui/components/BigButton.*`); `MainMenu.ApplyVisuals()` twice; `WS-*` colors repeated in docs and code | `ThemeManager.cs:60-120`, `MainMenu.cs:82,92` |
| **KISS** | Small pure rules (`WordPath`, `DragSelection`, `HintSystem`) | `BaseMinigame` with 20+ `GetNodeOrNull("%...")` and `WinModal`/`CompletionModal`/`WinModalPublic`; `CompletionModal` with callbacks + enum + overlapping signals | `BaseMinigame.cs:57-68`, `CompletionModal.cs:15-45` |
| **YAGNI** | — | `AdManager` no-op and `SafeAreaManager` before product value; test-only `WinModalPublic`; `scenes/ui/components/*` duplicates `ui/components/*` | `AdManager.cs`, `BaseMinigame.cs:33` |
| **SOLID · S** | See SRP | See SRP | — |
| **SOLID · O** | Minigames as independent scenes | `CompletionModal.CompletionState` requires switch edits for new states; `BaseMinigame` forces Word Search labels (`DifficultyLabel`, `WordsCounter`) onto Tangram/Blocks | `CompletionModal.cs:24`, `BaseMinigame.cs:21-25` |
| **SOLID · L** | `BigButton : PixelButton`, `GameCard : PixelButton`, `WordCell : PixelCell` | `WordSearchMain : BaseMinigame` only satisfies contract with exact Word Search node tree; base not substitutable without dummy nodes | `BaseMinigame.cs:57-68` |
| **SOLID · I** | Small implicit core-service interfaces | Fat base: every minigame inherits pause, clock, win modal, word counter even if unused | `BaseMinigame.cs` |
| **SOLID · D** | `SceneManager` decouples navigation | Concrete path dependencies: `GetNode<SceneManager>("/root/SceneManager")`, `GetNodeOrNull("%BtnBack")`; static global state `WordSearchSession` | `BaseMinigame.cs:53-55`, `WordSearchSession.cs:21-45` |

#### Patterns and architectures

| Pattern | Where it exists | Status / risk |
|---------|-----------------|---------------|
| **Singleton** | Autoloads `SceneManager`, `SaveManager`, `ThemeManager`, `AudioManager`, `AdManager` | Correct as services; `WordSearchSession` is a de-facto static singleton (state across scenes/tests, hard to reset) |
| **Factory** | `PixelStyles`, `PixelButtonStyle`, `PixelCellStyle` (styleboxes), `DifficultyCatalog` | Good for styles; missing single scene-component factory (`PixelButton`, `TopHud`, `ResultModal`) |
| **Strategy** | One minigame = one scene; `CompletionState`; service managers | `CompletionState` via enum/switch, not injectable strategy; minigames coupled to `BaseMinigame` |
| **Composition** | `PixelReliefPainter` + `PixelStyles` compose `StyleBoxFlat`; scenes compose `BigButton`/`GameCard` | Inheritance dominates `BaseMinigame`; no composed reusable HUD/modal |
| **Clean / DDD** | Word Search rules relatively isolated (`WordSearchGenerator`, `WordPath`, `DragSelection`, `WordSelection`, `HintSystem`, `DifficultyCatalog`) | Blurred boundary: sit alongside UI in `minigames/word_search/`; `SaveManager` mixes storage with stats domain; `WordSelection` depends on static state |

**Visual references vs code:** mockups (`menu-main`, `sub-manu`, `wathersoup`,
`modals`) fix 360×640 base, hard 2–3 px borders, offset shadow, pixel fonts, no
antialiasing. Code is close in Word Search (`PixelStyles`), but menu/settings
still mix ad-hoc styles (`ApplyWarmButtonStyle`) and `Darkened()` hover/pressed
states not present in references.

### 2.2 .NET inventory: pure rules vs UI/Godot

#### Pure logic / domain (port to GDScript first)

| File | Role | Godot dependencies |
|------|------|--------------------|
| `minigames/word_search/WordPath.cs` | Directions, steps, straight-path building | `Vector2I` |
| `minigames/word_search/DragSelection.cs` | Drag selection state machine and snap | `Vector2I` |
| `minigames/word_search/WordSelection.cs` | Theme/word picking | — |
| `minigames/word_search/WordSearchGenerator.cs` | Grid generation, placement, path reading | `Vector2I`, `char[,]` |
| `minigames/word_search/HintSystem.cs` | Pending hint selection | — |
| `minigames/word_search/ShuffleBagSystem.cs` | Persistable random bag | `RefCounted`, `Dictionary` |
| `minigames/word_search/DifficultyConfig.cs` + `DifficultyCatalog.cs` | Difficulty data and catalog | `Resource` |
| `minigames/word_search/BoardInputHandler.cs` | Event/point-to-cell translation | `Vector2I` (check node touch) |
| `core/ThemeData.cs`, `core/Constants.cs`, `core/Utils.cs` | Tokens, paths, helpers | `Color`, `Vector2` |
| `core/ui/PixelStyles.cs`, `PixelCellStyle.cs`, `PixelButtonStyle.cs`, `PixelReliefPainter.cs` | Visual factory / contrast | `Color`, `StyleBoxFlat` |
| `core/AppJsonContext.cs` | JSON serialization | `System.Text.Json` (removed; native `JSON`) |

#### UI / scenes / Godot nodes

| File | Role |
|------|------|
| `autoloads/SceneManager.cs` | Navigation and services |
| `core/SaveManager.cs`, `ThemeManager.cs`, `AudioManager.cs`, `AdManager.cs`, `SafeAreaManager.cs` | Autoloads/services |
| `core/BaseMinigame.cs`, `SettingsMenu.cs`, `core/ui/CompletionModal.cs`, `PixelConfettiEmitter.cs` | Game base and widgets |
| `minigames/word_search/WordSearchMain.cs` + `.tscn`, `WordSearchHud.cs`, `WordsPanel.cs`, `WordCell.cs`, `WordGridContainer.cs`, `WordTraceOverlay.cs`, `WordSearchVisuals.cs`, `WordSearchSession.cs` | Scene, HUD, board, session |
| `ui/main_menu/*`, `ui/difficulty_selector/*`, `ui/settings/*`, `ui/stats/*`, `ui/components/BigButton.*` | Screens and button |
| `scenes/ui/components/PixelButton.cs`, `PixelCell.cs` | Duplicated components to consolidate |
| `core/AccessibleTheme.tres`, `*.tscn`, `assets/fonts/*`, `assets/icons/*` | Visual assets |

### 2.3 .NET -> typed GDScript migration blueprint

#### 2.3.1 Branch and standard Godot project strategy (no .NET)

1. Freeze C# `main` as behavior/test reference.
2. Create clean branch `migration/gdscript-clean` (or orphan branch) with
   standard Godot project: no `ClasicosMenteActiva2D.csproj`/`.sln`, no
   `gdunit4_testadapter_v5/`, no `[dotnet]` in `project.godot`, no `"C#"` in
   `config/features`, `.gd` autoloads, export presets without Mono template.
3. Target structure: `autoloads/`, `core/` (`theme/`, `ui/`),
   `minigames/<game>/`, `ui/<screen>/`, `tests/` (headless GDScript runner), `docs/`.
4. Do not migrate file-by-file inside the C# project: rebuild the Godot layer
   on the clean branch and port pure rules with verified parity. Final APK must
   require no .NET runtime or Mono templates.
5. Closure criterion: `grep -r "\.cs\|\.csproj\|dotnet"` returns nothing in
   branch code/config; Android/web/desktop export with standard templates.

#### 2.3.2 Single minigame contract (`core/minigame_base.gd`)

`class_name MinigameBase extends Control` (Control base for anchors,
`canvas_items`, mobile UI; internal board may be `Control` or `Node2D`).

```gdscript
class_name MinigameBase
extends Control

signal finished(result: Dictionary)
signal paused_requested()

func setup(config: Dictionary) -> void:
    # config: game_id, level_id, difficulty_id, save_data, theme_id, seed...
    pass

func start_game() -> void:
    pass

func set_paused(active: bool) -> void:
    # freeze logic/input; does NOT pause the tree itself
    pass
```

Contract rules:
- Minigame **emits**; container decides (real pause, save, navigation, result modal).
- `finished` carries `result` with `game_id`, `level_id`, `won`,
  `time_seconds`, `score`, `progress` (no nodes or Godot types in dictionary).
- `paused_requested()` emitted by pause/system-back button; host calls
  `set_paused(true)` and shows the modal.
- Base exposes `GameConfig` injected via `setup`; no mandatory
  `GetNode("/root/...")` or `%Node` outside the minigame itself.
- No mutable static state between games (remove `WordSearchSession` singleton;
  instantiate `WordSearchRun` per game).

#### 2.3.3 Frozen pixel-art visual guide

Design base: **360×640**, `canvas_items`, `expand`, portrait; references
`docs/images/menu-main.jpeg` and
`docs/word_search/images/{wathersoup,sub-manu,modals}.jpeg` are the same layout
at ~2.13×; do not reinterpret proportions.

- **Filter:** global `Nearest` (`rendering/textures/canvas_textures/default_texture_filter=0`)
  and explicit on every `CanvasItem`; no mipmaps where inapplicable;
  `anti_aliasing = false`.
- **Geometry:** hard borders, hard relief, offset shadow, stepped pixel-grid
  corners (integer grid-aligned stairs, 6 px/2 px on shared buttons/plaques, as
  in the reference cards/buttons). Smooth or fractional curves are disallowed.
  Integer scaling for sprites/icons.
- **Typography:** one `Theme` with `default_font`; role variations:
  `PressStart2P` (titles), `VCR_OSD_Mono` (HUD/counters/buttons),
  `PixelOperator` (cells/lists), `AtkinsonHyperlegible` (help/settings).
- **Palette:** single tokens from `Palette.gd` (§3.1); minigames reference token
  names, never hex. `WS-*` is a documented local extension; rest uses global matrix.
- **Single Theme:** `ThemeManager` builds the one runtime `Theme`
  (`build_theme(theme_id, scope)`) with type variations for `TopHud`,
  `PixelButton`, `ResultModal`, `PixelCell`; `.tres` files provide fonts and
  constants only, never colors. No ad-hoc `AddThemeStyleboxOverride` per screen
  except local overrides justified in the art guide.
- **Safe area:** minimum panel insets; logical touch targets ≥ 56×56 px; states
  not color-only (border/icon/shape).
- **3 reusable scenes:**
  1. `TopHud.tscn`: title, subtitle/difficulty, timer, counter, Back and Pause
     buttons; slots exposed via signals.
  2. `PixelButton.tscn`: single button with normal/hover/pressed/focus/disabled
     states via Theme; replaces duplicate `BigButton` and `PixelButton`.
  3. `ResultModal.tscn`: frame + backdrop, victory/defeat/pause state via
     variant or `setup()`, metrics, actions; replaces `CompletionModal` +
     ad-hoc `WinModal`/`PauseModal`. Emits `action_selected(id)`.
- **Base screens:** carousel menu, difficulty selector, stats, and settings use
  the same 3 pieces + Theme. All labels/copy remain in Spanish.

#### 2.3.4 Port pure rules first (typed GDScript)

Order: `WordPath` -> `DragSelection` -> `WordSelection` -> `WordSearchGenerator`
-> `HintSystem` -> `ShuffleBagSystem` -> `DifficultyCatalog/Config` ->
remove session statics.

Mandatory style:
```gdscript
var grid: Array[String] = []
var found_words: Array[String] = []

func check_word(word: String) -> bool:
    return word in found_words

func build_path(start: Vector2i, end: Vector2i) -> Array[Vector2i]:
    var path: Array[Vector2i] = []
    return path
```
- Explicit types on variables, parameters, returns; `Array[T]` and
  `Dictionary` typed by convention; seeded `RandomNumberGenerator` for
  deterministic `.NET` parity.
- No `get_node` in pure rules; no `Node`/`SceneTree`; only `RefCounted`/resources.
- **Parity:** port C# `tests/unit` vectors (seeded generator, `WordPath`,
  `DragSelection`, `HintSystem`, `ShuffleBag`, difficulty catalog) to a headless
  GDScript runner exiting non-zero on failure. Compare outputs against C#
  baseline before touching UI. Minimum coverage: same grid/coordinates for same seeds.

#### 2.3.5 Main container wiring (`GameHost`)

`GameHost` (root or container scene):
1. **Entry:** instantiate minigame from scene, call
   `setup({game_id, level_id, difficulty_id, stats, seed})` then `start_game()`.
2. **Pause:** connect `paused_requested` -> `get_tree().paused = true`,
   `minigame.set_paused(true)`, show `ResultModal` pause variant with
   `process_mode = PROCESS_MODE_WHEN_PAUSED`; resume reverses order.
3. **Save:** connect `finished(result)` -> validate -> `SaveManager.register_result(...)`
   -> persist -> show `ResultModal` victory/defeat -> per action: retry
   (new `setup`+`start_game`) or return to menu.
4. **Return to menu:** `queue_free()` minigame, disconnect signals, restore
   `get_tree().paused = false`, clear references/session state, navigate via
   `SceneManager`. Criterion: zero residual state between games (no statics,
   timers, or autoload connections).

#### 2.3.6 1-page minigame spec standard

Before coding any minigame, `docs/<game>/spec.md` must fit one page with:
1. **Goal** (1–2 sentences) and non-goals.
2. **Max board** (rows×columns, minimum touch cell, measurements at 360×640).
3. **Touch controls** (allowed gestures, selection, zoom, targets ≥ 56×56).
4. **Win/loss condition** and pause/time rules.
5. **Difficulties** (table: id, grid, words/pieces, hints).
6. **Scoring and progression** (formula, save key, unlocks).
7. **UI/states** (HUD, modals, visual refs in `docs/<game>/images`).
8. **Accessibility and acceptance tests** (contrast, scalable text, test IDs).

---

## Phase 3 — Strict palette, reference mapping, and documentation cross-check

### 3.1 Chosen palette and Singleton as single source of truth

**Chosen palette (frozen):** global matrix in `docs/art_direction.md` §4
(`Fondo #FFFFFF`, `PlacaHeader/Arena-header #A0BFC7`, `Borde/Tinta #4E6077`,
`Arena #B0C2CC`, `CellIdle #EBF2F5`, `Celda #FFFCFB`, `Placa #EFEFEE`,
`TextDark #101010`, `TextLight #FFFFFF`, `Turquesa #099C92`, `Cian #08D0DF`,
`Amarillo #FDC109`, `CeldaSeleccion #6095FB`, `Trazo #2B56B8`,
`EncontradaBorde #06706A`, `PistaAcento #F9881E`, `PistaBorde #8A4600`,
`Sombra #8A9AAA`, `CelebrationRed #B45252`, `CreamYellow #EDE19E`)
**+ Word Search local extension `WS-*`** from
`docs/word_search/art_direction.md` §2.2 (`WS-Fondo/Madera #A17A5B`,
`WS-MaderaBorde #3A2A1E`, `WS-MaderaSombra #2E1D12`, `WS-Crema #EDE19E`,
`WS-CremaBorde #C4B476`, `WS-CremaSuave #F1EFE2`, `WS-Celda #F1EDE1`,
`WS-CeldaBorde #A17A5B`, `WS-Acento #FD6D52`, `WS-EncontradoBorde #8E3B33`,
`WS-CeldaAviso #B07259`, `WS-CianTitulo #65B9C4`, `WS-Tachado #9B4E48`).

Duplicates (`CreamYellow` = `WS-Crema` = `#EDE19E`,
`WS-Fondo` = `WS-CeldaBorde` = `#A17A5B`) are **token aliases**, not new colors.
No hex outside this list is allowed.

**Singleton `Palette.gd` design (`autoloads/Palette.gd`, autoload `Palette`):**
- Only project file containing color literals: `const TOKENS: Dictionary`
  (`StringName -> Color`) for global tokens and `const SCOPES: Dictionary`
  (`"word_search" -> { WS-* }`), plus
  `func color(token: StringName, scope := "") -> Color`
  and semantic aliases (`func found_color(theme_id, scope)`); no `Color("#...")`
  in any other script, scene, or `.tres`.
- **Dynamic themes:** `ThemeManager` requests colors from `Palette` and builds
  the single runtime `Theme` (`build_theme(theme_id, scope)`), assigned to
  `get_tree().root.theme`; theme `.tres` files contain fonts, sizes, and
  constants only, never colors.
- **CI/lint-verifiable bans:**
  - `*.gd`: no `Color(`, `Color.from_string`, `Color.html`, `#rrggbb` outside `autoloads/Palette.gd`.
  - `*.tscn`/`*.tres`: no `modulate`, `self_modulate`, `color`, `bg_color`,
    `font_color`, `border_color` literal properties; only `Theme` type-variation overrides.
  - `StyleBoxFlat` only created in `core/theme/style_factory.gd` (replaces
    `PixelStyles`, `PixelButtonStyle`, `PixelCellStyle`, `PixelReliefPainter`).
  - Documented exception: `modal_backdrop` may use `WS-MaderaSombra` with
    alpha approved by `Palette`; cells/panels always alpha 1.0.
- **Current drift normalization:** `PixelStyles.Borde/Tinta` uses `#477987`
  vs canonical `#4E6077`; `Arena #A0BFC7` vs `#B0C2CC`; contrast failure
  `477987ff vs arena = 2.47` disappears on adopting `#4E6077`.
  `ThemeManager.ClassicTheme()/DarkContrastTheme()` stop duplicating hex and
  resolve tokens from `Palette`.

### 3.2 Off-palette color mapping from visual references

24-color quantization sample of the 4 JPEG 768×13xx images. Hex values are
cluster centers with JPEG/antialias noise, not exact samples; map to closest
token (RGB distance) and ban the source hex.

| Reference | Off-palette hex (cluster) | Closest palette token | Normalization note |
|-----------|---------------------------|-----------------------|--------------------|
| `docs/images/menu-main.jpeg` | `#a07858`, `#9e7657`, `#a07856`, `#a07860`, `#a48056` | `WS-Fondo #A17A5B` | JPEG variants of wood background |
| | `#5c422d`, `#433123`, `#564638`, `#613f2c`, `#624430` | `WS-MaderaBorde #3A2A1E` | Card borders/shadows; use token, not variants |
| | `#2b1a10` | `WS-MaderaSombra #2E1D12` | Hard shadow |
| | `#ebdd9b`, `#ebdd99`, `#efe2ad`, `#e2c69a`, `#edda9e` | `WS-Crema / CreamYellow #EDE19E` | Cream plate/band |
| | `#bd996e` | `WS-CremaBorde #C4B476` | Plate border |
| | `#955837`, `#835f48`, `#908672` | `WS-Tachado #9B4E48` / `WS-Fondo #A17A5B` | Blends/JPEG; normalize to `WS-Tachado` or `WS-Fondo` |
| | `#c3cbc7` | `Arena #B0C2CC` | Blue-gray secondary buttons; do not use `#c3cbc7` |
| | `#0c0905` | `TextDark #101010` | Text/black |
| | `#b1785b`, `#ad694b` | `WS-CeldaAviso #B07259` | Muted wood accent |
| `docs/word_search/images/wathersoup.jpeg` | `#a17a5b`, `#9e795b`, `#a57c5c`, `#a57759`, `#a4795a`, `#a77a5b` | `WS-Fondo #A17A5B` | Exact background + noise |
| | `#f1ede1`, `#f1ede2`, `#f0edde`, `#f2eedf`, `#f0eee0`, `#efead6`, `#f4eddc`, `#f5e8d2` | `WS-Celda #F1EDE1` | Idle cell fill |
| | `#f2efe1`, `#f7f3e6` | `WS-CremaSuave #F1EFE2` | Plates/HUD |
| | `#e26851` | `WS-Acento #FD6D52` | Found/selection coral |
| | `#ece2b1` | `WS-Crema / CreamYellow #EDE19E` | Difficulty band |
| | `#c8c7b4`, `#c29a7e` | `WS-CremaBorde #C4B476` | Frame/border |
| | `#8d8e7e` | `WS-CremaBorde #C4B476` | Desaturated shadow/border |
| | `#3d2d23` | `WS-MaderaBorde #3A2A1E` | Dark border |
| | `#010100` | `TextDark #101010` | Text black |
| `docs/word_search/images/sub-manu.jpeg` | `#8f6a50`, `#8f6b4e`, `#906a4e`, `#926b4f`, `#8e694d`, `#906b51`, `#987258`, `#906a57`, `#8b6a4f`, `#9a6a51`, `#8f6a52`, `#906a4c`, `#8f6a47`, `#92694e` | `WS-Fondo #A17A5B` | Wood background darkened by shadow; use token |
| | `#4b3a2e`, `#503e31`, `#614a3c`, `#6f503f` | `WS-MaderaBorde #3A2A1E` | Locked card fills |
| | `#322116` | `WS-MaderaSombra #2E1D12` | Shadow |
| | `#785843`, `#88664d` | `WS-Tachado #9B4E48` / `WS-MaderaBorde` | Normalize to `WS-MaderaBorde` |
| | `#f5d3b5` | `WS-Crema #EDE19E` | Warm cream plate |
| | `#e09d7e` | `WS-CremaBorde #C4B476` (numeric) / `WS-Acento #FD6D52` (semantic) | Active card: use `WS-Acento` for accent and `WS-CremaSuave` inner fill |
| `docs/word_search/images/modals.jpeg` | `#92674c`, `#927055`, `#857058`, `#a17154`, `#a79280`, `#928879` | `WS-Fondo #A17A5B` / `WS-MaderaBorde` | Background behind backdrop |
| | `#948c7e`, `#8a8578`, `#8e8c7f`, `#645c4d` | `WS-MaderaBorde #3A2A1E` | Gray-brown backdrop/overlay; `modal_backdrop` token |
| | `#4f3926`, `#59412d`, `#583b28`, `#432f20`, `#473b2f` | `WS-MaderaBorde #3A2A1E` | Card frame |
| | `#211a12`, `#252822`, `#1c150c`, `#030201`, `#100603`, `#1c0d07` | `TextDark #101010` / `WS-MaderaSombra #2E1D12` | Dark text and shadow |
| | `#9d4036`, `#743b2b` | `WS-EncontradoBorde #8E3B33` | Exit button / accent border |
| | `#d1cbb2` | `WS-Crema #EDE19E` | Light plate |
| `docs/spec.md` §3 (doc, not image) | `#6C95A1` | `Borde/Subheader #477987` (historical; canonical `#4E6077`) | Not in palette; remove from spec |
| `docs/spec.md` §3 (doc) | `#477987` vs canonical `#4E6077` | `Borde/Tinta #4E6077` | Unify code and docs on `#4E6077` |

Rule: token name (not hex) is the contract. Any new color requires explicit
approval in `docs/art_direction.md` §4 and an entry in `Palette.TOKENS`; never
copy reference colors literally.

### 3.3 `plans` / SDD / `test.md` / code cross-check

All items below were resolved during Steps 0–5 and documentation was synced in
Step 6. Historical drift is retained for traceability only.

| Source | Historical drift / contradiction | Resolution |
|--------|----------------------------------|------------|
| `docs/plan.md` D7/D8 | Legacy baseline froze a different stack; GDScript migration contradicted D7/D8 | **Resolved:** D7/D8 marked historical; D9 active typed GDScript on standard Godot 4.8 |
| `docs/plan.md` Phase 3 | Said "`SceneManager` remains the only autoload", while `project.godot` registers five | **Resolved:** aligned with five active GDScript autoloads (`Palette`, `SaveManager`, `ThemeManager`, `AudioManager`, `SceneManager`) |
| `docs/plan.md` checklist | Several `[ ]` items already implemented in code | **Resolved:** checklist reconciled against code/tests with real `[x]`/`[ ]` states |
| `docs/spec.md` §2/§4 | Mentioned legacy `.cs`/`GameManager`, `PixelBanner`, `scenes/minigames`, `docs/minigames/<game>/` | **Resolved:** rewritten to typed GDScript, real tree and `docs/<game>/` |
| `docs/spec.md` §3 vs `docs/art_direction.md` | Old cold palette hexes without `WS-*` or current tokens | **Resolved:** spec references global palette matrix + additive `WS-*` scope without duplicate stale hexes |
| `docs/word_search/spec.md` §2 | Listed cold turquoise palette and old component names | **Resolved:** warm/wood/cream/coral `WS-*` scope, `Palette.gd`/`style_factory.gd`, `ResultModal`, `MinigameBase`/`GameHost` |
| `docs/word_search/spec.md` §4.2 | Hint rule conflicted between 1.5 s first-letter blink and 3 s word highlight | **Resolved (locked):** 3 hints per game, full pending word highlighted for 3 s with 3 px non-color border |
| `docs/word_search/spec.md` §4.3 vs code | Listed legacy `PixelConfettiEmitter`/`LevelCompleteModal` | **Resolved:** no confetti in current UI; victory/defeat/pause handled by shared `ResultModal` through `GameHost` |
| `docs/word_search/plan.md` | Old status/version, legacy stack, stale `docs/word_search/wathersoup.jpeg` path | **Resolved:** current status, typed GDScript stack, `images/` links, real checkboxes |
| `docs/word_search/test.md` | Listed nonexistent legacy test files, duplicate sections, cold accent hexes | **Resolved:** rewritten as headless GDScript test matrix with current IDs/tokens and commands |
| `docs/test.md` | Tied to legacy test framework/CLI and lacked startup/parity coverage | **Resolved:** headless `tests/run_tests.gd` + `GameHostLoopSmoke.gd`, parse gate, parity and baseline history |
| `docs/readme.md` | Legacy stack/tree, ghost files, `plan_audit.md`, `dotnet` command | **Resolved:** synced stack/tree, verification commands and links; `plan_audit.md` links removed |
| `README.md` (root) | Legacy stack/structure and incomplete verification commands | **Resolved:** synced with `docs/readme.md`, including smoke and zero-`.NET` gate |
| `docs/word_search/art_direction.md` | Linked missing `plan_audit.md`, stale image paths, legacy implementation names | **Resolved:** `images/` links, `Palette.gd`/`style_factory.gd` implementation, real `TopHud`/`BoardFrame`/`WordsPanel`/`ResultModal` nodes |
| Code vs docs palette | Legacy styles used differing border/arena hexes and duplicated literals | **Resolved in Step 1:** canonical `autoloads/Palette.gd` (global + `WS-*`), sole literals, contrast helpers/checks |

### 3.4 `/docs` update assessment — completed in Step 6

**Yes, `/docs` needed updating** after the audit. The table below records the
Step 6 resolution; all listed Markdown files are now in English and aligned to
standard Godot 4.8 typed GDScript, `MinigameBase`, `GameHost`, `Palette.gd`,
`style_factory.gd`, `TopHud`, `PixelButton`, `ResultModal`, the 3 s hint rule
and `WS-*` tokens.

| File | Updated? | Synced result |
|------|----------|---------------|
| `docs/spec.md` | [x] | Standard Godot 4.8 typed GDScript, real tree, palette by reference, `MinigameBase`/`GameHost`, startup loading, 360×640, no-ads rule |
| `docs/plan.md` | [x] | Historical D7/D8 + active D9, five real autoloads, real checkboxes, migration phases, loading/startup and export track |
| `docs/test.md` | [x] | Headless GDScript runner/smoke commands, startup/parity/core cases, baseline history, no legacy test framework references |
| `docs/art_direction.md` | [x] | Canonical `#4E6077`/`#B0C2CC`, Palette implementation + `WS-*` scope, reference paths, shared component names |
| `docs/word_search/spec.md` | [x] | `WS-*` tokens, unified 3 s hint, `MinigameBase`/`GameHost`, `ResultModal`, typed GDScript architecture |
| `docs/word_search/plan.md` | [x] | Current status, `images/` references, GDScript test runner, real checkboxes, pending manual items |
| `docs/word_search/test.md` | [x] | Headless GDScript test matrix, true IDs/files, warm tokens, commands, no ghost tests or duplicate sections |
| `docs/word_search/art_direction.md` | [x] | `images/` paths, `Palette`/`style_factory.gd`, real node/style names, `WS-*` warm palette and 3 s hint |
| `docs/readme.md` | [x] | GDScript stack, real tree, verification commands, canonical links, `plan_audit.md` links removed |
| `docs/word_search/plan_audit.md` | Removed links | Not created; references removed from synced docs |
| `docs/images/*`, `docs/word_search/images/*` | Untouched | Immutable reference assets; links point to `images/…` |
| `docs/.gdignore` | Untouched | Correctly excludes `docs/` from Godot import/export |
| `docs/audit_and_plan.md` | [x] | This document; status updated through Step 6 |
| `README.md` (root) | [x] | Stack, architecture, tree, verification commands consistent with `docs/readme.md` |

---

## Phase 4 — Recommended skills and ordered implementation/verification

### 4.1 Recommended project skills (list only; do not generate or delete)

| Proposed name | Purpose | Scope | Triggers |
|---------------|---------|-------|----------|
| `clasicos-pixel-palette` | Enforce `autoloads/Palette.gd` as sole color source; review tokens, contrast, art drift | `core/theme/`, `autoloads/Palette.gd`, `*.tscn`, `*.tres`, `docs/art_direction.md` | "off-palette color", "token", "palette", "contrast", "WS-*", "theme" |
| `clasicos-minigame-scaffold` | Create/review new minigame with 1-page spec, `MinigameBase`, `GameHost`, 3 visual components | `minigames/<game>/`, `docs/<game>/`, `core/minigame_base.gd` | "new minigame", "minigame spec", "MinigameBase", "ResultModal", "TopHud" |
| `clasicos-gdscript-migration` | Port pure .NET rules to typed GDScript with deterministic parity and no static state | Branch `migration/gdscript-clean`, `minigames/*/rules/`, `tests/` | "migrate to GDScript", "parity", "port rule", "typed GDScript" |
| `clasicos-headless-checks` | Run .NET baseline build/tests and headless GDScript runner with exit codes and regression report | `tests/`, local CI, phase verification | "verify", "headless tests", "parity", "regression", "CI" |
| `clasicos-services-save` | Autoload contract (`SaveManager`, `ThemeManager`, `AudioManager`, `SceneManager`) and per-game progress saving | `autoloads/`, `core/`, `user://save_data.json` | "save progress", "stats", "autoload", "settings", "theme" |
| `clasicos-docs-truthup` | Keep `plans`/`sdd`/`test.md`/`docs` aligned with code and single terms (GDScript, `WS-*`, `ResultModal`) | `docs/`, `README.md` | "update docs", "SDD", "plan", "test.md", "doc drift" |
| `clasicos-boot-loading` | Startup pattern: boot splash + Boot/Loading scene + scene transition without frozen first frame | `project.godot`, `scenes/boot/`, `autoloads/SceneManager.gd` | "loading screen", "startup", "splash", "transition", "loading" |

Note: these are project skill recommendations; host Godot skills may vary. No
skill is generated or deleted by this document.

### 4.2 Verification commands (locked)

**Godot binaries (locked):** Mono `4.7.2` `/home/helier/Downloads/Godot_v4.7.2-stable_mono_linux_x86_64/Godot_v4.7.2-stable_mono_linux.x86_64` (V1); standard `4.8` `/home/helier/projects/Godot_v4.8-stable_linux.x86_64` (V2).

**V1 — C# baseline (`main`, .NET/Mono project):**
```bash
dotnet build ClasicosMenteActiva2D.sln --nologo -v q
DOTNET_ROLL_FORWARD=Major \
GODOT_BIN=/home/helier/Downloads/Godot_v4.7.2-stable_mono_linux_x86_64/Godot_v4.7.2-stable_mono_linux.x86_64 \
dotnet test --no-build --nologo -v q
```
Criterion: `0 Warning(s)`, `0 Error(s)`; 0 regressions vs baseline fixed in
Step 0 (after Step 0: **122 passed / 0 failed / 122 total**).

**V2 — Branch `migration/gdscript-clean` (standard Godot, no .NET):**
```bash
GODOT_BIN=/home/helier/projects/Godot_v4.8-stable_linux.x86_64
"$GODOT_BIN" --headless --path . --check-only --quit
"$GODOT_BIN" --headless --path . -s res://tests/run_tests.gd
"$GODOT_BIN" --headless --path . -s res://tests/integration/GameHostLoopSmoke.gd
rg -n "\.cs|\.csproj|dotnet|C#" --glob '!docs/**' --glob '!.git/**' --glob '!.agents/**' .
```
Criterion: 0 parser errors/warnings, 0 failed tests, deterministic parity
vectors, `rg` returns nothing.

**Step 2 clean-branch note:** Godot 4.8 CLI defines `--check-only` as
"Only parse for errors and quit (use with `--script`)". Without `--script`, the
exact `--headless --path . --check-only` command boots the main loop and does not
self-terminate, so project-wide verification also runs `--check-only --script`
for every `.gd` file (all exit 0, 0 errors/warnings) and a bounded
`--headless --path . --quit-after 2` boot (exit 0). The gdUnit4 editor addon was
also removed because it shipped C# bridge files; Step 4 adds the headless
GDScript runner. `AdManager` is not part of the Step 2 autoload set.

**Step 3 done note:** `scenes/boot/Boot.tscn` is `main_scene` (pixel-art
`boot_splash` image with filtering off, threaded `MainMenu` preload, progress
bar in Spanish); `SceneManager` owns a
reusable `TransitionCurtain` on every `go_to`/`go_to_packed` with safe signal
timing. Reusable `TopHud.tscn`, `PixelButton.tscn`, `ResultModal.tscn` inherit
Theme type variations from `core/theme/style_factory.gd` (zero scene color
overrides; audited at 360×640, 360×800 and 768×1024: no overflow, targets
≥ 56×56, contrast and non-color cues pass). Menu, difficulty selector, stats
and settings are rebuilt in Spanish; Tangram/Blocks are locked with padlock +
"Próximamente"; legacy `BigButton`/`CompletionModal`/`WinModal` layers removed.

**Step 4 done note:** pure typed GDScript rules ported under
`minigames/word_search/` (`WordPath`, `DragSelection`, `WordSelection`,
`WordSearchGenerator`, `HintSystem`, `ShuffleBagSystem`, `WordSearchRun`,
`DifficultyCatalog`/`DifficultyConfig`, `WordPlacement`, `GenerationResult`) and
`resources/themes/` (`WordSearchTheme`, `WordBank`), plus `core/Utils.gd`.
`WordSearchRun` replaces static `WordSearchSession` state. Headless runner
`tests/run_tests.gd` (exit 0; 2307 assertions passed, 0 failed) covers
`UT-WS-01..07`, `DragSelection`, `HintSystem`, `ShuffleBag`, difficulty catalog
and exact C# reference grids/coordinates/selections/shuffle sequences from
`tests/fixtures/step4_parity.json`. No `Node`/`SceneTree`/`get_node` in pure
rules; `.tres` data scripts migrated to snake_case fields.

**Step 5 done note:** added `core/minigame_base.gd` (`MinigameBase` contract with
`finished(result: Dictionary)`, `paused_requested()`, `setup`, `start_game`,
`set_paused`) and `core/game_host.gd` + `scenes/game/GameHost.tscn` (entry,
real tree pause with `ResultModal` in `PROCESS_MODE_WHEN_PAUSED`, validated
`SaveManager.register_result` + `save_to_file`, retry/menu cleanup via
`SceneManager`). Migrated Word Search UI in `minigames/word_search/`
(`WordSearchMain.gd/.tscn`, `WordSearchBoard.gd`): drag selection, 8/10/12/15
boards, Spanish HUD/footer, 3 hints with 3 s full-word highlight, zoom, score,
20-win progression, no ads, and no `/root`/`get_node` coupling to host inside
the minigame. Difficulty selector launches the game through `SceneManager`.
Headless smoke `tests/integration/GameHostLoopSmoke.gd` ran the full
menu -> selector -> game -> pause -> resume/exit -> win -> save -> menu loop
20 times: `591` checks, `0` failed, `20` wins persisted, orphan nodes stable at
`0`. P0-3 closed.

**Step 6 done note:** synced `README.md`, `docs/readme.md`, `docs/spec.md`,
`docs/plan.md`, `docs/test.md`, `docs/art_direction.md` and
`docs/word_search/{spec,plan,test,art_direction}.md` to English with the
canonical typed-GDScript/Godot 4.8 architecture, `MinigameBase`, `GameHost`,
`Palette.gd`, `style_factory.gd`, `TopHud`, `PixelButton`, `ResultModal`, the
3 s full-word hint rule and `WS-*` tokens; replaced stale checkboxes with real
status, fixed all `images/` links and removed missing `plan_audit.md`
references. Link/contradiction audit passes with zero `.cs`/`.csproj`/`dotnet`/
`C#` occurrences in the synced user-facing docs, and V2 checks remain green
(`--check-only --quit` exit 0, `STEP4_TESTS passed=2307 failed=0`,
`STEP5_SMOKE checks=591 failed=0`). Step 7 not started.

**Step 7 done note:** final verification and non-.NET export complete.
V1 reference on detached `main` worktree (`4d6401f`, no `main` mutation):
`dotnet build` `0 Warning(s), 0 Error(s)`; `dotnet test` `122 passed / 0 failed`
(exit 0). V2 on `migration/gdscript-clean`: `--check-only --quit` exit 0;
`STEP4_TESTS passed=2307 failed=0`; `STEP5_SMOKE checks=591 failed=0 cycles=20
wins=20 orphans_baseline=0 orphans_max=0 root_children=6`; zero-legacy-code `rg`
gate returns no matches (exit 1). Startup/stats/settings/save smoke
(`STEP7_SMOKE checks=27 failed=0`) verified Boot -> MainMenu transition, locked
Tangram/Blocks cards, 56 px targets, Stats reset confirmation modal, Settings
persistence (`large`, `dark_contrast`, audio/music off) across reload, Spanish
labels, and unpaused tree. Standard Godot 4.8 export templates (`4.8.stable`,
Android release) installed in user template cache; Android preset (arm64-v8a,
Gradle APK, signed with debug keystore) exported
`builds/ClasicosMenteActiva2D-v0.4.0.apk` (`69 MiB`, `versionName=0.4.0`,
`versionCode=4`, package `com.helier.clasicosmenteactiva2d`, minSdk 29/target 36,
no permissions). APK inspection confirms v2 signature valid, only
`lib/arm64-v8a/libc++_shared.so` and `libgodot_android.so` native libs, and no
`.NET`/Mono/GodotSharp/assemblies/DLL artifacts. In-game UI/copy audit remains
100% Spanish. All P0/P1 items closed; Step 7 complete. Physical-device manual
checks (touch feel, production keystore release, store listing) remain outside
the automated Step 7 gate.

### 4.3 Locked execution checklist (Steps 0–7)

| Step | Focus | Key actions | Acceptance criterion | Verification |
|------|-------|-------------|----------------------|--------------|
| **0** (done) | Baseline and truth | Run V1; triage 6 failures (`PixelStylesTest` ×3, `ThemeManagerTest` ×1, `WordSearchGeneratorExtraTest` ×1, `WordSearchZoomConfettiTest` ×1); update `docs/plan.md` D7/D8/D9 and real autoloads | **Met:** baseline recorded; 6 failures fixed; only `docs/` updated; no Step 1/2 work started | V1: build 0 W / 0 E; tests 122 passed / 0 failed / 122 total |
| **1** (done) | `Palette.gd` and visual factory | Added `autoloads/Palette.gd` (global + `WS-*` + aliases/helpers), `core/theme/style_factory.gd`, `core/PaletteTokens.cs` bridge, `ThemeManager.BuildTheme`/`build_theme(theme_id, scope)`; canonical `#4E6077`/`#B0C2CC`; removed color literals from C#/`.tscn`/`.tres`; mapped §3.2 off-palette refs | **Met:** 0 color literals outside `Palette.gd`; 0 scene/`.tres` color overrides; border ≥ 3:1, text ≥ 4.5:1; mono V1 122/122; GDScript `--check-only` clean | Lint + contrast tests + GDScript parse |
| **2** (done) | Clean branch | Created `migration/gdscript-clean`; removed all C# scripts/projects/solutions/tests, `gdunit4_testadapter_v5/`, gdUnit4 addon, `[dotnet]`, `"C#"` feature and Mono tooling; updated `project.godot` (360×640, `canvas_items`/`expand`, Nearest, splash, five GDScript autoloads); added typed GDScript autoloads (`Palette.gd`, `SaveManager.gd`, `ThemeManager.gd`, `AudioManager.gd`, `SceneManager.gd`); cleaned `.tscn`/`.tres` script refs and created layout dirs `core/ui/`, `scenes/boot/` | **Met:** branch boots headless on standard Godot 4.8 (exit 0); every `.gd` parses cleanly; `rg` returns nothing outside docs/agent notes | V2 (`--check-only --script` per file + boot smoke + `rg`) |
| **3** (done) | Startup and pixel-art UI | Added `scenes/boot/Boot.tscn` as `main_scene` (boot splash, threaded `MainMenu` preload, Spanish progress UI, transition curtain in `SceneManager`); created Theme-variation `TopHud.tscn`, `PixelButton.tscn`, `ResultModal.tscn`; removed legacy duplicated/ad-hoc modal layers; rebuilt menu, difficulty selector, stats and settings in Spanish; locked Tangram/Blocks with padlock + "Próximamente" | **Met:** startup loading path works headless; layouts clean at 360×640, 20:9 and tablet; targets ≥ 56×56; 0 color overrides; contrast/non-color cues; curtain on every navigation | Layout/contrast script + V2 |
| **4** (done) | Pure GDScript rules | Ported `WordPath`, `DragSelection`, `WordSelection`, `WordSearchGenerator`, `HintSystem`, `ShuffleBagSystem`, `DifficultyCatalog/Config`, `WordSearchRun` (per-game, no static session), `WordSearchTheme`/`WordBank`, `WordPlacement`, `GenerationResult`; strict typing, seeded `RandomNumberGenerator`, no `Node`/`SceneTree`/`get_node` in rules; headless `tests/run_tests.gd` + C# parity fixture | **Met:** 0 parity failures (2307 assertions, 0 failed); same grids/coordinates/selections for same seeds; 0 parser errors; no static session state | V2 (`--check-only --quit` + runner + `rg`) |
| **5** (done) | `MinigameBase` + `GameHost` + Word Search | Added `core/minigame_base.gd`, `core/game_host.gd` + `scenes/game/GameHost.tscn`; `GameHost` handles entry, real pause (`get_tree().paused` + `ResultModal` `PROCESS_MODE_WHEN_PAUSED`), `SaveManager.register_result` + persist, victory/defeat/retry/menu cleanup via `SceneManager`; migrated `WordSearchMain.gd/.tscn` + `WordSearchBoard.gd` (drag, 8/10/12/15, footer, 3 hints at 3 s, 20 wins, no ads, Spanish UI) | **Met:** full loop menu → selector → game → pause → resume/exit → win → save → menu works; `GameHostLoopSmoke.gd`: 591 checks, 0 failed, 20 cycles, 20 wins saved, orphan nodes 0; no `/root` coupling inside minigame | V2 + headless smoke |
| **6** (done) | Sync `/docs` | Apply table §3.4: `docs/spec.md`, `docs/plan.md`, `docs/test.md`, `docs/word_search/{spec,plan,test,art_direction}.md`, `docs/art_direction.md`, `docs/readme.md`, `README.md`; remove `plan_audit.md` links; unify typed GDScript, `MinigameBase`, `GameHost`, `Palette.gd`, `TopHud`, `PixelButton`, `ResultModal`, 3 s hint, `WS-*`, headless GDScript runner; real checkboxes | **Met:** 0 C#/GDScript or cold/warm palette contradictions in synced docs; 0 broken links to `images/` or nonexistent files; all Markdown English, UI Spanish | Cross-review + link script + contradiction `rg` + V2 |
| **7** (done) | Final verification and non-.NET export | Run V1 reference and V2; export Android with standard templates and no `.NET` runtime; smoke startup/menu/Word Search/stats/settings/save; close P0/P1 | **Met:** V1 `0 W / 0 E`, `122/122`; V2 `2307/2307`, smoke `591` checks/`0` failed/`0` orphans, `rg` zero matches; Android Gradle APK exported with standard `4.8.stable` templates, `0` permissions, only arm64 Godot libs, no Mono/GodotSharp/DLL artifacts; P0/P1 closed | V1 + V2 + `STEP7_SMOKE=27/27` + APK artifact/signature `.NET` scan |

Execution rule: perform steps in order; a step is not closed while its
acceptance criterion fails. Record any deviation in this document before
continuing.

---

*Consolidated document — Final phase complete. Steps 0–7 locked in §4.3.
English applies to this `.md` plan only; all in-game UI, menus, modals,
buttons, labels, word-search content, and player-facing strings stay in Spanish.*
