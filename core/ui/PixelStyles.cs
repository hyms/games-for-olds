using Godot;
using System;
using System.Collections.Generic;
using ClasicosMenteActiva.core;

/// <summary>
///     Fábrica de estilos "pixel art limpio" del proyecto.
///     Fuente única de valores: <c>docs/art_direction.md</c>
///     (plantilla <c>docs/word_search/wathersoup.jpg</c>).
///     Los contrastes se verifican en <c>tests/unit/PixelStylesTest.cs</c>.
///     Equivalente C# de <c>core/ui/PixelStyles.gd</c>.
/// </summary>
public static class PixelStyles
{
    // --- Textura de esquina --------------------------------------------------
    public const int Radius = 0; // Esquinas cuadradas: regla de oro pixel art (spec §2)

    // --- Paleta base (tokens resolved through Palette.gd autoload) ------------
    public static readonly Color Fondo = PaletteTokens.G("fondo");
    public static readonly Color Arena = PaletteTokens.G("arena");
    public static readonly Color Celda = PaletteTokens.G("celda");
    public static readonly Color CeldaIdle = PaletteTokens.G("celda_idle");
    public static readonly Color CeldaSeleccion = PaletteTokens.G("celda_seleccion");
    public static readonly Color Placa = PaletteTokens.G("placa");
    public static readonly Color PlacaHeader = PaletteTokens.G("placa_header");
    public static readonly Color Tinta = PaletteTokens.G("tinta");
    public static readonly Color Borde = PaletteTokens.G("borde");
    public static readonly Color Sombra = PaletteTokens.G("sombra");
    public static readonly Color TextDark = PaletteTokens.G("text_dark");
    public static readonly Color TextLight = PaletteTokens.G("text_light");
    public static readonly Color BiselClaro = PaletteTokens.G("bisel_claro");
    public static readonly Color BiselOscuro = PaletteTokens.G("bisel_oscuro");

    public const int ButtonIconSize = 16;

    // --- Acentos -------------------------------------------------------------
    public static readonly Color Turquesa = PaletteTokens.G("turquesa");
    public static readonly Color Cian = PaletteTokens.G("cian");
    public static readonly Color Amarillo = PaletteTokens.G("amarillo");
    public static readonly Color CelebrationRed = PaletteTokens.G("celebration_red");
    public static readonly Color CreamYellow = PaletteTokens.G("cream_yellow");

    // --- Tokens locales de Word Search (WS-*, scoped) ------------------------
    public static readonly Color WSFondo = PaletteTokens.Ws("fondo");
    public static readonly Color WSMaderaBorde = PaletteTokens.Ws("madera_borde");
    public static readonly Color WSCrema = PaletteTokens.Ws("crema");
    public static readonly Color WSCremaBorde = PaletteTokens.Ws("crema_borde");
    public static readonly Color WSCremaSuave = PaletteTokens.Ws("crema_suave");
    public static readonly Color WSCelda = PaletteTokens.Ws("celda");
    public static readonly Color WSAcento = PaletteTokens.Ws("acento");
    public static readonly Color WSEncontradoBorde = PaletteTokens.Ws("encontrado_borde");
    public static readonly Color WSCeldaAviso = PaletteTokens.Ws("celda_aviso");
    public static readonly Color WSCianTitulo = PaletteTokens.Ws("cian_titulo");
    public static readonly Color WSMaderaSombra = PaletteTokens.Ws("madera_sombra");
    public static readonly Color WSTachado = PaletteTokens.Ws("tachado");

    // --- Estados del tablero -------------------------------------------------
    public static readonly Color Trazo = PaletteTokens.G("trazo");
    public static readonly Color EncontradaBorde = PaletteTokens.G("encontrada_borde");
    public static readonly Color PistaBorde = PaletteTokens.G("pista_borde");
    public static readonly Color PistaAcento = PaletteTokens.G("pista_acento");

    /// <summary>Contraste WCAG 2.1 entre dos colores (1.0 – 21.0).</summary>
    public static float ContrastRatio(Color a, Color b)
    {
        var light = Mathf.Max(Luminance(a), Luminance(b));
        var dark = Mathf.Min(Luminance(a), Luminance(b));
        return (light + 0.05f) / (dark + 0.05f);
    }

    /// <summary>Fuente PixelOperator para celdas del tablero (spec §1.3).</summary>
    public static Font CellFont { get; private set; }

    /// <summary>Fuente VCR OSD Mono para HUD, cronómetro y acciones (spec §1.2).</summary>
    public static Font HudFont { get; private set; }

    /// <summary>Fuente Atkinson Hyperlegible para menús y textos accesibles.</summary>
    public static Font UiFont { get; private set; }

    /// <summary>Fuente PressStart2P para botones HUD con peso gráfico de display (art_direction §2.1).</summary>
    public static Font DisplayFont { get; private set; }

