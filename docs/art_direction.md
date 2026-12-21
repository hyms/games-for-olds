# Global Art Direction — Clásicos Mente Activa 2D

> **Global visual SDD (master).** Version 1.2 · active · updated 2026-12-18.
> Applies to every screen and minigame. Word Search-specific layout/metrics live
> in [`word_search/art_direction.md`](word_search/art_direction.md), which
> inherits this document's palette, typography and accessibility rules.
>
> **Implementation source of truth:** `autoloads/Palette.gd` is the only project
> file with color literals; `core/theme/style_factory.gd` is the only file that
> builds `StyleBoxFlat`/runtime `Theme`; `core/ThemeManager.gd` applies the
> theme to the scene tree.

---

## 1. Scope and Authority

- This document is the global source of truth for presentation rules,
  accessibility, shared components, typography roles, the global palette matrix
  and visual inheritance policy.
- Board metrics, game layouts, zoom, footer and gameplay feedback belong to the
  minigame's own art direction.
- Precedence: **palette matrix (§4) + inheritance rules (§7)** > this document >
  minigame art direction > local implementation. Temporary deviations must be
  documented in the minigame.

---

## 2. Global Screen and Pixel-Art Rules

- **Sharp rendering:** `Texture Filter = Nearest`; no anti-aliasing; no mipmaps
  where inapplicable. `anti_aliasing = false`; corners follow the pixel grid
  with integer stepped pixel-grid corners (`6 px` stair, `2 px` steps on shared
  buttons/plaques) and no smooth or fractional curves. A forced square-only
  rule is retired. Reference cards/buttons use stepped pixel-grid corners.
- **Hard retro geometry:** integer borders (2 px standard, 3 px focus/hint),
  hard offset shadows, solid fills in active/found states (no translucent
  "ghost" modulations).
- **States never color-only:** shape, border width, icon or underline changes
  accompany color.
- **Background:** themeable light base (`fondo` token = `#FFFFFF` global).
- **Safe area:** root `MarginContainer` with device-safe margins; base layout
  guidance top ≥ 32 px, sides/bottom ≥ 8 px (scene-specific minimums in game
  docs).
- **Accessibility:** touch targets ≥ **56×56 px logical**; text contrast ≥ 4.5:1,
  UI borders ≥ 3:1; text sizes Normal 20 px / Large 24 px / Extra large 28 px
  without reducing touch targets.

---

## 3. Theme and Token Application

- `autoloads/Palette.gd` (autoload `Palette`) stores every color literal in
  `TOKENS` (global) and `SCOPES` (`word_search` `WS-*` tokens), plus aliases and
  semantic helpers (`color_of`, `text_color`, `border_color`, `opaque`,
  `with_alpha`, `found_color`). No hex/`Color(...)` literal is allowed in any
  other script, scene or `.tres`.
- `core/theme/style_factory.gd` builds every `StyleBoxFlat` and the single
  runtime `Theme` (`build_theme(theme_id, scope)`), including variations for
  `TopHud`, `PixelButton` (`PixelButtonPrimary`, `PixelButtonDanger`,
  `GameCard`), `ResultModal`, `ResultBackdrop`, `WarmCard`,
  `WarmTitlePlate`, `WarmBadge`, `MetalPlate`, `WoodBackdrop`,
  `TransitionCurtain`, `BootProgress`, and label roles.
- `core/ThemeManager.gd` applies the runtime theme to `get_tree().root.theme`,
  tracks `current_theme` / `current_text_size`, persists settings through
  `SaveManager` and emits `theme_changed` / `text_size_changed`.
- Scenes and scripts use **theme type variations**; no ad-hoc scene color
  properties. The only script style overrides are documented local panel
  styles built through `style_factory.gd` (`WordSearchMain` board/footer).
- `Panel`/`PanelContainer`/`Label`/`Button` colors come from `Palette` tokens;
  `ThemeManager.get_theme_data()` exposes resolved token values for runtime
  consumers.

---

## 4. Immutable Global Palette Matrix

**Canonical:** names, roles and values below are the global reference.
Word Search's additive `WS-*` scope is documented in
[`word_search/art_direction.md` §2.2](word_search/art_direction.md) and mapped
through `Palette` aliases.

| Token (`Palette` key) | Hex | Role |
|---|---|---|
| `fondo` / `BackgroundColor` | `#FFFFFF` | Base app/light background; `TextLight` alias |
| `placa_header` / `HeaderBannerColor` | `#A0BFC7` | Header banner / plate accent |
| `tinta` / `Borde` / `SubheaderBannerColor` | `#4E6077` | Primary text/border on light surfaces |
| `arena` / `Arena` | `#B0C2CC` | Soft secondary surfaces |
| `celda_idle` / `CellIdleBackgroundColor` | `#EBF2F5` | Idle cell/grid background (global scope) |
| `celda` | `#FFFCFB` | Light cell/panel fill |
| `placa` | `#EFEFEE` | Plate/modal interior |
| `text_dark` / `TextDark` | `#101010` | Base dark text / dark surfaces |
| `turquesa` / `Turquesa` | `#099C92` | Found/selection accent (global scope) |
| `cian` / `Cian` | `#08D0DF` | Secondary accent |
| `amarillo` / `Amarillo` | `#FDC109` | Secondary/warm accent |
| `celda_seleccion` | `#6095FB` | Active selection (global scope) |
| `trazo` | `#2B56B8` | Trace line/indicator |
| `encontrada_borde` | `#06706A` | Found-state border |
| `pista_acento` | `#F9881E` | Hint highlight |
| `pista_borde` | `#8A4600` | Hint border |
| `sombra` | `#8A9AAA` | Hard decorative shadow |
| `celebration_red` / `CelebrationRed` | `#B45252` | Celebration/confetti warm accent (additive) |
| `cream_yellow` / `CreamYellow` / `WS-Crema` | `#EDE19E` | Warm difficulty band (additive, Word Search) |

