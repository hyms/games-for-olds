# Word Search Art Direction — Sopa de Letras (SDD-WS-02)

> **Module:** Word Search minigame (`minigames/word_search/`).
> **Version:** 2.0 · active · updated 2026-12-18.
> **Inheritance:** follows the global rules in
> [`../art_direction.md`](../art_direction.md): palette matrix, typography roles,
> sharp pixel geometry, accessibility and shared components.
> **Implementation source of truth:** `autoloads/Palette.gd` (all color
> literals, `WS-*` scope) and `core/theme/style_factory.gd` (all `StyleBoxFlat`
> and runtime `Theme` through `ThemeManager.gd`).
>
> **Visual references (immutable):**
> [`images/wathersoup.jpeg`](images/wathersoup.jpeg) (gameplay screen),
> [`images/sub-manu.jpeg`](images/sub-manu.jpeg) (menu/selector),
> [`images/modals.jpeg`](images/modals.jpeg) (pause/victory/defeat modal).

---

## 1. Visual Intent

Sopa de Letras is a warm tabletop word puzzle: wood backdrop, cream cards,
coral found/selection accents and dark ink letters. It keeps the global pixel
art rigor (hard borders, sharp text, no blur/translucency in interactive
states) while using its own additive `WS-*` token scope instead of the cold
global HUD surfaces.

- **Mood:** calm, tactile, legible for adults 40+/60+, non-punitive.
- **Surface hierarchy:** wood scene background → cream board/footer cards →
  cream cells → coral found cells / highlight borders.
- **No color-only states:** selected, found and hint states always add border
  width and/or shape change; selection also draws a trace line.

---

## 2. Palette

### 2.1 Inherited global tokens used in Word Search

| Token | Hex | Use in Word Search |
|---|---|---|
| `text_dark` | `#101010` | Board letters, dark UI ink |
| `celda_seleccion` | `#6095FB` | Active selection cell fill |
| `trazo` | `#2B56B8` | Active selection cell border and trace line |
| `pista_acento` | `#F9881E` | 3 s hint highlight border (3 px) |
| `pista_borde` | `#8A4600` | Hint contrast border when text pairing is needed |
| `arena` | `#B0C2CC` | Disabled buttons (shared role) |
| `text_light` / `fondo` | `#FFFFFF` | Light text on dark/coral focus and hover states |

Cold surfaces (`placa`, `placa_header`/`HeaderBannerColor`, `turquesa`) are
**not** used as gameplay backgrounds inside Word Search.

### 2.2 Additive `WS-*` scope (`scope = word_search`)

Defined in `autoloads/Palette.gd` `SCOPES["word_search"]` and resolved through
`Palette.color_of(token, &"word_search")` or the `word_search` scope aliases.

| Token | Hex | Role |
|---|---|---|
| `WS-Fondo` / `ws_fondo` | `#A17A5B` | Wood scene background; idle cell border |
| `WS-MaderaBorde` / `ws_madera_borde` | `#3A2A1E` | Card, board, footer and button borders |
| `WS-MaderaSombra` / `ws_madera_sombra` | `#2E1D12` | Hard title/panel shadow |
| `WS-Crema` / `ws_crema` (alias `cream_yellow`) | `#EDE19E` | Warm difficulty band and hover/pressed fills |
| `WS-CremaBorde` / `ws_crema_borde` | `#C4B476` | Difficulty plate border |
| `WS-CremaSuave` / `ws_crema_suave` | `#F1EFE2` | Footer card, modal/plate interior, button hover |
| `WS-Celda` / `ws_celda` | `#F1EDE1` | Idle cell fill |
| `WS-Acento` / `ws_acento` | `#FD6D52` | Found cell fill, selection trace, primary buttons |
| `WS-EncontradoBorde` / `ws_encontrado_borde` | `#8E3B33` | Found cell/selection border, danger border |
| `WS-CeldaAviso` / `ws_celda_aviso` | `#B07259` | Hover/accent variant |
| `WS-CianTitulo` / `ws_cian_titulo` | `#65B9C4` | Title contrast on warm foreground |
| `WS-Tachado` / `ws_tachado` | `#9B4E48` | Strikethrough found words in footer, danger button fill |

