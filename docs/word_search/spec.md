# Word Search Specification — Sopa de Letras (SDD-WS-01)

> **Module:** Word Search minigame (`minigames/word_search/`).
> **Engine:** standard Godot 4.8 · strictly typed GDScript (no `.NET`/Mono).
> **Language rule:** `.md` docs in English; every in-game label, message and
> gameplay string is in Spanish.
>
> **Related:** [Global spec](../spec.md) · [Word Search plan](plan.md) ·
> [Word Search tests](test.md) · [Word Search art direction](art_direction.md)

---

## 1. Purpose and Non-Goals

Sopa de Letras challenges the player to find hidden words by dragging across a
letter grid. It targets adults 40+/60+ with large touch targets, clear Spanish
copy, non-punitive timing and no ads.

Non-goals: online play, downloadable themes, rewarded ads, pinch-only gestures,
and minigame-specific save files.

---

## 2. Visual Tokens and Typography

- Typography roles follow [`../art_direction.md`](../art_direction.md) §6:
  `PressStart2P.ttf` for titles, `VCR_OSD_Mono.ttf` for HUD/counters/buttons,
  `PixelOperator.ttf` for board letters and footer words, and
  `AtkinsonHyperlegible` for reading UI.
- Every color literal lives in `autoloads/Palette.gd`. Word Search uses the
  additive warm wood/cream/coral `WS-*` scope documented in
  [`art_direction.md`](art_direction.md) §2.2. Cold global surfaces (`Placa`,
  `HeaderBannerColor`, `Turquesa`) are not used inside Word Search.
- `core/theme/style_factory.gd` builds all `StyleBoxFlat`, the shared 3-color
  `PixelFrame` used by buttons/plaques, and the single runtime `Theme`; scenes
  use theme type variations only.
- Geometry: sharp pixel rendering (`Nearest` filter), hard borders, no
  anti-aliasing, stepped pixel-grid corners (integer grid-aligned stairs; no
  smooth or fractional curves).
  Selected/found states are solid (alpha 1.0)
  and always add a border-width or shape cue, never color alone.
- Shared components: `TopHud` (detached borderless blue-slate title band
  `SOPA DE LETRAS`, framed warm `PixelFrame` header, bold difficulty/level
  band, white `HudTimerBox` with `TIEMPO`/timer and 80%-scale single-line
  `X/Y Palabras`, icon-only 56×56 Back/Pause with Spanish accessible
  names/descriptions), `PixelButton` (≥ 56×56 targets) and `ResultModal`
  (pause/victory/defeat).

---

## 3. Difficulties

Difficulties are `.tres` resources under `resources/difficulties/`, loaded by
`DifficultyCatalog.gd` / `DifficultyConfig.gd`.

| Level id | Spanish name | Grid | Target words | Minimum (80%) | Categories | Directions | Par |
|---|---|---|---|---|---|---|---|
| `facil` | Fácil | 8×8 | 5 | 4 | 1 | horizontal + vertical forward | 240 s |
| `medio` | Medio | 10×10 | 8 | 7 | 1 | horizontal, vertical, both descending diagonals | 420 s |
| `dificil` | Difícil | 12×12 | 12 | 10 | 2 | all 8 directions (forward + reverse) | 600 s |
| `maestro` | Maestro | 15×15 | 20 | 16 | 4 | all 8 directions (forward + reverse) | 720 s |

Rules:

- `DifficultyConfig.validate()` rejects grids outside 5–15, invalid unit
  directions, non-positive par, impossible word targets, or a `minimum_words`
  outside the 80%–100% range.
- Word categories come from `resources/themes/themes/*.tres` (10 categories,
  693 normalized words) via `WordBank.gd`.
- `WordSearchRun` owns per-game selection and shuffle-bag state; no static
  mutable session state exists.

---

## 4. Gameplay Rules

### 4.1 Board and Generation

- `WordSelection.pick()` draws categories and words using a seeded
  `ShuffleBagSystem`, honoring `category_count` and the minimum word count.
- `WordSearchGenerator` places words with configurable direction vectors and an
  80% placement tolerance. A valid generation returns a full-letter grid plus
  `WordPlacement` entries (word, start/end cells, direction).
- `GenerationResult.get_letter(coord)` and `read_path(start, end)` resolve grid
  letters and candidate words.

### 4.2 Selection

- `WordSearchBoard` accepts `InputEventScreenTouch`/`InputEventScreenDrag` and
  emulated mouse press/drag/release.
- `DragSelection` + `WordPath` lock to a straight horizontal, vertical or
  diagonal direction on release; endpoints are included.
- One-cell, misaligned, already-found, or non-pending selections are rejected
  and flash for `0.5 s` without score or timer penalty.
- Leaving the board cancels the in-progress selection. Found words persist with
  a solid coral fill and reinforced border.

### 4.3 Hints (3 per Game)

