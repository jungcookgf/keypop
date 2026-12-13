import SwiftUI

/// Hand-made pixel letters (5 wide × 7 tall) and icons. "#" = filled pixel.
enum PixelArt {
    static let glyphs: [Character: [String]] = [
        "A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
        "C": [".####", "#....", "#....", "#....", "#....", "#....", ".####"],
        "E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
        "I": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "#####"],
        "M": ["#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"],
        "O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
        "P": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
        "S": [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
        "T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
        "U": ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
        "Y": ["#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.."],
        " ": [".....", ".....", ".....", ".....", ".....", ".....", "....."],
    ]

    static let heart = [
        ".##.##.",
        "#######",
        "#######",
        "#######",
        ".#####.",
        "..###..",
        "...#...",
    ]

    static let star = [
        "....#....",
        "....#....",
        "...###...",
        "#########",
        ".#######.",
        "..#####..",
        "..##.##..",
        ".##...##.",
        ".#.....#.",
    ]

    static let play = [
        "#....",
        "##...",
        "###..",
        "####.",
        "###..",
        "##...",
        "#....",
    ]

    /// Turns a word into one bitmap with 1 empty column between letters.
    static func text(_ s: String) -> [String] {
        let letters = s.uppercased().map { glyphs[$0] ?? glyphs[" "]! }
        return (0..<7).map { row in letters.map { $0[row] }.joined(separator: ".") }
    }
}

/// Draws a bitmap of "#" pixels as crisp squares.
struct PixelBitmap: View {
    let rows: [String]
    let pixel: CGFloat
    let color: Color
    var bold: CGFloat = 1 // >1 makes every pixel wider = chunkier letters

    var body: some View {
        let w = rows.map(\.count).max() ?? 0
        Canvas { ctx, _ in
            // one shape for all pixels = no thin seams between them
            var path = Path()
            for (y, row) in rows.enumerated() {
                for (x, ch) in row.enumerated() where ch == "#" {
                    path.addRect(CGRect(x: CGFloat(x) * pixel, y: CGFloat(y) * pixel, width: pixel * bold + 0.3, height: pixel + 0.3))
                }
            }
            ctx.fill(path, with: .color(color))
        }
        .frame(width: CGFloat(w) * pixel + pixel * (bold - 1), height: CGFloat(rows.count) * pixel)
    }
}
