using System;
using Godot;

namespace ClasicosMenteActiva.core;

/// <summary>
///     Gestor de temas y accesibilidad visual (plan Fase 3 §3.2 · spec §8.2).
///     Controla tamaño de texto (normal/grande/muy grande) y tema de color.
///     Emite <see cref="OnThemeChanged" /> con los <see cref="ThemeData" /> del tema activo
///     para que celdas, botones y banners se actualicen en tiempo real sin tocar escenas.
///     No cambia el viewport ni reduce objetivos táctiles (D4).
/// </summary>
public partial class ThemeManager : Node
{
    [Signal]
    public delegate void TextSizeChangedEventHandler(string sizeId);

    [Signal]
    public delegate void ThemeChangedEventHandler(string themeId);

    public const string SizeNormal = "normal";
    public const string SizeLarge = "large";
    public const string SizeXLarge = "xlarge";

    public const int FontNormal = 20;
    public const int FontLarge = 24;
    public const int FontXLarge = 28;

    public string CurrentTheme { get; private set; } = "default";

    public string CurrentTextSize { get; private set; } = SizeNormal;

    public ThemeData CurrentThemeData { get; private set; }

    public int CurrentFontSize => CurrentTextSize switch
    {
        SizeLarge => FontLarge,
        SizeXLarge => FontXLarge,
        _ => FontNormal
    };

    /// <summary>Evento C# puro notificado con el <see cref="ThemeData" /> del nuevo tema.</summary>
    public event Action<ThemeData> OnThemeChanged;

    public override void _Ready()
    {
        var save = GetNodeOrNull<SaveManager>("/root/SaveManager");
        if (save != null)
        {
            CurrentTheme = save.Settings.Theme;
            CurrentTextSize = save.Settings.TextSize;
        }

        CurrentThemeData = GetThemeData(CurrentTheme);
        ApplyRuntimeTheme(CurrentTheme, "");
    }

    /// <summary>Builds the single runtime Theme through core/theme/style_factory.gd (Palette tokens only).</summary>
    public Theme BuildTheme(string themeId = "classic", string scope = "")
    {
        var script = GD.Load<GDScript>("res://core/theme/style_factory.gd");
        var factory = script.New().AsGodotObject();
        var result = factory.Call("build_theme", themeId, scope);
        var theme = result.AsGodotObject() as Theme;
        factory.Free();
        return theme;
    }

    private void ApplyRuntimeTheme(string themeId, string scope)
    {
        if (!IsInsideTree()) return;
        var theme = BuildTheme(themeId, scope);
        if (theme != null) GetTree().Root.Theme = theme;
    }

    /// <summary>Devuelve los datos de tema para un id dado, o el tema por defecto si no se encuentra.</summary>
    public ThemeData GetThemeData(string themeId)
    {
        return themeId switch
        {
            "classic" or "default" => ClassicTheme(),
            "dark_contrast" => DarkContrastTheme(),
            _ => new ThemeData { ThemeId = themeId }
        };
    }

    static ThemeData ClassicTheme() => new ThemeData
    {
        ThemeId = "classic",
        BackgroundColor = PaletteTokens.G("fondo"),
        HeaderBannerColor = PaletteTokens.G("placa_header"),
        SubheaderBannerColor = PaletteTokens.G("tinta"),
        CellIdleBackgroundColor = PaletteTokens.Ws("celda"), // WS-Celda (rev. 1.1)
        CellIdleBorderColor = PaletteTokens.Ws("fondo"), // WS-Fondo (rev. 1.1)
        CellIdleTextColor = PaletteTokens.G("text_dark"),
        CellFoundBackgroundColor = PaletteTokens.Ws("acento"), // WS-Acento (rev. 1.1)
        CellFoundTextColor = PaletteTokens.G("text_dark"),
        FooterTextColor = PaletteTokens.G("text_dark"),
        FooterStrikethroughColor = PaletteTokens.Ws("tachado"), // WS-Tachado (rev. 1.1)
        CelebrationRed = PaletteTokens.G("celebration_red"),
        WSFondo = PaletteTokens.Ws("fondo"),
        WSMaderaBorde = PaletteTokens.Ws("madera_borde"),
        WSCrema = PaletteTokens.G("cream_yellow"),
        WSCremaBorde = PaletteTokens.Ws("crema_borde"),
        WSCremaSuave = PaletteTokens.Ws("crema_suave"),
        WSCelda = PaletteTokens.Ws("celda"),
        WSAcento = PaletteTokens.Ws("acento"),
        WSEncontradoBorde = PaletteTokens.Ws("encontrado_borde"),
        WSCeldaAviso = PaletteTokens.Ws("celda_aviso"),
        WSCianTitulo = PaletteTokens.Ws("cian_titulo"),
        WSMaderaSombra = PaletteTokens.Ws("madera_sombra"),
        WSTachado = PaletteTokens.Ws("tachado")
    };

