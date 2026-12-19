# Global Test Plan — Clásicos Mente Activa 2D

> **Global test/quality SDD.** Version 0.4 · active.
> Strategy, headless GDScript verification, core services, accessibility,
> stats and navigation. Game-specific cases live in
> [`docs/word_search/test.md`](word_search/test.md).
>
> **Related docs:** [Global spec](spec.md) · [Global plan](plan.md) ·
> [Word Search tests](word_search/test.md)

---

## 1. Strategy

### 1.1 Framework

- **Single runtime:** standard **Godot 4.8** with strictly typed GDScript tests.
  No external test framework or `.NET`/Mono dependency.
- **Unit/parity runner:** `tests/run_tests.gd` (`SceneTree` script). It loads
  `tests/unit/*Test.gd`, collects assertions through `tests/unit/TestAssert.gd`,
  prints `STEP4_TESTS passed=<n> failed=<n>`, and exits non-zero on failure.
- **Reference parity:** `tests/fixtures/step4_parity.json` holds frozen baseline
  vectors for generator grids/coordinates, selections and shuffle sequences.
- **Integration smoke:** `tests/integration/GameHostLoopSmoke.gd` drives real
  scenes through `SceneManager` and `SaveManager` for the full gameplay loop.
- **Headless execution:** commands must fail with non-zero exit code on failure.
- **Manual/device verification:** accessibility, Android lifecycle, visual
  fidelity and usability remain manual/deferred to Step 7/Phase 9.

### 1.2 Levels

| Level | When | Where |
|-------|------|-------|
| Headless parse check | Every change | `--headless --path . --check-only --quit` + per-file `--check-only --script` |
| Unit/parity | Every pure rule change | `tests/run_tests.gd` (`2307` assertions currently) |
| Integration smoke | Every host/UI change | `tests/integration/GameHostLoopSmoke.gd` (`591` checks, 20 cycles) |
| Device/accessibility | Before release | Editor + Android device |
| Usability | Before publishing | Users 40+ / 60+ |

### 1.3 Locked V2 Commands

```bash
GODOT_BIN=/home/helier/projects/Godot_v4.8-stable_linux.x86_64
"$GODOT_BIN" --headless --path . --check-only --quit
"$GODOT_BIN" --headless --path . -s res://tests/run_tests.gd
"$GODOT_BIN" --headless --path . -s res://tests/integration/GameHostLoopSmoke.gd
rg -n "\.cs|\.csproj|dotnet|C#" --glob '!docs/**' --glob '!.git/**' --glob '!.agents/**' .
```

Acceptance: parse exit `0`, runner exit `0` with `failed=0`, smoke exit `0` with
`failed=0`, `rg` returns no matches (exit `1`).

### 1.4 Baseline History

- Step 0 froze the legacy baseline and fixed 6 failing legacy tests (border
  contrast, hex format, out-of-bounds path text, counter mismatch, modal script
  binding). Legacy baseline recorded `122 passed / 0 failed / 122 total`.
- Steps 1–5 migrated to standard Godot 4.8 typed GDScript; current V2 verification
  is the headless runner + smoke above.

---

## 2. Environments

| ID | Environment | Use |
|----|-------------|-----|
| E1 | Godot editor, 360×640 | Daily development |
| E2 | Godot editor, 720×1280 | Intermediate scale |
| E3 | Low-end Android (2–3 GB RAM) | Minimum performance |
| E4 | Mid-range Android (4–6 GB RAM) | Reference |
| E5 | 20:9 screen | No clipping |
| E6 | Portrait tablet | Scaling/centering |
| E7 | Airplane mode | Fully offline |

Configurations: Normal / Large / Extra-large text; sound on/off; clean install
and upgrade with existing data.

---

## 3. Core Services

Status legend: `[x]` covered by headless checks; `[ ]` pending manual or
extended automated coverage.

### 3.1 `SaveManager`

| ID | Case | Expected | Status |
|----|------|----------|--------|
| `CORE-SAVE-01` | Default file creation | Valid JSON with `Version`, default `Settings`, empty-by-game `Stats` | [x] smoke/load |
| `CORE-SAVE-02` | Register result | `Plays`/`Wins` increment, best time/score only improve, 20-win unlock logs next level | [x] smoke 20 wins |
| `CORE-SAVE-03` | Corrupt JSON | Restore backup or defaults; no crash | [ ] extended test |
| `CORE-SAVE-04` | Safe write | Temp + backup + rename; no partial JSON | [x] code review/smoke file |
| `CORE-SAVE-05` | Version migration | Older `Version` migrates preserving settings/stats | [ ] extended test |
| `CORE-SAVE-06` | Reset stats | All games return to initial values | [ ] extended test |

