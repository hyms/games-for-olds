# Global Work Plan — Clásicos Mente Activa 2D

> **Global product SDD.** Roadmap, decisions and high-level checklist for branch
> `migration/gdscript-clean`. Detailed game work lives in each game `plan.md`.
>
> **Version:** 0.4 · **Status:** Steps 0–7 complete (V1/V2 verification and
> non-.NET Android export done). **Engine:** standard Godot 4.8 · strict typed
> GDScript, no `.NET`/Mono.
>
> **Related docs:** [Global spec](spec.md) · [Global tests](test.md) ·
> [Art direction](art_direction.md) · [Word Search spec](word_search/spec.md) ·
> [Word Search plan](word_search/plan.md)
>
> **Language rule:** `.md` docs in English; all in-game UI/copy in Spanish.

## Legend

- `[x]` Implemented and verified in code/headless checks
- `[ ]` Pending or manual device verification not yet performed
- 🟡 Partial — implemented, but a manual/device acceptance item remains

---

## Decisions

| ID | Decision | Result |
|----|----------|--------|
| D1 | Folder structure | Keep `autoloads/`, `core/`, `ui/`, `minigames/`, `resources/`, `assets/`, `tests/`, `docs/` |
| D2 | Hints | Each game owns its hints. Word Search: 3 per game, no ads |
| D3 | Time and stats | Global per-game stats: current level, best time, best score; elapsed time non-punitive |
| D4 | Accessible text size | Text-only scaling: Normal 20 px, Large 24 px, Extra large 28 px; viewport/touch targets unchanged |
| D5 | Advertising | No ad provider in the clean branch; no ads inside gameplay. Word Search has no rewarded hints |
| D6 | Difficulties | Each game defines its own. Word Search: Fácil 8×8/5, Medio 10×10/8, Difícil 12×12/12, Maestro 15×15/20 |
| D7 | Historical baseline | Legacy baseline frozen on `main` as reference only; superseded by D9 |
| D8 | Historical stack | Legacy stack frozen on `main` only; superseded by D9 |
| D9 | Active migration target | **Typed GDScript on standard Godot 4.8**, branch `migration/gdscript-clean`: no `.cs`/`.csproj`/`.sln`/`[dotnet]`/Mono, `Palette.gd` sole color source, `MinigameBase`/`GameHost` contract, headless GDScript runner (`tests/run_tests.gd`) + `--check-only`. All in-game UI stays Spanish |

Word Search decisions C1–C11 (closed): keep `minigames/word_search/`; no ads;
4 difficulty levels; drag selection; 360×640 viewport; 20 wins to unlock next
level; score formula C7; board zoom buttons + reset; safe-area margins; continuous
wrapped footer; color centralization through `Palette.gd`/`style_factory.gd`.

---

## Dependency Order

```text
Step/Phase 0  Technical base (done)
Phase 1       Word Search base/rules (done)
Phase 2       SDD alignment and decisions (done)
Phase 3       Core services + headless tests (done in GDScript)
Phase 4       MinigameBase + GameHost + shared UI (done)
Phase 5       Word Search gameplay closure (done)
Phase 6       Tangram (pending)
Phase 7       Blocks logic (pending)
Phase 8       Ads (not part of current clean branch)
Phase 9       Quality, performance and non-.NET export
```

---

## Phase 0 — Technical Base

- [x] Folder structure (`autoloads/`, `core/`, `ui/`, `minigames/`, `resources/`, `assets/`, `tests/`, `docs/`).
- [x] Portrait 360×640, `canvas_items`, expand, mobile orientation.
- [x] Touch-to-mouse desktop emulation.
- [x] Five GDScript autoloads in `project.godot`: `Palette`, `SaveManager`, `ThemeManager`, `AudioManager`, `SceneManager`.
- [x] Shared accessible theme built from tokens/fonts.
- [x] Reusable `PixelButton` (minimum 56×56, focus ring).
- [x] Main menu with three game cards and Quit.
- [x] Global and Word Search SDD docs.
- [x] `.gitignore`, `.gitattributes`, remote origin.