    static ThemeData DarkContrastTheme() => new ThemeData
    {
        ThemeId = "dark_contrast",
        BackgroundColor = PaletteTokens.G("text_dark"),
        HeaderBannerColor = PaletteTokens.Ws("madera_borde"),
        SubheaderBannerColor = PaletteTokens.G("tinta"),
        CellIdleBackgroundColor = PaletteTokens.Ws("celda"), // WS-Celda (rev. 1.1)
        CellIdleBorderColor = PaletteTokens.Ws("fondo"), // WS-Fondo (rev. 1.1)
        CellIdleTextColor = PaletteTokens.G("text_dark"),
        CellFoundBackgroundColor = PaletteTokens.Ws("acento"), // WS-Acento (rev. 1.1)
        CellFoundTextColor = PaletteTokens.G("text_dark"),
        FooterTextColor = PaletteTokens.G("text_dark"),
        FooterStrikethroughColor = PaletteTokens.Ws("tachado"), // WS-Tachado (rev. 1.1)
        CelebrationRed = PaletteTokens.G("celebration_red"),
        WSFondo = PaletteTokens.Ws("fondo"),
        WSMaderaBorde = PaletteTokens.Ws("madera_borde"),
        WSCrema = PaletteTokens.G("cream_yellow"),
        WSCremaBorde = PaletteTokens.Ws("crema_borde"),
        WSCremaSuave = PaletteTokens.Ws("crema_suave"),
        WSCelda = PaletteTokens.Ws("celda"),
        WSAcento = PaletteTokens.Ws("acento"),
        WSEncontradoBorde = PaletteTokens.Ws("encontrado_borde"),
        WSCeldaAviso = PaletteTokens.Ws("celda_aviso"),
        WSCianTitulo = PaletteTokens.Ws("cian_titulo"),
        WSMaderaSombra = PaletteTokens.Ws("madera_sombra"),
        WSTachado = PaletteTokens.Ws("tachado")
    };

    public void SetTheme(string themeId)
    {
        if (string.IsNullOrEmpty(themeId)) return;

        CurrentTheme = themeId;
        CurrentThemeData = GetThemeData(themeId);
        ApplyRuntimeTheme(CurrentTheme, "");

        var save = GetNodeOrNull<SaveManager>("/root/SaveManager");
        if (save != null)
        {
            save.Settings.Theme = themeId;
            save.SaveSettings();
        }

        EmitSignal(SignalName.ThemeChanged, CurrentTheme);
        OnThemeChanged?.Invoke(CurrentThemeData);
    }

    public void SetTextSize(string sizeId)
    {
        if (sizeId != SizeNormal && sizeId != SizeLarge && sizeId != SizeXLarge) return;

        CurrentTextSize = sizeId;
        var save = GetNodeOrNull<SaveManager>("/root/SaveManager");
        if (save != null)
        {
            save.Settings.TextSize = sizeId;
            save.SaveSettings();
        }

        EmitSignal(SignalName.TextSizeChanged, CurrentTextSize);
    }
}