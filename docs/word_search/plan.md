# Word Search Plan — Sopa de Letras

> **Module:** Word Search minigame (`minigames/word_search/`).
> **Status:** Steps 0–7 complete (implementation, host integration, docs sync,
> V1/V2 verification and non-.NET Android export done on
> `migration/gdscript-clean`). Physical-device manual checks remain pending.
> **Engine:** standard Godot 4.8 · strictly typed GDScript, no `.NET`/Mono.
> **Language rule:** `.md` docs in English; all in-game UI/copy in Spanish.
>
> **Related:** [Word Search spec](spec.md) · [Word Search tests](test.md) ·
> [Word Search art direction](art_direction.md) · [Global plan](../plan.md)

## Legend

- `[x]` Implemented and verified by headless checks/code review
- `[ ]` Pending or requires manual device/visual acceptance
- 🟡 Partial — implemented, but manual/device verification remains

---

## 1. Decisions (C1–C11, closed)

| ID | Decision | Current implementation |
|---|---|---|
| C1 | Keep `minigames/word_search/` as the module folder | Pure rules + `WordSearchMain.gd/.tscn` + `WordSearchBoard.gd` |
| C2 | No ads inside gameplay | No ad provider; no rewarded hints; 3 fixed hints per game |
| C3 | Four difficulty levels | `.tres` resources `facil`, `medio`, `dificil`, `maestro` (8×8/5, 10×10/8, 12×12/12, 15×15/20) |
| C4 | Drag selection | Touch/mouse drag with straight-path lock (`DragSelection`, `WordPath`) |
| C5 | 360×640 portrait target | Viewport 360×640 `canvas_items`/`expand`, fit-to-area board |
| C6 | 20 wins unlock next level | `SaveManager.register_result()` tracks wins and updates `CurrentLevelId` |
| C7 | Score formula | `max(0, round((found*100 + max(0, par-seconds) - hints*50) * multiplier))` |
| C8 | Board zoom with reset | `1.0×`–`2.5×` in `0.25` steps, `+`/`−` buttons, reset on new game |
| C9 | Safe-area margins | Root layout respects ≥ 32 px top / ≥ 8 px sides-bottom guidance |
| C10 | Continuous wrapped footer | Pending words then found words with strikethrough (`WS-Tachado`) |
| C11 | Centralized colors/styles | All colors in `autoloads/Palette.gd`; `WS-*` scope; styles in `core/theme/style_factory.gd` |
| — | Hints | 3 per game; full-word 3 s highlight with `pista_acento` border, no ads |
| — | Minigame contract | `WordSearchMain extends MinigameBase`; host behavior in `GameHost` |

---

## 2. Completed Phases

### Phase A — Pure Rules and Data

- [x] Four difficulty resources (`resources/difficulties/*.tres`) with validation in `DifficultyConfig.gd`.
- [x] `DifficultyCatalog.gd` load/cache/lookup by id and level number.
- [x] 10 category word-bank resources (693 normalized words) via `WordBank.gd`.
- [x] `WordSearchTheme.gd` normalization and validation of category words.
- [x] `ShuffleBagSystem.gd` seeded bag with restore/continuation.
- [x] `WordSearchRun.gd` per-game difficulty + bag state (no static session state).
- [x] `WordSelection.gd` deterministic category/word picks.
- [x] `WordSearchGenerator.gd` + `WordPlacement.gd` + `GenerationResult.gd` with configurable direction vectors and 80% placement tolerance.
- [x] `WordPath.gd` line/path geometry and `DragSelection.gd` direction lock/validation.
- [x] `HintSystem.gd` per-level Spanish text hint catalog.
- [x] Strict typing and pure-rule isolation (`RefCounted`/`Resource`; no `Node`/`SceneTree`/`get_node`).
- [x] Reference parity fixture `tests/fixtures/step4_parity.json` for generator, selection, shuffle and catalog behavior.

### Phase B — MinigameBase and GameHost Integration

- [x] `WordSearchMain` extends `MinigameBase` and implements `setup(config)`, `start_game()`, `set_paused(active)`.
- [x] Emits `finished(result)` with `game_id`, `level_id`, `won`, `time_seconds`, `score`, `progress`.
- [x] Emits `paused_requested()` / `back_requested()`; never touches host services directly.
- [x] `GameHost` entry (`setup` + `start_game`), real tree pause (`get_tree().paused = true`), modal pause with `PROCESS_MODE_WHEN_PAUSED`.
- [x] `GameHost` validates results, calls `SaveManager.register_result()` + `save_to_file()`, shows victory/defeat `ResultModal`, supports retry and cleans up signals/nodes/pause state.
- [x] Navigation through `autoloads/SceneManager.gd` back to menu/difficulty selector.
- [x] Selector passes chosen `difficulty_id` (`facil`, `medio`, `dificil`, `maestro`) to `GameHost`.
- [x] No ads or `.NET` dependencies in the flow.

### Phase C — Word Search UI and Gameplay

#### Board and input

