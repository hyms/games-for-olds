# Fonts

Fonts included for Sopa de Letras according to `docs/word_search/spec.md` §1:

| File | License | License file | Use (spec §1) |
|------|---------|--------------|---------------|
| `PressStart2P.ttf` | SIL OFL 1.1 | `OFL-PressStart2P.txt` | §1.1 Main titles, banners, victory modals and highlighted timer numbers |
| `VCR_OSD_Mono.ttf` | Freeware | `VCR-OSD-Mono-LICENSE.txt` | §1.2 Control HUD, timer, progress counter, `PixelButton` and CRT/arcade messages |
| `PixelOperator.ttf` | CC0 1.0 | `CC0-PixelOperator.txt` | §1.3 Board cells (`PixelCell`), letter grid and pending word list |
| `AtkinsonHyperlegible-Regular.ttf` | SIL OFL 1.1 | `OFL-AtkinsonHyperlegible.txt` | Global accessible UI (`core/AccessibleTheme.tres`) |
| `AtkinsonHyperlegible-Bold.ttf` | SIL OFL 1.1 | `OFL-AtkinsonHyperlegible.txt` | Bold UI (punctuation and emphasis) |

## Decisions (spec §1)

- **Board letters and word list:** `PixelOperator.ttf`, pixel font with high
  legibility that replaces `PressStart2P.ttf` for cells (spec §1.3).
- **HUD, timer, counters and buttons:** `VCR_OSD_Mono.ttf`, CRT/arcade style (spec §1.2).
- **Titles and modals:** `PressStart2P.ttf`, 8×8 grid matching the visual reference.
  Game words normalize to A–Z without accents or Ñ, so it covers every needed glyph.
- **Global accessible UI:** Atkinson Hyperlegible (Braille Institute, 40+/60+ profile),
  default font in `core/AccessibleTheme.tres` for the rest of the app.

## Use in Godot

- The global theme (`core/AccessibleTheme.tres`) references
  `AtkinsonHyperlegible-Regular.ttf` as `default_font`.
- Board cells load `PixelOperator.ttf` through the gameplay GDScript module.
- HUD/buttons use `VCR_OSD_Mono.ttf` through Theme type variations built in
  `core/theme/style_factory.gd` (applied by `TopHud.tscn` / `PixelButton.tscn`).

## Changing Fonts

1. Add the `.ttf/.otf` file here with its license.
2. Update the GDScript constants and scenes that reference the font.
3. Record the change in `docs/art_direction.md` §4 and `assets/asset-manifest.json`.

> Note: `VCR_OSD_Mono.ttf` (renamed from `VCR OSD Mono.ttf` to avoid spaces in the
> resource path) is freeware from dafont.com, not OFL; `PixelOperator.ttf` is CC0 1.0.
> Both licenses are documented in `VCR-OSD-Mono-LICENSE.txt` and
> `CC0-PixelOperator.txt`.
