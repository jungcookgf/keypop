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

    private static var lastExplained = Date.distantPast

    /// One clear message instead of the system asking again on every click.
    static func explainPermission() {
        guard Date().timeIntervalSince(lastExplained) > 3 else { return }
        lastExplained = Date()
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "Keypop needs the Accessibility permission"
        alert.informativeText = "COPY and PASTE press ⌘C / ⌘V for you, and macOS only allows that with Accessibility.\n\n1. Open Settings and turn Keypop ON (if it's already on, turn it off and on again).\n2. Then click Restart Keypop — macOS often only notices the change after a restart."
        alert.addButton(withTitle: "Open Settings")
        alert.addButton(withTitle: "Restart Keypop")
        alert.addButton(withTitle: "Later")
        switch alert.runModal() {
        case .alertFirstButtonReturn: openAccessibilitySettings()
        case .alertSecondButtonReturn: restart()
        default: break
        }
    }

    /// Quits and opens Keypop again.
    static func restart() {
        let path = Bundle.main.bundlePath
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/sh")
        task.arguments = ["-c", "sleep 0.6; /usr/bin/open \"\(path)\""]
        try? task.run()
        NSApp.terminate(nil)
    }

    static func run(_ action: KeyAction) {
        switch action {
        case .copy: shortcut(key: 0x08) // C
        case .paste: shortcut(key: 0x09) // V
        case .music: toggleMusic()
        case .nextWindow: nextWindow()
        case .none: break
        }
    }

    /// Presses ⌘ + key in whatever app is in front (Keypop never takes the focus).
    private static func shortcut(key: CGKeyCode) {
        guard AXIsProcessTrusted() else {
            explainPermission()
            return
        }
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

    /// The app with the most recent window on screen (front to back), ignoring `pid` and Keypop.
    private static func mostRecentApp(excluding pid: pid_t) -> NSRunningApplication? {
        guard let info = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else { return nil }
        let me = ProcessInfo.processInfo.processIdentifier
        for w in info {
            guard (w[kCGWindowLayer as String] as? Int) == 0,
                  let owner = w[kCGWindowOwnerPID as String] as? pid_t, owner != pid, owner != me,
                  let app = NSRunningApplication(processIdentifier: owner), app.activationPolicy == .regular
            else { continue }
            return app
        }
        return nil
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

    /// The app you were using before MUSIC brought the music app to the center.
    private static var beforeMusic: pid_t?

    /// MUSIC: opens your music app in the center; if it's already in the center, sends it back
    /// to the side (bringing back what you had before) and the music keeps playing.
    private static func toggleMusic() {
        let choice = MusicApp.current
        let front = NSWorkspace.shared.frontmostApplication
        if let music = choice.runningApp {
            if front?.processIdentifier == music.processIdentifier {
                // in the center → back to the side strip
                if let pid = beforeMusic, let previous = NSRunningApplication(processIdentifier: pid), !previous.isTerminated {
                    bringToFront(previous)
                } else if let other = mostRecentApp(excluding: music.processIdentifier) {
                    bringToFront(other)
                } else {
                    music.hide()
                }
            } else {
                // waiting on the side → to the center
                beforeMusic = front?.processIdentifier
                bringToFront(music)
            }
            return
        }
        beforeMusic = front?.processIdentifier
        if let url = choice.installedURL {
            NSWorkspace.shared.openApplication(at: url, configuration: .init())
        } else if let web = choice.website {
            NSWorkspace.shared.open(web)
        }
    }

}
