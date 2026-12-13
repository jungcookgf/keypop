using System.Windows.Media;

namespace Keypop
{
    public sealed record Palette(Color Top, Color TopLight, Color Side, Color SideLight, Color Ink);

    public enum ThemeName { Pink, Blue, Navy }
    public enum KeyColor { Accent, White, Black }

    public static class Themes
    {
        static Color Hex(uint h) => Color.FromRgb((byte)(h >> 16), (byte)(h >> 8), (byte)h);

        public static ThemeName Parse(string s) => s switch { "blue" => ThemeName.Blue, "navy" => ThemeName.Navy, _ => ThemeName.Pink };
        public static string Id(ThemeName t) => t switch { ThemeName.Blue => "blue", ThemeName.Navy => "navy", _ => "pink" };
        public static string Title(ThemeName t) => t switch { ThemeName.Blue => "Blue", ThemeName.Navy => "Navy", _ => "Pink" };

        public static Palette Accent(ThemeName t) => t switch
        {
            ThemeName.Blue => new Palette(Hex(0x3D86FF), Hex(0x74AAFF), Hex(0x1F5ED6), Hex(0x9CC3FF), Hex(0x111114)),
            ThemeName.Navy => new Palette(Hex(0x1E3A8A), Hex(0x3655B3), Hex(0x112360), Hex(0x5470C9), Hex(0xFFFFFF)),
            _ => new Palette(Hex(0xF2389A), Hex(0xFF6DB8), Hex(0xC91C77), Hex(0xFF8CC6), Hex(0x111114)),
        };

        public static Color Play(ThemeName t) => t switch
        {
            ThemeName.Blue => Hex(0x4D90FF),
            ThemeName.Navy => Hex(0x6F94FF),
            _ => Hex(0xF2389A),
        };

        public static Palette For(KeyColor c, ThemeName t) => c switch
        {
            KeyColor.White => new Palette(Hex(0xFBF9FA), Hex(0xFFFFFF), Hex(0xD9D2D8), Hex(0xFFFFFF), Hex(0x111114)),
            KeyColor.Black => new Palette(Hex(0x1B1A1F), Hex(0x34333A), Hex(0x0A0A0C), Hex(0x4A4950), Hex(0xFFFFFF)),
            _ => Accent(t),
        };
    }
}