---

## Phase 1 — Word Search Base and Rules

- [x] Word Search spec, plan and test docs.
- [x] 10 categories / 693 normalized words in `.tres` resources (`WordBank`).
- [x] `WordSearchTheme.normalize_word()` / `validate()` and length filters.
- [x] Seeded `WordSearchGenerator` with configurable directions and 80% tolerance.
- [x] `ShuffleBagSystem`, `WordSelection`, `WordSelectionResult`.
- [x] Pure typed GDScript rules with reference parity vectors (`tests/fixtures/step4_parity.json`).
- [x] Strict typing; no `Node`/`SceneTree`/`get_node` in pure rules; no static session state.

---

## Phase 2 — SDD Alignment and Decisions

- [x] D1–D9 resolved (D7/D8 historical, D9 active typed GDScript).
- [x] Word Search spec/plan/test aligned to 4 levels, 3 hints, no ads, scoring.
- [x] Cross-document links checked (Step 6 sync).

---

## Phase 3 — Core Services and Headless Tests

### 3.1 Infrastructure

- [x] Headless GDScript test runner `tests/run_tests.gd` (exits non-zero on failure).
- [x] `tests/unit/*Test.gd` + `tests/unit/TestAssert.gd` collector.
- [x] `tests/integration/GameHostLoopSmoke.gd` loop/leak smoke.
- [x] Zero-.NET `rg` gate documented and passing.

### 3.2 SaveManager

- [x] JSON v1 schema with `Version`, `Settings`, `Stats`.
- [x] Defaults and first-run file creation.
- [x] Safe write (temp + backup + rename).
- [x] Backup restore on corrupt JSON.
- [x] Version migration hook.
- [x] Settings API (theme, text size, audio flags) persisted.
- [x] Stats API (`CurrentLevelId`, `Plays`, `Wins`, `BestTimeSeconds`, `BestScore`).
- [x] `register_result` + `save_to_file`; 20-win unlock log.
- [ ] Full coded tests `CORE-SAVE-01`…`06` beyond smoke coverage.

### 3.3 ThemeManager

- [x] Runtime `Theme` via `style_factory.build_theme()` with dark-contrast/high-contrast token mapping.
- [x] Text sizes Normal/Large/Extra large (text-only).
- [x] Hot runtime theme application; `theme_changed` / `text_size_changed` signals.
- [x] Contrast helpers in `Palette.gd`; shared component contrast verified headlessly.
- [ ] Manual visual check of all theme/text-size combinations on device.

### 3.4 AudioManager

- [x] BGM/SFX bus setup and volume/mute API.
- [x] Settings persistence hooks.
- [ ] Manual background/lifecycle audio verification.

### 3.5 Advertising

- [x] No ads in gameplay; no ad provider/autoload in the clean branch.
- [ ] Future banner provider/consent flow (post-MVP, Phase 8).

### 3.6 SceneManager

- [x] Route navigation to menu/selector/game/screens.
- [x] Transition curtain on every `go_to` / `go_to_packed`.
- [x] Pending game config handoff (`go_to_game` / `take_pending_game_config`).
- [x] 20-cycle navigation/game smoke without orphan nodes.

---

## Phase 4 — MinigameBase, Settings and Stats

### 4.1 MinigameBase / GameHost

- [x] `core/minigame_base.gd` contract (`finished`, `paused_requested`, `setup`, `start_game`, `set_paused`; `back_requested`).
- [x] `core/game_host.gd` + `scenes/game/GameHost.tscn` entry, real pause, resume order, save, modal, retry, cleanup.
- [x] No ads in the contract.
- [x] Word Search migrated to `MinigameBase` (`WordSearchMain extends MinigameBase`).

### 4.2 Settings

