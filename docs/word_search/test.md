# Word Search Test Plan — Sopa de Letras

> **Module:** Word Search minigame (`minigames/word_search/`).
> **Status:** Steps 0–6 complete; headless pure/parity and integration smoke
> pass. Device/manual acceptance items remain open for Step 7/Phase 9.
> **Language rule:** `.md` docs in English; in-game copy is Spanish.
>
> **Related:** [Word Search spec](spec.md) · [Global test plan](../test.md) ·
> [Word Search plan](plan.md)

---

## 1. Test Strategy

- **Runtime:** standard **Godot 4.8** with typed GDScript tests; no external
  test framework, no `.NET`/Mono, no `dotnet` commands.
- **Pure rule/parity runner:** `tests/run_tests.gd` (`SceneTree` script) loads
  `tests/unit/*Test.gd`, collects assertions via `tests/unit/TestAssert.gd`,
  prints `STEP4_TESTS passed=<n> failed=<n>`, and exits non-zero on failure.
- **Reference parity:** `tests/fixtures/step4_parity.json` holds frozen vectors
  for generator grids/coordinates, word selections, shuffle sequences and
  catalog/hint behavior.
- **Integration smoke:** `tests/integration/GameHostLoopSmoke.gd` drives real
  scenes through `SceneManager`, `SaveManager` and `GameHost` for 20 cycles.
- **Parse gate:** project-wide `--check-only --quit`, plus per-file
  `--check-only --script` when touching scripts.
- **Manual/device checks:** touch feel, visual fidelity, accessibility, audio
  lifecycle, performance and Android export remain manual/Step 7.

### Commands

```bash
GODOT_BIN=/home/helier/projects/Godot_v4.8-stable_linux.x86_64
"$GODOT_BIN" --headless --path . --check-only --quit
"$GODOT_BIN" --headless --path . -s res://tests/run_tests.gd
"$GODOT_BIN" --headless --path . -s res://tests/integration/GameHostLoopSmoke.gd
rg -n "\.cs|\.csproj|dotnet|C#" --glob '!docs/**' --glob '!.git/**' --glob '!.agents/**' .
```

Acceptance: parse exit `0`; runner exit `0` with `failed=0`; smoke exit `0`
with `failed=0`; `rg` returns no matches (exit `1`).

### Current Headless Baseline

| Gate | Expected/current result |
|---|---|
| `--check-only --quit` | exit `0` |
| `tests/run_tests.gd` | `STEP4_TESTS passed=2307 failed=0` |
| `tests/integration/GameHostLoopSmoke.gd` | `STEP5_SMOKE checks=591 failed=0 cycles=20 wins=20 orphans_baseline=0 orphans_max=0 root_children=6` |
| Zero-.NET `rg` gate | no matches outside docs history |

---

## 2. Pure Rule and Parity Matrix

All items below run in `tests/run_tests.gd` (`[x]` = covered headlessly).

### 2.1 Path and Geometry — `WordPathTest.gd`

| ID | Case | Expected | Status |
|---|---|---|---|
| `WS-PATH-01` | Horizontal path | Includes endpoints, left→right cells | [x] |
| `WS-PATH-02` | Vertical path | Includes endpoints, top→bottom cells | [x] |
| `WS-PATH-03` | Diagonal paths | Both diagonal slopes supported | [x] |
| `WS-PATH-04` | Reversed direction | Path reversible without duplication | [x] |
| `WS-PATH-05` | Invalid alignment | Non-straight or non-unit vector rejected | [x] |
| `WS-PATH-06` | Unit direction check | Only 8 neighbor vectors accepted | [x] |

### 2.2 Drag Selection — `DragSelectionTest.gd`

| ID | Case | Expected | Status |
|---|---|---|---|
| `WS-DRAG-01` | Single cell press | One-cell completion rejected | [x] |
| `WS-DRAG-02` | Direction lock | First drag locks axis/diagonal | [x] |
| `WS-DRAG-03` | Axis snap | Later drag maps onto locked line | [x] |
| `WS-DRAG-04` | Out-of-bounds update | Ignored/clamped safely by coordinates | [x] |
| `WS-DRAG-05` | Cancel/release | Cancelled selection produces no completion | [x] |
| `WS-DRAG-06` | Reverse drag | Supports both directions along a line | [x] |

### 2.3 Difficulty Catalog — `DifficultyCatalogTest.gd`