    static PixelStyles()
    {
        CellFont = LoadFont("res://assets/fonts/PixelOperator.ttf");
        HudFont = LoadFont("res://assets/fonts/VCR_OSD_Mono.ttf");
        UiFont = LoadFont("res://assets/fonts/AtkinsonHyperlegible-Regular.ttf");
        DisplayFont = LoadFont("res://assets/fonts/PressStart2P.ttf");
    }

    private static Font LoadFont(string path)
    {
        return ResourceLoader.Exists(path) ? GD.Load<Font>(path) : null;
    }

    private static readonly Dictionary<string, StyleBoxFlat> _styleCache = new();

    private static StyleBoxFlat Cached(string themeId, string key, Func<StyleBoxFlat> build)
    {
        var cacheKey = $"{themeId}:{key}";
        if (!_styleCache.TryGetValue(cacheKey, out var box))
        {
            box = build();
            _styleCache[cacheKey] = box;
        }
        return box;
    }

    /// <summary>Color de texto legible sobre un relleno: blanco, tinta o tinta oscura.</summary>
    public static Color TextColor(Color fill)
    {
        var best = TextLight;
        var bestRatio = ContrastRatio(best, fill);

        foreach (var candidate in new[] { Tinta, TextDark })
        {
            var ratio = ContrastRatio(candidate, fill);
            if (ratio > bestRatio)
            {
                best = candidate;
                bestRatio = ratio;
            }
        }

        return best;
    }

    /// <summary>Borde legible sobre un relleno: tinta si alcanza 3:1, si no un tono oscuro o claro según el fondo.</summary>
    public static Color BorderColor(Color fill)
    {
        if (ContrastRatio(Tinta, fill) >= 3.0f) return Tinta;
        return ContrastRatio(TextDark, fill) >= 3.0f ? TextDark : TextLight;
    }

    /// <summary>Placa de encabezado, cronómetro o modal: crema suave con borde madera 2px y padding interno (Word Search, rev. 1.1). Devuelto desde caché flyweight por themeId; no mutar.</summary>
    public static StyleBoxFlat Plate(string themeId = "classic") => Cached(themeId, nameof(Plate), BuildPlate);

    private static StyleBoxFlat BuildPlate()
    {
        var box = MakeBox(WSCremaSuave, WSMaderaBorde, 2, Radius);
        box.ContentMarginLeft = 12.0f;
        box.ContentMarginRight = 12.0f;
        box.ContentMarginTop = 4.0f;
        box.ContentMarginBottom = 4.0f;
        return box;
    }

    /// <summary>Panel del título principal: fondo madera WS-Fondo con borde madera, borde pixel 2px (sin placa fría). Devuelto desde caché flyweight por themeId; no mutar.</summary>
    public static StyleBoxFlat TitlePanel(string themeId = "classic") => Cached(themeId, nameof(TitlePanel), BuildTitlePanel);

    private static StyleBoxFlat BuildTitlePanel()
    {
        var box = new StyleBoxFlat
        {
            BgColor = Opaque(PlacaHeader),
            BorderColor = Opaque(Borde),
            AntiAliasing = false,
            CornerDetail = 2
        };
        box.SetBorderWidthAll(2);
        // 1px top highlight: reduce top border width for "lit-from-above" effect
        box.BorderWidthTop = 1;
        // Hard retro drop shadow: 2px offset down-right in dark teal
        box.ShadowSize = 2;
        box.ShadowColor = Opaque(Tinta);
        box.ShadowOffset = new Vector2(2, 2);
        // Generous content margins for the taller 72px banner
        box.ContentMarginLeft = 16.0f;
        box.ContentMarginRight = 16.0f;
        box.ContentMarginTop = 10.0f;
        box.ContentMarginBottom = 10.0f;
        return box;
    }

    /// <summary>Panel del título de Word Search: fondo madera WS-Fondo sobre el lienzo de escena (sin placa fría). Devuelto desde caché flyweight por themeId; no mutar.</summary>
    public static StyleBoxFlat WordSearchTitlePanel(string themeId = "classic") => Cached(themeId, nameof(WordSearchTitlePanel), BuildWordSearchTitlePanel);

    private static StyleBoxFlat BuildWordSearchTitlePanel()
    {
        var box = MakeBox(WSFondo, WSMaderaBorde, 2, Radius);
        box.ContentMarginLeft = 16.0f;
        box.ContentMarginRight = 16.0f;
        box.ContentMarginTop = 10.0f;
        box.ContentMarginBottom = 10.0f;
        return box;
    }