### 3.2 `ThemeManager`

| ID | Case | Expected | Status |
|----|------|----------|--------|
| `CORE-THEME-01` | Theme change | `theme_changed` emitted; runtime theme updates | [x] code/headless boot |
| `CORE-THEME-02` | Text size | `set_text_size("large"/"xlarge")` signals; viewport/touch unchanged | [x] code/headless boot |
| `CORE-THEME-03` | Persistence | Text size/theme survives restart via `SaveManager` | [x] code path |

### 3.3 `AudioManager`

| ID | Case | Expected | Status |
|----|------|----------|--------|
| `CORE-AUDIO-01` | Bus volume | BGM/SFX volumes independent | [ ] extended test |
| `CORE-AUDIO-02` | Mute | No audio while muted | [ ] manual |
| `CORE-AUDIO-03` | Background | Audio pauses/resumes correctly | [ ] manual device |

### 3.4 Advertising

- The clean branch has no ad provider/autoload.
- `CORE-AD-*` banner tests are deferred/not applicable until Phase 8; the
  invariant **no ads in gameplay** is enforced and covered by Word Search design.

---

## 4. Stats and Progression

| ID | Case | Expected | Status |
|----|------|----------|--------|
| `STAT-01` | Per-game stats | Stats screen shows level, best time, best score | [ ] manual visual |
| `STAT-02` | Current level | Level advances through wins; unlock logged at 20 wins | [x] smoke |
| `STAT-03` | Best time | Faster time replaces best; slower does not | [x] SaveManager logic |
| `STAT-04` | Best score | Higher score replaces best; lower does not | [x] SaveManager logic |
| `STAT-05` | Abandoned game | No win/best time registered | [x] smoke pause-exit path |
| `STAT-06` | Reset | All games reset | [ ] manual |
| `STAT-07` | Persistence | Level/best values survive restart | [x] smoke saved JSON |

---

## 5. Accessibility

| ID | Case | Expected | Status |
|----|------|----------|--------|
| `UI-ACC-01` | Touch targets | ≥ 56×56 px on controls | [x] headless layout checks / [ ] device |
| `UI-ACC-02` | Normal text | Base ≥ 20 px | [x] theme constants |
| `UI-ACC-03` | Large text | Primary ≥ 24 px, controls ≥ 56×56 | [ ] device |
| `UI-ACC-04` | Extra-large text | Primary ≥ 28 px, no clipping | [ ] device |
| `UI-ACC-05` | No overflow | All screens at E1/E5/E6 | [ ] device |
| `UI-ACC-06` | Contrast | Text ≥ 4.5:1, borders ≥ 3:1 via `Palette` helpers | [x] automated helpers / [ ] visual |
| `UI-ACC-07` | Non-color cues | Selected/found/hint add border/shape cues | [x] board implementation |
| `UI-ACC-08` | Immediate feedback | < 0.2 s response | [ ] manual |
| `UI-ACC-09` | Reduced motion | If animated background active, stop it | [ ] pending |
| `UI-ACC-10` | No fine gestures | Every action has simple touch alternative | [x] drag + zoom buttons |

---

## 6. Navigation and Smoke

| ID | Case | Expected | Status |
|----|------|----------|--------|
| `NAV-01` | Main menu | Three game cards, Stats, Settings, Quit | [x] headless scene load |
| `NAV-02` | Enter game | Menu → selector → game | [x] smoke 20 cycles |
| `NAV-03` | Back navigation | Menu reachable in ≤ 2 touches | [x] smoke exit paths |
| `NAV-04` | Repeated entry/exit | 20 cycles without stale state | [x] smoke 20 cycles |
| `NAV-05` | Pending games | Tangram/Blocks locked with padlock + "Próximamente" | [x] menu code |
| `NAV-06` | System back | Predictable; no accidental exit | [ ] manual device |
| `NAV-07` | Rotation | Portrait-only | [x] project settings |
| `SMK-01` | Gameplay smoke | Enter, pause/resume/exit, win, save, return | [x] `GameHostLoopSmoke.gd` |
| `SMK-02` | Console | No new errors/warnings in V2 checks | [x] headless checks |