| ID | Case | Expected | Status |
|---|---|---|---|
| `WS-CAT-01` | Load all | Four levels in order: fácil, medio, difícil, maestro | [x] |
| `WS-CAT-02` | Load by id | Returns matching resource; unknown/empty returns `null` | [x] |
| `WS-CAT-03` | Level number | 1-based index matching order | [x] |
| `WS-CAT-04` | Validation | Rejects bad grid size, directions, par and 80% minimum | [x] |
| `WS-CAT-05` | 80% floor | `eighty_percent(20)=16`, `eighty_percent(5)=4` | [x] |
| `WS-CAT-06` | Labels | Spanish display/board/summary labels formatted | [x] |

### 2.4 Shuffle Bag — `ShuffleBagSystemTest.gd`

| ID | Case | Expected | Status |
|---|---|---|---|
| `WS-BAG-01` | Deterministic seed | Same seed yields same sequence | [x] |
| `WS-BAG-02` | No repeat before exhaustion | Every item drawn once per cycle | [x] |
| `WS-BAG-03` | Reseed/reset | Sequence restarts deterministically | [x] |
| `WS-BAG-04` | State snapshot/restore | Restored bag continues exact sequence | [x] |
| `WS-BAG-05` | Remaining counts | Bag size/remaining items stay consistent | [x] |

### 2.5 Word Bank — `WordBankTest.gd`

| ID | Case | Expected | Status |
|---|---|---|---|
| `WS-BANK-01` | Category count | 10 category ids load from `.tres` | [x] |
| `WS-BANK-02` | Total word count | 693 normalized words across categories | [x] |
| `WS-BANK-03` | Normalization | Uppercase, accents stripped, no whitespace/invalid chars | [x] |
| `WS-BANK-04` | Unique/valid words | No empty/duplicate malformed entries | [x] |

### 2.6 Word Selection — `WordSelectionTest.gd`

| ID | Case | Expected | Status |
|---|---|---|---|
| `WS-SEL-01` | Deterministic seed | Same seed + category yields same picks | [x] |
| `WS-SEL-02` | Minimum word count | Honours 80% minimum per difficulty | [x] |
| `WS-SEL-03` | Category count | Draws 1/1/2/4 categories per difficulty | [x] |
| `WS-SEL-04` | Unique words | Selected words unique and length-valid | [x] |
| `WS-SEL-05` | Result shape | `WordSelectionResult` carries categories/words metadata | [x] |

### 2.7 Generator — `WordSearchGeneratorTest.gd`

| ID | Case | Expected | Status |
|---|---|---|---|
| `WS-GEN-01` | Target placement | Places target words at allowed directions | [x] |
| `WS-GEN-02` | 80% tolerance | Succeeds with ≥ 80% placed and reports missing | [x] |
| `WS-GEN-03` | No overlap conflict | Crossings only where letters match | [x] |
| `WS-GEN-04` | Grid dimensions | Grid rows/columns match difficulty size | [x] |
| `WS-GEN-05` | Determinism | Same config/seed matches parity fixture | [x] |
| `WS-GEN-06` | Difficulty directions | Easy restricts directions; master allows all 8 | [x] |
| `WS-GEN-07` | Path read | `read_path(start,end)` returns placed word or empty | [x] |
| `WS-GEN-08` | 15×15 timing | 15×15 placement completes well under 0.5 s | [x] |

### 2.8 Hints — `HintSystemTest.gd`

| ID | Case | Expected | Status |
|---|---|---|---|
| `WS-HINT-01` | Per-level catalog | Each difficulty returns 3 Spanish hints | [x] |
| `WS-HINT-02` | Invalid level | Empty/unknown returns fallback/no hints gracefully | [x] |
| `WS-HINT-03` | Draw order access | `get_hints()` returns ordered copies | [x] |
| `WS-HINT-04` | UI highlight rule | 3 hints/game, 3 s full-word highlight, non-color 3 px border | [x] smoke + code review |

### 2.9 Per-Game Run — `WordSearchRunTest.gd`

| ID | Case | Expected | Status |
|---|---|---|---|
| `WS-RUN-01` | Default difficulty | Resolves `facil` when unset | [x] |
| `WS-RUN-02` | Select/resolve | Selected difficulty returned without global state | [x] |
| `WS-RUN-03` | Reset | Clears selection and bag | [x] |
| `WS-RUN-04` | Seeded picks | Seed controls bag/word selection deterministically | [x] |
| `WS-RUN-05` | Independent instances | Two runs do not share mutable state | [x] |

### 2.10 Reference Parity — `ParityVectorsTest.gd`