Aliases (`ws_crema -> cream_yellow`, `ws_celda_borde -> ws_fondo`,
`encontrado -> ws_acento`, etc.) are lookups, never new color literals. No hex
or `Color(...)` literal is allowed outside `Palette.gd`.

---

## 3. Board, Cells and Input Feedback

- **Board panel:** `style_factory.board_frame()` on `BoardFrame` — `WS-Fondo`
  interior, 3 px `WS-MaderaBorde`, dashed-free hard edges, stepped pixel-grid
  corners (integer grid-aligned stairs, no smooth or fractional curve).
- **Layout:** grid fits available `WordSearchBoard` area; cell size is
  floored from min(fit width, fit height) with 4 px inner padding. Gap adapts:
  6 px (≤8×8), 4 px (≤10×10), 3 px (≤12×12), 2 px (15×15). Grid is centered.
- **Cell typography:** `PixelOperator.ttf`, size clamped 10–26 px
  (`round(cell_size × 0.62)`), `text_dark` letters centered in each cell.
- **Cell states:**

| State | Fill | Border | Non-color cue |
|---|---|---|---|
| Idle (`normal`) | `WS-Celda` `#F1EDE1` | `WS-Fondo` `#A17A5B`, 1 px | Flat pixel grid |
| Selected | `celda_seleccion` `#6095FB` | `trazo` `#2B56B8`, 2 px | Border grows 1→2 px; trace line drawn between locked endpoints |
| Found | `WS-Acento` `#FD6D52` | `WS-EncontradoBorde` `#8E3B33`, 2 px | Border grows; stays solid after selection clears |
| Hint | `WS-Celda` `#F1EDE1` | `pista_acento` `#F9881E`, 3 px | Border grows 1→3 px for 3 s |

- **Selection trace:** 4 px line in `WS-Acento` between endpoint cell centers
  plus 4 px endpoint circles, only while drag direction is locked.
- **Invalid feedback:** rejected path flashes in the selected style for `0.5 s`
  (`INVALID_FLASH_SECONDS`), no score/timer penalty.
- **Hint feedback:** pressing `Pista (N)` decrements the counter and calls
  `WordSearchBoard.flash_hint()` for the first pending word; the 3 px
  `pista_acento` outline remains for `3.0 s` (`HINT_FLASH_SECONDS`).
- **Zoom:** board scales around center pivot from `1.0×` to `2.5×` in `0.25`
  steps (`BtnZoomIn`, `BtnZoomOut`, reset on new game); board container clips
  within its layout.
- **Sharpness:** all drawn rectangles/lines are un-antialiased; font rendering
  uses the project `Nearest` filter convention.

---

## 4. HUD, Footer and Controls

- **TopHud** (`TopHud.tscn`, theme variation `TopHud` with `word_search`
  scope): title `SOPA DE LETRAS` (`PressStart2P` 14 px), subtitle
  `NIVEL N` + difficulty (`VCR_OSD_Mono` 14 px), timer `MM:SS` and counter
  `X/Y Palabras` (`VCR_OSD_Mono` 16 px), Back/Pause `PixelButton` controls
  ≥ 56×56 px. Title panel uses `WS-Crema` band with `WS-CremaBorde` border.
- **Board frame:** `BoardFrame` `PanelContainer` uses
  `style_factory.board_frame()` (wood interior, 3 px dark border).
- **Footer words panel:** `WordsPanel` uses `style_factory.word_panel()` —
  `WS-CremaSuave` fill, 3 px `WS-MaderaBorde`, hard offset shadow; wrapped
  `RichTextLabel` in `PixelOperator` lists pending words then found words with
  strikethrough colored `WS-Tachado`. Separator is `" | "`; all copy Spanish.
