using System;
using System.IO;
using System.Text.Json;

namespace Keypop
{
    /// Saved in %APPDATA%\Keypop\settings.json
    public sealed class Settings
    {
        public string Theme { get; set; } = "pink";
        public string Music { get; set; } = ""; // empty = first one installed
        public bool AlwaysOnTop { get; set; } = true;
        public double? X { get; set; }
        public double? Y { get; set; }

        private static string FilePath =>
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "Keypop", "settings.json");

        public static Settings Load()
        {
            try
            {
                if (File.Exists(FilePath))
                    return JsonSerializer.Deserialize<Settings>(File.ReadAllText(FilePath)) ?? new Settings();
            }
            catch { /* broken file: start fresh */ }
            return new Settings();
        }

        public void Save()
        {
            try
            {
                Directory.CreateDirectory(Path.GetDirectoryName(FilePath)!);
                File.WriteAllText(FilePath, JsonSerializer.Serialize(this, new JsonSerializerOptions { WriteIndented = true }));
            }
            catch { /* not important enough to crash */ }
        }
    }
}