- [x] `WordSearchMain.tscn` composes `TopHud`, board panel, footer panel, hint/reset/zoom controls.
- [x] `WordSearchBoard.gd` renders fit-to-area grid with adaptive cell size and isometric gaps (6/4/3/2 px).
- [x] Touch/drag and emulated mouse selection; path snap/lock; endpoints included.
- [x] Reject one-cell, misaligned, already-found, or unknown words; 0.5 s invalid flash, no penalty.
- [x] Cancel selection when pointer leaves board; selection trace line follows locked direction.
- [x] Solid cell states: found coral fill + 2 px `WS-EncontradoBorde`, selected fill + 2 px border, hint 3 px `pista_acento` border; letters drawn with `PixelOperator`.
- [x] Zoom `+`/`−` over `1.0×`–`2.5×`, centered pivot, reset on new game.

#### HUD, footer and hints

- [x] `TopHud`: `SOPA DE LETRAS`, difficulty/level subtitle, non-punitive timer, `X/Y Palabras`, Back/Pause buttons.
- [x] Footer `RichTextLabel`: pending words in order then found words with strikethrough (`WS-Tachado`), Spanish UI.
- [x] 3 hints per game, `Pista (N)` / `Sin pistas`, disabled at zero.
- [x] Hint highlights the full first pending word for 3 s with 3 px border; non-color cue.
- [x] Hints restore to 3 on retry/reset; no ads or rewarded flow.

#### Scoring and progression

- [x] Timer increments only while running, unpaused and incomplete; resets on restart.
- [x] Score formula C7 and difficulty multipliers (1.0 / 1.25 / 1.5 / 2.0).
- [x] `GameHost` persists results; 20 wins per level unlocks the next and logs in Spanish.
- [x] Victory requires all target words; input disabled on completion.
- [x] Pause modal shows `PAUSA` and remaining hints; resume/restart/exit cleanup verified by smoke.
- [x] Stats show current level, best time and best score via `SaveManager`.

#### Styling

- [x] Word Search uses warm `WS-*` tokens from `Palette.gd`; cold `Placa`/`HeaderBannerColor`/`Turquesa` surfaces avoided in game.
- [x] Board/footer panel styles built by `style_factory.gd` (`board_frame()`, `word_panel()`), no color literals in scripts/scenes.
- [x] Variable fonts `PressStart2P`, `VCR_OSD_Mono`, `PixelOperator`, `AtkinsonHyperlegible` wired through the runtime theme.

---

## 3. Verification Status

- [x] Per-file parse and project parse: standard Godot 4.8 `--headless --path . --check-only --quit` exits `0`.
- [x] Headless pure/parity suite: `tests/run_tests.gd` → `STEP4_TESTS passed=2307 failed=0`.
- [x] Integration smoke: `tests/integration/GameHostLoopSmoke.gd` → `STEP5_SMOKE checks=591 failed=0 cycles=20 wins=20 orphans_baseline=0 orphans_max=0 root_children=6`.
- [x] 15×15 generation time measured ~70–85 ms headless (< 0.5 s requirement).
- [x] Zero `.cs`/`.csproj`/`dotnet`/`C#` matches outside docs/history.
- [x] Documentation sync to English and current typed GDScript architecture (Step 6).

### Pending manual/device acceptance

- [ ] Lock badge / `X de 20` progress chip on difficulty selector (stats already track wins/current level).
- [ ] Manual visual comparison against `docs/word_search/images/wathersoup.jpeg`, `sub-manu.jpeg`, `modals.jpeg` on editor/device.
- [ ] Manual gameplay UX verification on Android (touch drag feel, sounds, pause lifecycle).
- [ ] Visual overflow check at Normal 20 px / Large 24 px / Extra large 28 px on 360×640, 20:9 and tablet.
- [ ] 60 fps low-end device, cold start < 3 s, memory < 150 MB over 15 min.
- [x] Standard non-.NET export templates, Android preset and non-.NET APK export verified (project Step 7).
- [ ] Production-signed build and physical-device smoke (current APK is debug-signed; no device attached).

---

## 4. Out of Scope / Follow-ups

- [ ] Tangram and Blocks minigames remain locked ("Próximamente") until their own SDD phases.
- [ ] Ads/consent flow deferred to Phase 8 (never in gameplay or rewarded hints).
- [ ] Additional automated integration suites for every legacy `IT-WS`/`VT-WS`/`ST-WS` id beyond current smoke coverage.
- [ ] Manual accessibility/usability sessions with adults 40+/60+.

---

## 5. Risks and Mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| 15×15 cells too small on touch | Hard drag selection | Fit layout + 2.5× zoom + reset + ≥ 56×56 controls |
| Large text overflows footer/HUD | Poor legibility | Theme scaling tests and manual device checks |
| Pause leaks across scenes | Frozen app | `GameHost` cleanup + `_exit_tree` unpause + 20-cycle smoke |
| Stats/progression mismatch | Confusing progress | Single `SaveManager` result path + 20-win smoke |
| Palette drift into game scenes | Visual inconsistency | `Palette.gd` sole literals + `style_factory.gd` + headless color checks |
| Save corruption | Data loss | Temp write + backup + migration |
