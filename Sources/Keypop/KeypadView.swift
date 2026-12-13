import SwiftUI
import AppKit

let keyUnit: CGFloat = 86
let keyGap: CGFloat = 10
let padMargin: CGFloat = 18 // room around the keys for their shadows

/// Lets a key drag the whole (invisible) window around.
final class WindowMover {
    static let shared = WindowMover()
    weak var window: NSWindow?
    private var startMouse = NSPoint.zero
    private var startOrigin = NSPoint.zero
    var onMoved: (() -> Void)?

    func begin() {
        startMouse = NSEvent.mouseLocation
        startOrigin = window?.frame.origin ?? .zero
    }

    /// Returns how far the mouse moved since `begin()`.
    func distance() -> CGFloat {
        let m = NSEvent.mouseLocation
        return hypot(m.x - startMouse.x, m.y - startMouse.y)
    }

    func move() {
        let m = NSEvent.mouseLocation
        window?.setFrameOrigin(NSPoint(x: startOrigin.x + m.x - startMouse.x, y: startOrigin.y + m.y - startMouse.y))
    }

    func end() { onMoved?() }
}

struct KeyCap: View {
    let def: KeyDef
    let perform: (KeyAction) -> Void
    @AppStorage(Theme.key) private var themeRaw = Theme.pink.rawValue
    @State private var pressed = false
    @State private var dragging = false
    @State private var started = false

    private var width: CGFloat { keyUnit * def.units + keyGap * (def.units - 1) }

    var body: some View {
        let c = def.color.palette(Theme(rawValue: themeRaw) ?? .pink)
        let isBlack = def.color == .black
        let sink: CGFloat = pressed ? 3 : 0
        ZStack(alignment: .top) {
            // the sides of the keycap (what you see around the top face)
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(LinearGradient(colors: [c.sideLight, c.side, c.side], startPoint: .top, endPoint: .bottom))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.black.opacity(isBlack ? 0.6 : 0.12), lineWidth: 1)
                )

            // the top face, where you press
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(LinearGradient(colors: [c.topLight, c.top], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.white.opacity(isBlack ? 0.12 : 0.45), lineWidth: 1)
                )
                .overlay(label.foregroundStyle(c.ink))
                .padding(.horizontal, 8)
                .padding(.top, 6 + sink)
                .padding(.bottom, 13 - sink)
        }
        .frame(width: width, height: keyUnit)
        .shadow(color: .black.opacity(pressed ? 0.25 : 0.38), radius: pressed ? 3 : 7, x: 0, y: pressed ? 2 : 6)
        .scaleEffect(pressed ? 0.98 : 1)
        .animation(.spring(response: 0.18, dampingFraction: 0.6), value: pressed)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .global)
                .onChanged { _ in
                    if !started {
                        started = true
                        pressed = true
                        WindowMover.shared.begin()
                    }
                    if !dragging && WindowMover.shared.distance() > 4 {
                        dragging = true
                        pressed = false
                    }
                    if dragging { WindowMover.shared.move() }
                }
                .onEnded { _ in
                    if dragging {
                        WindowMover.shared.end()
                    } else {
                        perform(def.action)
                    }
                    started = false
                    dragging = false
                    pressed = false
                }
        )
        .help(tooltip)
    }

    @ViewBuilder private var label: some View {
        let theme = Theme(rawValue: themeRaw) ?? .pink
        let ink = def.color.palette(theme).ink
        switch def.label {
        case .text(let s):
            PixelBitmap(rows: PixelArt.text(s), pixel: s.count > 4 ? 2.3 : 2.7, color: ink, bold: 1.6)
        case .icon(let rows, let pixel, let color):
            PixelBitmap(rows: rows, pixel: pixel, color: color ?? ink)
        case .iconText(let icon, let s):
            HStack(spacing: 10) {
                PixelBitmap(rows: icon, pixel: 3.4, color: theme.play)
                PixelBitmap(rows: PixelArt.text(s), pixel: 3.4, color: ink, bold: 1.6)
            }
        }
    }

    private var tooltip: String {
        switch def.action {
        case .copy: return "Copy (⌘C)"
        case .paste: return "Paste (⌘V)"
        case .music: return "\(MusicApp.current.title) (click again to send it back)"
        case .nextWindow: return "Next window (Stage Manager)"
        case .none: return "Drag to move"
        }
    }
}

struct KeypadView: View {
    let perform: (KeyAction) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: keyGap) {
            ForEach(Array(keyRows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: keyGap) {
                    ForEach(row) { key in KeyCap(def: key, perform: perform) }
                }
            }
        }
        .padding(padMargin)
        .fixedSize()
    }
}
