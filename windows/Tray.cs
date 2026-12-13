using System;
using System.Drawing;
using System.Windows.Forms;

namespace Keypop
{
    /// The little heart next to the clock (Windows' version of the Mac menu bar icon).
    public sealed class Tray : IDisposable
    {
        readonly NotifyIcon _icon;
        readonly KeypadWindow _window;
        readonly Settings _settings;

        public Tray(KeypadWindow window, Settings settings)
        {
            _window = window;
            _settings = settings;
            _icon = new NotifyIcon { Text = "Keypop", Visible = true, Icon = HeartIcon(Themes.Parse(settings.Theme)) };
            _icon.MouseClick += (_, e) => { if (e.Button == MouseButtons.Left) ToggleKeys(); };
            Rebuild();
        }

        void Rebuild()
        {
            var menu = new ContextMenuStrip();
            menu.Items.Add(new ToolStripMenuItem(_window.IsVisible ? "Hide keys" : "Show keys", null, (_, _) => ToggleKeys()));
            menu.Items.Add(new ToolStripMenuItem("Always on top", null, (_, _) =>
            {
                _settings.AlwaysOnTop = !_settings.AlwaysOnTop;
                _settings.Save();
                _window.SetOnTop(_settings.AlwaysOnTop);
                Rebuild();
            }) { Checked = _settings.AlwaysOnTop });
            menu.Items.Add(new ToolStripMenuItem("Move keys to the corner", null, (_, _) => { _window.Show(); _window.MoveToCorner(); Rebuild(); }));
            menu.Items.Add(new ToolStripSeparator());

            var colors = new ToolStripMenuItem("Color");
            var current = Themes.Parse(_settings.Theme);
            foreach (ThemeName t in Enum.GetValues(typeof(ThemeName)))
            {
                var theme = t;
                var c = Themes.Accent(theme).Top;
                colors.DropDownItems.Add(new ToolStripMenuItem(Themes.Title(theme), Swatch(Color.FromArgb(c.R, c.G, c.B)), (_, _) =>
                {
                    _settings.Theme = Themes.Id(theme);
                    _settings.Save();
                    _window.SetTheme(theme);
                    var oldIcon = _icon.Icon;
                    _icon.Icon = HeartIcon(theme);
                    oldIcon?.Dispose();
                    Rebuild();
                }) { Checked = current == theme });
            }
            menu.Items.Add(colors);

            var music = new ToolStripMenuItem("Music key opens");
            var currentMusic = Actions.CurrentMusic;
            foreach (MusicApp m in Enum.GetValues(typeof(MusicApp)))
            {
                var app = m;
                music.DropDownItems.Add(new ToolStripMenuItem(Actions.Title(app), null, (_, _) =>
                {
                    _settings.Music = Actions.Id(app);
                    _settings.Save();
                    Rebuild();
                }) { Checked = currentMusic == app });
            }
            menu.Items.Add(music);
            menu.Items.Add(new ToolStripSeparator());
            menu.Items.Add(new ToolStripMenuItem("Quit Keypop", null, (_, _) => System.Windows.Application.Current.Shutdown()));

            var old = _icon.ContextMenuStrip;
            _icon.ContextMenuStrip = menu;
            old?.Dispose();
        }

        void ToggleKeys()
        {
            if (_window.IsVisible) _window.Hide(); else _window.Show();
            Rebuild();
        }

        static Bitmap Swatch(Color c)
        {
            var bmp = new Bitmap(12, 12);
            using var g = Graphics.FromImage(bmp);
            g.SmoothingMode = System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
            using var b = new SolidBrush(c);
            g.FillEllipse(b, 1, 1, 10, 10);
            return bmp;
        }

        /// A pixel heart in the theme colour, drawn at runtime (no icon file needed).
        static Icon HeartIcon(ThemeName theme)
        {
            var c = Themes.Accent(theme).Top;
            using var bmp = new Bitmap(32, 32);
            using (var g = Graphics.FromImage(bmp))
            using (var fill = new SolidBrush(Color.FromArgb(c.R, c.G, c.B)))
            {
                g.Clear(Color.Transparent);
                var rows = PixelArt.Heart;
                const int px = 4;
                int ox = (32 - rows[0].Length * px) / 2, oy = (32 - rows.Length * px) / 2;
                for (int y = 0; y < rows.Length; y++)
                    for (int x = 0; x < rows[y].Length; x++)
                        if (rows[y][x] == '#') g.FillRectangle(fill, ox + x * px, oy + y * px, px, px);
            }
            return Icon.FromHandle(bmp.GetHicon());
        }

        public void Dispose()
        {
            _icon.Visible = false;
            _icon.Dispose();
        }
    }
}