- [x] Access from main menu.
- [x] Audio/music flags, text size, color theme, stats reset with confirmation.
- [x] Immediate persistence through `SaveManager`.
- [ ] Access from pause menu (currently pause modal offers resume/restart/exit; settings remain in main menu).

### 4.3 Stats Screen

- [x] Access from main menu.
- [x] Per-game card: current level, best time and best score.
- [x] Stats reset with confirmation.
- [ ] Manual device verification of long-term stats display.

### 4.4 Animated Background and Accessible Text

- [x] Pixel-art static/animated background tokens and performance-conscious panels.
- [ ] Reduced-motion setting if background animation is enabled.
- [ ] Manual overflow verification at 20/24/28 px in 360×640, 20:9 and tablet.

### 4.5 Art Direction

- [x] Visual reference analyzed; palette/geometry/contrast extracted.
- [x] `docs/art_direction.md` and `assets/asset-manifest.json`.
- [x] Fonts installed: PressStart2P, VCR OSD Mono, PixelOperator, Atkinson Hyperlegible.
- [x] Icon set migrated to `assets/icons/pixelarticons/*.png` (MIT, see `assets/icons/CREDITS.md`).
- [x] Palette `autoloads/Palette.gd` + `style_factory.gd` + shared Theme variations.
- [x] Zero color literals outside `Palette.gd`; contrast checks automated.
- [x] Navigation buttons ≥ 56×56 logical; non-color cell states.
- [ ] Final visual comparison with references on editor/device.

---

## Phase 5 — Word Search Gameplay Closure

### 5.1 Drag Selection

- [x] `ScreenTouch` start, `ScreenDrag` tracking, mouse emulation.
- [x] Straight path on release with endpoints included; direction snap/lock.
- [x] Reject misaligned/one-cell selections; invalid flash 0.5 s, no penalty.
- [x] Validate against pending words in selected direction; found-word repeat rejected.
- [x] Cancel when pointer leaves board; trace overlay drawn by board.

### 5.2 Board and Levels

- [x] Complete 8×8, 10×10, 12×12, 15×15 boards with fit-to-area layout.
- [x] Cell size adapts to available area; centered with grid gap.
- [x] Zoom 1.0×–2.5× with +/− buttons and reset-to-1× on new game.
- [x] Selector launches `GameHost` with chosen difficulty (`facil`, `medio`, `dificil`, `maestro`).
- [x] Difficulty selector shows all four level cards.
- [ ] Lock badges / X of 20 progress UI on selector (stats already track wins/current level).

### 5.3 Word List and Hints

- [x] Footer lists pending words and moves found words to end with strikethrough (`WS-Tachado`).
- [x] Continuous flow with auto-wrap; Spanish labels.
- [x] 3 hints per game with visible counter `Pista (N)` / `Sin pistas`.
- [x] Hint highlights full pending word for 3 s with `pista_acento` border (non-color cue).
- [x] Hints restored on retry/restart; no ads/rewarded flow.

### 5.4 Progress, Score and Stats

- [x] Counter and timer synced; timer non-punitive; resets on restart.
- [x] Score formula C7 with level multipliers (1.0/1.25/1.5/2.0).
- [x] `GameHost` validates result and calls `SaveManager.register_result` + persist.
- [x] 20-win unlock tracking/log in `SaveManager`; current level updated.
- [x] `ResultModal` victory (`FELICIDADES`) / defeat / pause (`PAUSA`) actions.
- [x] Real pause stops tree; resume/restart/exit clean.
- [ ] Manual editor/Android visual/UX verification.

### 5.5 Tests

- [x] Pure/parity runner covers `UT-WS-01`…`07`, DragSelection, HintSystem, ShuffleBag, catalog, WordBank, WordSelection, WordSearchRun, generator/selection/shuffle parity.
- [x] `GameHostLoopSmoke.gd`: 20 cycles menu → selector → game → pause/resume/exit → drag → win → save → menu, 591 checks, 0 failed, 0 orphans.
- [ ] Separate automated integration suite for every legacy `IT-WS`/`VT-WS`/`ST-WS` ID beyond smoke coverage.
- [ ] Close manual P0/P1 visual review items.