- **Action row:** `Pista (N)` / `Sin pistas` (disabled at 0), `Reiniciar`,
  `−`, `+` — all `PixelButton`-based with warm states:
  - Normal: `WS-Fondo` fill, `WS-MaderaBorde` border, `text_dark` label.
  - Hover/pressed: `WS-CremaSuave`/`WS-Crema` fills with press shift.
  - Focus: 3 px `text_light` ring; disabled: flat `arena` fill.
- **Modals** (`ResultModal.tscn`): backdrop `text_dark` at 72% alpha;
  card `WS-CremaSuave` + 3 px `WS-MaderaBorde` + hard shadow; title
  `PressStart2P` 16 px, message `AtkinsonHyperlegible` 18 px, metric
  `VCR_OSD_Mono` 20 px. Displayed by `GameHost` for pause (`PAUSA`), victory
  (`FELICIDADES`) and defeat (`FIN DE LA PARTIDA`); pause variant runs with
  `PROCESS_MODE_WHEN_PAUSED`.

---

## 5. Typography and Accessibility

- **Titles/headers:** `assets/fonts/PressStart2P.ttf`.
- **HUD, timer, counters, buttons, modals metrics:** `assets/fonts/VCR_OSD_Mono.ttf`.
- **Board letters and word list:** `assets/fonts/PixelOperator.ttf`.
- **Reading UI/modals body:** `assets/fonts/AtkinsonHyperlegible-Regular.ttf`
  and `Bold.ttf`.
- Text size scaling: Normal 20 px / Large 24 px / Extra large 28 px through
  `ThemeManager` (viewport and ≥ 56×56 touch targets never shrink).
- Contrast targets: body text ≥ 4.5:1, UI borders ≥ 3:1, checked via
  `Palette.contrast_ratio()`/`text_color()`/`border_color()` helpers.
- Board cell states never rely on color alone (border width + trace line).
- All visible strings are Spanish; documentation stays English.

---

## 6. Style Factory and Theme Variations

`core/theme/style_factory.gd` owns the visual definitions; scenes/scripts only
apply node-level overrides where documented:

| API/variation | Scope | Purpose |
|---|---|---|
| `build_theme(theme_id, "word_search")` / `ThemeManager` | `word_search` | Single runtime theme; all controls inherit |
| `board_frame()` | `word_search` | Wood board interior + 3 px dark border |
| `word_panel()` | `word_search` | Cream footer panel + hard shadow |
| `title_panel(&"word_search")` | `word_search` | TopHud panel with cream band |
| `WarmCard`, `WarmTitlePlate`, `WarmBadge`, `MetalPlate`, `WoodBackdrop` | `word_search`/global | Shared plates, badges and backdrops |
| `PixelButton`, `PixelButtonPrimary`, `PixelButtonDanger`, `GameCard` | `word_search` | Warm button roles/states |
| `TopHud`, `ResultModal`, `TransitionCurtain`, `BootProgress` | runtime theme | Shared component variations |
| `WordSearchMain._ready()` | script | Only `board_frame()`, `word_panel()` and word-list text color overrides |

Implementation notes:

- Current scenes/scripts use only `TopHud`, `PixelButton`, `ResultModal`,
  `WordSearchMain`, `WordSearchBoard`, `BoardFrame`/`Board` and
  `WordsPanel`/`WordList`.
- Tokens live only in `Palette.gd`; all `StyleBoxFlat` and the runtime theme
  are built only by `style_factory.gd` and applied by `ThemeManager.gd`.
- Pause, victory and defeat overlays all use the shared `ResultModal` owned by
  `GameHost`; the board is custom-drawn by `WordSearchBoard._draw()`.

---

## 7. Visual Regression Checklist

- [x] Palette literals only in `autoloads/Palette.gd`; `WS-*` scope wired.
- [x] Warm board/footer/tokens in `style_factory.gd` and `ThemeManager`.
- [x] Cell states use fill + border-width/line cues; hint 3 s, invalid 0.5 s.
- [x] Spanish UI labels and footer strikethrough found words.
- [x] Reference images linked under `images/` (no missing links).
- [ ] Manual side-by-side visual comparison with the three reference images.
- [ ] Device check at Normal/Large/Extra-large text without clipping.
- [ ] Device touch-target/contrast verification on Android.