- Each game grants exactly **3 hints**. The HUD button shows `Pista (N)` and
  changes to `Sin pistas` with `disabled = true` at `0`.
- Pressing the hint button targets the first pending word in draw order and
  highlights its full cell path for **3 seconds** with a 3 px `pista_acento`
  border (`WS` warm palette), then clears. The highlight is non-color-coded by
  border width.
- Hints reset on restart (`BtnReset`). There are no rewarded hints or ads.
- `HintSystem.gd` keeps the Spanish per-level text hint catalog for tests; the
  active gameplay highlight is implemented by `WordSearchBoard.flash_hint()`.

### 4.4 Zoom and Footer

- Zoom range `1.0×`–`2.5×` in `0.25` steps with `+` / `−` controls; new games
  reset zoom to `1.0×`. The row shows `Zoom: N%` and disables `−` at 100% /
  `+` at 250% with the shared disabled style and accessible labels.
- The footer `RichTextLabel` lists pending words in draw order, followed by
  found words wrapped in strikethrough (`WS-Tachado`).

### 4.5 Victory, Score and Progression

- Victory occurs when all pending words are found; the timer stops and input is
  disabled. `WordSearchMain` emits `finished(result)` to `GameHost`.
- Score formula (C7):

  ```text
  base  = words_found * 100 + max(0, par_seconds - elapsed_seconds) - hints_used * 50
  score = max(0, round(base * level_multiplier))
  ```

  Multipliers: `facil` 1.0, `medio` 1.25, `dificil` 1.5, `maestro` 2.0.
- `GameHost` validates and persists the result through
  `SaveManager.register_result()` + `save_to_file()`.
- `SaveManager` tracks per-game `CurrentLevelId`, `Plays`, `Wins`,
  `BestTimeSeconds`, `BestScore`; **20 wins** in the current level unlock the
  next level (logged in Spanish). Fácil is the default unlocked level.

### 4.6 Pause, Defeat and Exit

- Pause is owned by `GameHost`: real `get_tree().paused = true`, `set_paused(true)`
  on the minigame, and a `ResultModal` in `PAUSA` with `PROCESS_MODE_WHEN_PAUSED`.
- The timer stops while paused because `WordSearchMain._process` checks
  `_paused`; the modal message shows remaining hints (`La partida está en pausa.
  Pistas: N/3`).
- Abandoning a game via Back or pause-exit registers no win. Back/Reset with
  progress (`found > 0` or elapsed > 0) show a Spanish confirmation with
  `Cancelar`/`Continuar` focused first; Escape/Android back cancels. Defeat/
  victory modals are owned and shown by `GameHost`, not by `WordSearchMain`.

---

## 5. Architecture (Typed GDScript)

| File | Responsibility |
|---|---|
| `WordSearchMain.gd` | Only minigame node extending `MinigameBase`; wiring, timer, hints, score, result emission |
| `WordSearchMain.tscn` | HUD, board frame/board, footer word list, hint/reset/zoom buttons |
| `WordSearchBoard.gd` | Fit-cell layout, drag input, state rendering, invalid flash, 3 s hint highlight, zoom |
| `WordSearchRun.gd` | Per-game difficulty + shuffle-bag state |
| `DifficultyCatalog.gd` / `DifficultyConfig.gd` | Resource loading and validation |
| `WordSelection.gd` / `WordSelectionResult.gd` | Deterministic category/word pick |
| `ShuffleBagSystem.gd` / `WordSearchGenerator.gd` | Bag draws and board placement |
| `WordPath.gd` / `DragSelection.gd` / `WordPlacement.gd` / `GenerationResult.gd` | Pure geometry and data |
| `HintSystem.gd` | Per-level text hint catalog |

Contract rules:

- Pure rules (`RefCounted`/`Resource`) must not use `Node`, `SceneTree` or
  `get_node`.
- `WordSearchMain` emits `finished(result: Dictionary)`, `paused_requested()`
  and `back_requested()`; it never calls `SaveManager`, `SceneManager` or host
  nodes directly. `GameHost` owns pause, persistence, modals, retry and
  cleanup/navigation.
- Result payload: `game_id = "word_search"`, `level_id`, `won`, `time_seconds`,
  `score`, and `progress = {found, total, hints_used}`.

---

## 6. Acceptance Summary

- Four difficulties load and validate from `.tres`; deterministic parity
  vectors match `tests/fixtures/step4_parity.json`.
- Drag selection accepts straight pending words and rejects invalid/repeated
  selections with 0.5 s flash and no penalty.
- Exactly 3 hints per game, 3-second full-word highlight, `Sin pistas` at zero.
- Footer shows pending and strikethrough found words in Spanish.
- Score, stats, 20-win unlock, pause/retry/exit and cleanup work through
  `MinigameBase` + `GameHost` (verified headlessly by `GameHostLoopSmoke.gd`).
- No ads, no `.NET`/C# code, no color literals outside `Palette.gd`.