| ID | Case | Expected | Status |
|---|---|---|---|
| `WS-PAR-01` | Generator vectors | Grids and placements match `fixtures/step4_parity.json` | [x] |
| `WS-PAR-02` | Selection vectors | Category ids/words match fixture | [x] |
| `WS-PAR-03` | Shuffle vectors | Draw sequences and continuation match fixture | [x] |
| `WS-PAR-04` | Catalog/hint vectors | Level metadata and hint strings match fixture | [x] |
| `WS-PAR-05` | Pure isolation | Pure rules avoid `Node`/`SceneTree`/`get_node` | [x] grep/lint gate |

---

## 3. Integration Smoke — `GameHostLoopSmoke.gd`

Runs 20 cycles of menu → difficulty selector → game → pause/resume/exit →
drag selection → win → save → menu with real scenes/services.

| ID | Case | Expected | Status |
|---|---|---|---|
| `WS-INT-01` | Enter game | Selector launches `GameHost` with chosen difficulty | [x] smoke |
| `WS-INT-02` | Pause/resume | Tree pauses, modal processes while paused, timer/input stop, resume restores | [x] smoke |
| `WS-INT-03` | Pause exit | No win registered; cleanup restores unpaused tree/menu | [x] smoke |
| `WS-INT-04` | Drag/selection | Board accepts straight selection and `WordSearchBoard` path | [x] smoke |
| `WS-INT-05` | Hint | 3 hints, 3 s highlight window and button text update | [x] smoke/unit helpers |
| `WS-INT-06` | Win | All words found emits result, shows `FELICIDADES`, saves stats | [x] smoke |
| `WS-INT-07` | Retry/reset | New board resets timer, hints, zoom and pending list | [x] smoke/code |
| `WS-INT-08` | Stats | `Plays`/`Wins`/best time/score and 20-win unlock update | [x] smoke 20 wins |
| `WS-INT-09` | Navigation cleanup | Returns to menu/selector; pending config cleared | [x] smoke |
| `WS-INT-10` | Orphans/root nodes | Orphan count stable (`baseline=0`, `max=0`), `root_children=6` | [x] smoke |
| `WS-INT-11` | No stationarity leak | 20 cycles keep repeated entry/exit clean with no pause leak | [x] smoke |

---

## 4. UI, Accessibility and Manual Checks

| ID | Case | Expected | Status |
|---|---|---|---|
| `WS-UI-01` | TopHud content | `SOPA DE LETRAS`, difficulty/level, timer, `X/Y Palabras` | [x] code/smoke |
| `WS-UI-02` | Footer wrapping | Pending words first; found words wrapped with `WS-Tachado` strikethrough | [x] code |
| `WS-UI-03` | Hint button states | `Pista (3..1)`, `Sin pistas` disabled at 0 | [x] code |
| `WS-UI-04` | Cell states | Idle/selected/found/hint distinguishable by border width/shape + color | [x] code |
| `WS-UI-05` | Invalid feedback | 0.5 s flash, no penalty, repeat words rejected | [x] code/unit |
| `WS-UI-06` | Touch targets | All game buttons ≥ 56×56 px | [x] layout/code / [ ] device |
| `WS-UI-07` | Warm palette only | `WS-*` scope; no cold `Placa`/`HeaderBannerColor`/`Turquesa` in game | [x] palette audit |
| `WS-UI-08` | Spanish copy | All labels/modals/footer strings Spanish | [x] code review |
| `WS-UI-09` | Text sizes | Normal/Large/Extra large without clipping | [ ] device |
| `WS-UI-10` | Visual references | Compare with `images/wathersoup.jpeg`, `sub-manu.jpeg`, `modals.jpeg` | [ ] manual |
| `WS-UI-11` | Contrast | Text ≥ 4.5:1, borders ≥ 3:1 in warm scope | [x] automated helpers / [ ] visual |
| `WS-UI-12` | Zoom | 1.0×–2.5× in 0.25 steps, reset on new game | [x] code / [ ] touch feel |
| `WS-UI-13` | Android lifecycle | Pause/background/audio behaves correctly | [ ] device |
| `WS-UI-14` | Performance | 60 fps low-end; load < 0.5 s | [x] gen timing / [ ] device |

---

## 5. Severity and Exit Criteria

| Severity | Description | Example |
|---|---|---|
| P0 | Blocker/data loss/crash | Entering game freezes; save corrupts |
| P1 | Prevents play or accessibility failure | Board cannot be selected; clipped text |
| P2 | Annoying with workaround | Footer wraps awkwardly; hint button unclear |
| P3 | Cosmetic | Slight offset in label |

No release with an open P0/P1 in navigation, gameplay, persistence,
accessibility or Android lifecycle. Every pure rule change must be paired with
runner parity/unit coverage, and host/UI changes must keep the 20-cycle smoke
and zero-orphan checks green.
