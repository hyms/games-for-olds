using Godot;

namespace ClasicosMenteActiva.core;

/// <summary>
///     C# bridge to the single GDScript palette source (<c>autoloads/Palette.gd</c>).
///     No color literals live in C# code; every value resolves through the Palette autoload.
/// </summary>
internal static class PaletteTokens
{
    private static Node _palette;

    private static Node PaletteNode()
    {
        if (_palette != null && GodotObject.IsInstanceValid(_palette)) return _palette;
        var tree = Engine.GetMainLoop() as SceneTree;
        _palette = tree?.Root?.GetNodeOrNull<Node>("Palette");
        if (_palette == null)
        {
            var script = GD.Load<GDScript>("res://autoloads/Palette.gd");
            _palette = script.New().AsGodotObject() as Node;
        }
        return _palette;
    }

    public static Color G(string token)
    {
        return PaletteNode().Call("color", new StringName(token), new StringName("")).AsColor();
    }

    public static Color Ws(string token)
    {
        return PaletteNode().Call("color", new StringName(token), new StringName("word_search")).AsColor();
    }

    public static Color WithAlpha(Color color, float alpha)
    {
        return PaletteNode().Call("with_alpha", color, alpha).AsColor();
    }

    public static Color Transparent()
    {
        return PaletteNode().Call("transparent").AsColor();
    }
}
