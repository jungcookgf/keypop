using System;
using System.IO;
using System.Threading;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace Keypop
{
    public static class Program
    {
        [STAThread]
        public static void Main(string[] args)
        {
            // `Keypop.exe --render keys.png [--theme blue]` saves a picture of the keys and quits (used by the build check)
            int r = Array.IndexOf(args, "--render");
            if (r >= 0 && r + 1 < args.Length)
            {
                int t = Array.IndexOf(args, "--theme");
                Render(args[r + 1], t >= 0 && t + 1 < args.Length ? Themes.Parse(args[t + 1]) : ThemeName.Pink);
                return;
            }

            using var single = new Mutex(true, "Keypop.jungcookgf.single", out bool first);
            if (!first) return; // already running

            var app = new Application { ShutdownMode = ShutdownMode.OnExplicitShutdown };
            var settings = Settings.Load();
            Actions.Settings = settings;
            var window = new KeypadWindow(settings);
            using var tray = new Tray(window, settings);
            window.Show();
            app.Run();
        }

        static void Render(string path, ThemeName theme)
        {
            var window = new KeypadWindow(new Settings { Theme = Themes.Id(theme) });
            var pad = window.Pad;
            window.Content = null;
            var host = new System.Windows.Controls.Border { Background = new SolidColorBrush(Color.FromRgb(0xF4, 0xF1, 0xF3)), Child = pad };
            host.Measure(new Size(double.PositiveInfinity, double.PositiveInfinity));
            host.Arrange(new Rect(host.DesiredSize));
            host.UpdateLayout();
            var bmp = new RenderTargetBitmap((int)(host.ActualWidth * 2), (int)(host.ActualHeight * 2), 192, 192, PixelFormats.Pbgra32);
            bmp.Render(host);
            var enc = new PngBitmapEncoder();
            enc.Frames.Add(BitmapFrame.Create(bmp));
            using var f = File.Create(path);
            enc.Save(f);
        }
    }
}
