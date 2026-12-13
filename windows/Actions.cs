using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;

namespace Keypop
{
    public enum MusicApp { YouTubeMusic, Spotify, AppleMusic }

    public static class Actions
    {
        public static Settings Settings = new();

        public static void Run(KeyAction action)
        {
            switch (action)
            {
                case KeyAction.Copy: CtrlPlus(0x43); break;   // C
                case KeyAction.Paste: CtrlPlus(0x56); break;  // V
                case KeyAction.NextWindow: NextWindow(); break;
                case KeyAction.Music: ToggleMusic(); break;
            }
        }

        /// Presses Ctrl + key in the app you are using (Keypop never takes the focus).
        static void CtrlPlus(byte key)
        {
            Native.Key(Native.VK_CONTROL, false);
            Native.Key(key, false);
            Native.Key(key, true);
            Native.Key(Native.VK_CONTROL, true);
        }

        /// ★ on Windows: Alt+Esc sends the current window to the back and brings the next one,
        /// so pressing it again and again goes through all your windows.
        static void NextWindow()
        {
            Native.Key(Native.VK_MENU, false);
            Native.Key(Native.VK_ESCAPE, false);
            Native.Key(Native.VK_ESCAPE, true);
            Native.Key(Native.VK_MENU, true);
        }

        // ---------------- music ----------------

        public static string Title(MusicApp m) => m switch
        {
            MusicApp.Spotify => "Spotify",
            MusicApp.AppleMusic => "Apple Music",
            _ => "YouTube Music",
        };
        public static string Id(MusicApp m) => m switch { MusicApp.Spotify => "spotify", MusicApp.AppleMusic => "appleMusic", _ => "youtubeMusic" };

        static string AppData => Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData);
        static string LocalAppData => Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
        static string StartMenu => Path.Combine(AppData, @"Microsoft\Windows\Start Menu\Programs");

        /// YouTube Music installed from Chrome or Edge as an app = a Start menu shortcut.
        static string? YouTubeMusicShortcut() => new[]
        {
            Path.Combine(StartMenu, "Chrome Apps", "YouTube Music.lnk"),
            Path.Combine(StartMenu, "YouTube Music.lnk"),
        }.FirstOrDefault(File.Exists);

        static string SpotifyExe => Path.Combine(AppData, "Spotify", "Spotify.exe");
        static string AppleMusicPackage => Path.Combine(LocalAppData, "Packages", "AppleInc.AppleMusicWin_nzyj5cx40ttqa");
        static string SpotifyStorePackage => Path.Combine(LocalAppData, "Packages", "SpotifyAB.SpotifyMusic_zpdnekdrzrea0");

        static bool Installed(MusicApp m) => m switch
        {
            MusicApp.Spotify => File.Exists(SpotifyExe) || Directory.Exists(SpotifyStorePackage),
            MusicApp.AppleMusic => Directory.Exists(AppleMusicPackage),
            _ => YouTubeMusicShortcut() != null,
        };

        public static MusicApp CurrentMusic
        {
            get
            {
                foreach (MusicApp m in Enum.GetValues(typeof(MusicApp)))
                    if (Id(m) == Settings.Music) return m;
                foreach (MusicApp m in Enum.GetValues(typeof(MusicApp)))
                    if (Installed(m)) return m;
                return MusicApp.YouTubeMusic;
            }
        }

        /// MUSIC: opens your music app; if it's already in front, minimizes it (the music keeps playing);
        /// if it's open behind other windows, brings it to the front.
        static void ToggleMusic()
        {
            var app = CurrentMusic;
            var window = FindMusicWindow(app);
            if (window != IntPtr.Zero)
            {
                if (Native.GetForegroundWindow() == window) Native.ShowWindow(window, Native.SW_MINIMIZE);
                else Native.ForceForeground(window);
                return;
            }
            Open(app);
        }

        static IntPtr FindMusicWindow(MusicApp app)
        {
            var found = IntPtr.Zero;
            Native.EnumWindows((h, _) =>
            {
                if (!Native.IsWindowVisible(h) && !Native.IsIconic(h)) return true;
                var title = Native.Title(h);
                if (string.IsNullOrWhiteSpace(title)) return true;
                Native.GetWindowThreadProcessId(h, out var pid);
                string process;
                try { process = Process.GetProcessById((int)pid).ProcessName; } catch { return true; }
                bool match = app switch
                {
                    MusicApp.Spotify => process.Equals("Spotify", StringComparison.OrdinalIgnoreCase),
                    MusicApp.AppleMusic => process.Equals("AppleMusic", StringComparison.OrdinalIgnoreCase),
                    _ => title.Contains("YouTube Music", StringComparison.OrdinalIgnoreCase),
                };
                if (match) { found = h; return false; }
                return true;
            }, IntPtr.Zero);
            return found;
        }

        static void Open(MusicApp app)
        {
            try
            {
                switch (app)
                {
                    case MusicApp.Spotify:
                        if (File.Exists(SpotifyExe)) Start(SpotifyExe);
                        else if (Directory.Exists(SpotifyStorePackage)) Start("spotify:");
                        else Start("https://open.spotify.com");
                        break;
                    case MusicApp.AppleMusic:
                        if (Directory.Exists(AppleMusicPackage)) Start("explorer.exe", @"shell:AppsFolder\AppleInc.AppleMusicWin_nzyj5cx40ttqa!App");
                        else Start("https://music.apple.com");
                        break;
                    default:
                        Start(YouTubeMusicShortcut() ?? "https://music.youtube.com");
                        break;
                }
            }
            catch { /* nothing to open */ }
        }

        static void Start(string target, string? args = null)
        {
            var psi = new ProcessStartInfo(target) { UseShellExecute = true };
            if (args != null) psi.Arguments = args;
            Process.Start(psi);
        }
    }
}
