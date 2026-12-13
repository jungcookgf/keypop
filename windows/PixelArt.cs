using System.Collections.Generic;
using System.Linq;

namespace Keypop
{
    /// Hand-made pixel letters (5 wide x 7 tall) and icons, same as the Mac version. "#" = filled pixel.
    public static class PixelArt
    {
        static readonly Dictionary<char, string[]> Glyphs = new()
        {
            ['A'] = new[] { ".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#" },
            ['C'] = new[] { ".####", "#....", "#....", "#....", "#....", "#....", ".####" },
            ['E'] = new[] { "#####", "#....", "#....", "####.", "#....", "#....", "#####" },
            ['I'] = new[] { "#####", "..#..", "..#..", "..#..", "..#..", "..#..", "#####" },
            ['M'] = new[] { "#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#" },
            ['O'] = new[] { ".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###." },
            ['P'] = new[] { "####.", "#...#", "#...#", "####.", "#....", "#....", "#...." },
            ['S'] = new[] { ".####", "#....", "#....", ".###.", "....#", "....#", "####." },
            ['T'] = new[] { "#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.." },
            ['U'] = new[] { "#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###." },
            ['Y'] = new[] { "#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.." },
            [' '] = new[] { ".....", ".....", ".....", ".....", ".....", ".....", "....." },
        };

        public static readonly string[] Heart =
        {
            ".##.##.",
            "#######",
            "#######",
            "#######",
            ".#####.",
            "..###..",
            "...#...",
        };

        public static readonly string[] Star =
        {
            "....#....",
            "....#....",
            "...###...",
            "#########",
            ".#######.",
            "..#####..",
            "..##.##..",
            ".##...##.",
            ".#.....#.",
        };

        public static readonly string[] Play =
        {
            "#....",
            "##...",
            "###..",
            "####.",
            "###..",
            "##...",
            "#....",
        };

        public static string[] Text(string s)
        {
            var letters = s.ToUpperInvariant().Select(c => Glyphs.TryGetValue(c, out var g) ? g : Glyphs[' ']).ToList();
            return Enumerable.Range(0, 7).Select(row => string.Join(".", letters.Select(l => l[row]))).ToArray();
        }
    }
}
