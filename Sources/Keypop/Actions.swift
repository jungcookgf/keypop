import AppKit
import ApplicationServices

enum Actions {
    /// macOS asks once: System Settings → Privacy & Security → Accessibility → Keypop.
    /// Needed so the keys can press ⌘C / ⌘V in the app you are using.
    @discardableResult
    static func ensureAccessibility(prompt: Bool) -> Bool {
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: prompt] as CFDictionary
        return AXIsProcessTrustedWithOptions(opts)
    }

    static func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    static func run(_ action: KeyAction) {
        switch action {
        case .copy: shortcut(key: 0x08) // C
        case .paste: shortcut(key: 0x09) // V
        case .youtubeMusic: openYouTubeMusic()
        case .none: break
        }
    }

    /// Presses ⌘ + key in whatever app is in front (Keypop never takes the focus).
    private static func shortcut(key: CGKeyCode) {
        guard ensureAccessibility(prompt: true) else { return }
        let src = CGEventSource(stateID: .hidSystemState)
        let down = CGEvent(keyboardEventSource: src, virtualKey: key, keyDown: true)
        let up = CGEvent(keyboardEventSource: src, virtualKey: key, keyDown: false)
        down?.flags = .maskCommand
        up?.flags = .maskCommand
        down?.post(tap: .cghidEventTap)
        up?.post(tap: .cghidEventTap)
    }

    private static func openYouTubeMusic() {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let apps = [
            "\(home)/Applications/Chrome Apps.localized/YouTube Music.app",
            "\(home)/Applications/YouTube Music.app",
            "/Applications/YouTube Music.app",
        ]
        if let path = apps.first(where: { FileManager.default.fileExists(atPath: $0) }) {
            NSWorkspace.shared.openApplication(at: URL(fileURLWithPath: path), configuration: .init())
        } else if let url = URL(string: "https://music.youtube.com") {
            NSWorkspace.shared.open(url)
        }
    }
}
