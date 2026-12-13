import SwiftUI

enum KeyAction {
    case copy
    case paste
    case music // YouTube Music, Spotify or Apple Music (menu bar → Music key opens)
    case nextWindow // Stage Manager: bring the next window from the side strip to the center
    case none // decoration only, for now
}

/// Colour themes, chosen in the menu bar heart → Color. Only the accent keys change.
enum Theme: String, CaseIterable {
    case pink, blue, navy

    var title: String {
        switch self {
        case .pink: return "Pink"
        case .blue: return "Blue"
        case .navy: return "Navy"
        }
    }

    static let key = "theme"
    static var current: Theme {
        get { Theme(rawValue: UserDefaults.standard.string(forKey: key) ?? "") ?? .pink }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: key) }
    }

    var accent: KeyPalette {
        switch self {
        case .pink:
            return KeyPalette(top: 0xF2389A, topLight: 0xFF6DB8, side: 0xC91C77, sideLight: 0xFF8CC6, ink: 0x111114)
        case .blue:
            return KeyPalette(top: 0x3D86FF, topLight: 0x74AAFF, side: 0x1F5ED6, sideLight: 0x9CC3FF, ink: 0x111114)
        case .navy:
            return KeyPalette(top: 0x1E3A8A, topLight: 0x3655B3, side: 0x112360, sideLight: 0x5470C9, ink: 0xFFFFFF)
        }
    }

    /// colour of the little ▶ on the black MUSIC key
    var play: Color {
        switch self {
        case .pink: return Color(hex: 0xF2389A)
        case .blue: return Color(hex: 0x4D90FF)
        case .navy: return Color(hex: 0x6F94FF)
        }
    }
}

struct KeyPalette {
    let top: Color, topLight: Color, side: Color, sideLight: Color, ink: Color
    init(top: UInt32, topLight: UInt32, side: UInt32, sideLight: UInt32, ink: UInt32) {
        self.top = Color(hex: top)
        self.topLight = Color(hex: topLight)
        self.side = Color(hex: side)
        self.sideLight = Color(hex: sideLight)
        self.ink = Color(hex: ink)
    }
}

enum KeyColor {
    case accent, white, black

    func palette(_ theme: Theme) -> KeyPalette {
        switch self {
        case .accent: return theme.accent
        case .white: return KeyPalette(top: 0xFBF9FA, topLight: 0xFFFFFF, side: 0xD9D2D8, sideLight: 0xFFFFFF, ink: 0x111114)
        case .black: return KeyPalette(top: 0x1B1A1F, topLight: 0x34333A, side: 0x0A0A0C, sideLight: 0x4A4950, ink: 0xFFFFFF)
        }
    }
}

enum KeyLabel {
    case text(String)
    case icon([String], pixel: CGFloat, color: Color? = nil)
    case iconText([String], String)
}

struct KeyDef: Identifiable {
    let id: String
    let label: KeyLabel
    let color: KeyColor
    let action: KeyAction
    var units: CGFloat = 1 // 2 = wide key
}

/// The keypad, row by row. Change things here to change the keys.
let keyRows: [[KeyDef]] = [
    [
        KeyDef(id: "copy", label: .text("COPY"), color: .white, action: .copy),
        KeyDef(id: "paste", label: .text("PASTE"), color: .white, action: .paste),
        KeyDef(id: "star", label: .icon(PixelArt.star, pixel: 5, color: .white), color: .accent, action: .nextWindow),
    ],
    [
        KeyDef(id: "music", label: .iconText(PixelArt.play, "MUSIC"), color: .black, action: .music, units: 2),
        KeyDef(id: "heart", label: .icon(PixelArt.heart, pixel: 6), color: .accent, action: .none),
    ],
]

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