**Word Search additive scope (`scope = word_search`):**

| Token | Hex | Role |
|---|---|---|
| `ws_fondo` | `#A17A5B` | Wood scene background / cell border alias |
| `ws_madera_borde` | `#3A2A1E` | Card/board/footer/button border |
| `ws_madera_sombra` | `#2E1D12` | Hard title/shadow |
| `ws_crema_borde` | `#C4B476` | Difficulty plate border |
| `ws_crema_suave` | `#F1EFE2` | Time box/footer card |
| `ws_celda` | `#F1EDE1` | Idle cell fill |
| `ws_acento` | `#FD6D52` | Selection/found coral accent |
| `ws_encontrado_borde` | `#8E3B33` | Found/selection border |
| `ws_celda_aviso` | `#B07259` | Hover/accent variant |
| `ws_cian_titulo` | `#65B9C4` | Word Search title on wood |
| `ws_tachado` | `#9B4E48` | Strikethrough/found footer text |

Token aliases are not new colors (`borde -> tinta`, `text_light -> fondo`,
`ws_crema -> cream_yellow`, `ws_celda_borde -> ws_fondo`, etc.). Any new color
requires approval in this document and an entry in `Palette.gd`.

---

## 5. Shared Base Components

Reusable scenes live in `res://scenes/ui/components/`; scripts live in
`res://core/ui/`.

| Component | Purpose | Visual guide |
|---|---|---|
| `PixelButton.tscn` (`PixelButton`) | Single action button with roles (`primary`, `secondary`, `danger`, `card`) | ≥ 56×56 px, normal/hover/pressed/focus/disabled states, unified 3-color `PixelFrame` (fill + dark border/hard shadow + light highlight), stepped 6 px/2 px corners, focus ring 3 px, pressed shift 2 px, shadow offset 3 px (hover 4 px) |
| `TopHud.tscn` (`TopHud`) | Minigame header: Back, title, Pause, subtitle, timer/counter badge | Compose title/badge tokens; emits `back_pressed`, `pause_pressed`; supports hiding counters/pause |
| `ResultModal.tscn` (`ResultModal`) | Pause, victory and defeat modal | Backdrop + card, `setup(mode, data)`, emits `action_selected(id)`, processes while paused for pause variant |
| Panels/plates (`WarmCard`, `WarmTitlePlate`, `WarmBadge`, `MetalPlate`, `WoodBackdrop`) | Cards, title plates, badges, backdrops | Built in `style_factory.gd`; no scene color literals |
| `TransitionCurtain` | Scene transition overlay owned by `SceneManager` | Wood backdrop, blocks input while visible |

Minigames compose these pieces and may adjust local metrics without redefining
token semantics or duplicating scene-level color literals.

---

## 6. Global Typography Roles

| Role | Font | Use |
|---|---|---|
| Display / title | `assets/fonts/PressStart2P.ttf` | Screen titles, prominent modal titles |
| HUD / mono / technical UI | `assets/fonts/VCR_OSD_Mono.ttf` | Timer, counters, interface/modal buttons |
| Grid / game content | `assets/fonts/PixelOperator.ttf` | Board letters, game word lists |
| Accessible reading UI | `assets/fonts/AtkinsonHyperlegible-Regular.ttf` / `Bold.ttf` | Menus, settings, help, long text |

Use `Nearest` filtering; keep hierarchy readable at 360×640, 20:9 and tablet.

---

## 7. Visual Inheritance Rules

1. **Inherited (immutable):** global palette tokens, state color semantics,
   base component styles/relief and typography roles.
2. **Minigame-owned:** layout, spacing, board metrics, controls (zoom), HUD/
   footer composition, local animations/copy, always within accessibility rules.
3. **Allowed local overrides:** metric/composition adjustments for visual
   reference fidelity; document exceptions in the minigame doc.
4. **Local additive tokens:** a minigame may define a prefixed token scope
   (e.g. `WS-*`) extending the global matrix without replacing global tokens.

---

## 8. Master Index — Minigame Art Directions

| Minigame | Document | Scope |
|---|---|---|
| Sopa de Letras (Word Search) | [`word_search/art_direction.md`](word_search/art_direction.md) | Wood/cream/coral `WS-*` sub-palette, board/HUD/footer/zoom/modal metrics; inherits global rules |
| Future minigames | `docs/<game>/art_direction.md` | Add one row per minigame with the same inheritance convention |

---

## 9. Micro-animations and Feedback

- **Selection/press:** immediate response (< 0.2 s) with press shift/border cue.
- **Found/invalid:** brief cell feedback; invalid selection flashes ~0.5 s
  without penalty; found cells stay solid with border reinforcement.
- **Hint:** full pending word highlighted with `pista_acento` border for 3 s.
- **Transitions/modals:** short and legible; pause modal shown in `PAUSA`,
  victory in `FELICIDADES`, defeat in `FIN DE LA PARTIDA`.

---

## 10. Implementation References

- `autoloads/Palette.gd` — token matrix and semantic helpers
- `core/theme/style_factory.gd` — all `StyleBoxFlat` and runtime `Theme`
- `core/ThemeManager.gd` — runtime theme application and signals
- `core/ui/{top_hud,pixel_button,result_modal}.gd` and
  `scenes/ui/components/*.tscn` — shared components
- `docs/word_search/art_direction.md` — Word Search inherited example