---

## Phase 6 — Tangram / Fit Puzzles (Pending)

- [ ] SDD docs (`spec`, `plan`, `test`) before code.
- [ ] Game scene and menu access (currently locked "Próximamente").
- [ ] Seven classic pieces, drag/drop, step rotation, snap tolerance.
- [ ] Levels/difficulties as editable data; hints, score and per-level stats.
- [ ] Pause, settings/accessibility, tests.

---

## Phase 7 — Blocks Logic (Pending)

- [ ] SDD docs before code.
- [ ] Game scene and menu access (currently locked "Próximamente").
- [ ] Board, capsules, movement, rotation, line clear, chains.
- [ ] Relaxed default mode and normal mode; levels/hints/score/stats.
- [ ] Accessible pause and shape/symbol cues; tests.

---

## Phase 8 — Advertising (Future)

- [ ] Decide whether a banner provider returns after current clean branch scope.
- [ ] Consent, offline hiding, no-op editor provider, top banner only in menu/stats.
- [ ] Never in gameplay or rewarded flows.

---

## Phase 9 — Quality, Performance and Non-.NET Export

### 9.1 Global Tests

- [ ] Execute full global test plan in editor and Android.
- [ ] Test 16:9, 18:9, 19.5:9, 20:9 and tablet.
- [ ] Usability sessions 40+/60+.
- [ ] Console clean of new errors/warnings.

### 9.2 Performance

- [x] 15×15 generation measured < 0.5 s in headless parity output (~70–85 ms).
- [ ] 60 fps on low-end device (min 55).
- [ ] Cold boot < 3 s; level load < 0.5 s on device.
- [x] 20 scene/game cycles with no orphan nodes (headless smoke).
- [ ] Memory < 150 MB over 15 min; background lifecycle verified.

### 9.3 Accessibility and Content

- [ ] Contrast verified on all three themes on device.
- [ ] Text Normal / Large / Extra large without overflow on device.
- [ ] 56×56 px in all modes on device.
- [x] Stats registered/persisted per game/level; 20-win flow smoke.
- [ ] Copy/tutorial/help reviewed in Spanish.

### 9.4 Export and Release

- [x] Install standard (non-.NET) export templates (Godot 4.8 Android release).
- [x] Configure Android preset without Mono templates (arm64-v8a, Gradle APK).
- [x] Export non-.NET APK and verify signature/no Mono runtime artifacts.
- [ ] Production-signed build and clean install/device smoke (current export uses debug keystore; no device attached).
- [ ] Minimal permissions, offline, store listing/privacy.
- [ ] Publish and archive.

---

## Risks and Assumptions

| Risk | Impact | Mitigation |
|------|--------|------------|
| Large text overflows buttons/lists | Poor legibility | Test 20/24/28 px at 360×640, 20:9, tablet; allow height growth |
| 15×15 cells too small on touch | Hard to drag | Fit layout + zoom + reset button + ≥ 56×56 controls |
| Stats/progression mismatch | Confusing progress | Keep `CurrentLevelId`, `Wins`, `BestTimeSeconds`, `BestScore` per game |
| Pause state leak across scenes | Frozen app | `GameHost` cleanup + `_exit_tree` unpause + smoke check |
| Corrupt JSON | Data loss | Atomic temp write + backup + migration |
| JSON schema changes | Broken saves | Versioned save with defaults merge |

---

## SDD Governance

- Every minigame starts with `spec.md`, `plan.md` and `test.md` before logic.
- Global docs summarize and link; they do not duplicate game rules.
- Every completed task is checked in its plan; docs stay in English, UI in Spanish.
- Rule changes are reflected first in spec, then code and tests.
- No phase closes with open P0/P1 defects or doc contradictions.
