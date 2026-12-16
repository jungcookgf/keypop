import AppKit
import ApplicationServices
import SwiftUI

/// A window that never steals focus: clicking a key keeps your other app active,
/// so COPY / PASTE act on what you were doing.
final class KeyPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

/// Lets the very first click on a key work, even when Keypop is in the background.
final class FirstClickHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var panel: KeyPanel!
    private var statusItem: NSStatusItem!
    private let defaults = UserDefaults.standard
    private var alwaysOnTop: Bool {
        get { defaults.object(forKey: "alwaysOnTop") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "alwaysOnTop") }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        makePanel()
        makeMenuBarIcon()
        // ask for the Accessibility permission right away (macOS only shows this if it's missing)
        if !AXIsProcessTrusted() { Actions.ensureAccessibility(prompt: true) }
    }

    private func makePanel() {
        let host = FirstClickHostingView(rootView: KeypadView(perform: Actions.run))
        let size = host.fittingSize
        panel = KeyPanel(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.contentView = host
        panel.isOpaque = false
        panel.backgroundColor = .clear // no block behind the keys
        panel.hasShadow = false // each key draws its own shadow
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        applyLevel()

        if let x = defaults.object(forKey: "x") as? Double, let y = defaults.object(forKey: "y") as? Double {
            panel.setFrameOrigin(NSPoint(x: x, y: y))
        } else if let screen = NSScreen.main?.visibleFrame {
            panel.setFrameOrigin(NSPoint(x: screen.maxX - size.width - 24, y: screen.minY + 24))
        }
        WindowMover.shared.window = panel
        WindowMover.shared.onMoved = { [weak self] in self?.savePosition() }
        panel.orderFrontRegardless()
    }

    private func applyLevel() {
        panel.level = alwaysOnTop ? .floating : NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
    }

    private func savePosition() {
        defaults.set(Double(panel.frame.origin.x), forKey: "x")
        defaults.set(Double(panel.frame.origin.y), forKey: "y")
    }

    // MARK: menu bar

    private func makeMenuBarIcon() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = Self.menuBarImage()
        statusItem.button?.toolTip = "Keypop"
        rebuildMenu()
    }

    private func rebuildMenu() {
        let menu = NSMenu()
        let show = NSMenuItem(title: panel.isVisible ? "Hide keys" : "Show keys", action: #selector(toggleKeys), keyEquivalent: "")
        let top = NSMenuItem(title: "Always on top", action: #selector(toggleOnTop), keyEquivalent: "")
        top.state = alwaysOnTop ? .on : .off
        let reset = NSMenuItem(title: "Move keys to the corner", action: #selector(resetPosition), keyEquivalent: "")
        let colorItem = NSMenuItem(title: "Color", action: nil, keyEquivalent: "")
        let colorMenu = NSMenu()
        for theme in Theme.allCases {
            let item = NSMenuItem(title: theme.title, action: #selector(pickTheme(_:)), keyEquivalent: "")
            item.representedObject = theme.rawValue
            item.state = Theme.current == theme ? .on : .off
            item.target = self
            item.image = Self.swatch(theme.accent.top)
            colorMenu.addItem(item)
        }
        colorItem.submenu = colorMenu
        let musicItem = NSMenuItem(title: "Music key opens", action: nil, keyEquivalent: "")
        let musicMenu = NSMenu()
        for choice in MusicApp.allCases {
            let item = NSMenuItem(title: choice.title, action: #selector(pickMusic(_:)), keyEquivalent: "")
            item.representedObject = choice.rawValue
            item.state = MusicApp.current == choice ? .on : .off
            item.target = self
            musicMenu.addItem(item)
        }
        musicItem.submenu = musicMenu
        let access = NSMenuItem(title: "Accessibility permission…", action: #selector(openAccess), keyEquivalent: "")
        let restart = NSMenuItem(title: "Restart Keypop", action: #selector(restartApp), keyEquivalent: "")
        let quit = NSMenuItem(title: "Quit Keypop", action: #selector(quit), keyEquivalent: "q")
        for item in [show, top, reset, access, restart, quit] { item.target = self }
        menu.addItem(show)
        menu.addItem(top)
        menu.addItem(reset)
        menu.addItem(.separator())
        menu.addItem(colorItem)
        menu.addItem(musicItem)
        menu.addItem(.separator())
        menu.addItem(access)
        menu.addItem(.separator())
        menu.addItem(restart)
        menu.addItem(quit)
        statusItem.menu = menu
    }

    @objc private func toggleKeys() {
        if panel.isVisible { panel.orderOut(nil) } else { panel.orderFrontRegardless() }
        rebuildMenu()
    }

    @objc private func toggleOnTop() {
        alwaysOnTop.toggle()
        applyLevel()
        rebuildMenu()
    }

    @objc private func resetPosition() {
        guard let screen = NSScreen.main?.visibleFrame else { return }
        panel.setFrameOrigin(NSPoint(x: screen.maxX - panel.frame.width - 24, y: screen.minY + 24))
        panel.orderFrontRegardless()
        savePosition()
        rebuildMenu()
    }

    @objc private func restartApp() { Actions.restart() }

    @objc private func openAccess() {
        if !AXIsProcessTrusted() { Actions.explainPermission() }
        else {
            let a = NSAlert()
            a.messageText = "Keypop already has the Accessibility permission ✨"
            a.runModal()
        }
    }

    @objc private func pickTheme(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String, let theme = Theme(rawValue: raw) {
            Theme.current = theme // the keys update right away
        }
        rebuildMenu()
    }

    /// little colour circle shown next to each Color option
    private static func swatch(_ color: Color) -> NSImage {
        let ns = NSColor(color)
        return NSImage(size: NSSize(width: 12, height: 12), flipped: false) { rect in
            ns.setFill()
            NSBezierPath(ovalIn: rect.insetBy(dx: 0.5, dy: 0.5)).fill()
            return true
        }
    }

    @objc private func pickMusic(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String, let choice = MusicApp(rawValue: raw) {
            MusicApp.current = choice
        }
        rebuildMenu()
    }

    @objc private func quit() { NSApp.terminate(nil) }

    /// A tiny pixel heart for the menu bar (template = follows light/dark menu bar).
    private static func menuBarImage() -> NSImage {
        let rows = PixelArt.heart
        let px: CGFloat = 2
        let img = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { _ in
            NSColor.black.setFill()
            let ox = (18 - CGFloat(rows[0].count) * px) / 2
            let oy = (18 - CGFloat(rows.count) * px) / 2
            for (y, row) in rows.enumerated() {
                for (x, ch) in row.enumerated() where ch == "#" {
                    NSRect(x: ox + CGFloat(x) * px, y: oy + CGFloat(y) * px, width: px, height: px).fill()
                }
            }
            return true
        }
        img.isTemplate = true
        return img
    }
}
