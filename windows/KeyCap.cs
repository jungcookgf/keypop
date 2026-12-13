using System;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Effects;

namespace Keypop
{
    /// One 3D keycap, drawn by hand (sides, top face, pixel label, shadow).
    public sealed class KeyCap : FrameworkElement
    {
        public KeyDef Def { get; }
        public ThemeName Theme { get => _theme; set { _theme = value; InvalidateVisual(); } }
        public bool Pressed
        {
            get => _pressed;
            set
            {
                if (_pressed == value) return;
                _pressed = value;
                _shadow.BlurRadius = value ? 6 : 14;
                _shadow.ShadowDepth = value ? 2 : 6;
                _shadow.Opacity = value ? 0.25 : 0.38;
                _scale.ScaleX = _scale.ScaleY = value ? 0.98 : 1;
                InvalidateVisual();
            }
        }

        ThemeName _theme;
        bool _pressed;
        readonly DropShadowEffect _shadow = new() { Color = Colors.Black, Direction = 270, BlurRadius = 14, ShadowDepth = 6, Opacity = 0.38 };
        readonly ScaleTransform _scale = new(1, 1);

        public KeyCap(KeyDef def, ThemeName theme)
        {
            Def = def;
            _theme = theme;
            Width = Keys.Unit * def.Units + Keys.Gap * (def.Units - 1);
            Height = Keys.Unit;
            Effect = _shadow;
            RenderTransformOrigin = new Point(0.5, 0.5);
            RenderTransform = _scale;
            ToolTip = def.Action switch
            {
                KeyAction.Copy => "Copy (Ctrl+C)",
                KeyAction.Paste => "Paste (Ctrl+V)",
                KeyAction.Music => "Music (click again to minimize it)",
                KeyAction.NextWindow => "Next window",
                _ => "Drag to move",
            };
        }

        protected override void OnRender(DrawingContext dc)
        {
            var p = Themes.For(Def.Color, _theme);
            bool black = Def.Color == KeyColor.Black;
            double w = ActualWidth, h = ActualHeight;
            double sink = _pressed ? 3 : 0;

            // sides of the keycap
            var side = new LinearGradientBrush { StartPoint = new Point(0, 0), EndPoint = new Point(0, 1) };
            side.GradientStops.Add(new GradientStop(p.SideLight, 0));
            side.GradientStops.Add(new GradientStop(p.Side, 0.35));
            side.GradientStops.Add(new GradientStop(p.Side, 1));
            var outline = new Pen(new SolidColorBrush(Color.FromArgb((byte)(black ? 150 : 30), 0, 0, 0)), 1);
            dc.DrawRoundedRectangle(side, outline, new Rect(0, 0, w, h), 14, 14);

            // top face
            var face = new Rect(8, 6 + sink, w - 16, h - 19);
            var top = new LinearGradientBrush(p.TopLight, p.Top, new Point(0, 0), new Point(1, 1));
            var rim = new Pen(new SolidColorBrush(Color.FromArgb((byte)(black ? 30 : 115), 255, 255, 255)), 1);
            dc.DrawRoundedRectangle(top, rim, face, 10, 10);

            // label
            var ink = new SolidColorBrush(p.Ink);
            switch (Def.Kind)
            {
                case LabelKind.Text:
                    DrawPixels(dc, PixelArt.Text(Def.Text), Def.Text.Length > 4 ? 2.3 : 2.7, 1.6, ink, face, 0);
                    break;
                case LabelKind.Icon:
                    DrawPixels(dc, Def.Icon!, Def.IconPixel, 1, Def.IconWhite ? Brushes.White : ink, face, 0);
                    break;
                case LabelKind.IconText:
                    var text = PixelArt.Text(Def.Text);
                    double px = 3.4, gap = 10;
                    double iconW = Def.Icon![0].Length * px;
                    double textW = text[0].Length * px + px * 0.6;
                    double startX = face.X + (face.Width - iconW - gap - textW) / 2;
                    DrawPixelsAt(dc, Def.Icon, px, 1, new SolidColorBrush(Themes.Play(_theme)), startX, face.Y + (face.Height - 7 * px) / 2);
                    DrawPixelsAt(dc, text, px, 1.6, ink, startX + iconW + gap, face.Y + (face.Height - 7 * px) / 2);
                    break;
            }
        }

        static void DrawPixels(DrawingContext dc, string[] rows, double px, double bold, Brush brush, Rect face, double _)
        {
            int cols = 0;
            foreach (var r in rows) cols = Math.Max(cols, r.Length);
            double w = cols * px + px * (bold - 1), h = rows.Length * px;
            DrawPixelsAt(dc, rows, px, bold, brush, face.X + (face.Width - w) / 2, face.Y + (face.Height - h) / 2);
        }

        /// All pixels as one shape (Nonzero fill) so there are no thin seams between them.
        static void DrawPixelsAt(DrawingContext dc, string[] rows, double px, double bold, Brush brush, double x0, double y0)
        {
            var g = new GeometryGroup { FillRule = FillRule.Nonzero };
            for (int y = 0; y < rows.Length; y++)
                for (int x = 0; x < rows[y].Length; x++)
                    if (rows[y][x] == '#')
                        g.Children.Add(new RectangleGeometry(new Rect(x0 + x * px, y0 + y * px, px * bold + 0.3, px + 0.3)));
            dc.DrawGeometry(brush, null, g);
        }
    }
}
