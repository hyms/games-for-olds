using Godot;

namespace ClasicosMenteActiva.core;

/// <summary>
///     Tokens de color de un tema visual. Define la paleta completa que se aplica
///     globalmente a celdas, banners, botones y paneles (docs/art_direction.md §2.1).
///     Es una clase pura (no Resource) para poder crear temas en código sin depender
///     de archivos .tres.
/// </summary>
public sealed class ThemeData
{
    public string ThemeId { get; init; } = "classic";

    /// <summary>Fondo principal del juego.</summary>
    public Color BackgroundColor { get; init; } = PaletteTokens.G("fondo");

    /// <summary>Color de relleno de banners de cabecera.</summary>
    public Color HeaderBannerColor { get; init; } = PaletteTokens.G("placa_header");

    /// <summary>Color de relleno de sub-banners secundarios.</summary>
    public Color SubheaderBannerColor { get; init; } = PaletteTokens.G("tinta");

    /// <summary>Fondo de celdas en reposo (idle).</summary>
    public Color CellIdleBackgroundColor { get; init; } = PaletteTokens.Ws("celda");

    /// <summary>Borde de celdas en reposo.</summary>
    public Color CellIdleBorderColor { get; init; } = PaletteTokens.G("arena");

    /// <summary>Texto de celdas en reposo.</summary>
    public Color CellIdleTextColor { get; init; } = PaletteTokens.G("text_dark");

    /// <summary>Fondo de celdas cuando la palabra está completada.</summary>
    public Color CellFoundBackgroundColor { get; init; } = PaletteTokens.Ws("acento");

    /// <summary>Texto de celdas cuando la palabra está completada (blanco puro).</summary>
    public Color CellFoundTextColor { get; init; } = PaletteTokens.G("fondo");

    /// <summary>Texto del panel inferior (palabras pendientes/encontradas).</summary>
    public Color FooterTextColor { get; init; } = PaletteTokens.G("tinta");

    /// <summary>Color del tachado de palabras encontradas en el footer.</summary>
    public Color FooterStrikethroughColor { get; init; } = PaletteTokens.Ws("tachado");

    /// <summary>
    ///     Color cálido de confeti/celebración (coral). Usado en el estallido de
    ///     partículas de victoria de la Sopa de Letras (docs/art_direction.md §4,
    ///     token agregado v0.5.0 de forma aditiva). No altera ningún token existente.
    /// </summary>
    public Color CelebrationRed { get; init; } = PaletteTokens.G("celebration_red");

    /// <summary>WS-Fondo: fondo madera de escena y relleno de botones HUD (Word Search rev. 1.1).</summary>
    public Color WSFondo { get; init; } = PaletteTokens.Ws("fondo");

    /// <summary>WS-MaderaBorde: borde visible de botones, marco del tablero y del footer.</summary>
    public Color WSMaderaBorde { get; init; } = PaletteTokens.Ws("madera_borde");

    /// <summary>WS-Crema: placa de dificultad (banda de nivel).</summary>
    public Color WSCrema { get; init; } = PaletteTokens.G("cream_yellow");

    /// <summary>WS-CremaBorde: borde de la placa de dificultad.</summary>
    public Color WSCremaBorde { get; init; } = PaletteTokens.Ws("crema_borde");

    /// <summary>WS-CremaSuave: %TimeBox y tarjeta del footer.</summary>
    public Color WSCremaSuave { get; init; } = PaletteTokens.Ws("crema_suave");

    /// <summary>WS-Celda: relleno de celda en reposo.</summary>
    public Color WSCelda { get; init; } = PaletteTokens.Ws("celda");

    /// <summary>WS-Acento / WS-Encontrado: estado encontrado/selección (coral sólido).</summary>
    public Color WSAcento { get; init; } = PaletteTokens.Ws("acento");

    /// <summary>WS-EncontradoBorde: borde/contorno de celda encontrada.</summary>
    public Color WSEncontradoBorde { get; init; } = PaletteTokens.Ws("encontrado_borde");

    /// <summary>WS-CeldaAviso: variante de celda en foco/hover/hint suave.</summary>
    public Color WSCeldaAviso { get; init; } = PaletteTokens.Ws("celda_aviso");

    /// <summary>WS-CianTitulo: título sobre fondo madera (requiere contorno WS-MaderaSombra).</summary>
    public Color WSCianTitulo { get; init; } = PaletteTokens.Ws("cian_titulo");

    /// <summary>WS-MaderaSombra: contorno/sombra dura del título y separadores.</summary>
    public Color WSMaderaSombra { get; init; } = PaletteTokens.Ws("madera_sombra");

    /// <summary>WS-Tachado: tachado + texto de palabra encontrada en el footer.</summary>
    public Color WSTachado { get; init; } = PaletteTokens.Ws("tachado");
}