    /// <summary>
    ///     Banda de dificultad: acento cálido <c>CreamYellow</c> (WS-Crema) con borde pixel 2px,
    ///     según la referencia wathersoup. Texto oscuro <c>TextDark</c> encima (14.4:1).
    ///     Borde WS-CremaBorde (rev. 1.1) en lugar de Borde frío. Devuelto desde caché flyweight por themeId; no mutar.
    /// </summary>
    public static StyleBoxFlat SubtitlePanel(string themeId = "classic") => Cached(themeId, nameof(SubtitlePanel), BuildSubtitlePanel);

    private static StyleBoxFlat BuildSubtitlePanel()
    {
        var box = new StyleBoxFlat
        {
            BgColor = Opaque(CreamYellow),
            BorderColor = Opaque(WSCremaBorde),
            AntiAliasing = false,
            CornerDetail = 1
        };
        box.SetBorderWidthAll(2);
        box.SetCornerRadiusAll(0);
        box.ContentMarginLeft = 18.0f;
        box.ContentMarginRight = 18.0f;
        box.ContentMarginTop = 2.0f;
        box.ContentMarginBottom = 2.0f;
        return box;
    }

    /// <summary>Marco del tablero: fondo madera WS-Fondo con borde WS-MaderaBorde de 3 px, plano (sin sombra). Devuelto desde caché flyweight por themeId; no mutar.</summary>
    public static StyleBoxFlat BoardFrame(string themeId = "classic") => Cached(themeId, nameof(BoardFrame), BuildBoardFrame);

    private static StyleBoxFlat BuildBoardFrame()
    {
        var box = MakeBox(WSFondo, WSMaderaBorde, 3, Radius, false);
        box.ContentMarginLeft = 10.0f;
        box.ContentMarginRight = 10.0f;
        box.ContentMarginTop = 10.0f;
        box.ContentMarginBottom = 10.0f;
        return box;
    }

    /// <summary>Panel inferior de palabras: crema suave WS-CremaSuave con marco madera WS-MaderaBorde de 3px. Devuelto desde caché flyweight por themeId; no mutar.</summary>
    public static StyleBoxFlat WordPanel(string themeId = "classic") => Cached(themeId, nameof(WordPanel), BuildWordPanel);

    private static StyleBoxFlat BuildWordPanel()
    {
        var box = MakeBox(WSCremaSuave, WSMaderaBorde, 3, Radius);
        box.ContentMarginLeft = 16.0f;
        box.ContentMarginRight = 16.0f;
        box.ContentMarginTop = 12.0f;
        box.ContentMarginBottom = 12.0f;
        return box;
    }

    /// <summary>Fondo del modal: panel sólido que bloquea el tablero (sin alfa reducido, spec §2). Devuelto desde caché flyweight por themeId; no mutar.</summary>
    public static StyleBoxFlat ModalBackdrop(string themeId = "classic") => Cached(themeId, nameof(ModalBackdrop), () => MakeBox(TextDark, Borde, 0, 0, false));

    /// <summary>Tarjeta interior de un modal. Devuelto desde caché flyweight por themeId; no mutar.</summary>
    public static StyleBoxFlat ModalCard(string themeId = "classic") => Cached(themeId, nameof(ModalCard), BuildModalCard);

    private static StyleBoxFlat BuildModalCard()
    {
        var box = MakeBox(Placa, Tinta, 2, Radius);
        box.ContentMarginLeft = 18.0f;
        box.ContentMarginRight = 18.0f;
        box.ContentMarginTop = 16.0f;
        box.ContentMarginBottom = 16.0f;
        return box;
    }

    /// <summary>Píldora de categoría. Devuelto desde caché flyweight por themeId; no mutar.</summary>
    public static StyleBoxFlat Pill(string themeId = "classic") => Cached(themeId, nameof(Pill), () => MakeBox(Arena, BorderColor(Arena), 2, 999, false));

    private static StyleBoxFlat MakeBox(Color bg, Color border, int borderWidth, int radius, bool shadow = true)
    {
        StyleBoxFlat box = new()
        {
            BgColor = Opaque(bg),
            BorderColor = Opaque(border),
            AntiAliasing = false,
            CornerDetail = 2
        };
        box.SetBorderWidthAll(borderWidth);
        box.SetCornerRadiusAll(radius);
        if (shadow)
        {
            box.ShadowSize = 2;
            box.ShadowColor = Opaque(Sombra);
            box.ShadowOffset = new Vector2(2, 2);
        }

        return box;
    }

    /// <summary>Fuerza opacidad total (alpha = 1.0): regla pixel art sin transparencias.</summary>
    public static Color Opaque(Color color) => new(color.R, color.G, color.B, 1f);

    private static float Luminance(Color color)
    {
        return 0.2126f * Channel(color.R) + 0.7152f * Channel(color.G) + 0.0722f * Channel(color.B);
    }

    private static float Channel(float value)
    {
        return value <= 0.03928f ? value / 12.92f : Mathf.Pow((value + 0.055f) / 1.055f, 2.4f);
    }
}