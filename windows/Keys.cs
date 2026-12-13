namespace Keypop
{
    public enum KeyAction { Copy, Paste, Music, NextWindow, None }
    public enum LabelKind { Text, Icon, IconText }

    public sealed record KeyDef(
        string Id,
        LabelKind Kind,
        KeyColor Color,
        KeyAction Action,
        string Text = "",
        string[]? Icon = null,
        double IconPixel = 4,
        bool IconWhite = false,
        int Units = 1);

    public static class Keys
    {
        /// The keypad, row by row (same as the Mac version).
        public static readonly KeyDef[][] Rows =
        {
            new[]
            {
                new KeyDef("copy", LabelKind.Text, KeyColor.White, KeyAction.Copy, Text: "COPY"),
                new KeyDef("paste", LabelKind.Text, KeyColor.White, KeyAction.Paste, Text: "PASTE"),
                new KeyDef("star", LabelKind.Icon, KeyColor.Accent, KeyAction.NextWindow, Icon: PixelArt.Star, IconPixel: 5, IconWhite: true),
            },
            new[]
            {
                new KeyDef("music", LabelKind.IconText, KeyColor.Black, KeyAction.Music, Text: "MUSIC", Icon: PixelArt.Play, Units: 2),
                new KeyDef("heart", LabelKind.Icon, KeyColor.Accent, KeyAction.None, Icon: PixelArt.Heart, IconPixel: 6),
            },
        };

        public const double Unit = 86;
        public const double Gap = 10;
        public const double Margin = 18; // room for the shadows
    }
}
