import AppKit
import SwiftUI

// `Keypop --render file.png` saves a picture of the keys (for the README / testing) and quits.
if let i = CommandLine.arguments.firstIndex(of: "--render"), i + 1 < CommandLine.arguments.count {
    if let t = CommandLine.arguments.firstIndex(of: "--theme"), t + 1 < CommandLine.arguments.count {
        UserDefaults.standard.set(CommandLine.arguments[t + 1], forKey: Theme.key)
    }
    let out = URL(fileURLWithPath: CommandLine.arguments[i + 1])
    MainActor.assumeIsolated {
        let renderer = ImageRenderer(content: KeypadView(perform: { _ in }).background(Color(hex: 0xF4F1F3)))
        renderer.scale = 2
        if let cg = renderer.cgImage {
            let rep = NSBitmapImageRep(cgImage: cg)
            try? rep.representation(using: .png, properties: [:])?.write(to: out)
        }
    }
    exit(0)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory) // lives in the menu bar, no Dock icon
app.run()
