import AppKit

/// Which app the MUSIC key controls. Chosen in the menu bar heart → "Music key opens".
enum MusicApp: String, CaseIterable {
    case youtubeMusic, spotify, appleMusic

    var title: String {
        switch self {
        case .youtubeMusic: return "YouTube Music"
        case .spotify: return "Spotify"
        case .appleMusic: return "Apple Music"
        }
    }

    private var bundleIDs: [String] {
        switch self {
        case .youtubeMusic: return []
        case .spotify: return ["com.spotify.client"]
        case .appleMusic: return ["com.apple.Music"]
        }
    }

    /// YouTube Music has no official Mac app: people install it from Chrome or Safari as a web app.
    private var appPaths: [String] {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        switch self {
        case .youtubeMusic:
            return [
                "\(home)/Applications/Chrome Apps.localized/YouTube Music.app",
                "\(home)/Applications/YouTube Music.app",
                "/Applications/YouTube Music.app",
            ]
        case .spotify: return ["/Applications/Spotify.app", "\(home)/Applications/Spotify.app"]
        case .appleMusic: return ["/System/Applications/Music.app"]
        }
    }

    var website: URL? {
        switch self {
        case .youtubeMusic: return URL(string: "https://music.youtube.com")
        case .spotify: return URL(string: "https://open.spotify.com")
        case .appleMusic: return URL(string: "https://music.apple.com")
        }
    }

    var installedURL: URL? {
        for id in bundleIDs {
            if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) { return url }
        }
        return appPaths.first { FileManager.default.fileExists(atPath: $0) }.map { URL(fileURLWithPath: $0) }
    }

    var runningApp: NSRunningApplication? {
        NSWorkspace.shared.runningApplications.first { app in
            if let id = app.bundleIdentifier, bundleIDs.contains(id) { return true }
            if let path = app.bundleURL?.path, appPaths.contains(path) { return true }
            return self == .youtubeMusic && app.localizedName == "YouTube Music" && app.activationPolicy == .regular
        }
    }

    // MARK: the saved choice

    private static let key = "musicApp"

    /// Saved choice, or the first one installed on this Mac.
    static var current: MusicApp {
        get {
            if let raw = UserDefaults.standard.string(forKey: key), let app = MusicApp(rawValue: raw) { return app }
            return allCases.first { $0.installedURL != nil } ?? .youtubeMusic
        }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: key) }
    }
}
