import SwiftUI

enum KeyAction {
    case copy
    case paste
    case youtubeMusic
    case nextWindow // Stage Manager: bring the next window from the side strip to the center
    case none // decoration only, for now
}

enum KeyColor {
    case pink, white, black

    var top: Color {
        switch self {
        case .pink: return Color(hex: 0xF2389A)
        case .white: return Color(hex: 0xFBF9FA)
        case .black: return Color(hex: 0x1B1A1F)
        }
    }
    var topLight: Color {
        switch self {
        case .pink: return Color(hex: 0xFF6DB8)
        case .white: return Color(hex: 0xFFFFFF)
        case .black: return Color(hex: 0x34333A)
        }
    }
    var side: Color {
        switch self {
        case .pink: return Color(hex: 0xC91C77)
        case .white: return Color(hex: 0xD9D2D8)
        case .black: return Color(hex: 0x0A0A0C)
        }
    }
    var sideLight: Color {
        switch self {
        case .pink: return Color(hex: 0xFF8CC6)
        case .white: return Color(hex: 0xFFFFFF)
        case .black: return Color(hex: 0x4A4950)
        }
    }
    var ink: Color {
        switch self {
        case .pink: return Color(hex: 0x111114)
        case .white: return Color(hex: 0x111114)
        case .black: return Color(hex: 0xFFFFFF)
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
        KeyDef(id: "star", label: .icon(PixelArt.star, pixel: 5, color: .white), color: .pink, action: .nextWindow),
    ],
    [
        KeyDef(id: "music", label: .iconText(PixelArt.play, "MUSIC"), color: .black, action: .youtubeMusic, units: 2),
        KeyDef(id: "heart", label: .icon(PixelArt.heart, pixel: 6), color: .pink, action: .none),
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