### 6.1 Startup and Loading

| ID | Case | Expected | Status |
|----|------|----------|--------|
| `BOOT-01` | Main scene | `Boot.tscn` loads splash/progress then threaded `MainMenu` | [x] headless boot |
| `BOOT-02` | Transition curtain | `SceneManager` curtain on every `go_to`/`go_to_packed` | [x] code/smoke navigation |
| `BOOT-03` | Cold start timing | < 3 s on device | [ ] device |

### 6.2 Rules Parity

| ID | Case | Expected | Status |
|----|------|----------|--------|
| `PAR-01` | Generator grids/coordinates | Same seed matches frozen reference fixture | [x] `ParityVectorsTest.gd` |
| `PAR-02` | Word selection | Category ids/words match fixture | [x] `ParityVectorsTest.gd` |
| `PAR-03` | Shuffle bag + restore | Sequence/state continuation match fixture | [x] `ParityVectorsTest.gd` |
| `PAR-04` | Pure rules isolation | No `Node`/`SceneTree`/`get_node` in pure rules | [x] grep/lint gate |

---

## 7. Performance and Stability

| ID | Case | Expected | Status |
|----|------|----------|--------|
| `PERF-01` | Low-end FPS | 60 fps stable (min 55) | [ ] device |
| `PERF-02` | Cold start | < 3 s to menu | [ ] device |
| `PERF-03` | Level load | < 0.5 s to playable board | [x] 15×15 gen ~70–85 ms headless |
| `PERF-04` | Memory | < 150 MB over 15 min | [ ] device |
| `PERF-05` | Scene changes | 20 entries/exits no leaks/errors | [x] smoke 0 orphans |
| `PERF-06` | Background | Restores state correctly | [ ] device |

---

## 8. Usability Protocol

With adults 40+/60+:

1. **Initial autonomy:** "Open the app, enlarge text and start a Word Search on
   Fácil." Success ≤ 45 s without assistance.
2. **Stats comprehension:** "Look at your level, best time and best score."
   Success: identifies all three without help.
3. **Exit without frustration:** "Exit halfway through a game." Success: finds
   Back or Pause on first try.

---

## 9. Traceability Matrix

| Spec area | Cases | Phase |
|-----------|-------|-------|
| §5.1 Main menu | `NAV-01` | 3 |
| §5.2 Stats | `STAT-01`, `STAT-06`, `STAT-07` | 3–5 |
| §5.3 Settings | `CORE-THEME-01`…`03`, `CORE-AUDIO-01`…`03` | 3 |
| §5.4 Gameplay | `SMK-01`, `NAV-02`, gameplay tests | 5 |
| §5.5 End of game | Score/stats tests, `STAT-02`…`05` | 5 |
| §5.6 Navigation | `NAV-01`…`NAV-07`, `BOOT-01`…`03` | 3–5 |
| §6 Accessibility | `UI-ACC-01`…`10` | 3–9 |
| §7 Platform/performance | `PERF-01`…`06`, `NAV-07` | 9 |
| §2/§6 Architecture/services | `CORE-SAVE-*`, `CORE-THEME-*`, `AUDIO`, `PAR-*` | 3–5 |
| §10 Persistence/stats | `CORE-SAVE-01`…`06`, `STAT-01`…`07` | 3–5 |

---

## 10. Regression and Exit Criteria

Before release:

1. Clean install and cold start.
2. Menu → stats → settings → all games.
3. Gameplay smoke for each implemented game.
4. Basic accessibility (`UI-ACC-01`…`08`).
5. 20 repeated scene/game entries.
6. Console with no new errors/warnings.
7. Airplane mode.
8. Upgrade over previous install.
9. One complete game of each modified game.

Do not release with an open **P0** (crash/block/data loss) or **P1** in
navigation, basic accessibility, stats or main flow.

---

## 11. Severities and Reporting

| Severity | Description | Example |
|----------|-------------|---------|
| P0 | Total blocker | App closes on entering a game |
| P1 | Prevents play or violates accessibility | Cannot complete level; text clipped |
| P2 | Annoying with workaround | Secondary button unresponsive |
| P3 | Cosmetic | Off-center text |

Report template: ID, title, severity, screen, environment, steps, expected
result, actual result, evidence, frequency, related case and notes.
