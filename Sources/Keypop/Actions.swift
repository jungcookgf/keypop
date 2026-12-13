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
        case .nextWindow: nextWindow()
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

    /// The order ★ goes through. Stage Manager swaps slots (the window you leave takes the place
    /// of the one you pick), so Keypop keeps its own list instead of trusting the strip order.
    private static var cycle: [pid_t] = []
    private static var cycleIndex = 0

    /// ★: brings the next window to the center. First press notes every window
    /// (side strip from top to bottom, then the one in the center) and walks through that list.
    private static func nextWindow() {
        guard let info = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else { return }
        let me = ProcessInfo.processInfo.processIdentifier

        struct Win { let pid: pid_t; let frame: CGRect }
        let wins: [Win] = info.compactMap { w in
            guard (w[kCGWindowLayer as String] as? Int) == 0,
                  let pid = w[kCGWindowOwnerPID as String] as? pid_t, pid != me,
                  (w[kCGWindowOwnerName as String] as? String) != "WindowManager",
                  let b = w[kCGWindowBounds as String] as? [String: CGFloat],
                  let width = b["Width"], let height = b["Height"], width > 60, height > 60,
                  let app = NSRunningApplication(processIdentifier: pid), app.activationPolicy == .regular
            else { return nil }
            return Win(pid: pid, frame: CGRect(x: b["X"] ?? 0, y: b["Y"] ?? 0, width: width, height: height))
        }

        // Stage Manager thumbnails = small windows at the left (or right) edge
        let screenWidth = NSScreen.main?.frame.width ?? 1440
        let isThumb = { (w: Win) in w.frame.width < 320 && w.frame.height < 320 && (w.frame.maxX < 340 || w.frame.minX > screenWidth - 340) }
        var current: [pid_t] = []
        for w in wins.filter(isThumb).sorted(by: { $0.frame.midY < $1.frame.midY }) where !current.contains(w.pid) {
            current.append(w.pid) // strip, top to bottom
        }
        let front = NSWorkspace.shared.frontmostApplication?.processIdentifier
        if let f = front, f != me, !current.contains(f) { current.append(f) }
        if current.isEmpty {
            // no Stage Manager: every app with a window, front to back
            for w in wins where !current.contains(w.pid) { current.append(w.pid) }
        }
        guard current.count > 1 else { return }

        // new list when apps were opened or closed
        if Set(current) != Set(cycle) {
            cycle = current
            cycleIndex = 0
        }
        // next one in the list that isn't already in front
        for _ in 0..<cycle.count {
            let pid = cycle[cycleIndex % cycle.count]
            cycleIndex = (cycleIndex + 1) % cycle.count
            if pid != front, let app = NSRunningApplication(processIdentifier: pid) {
                bringToFront(app)
                return
            }
        }
    }

    private static func bringToFront(_ app: NSRunningApplication) {
        if let url = app.bundleURL {
            let config = NSWorkspace.OpenConfiguration()
            config.activates = true
            NSWorkspace.shared.openApplication(at: url, configuration: config)
        } else {
            app.activate()
        }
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
