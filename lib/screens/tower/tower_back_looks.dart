// The backs of the Tower's face-down cards in pixel art (UX-2). The user's
// answer to the first four patterns: "the colour the same as the centre, in
// cream, and then maybe sigils from the borders". The field is the cream of
// the picture panel at the card's heart; small ink sigils (pixel glyphs on a
// 2 px grid, in the Tower's ink and red) come in from the borders, leaving
// the middle clear for the pouch's picture. Three ways to lay them, until
// the user picks: [towerBackLook] chooses (pictures, tests).
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'ink/ink_palette.dart';

enum TowerBackLook {
  /// Today's: concentric diamonds in paper and red on black stock.
  diamonds,

  /// A: a big ornament at each corner, sigils thinning out along the edges.
  corners,

  /// B: a full band of sigils all round the border.
  band,

  /// C: sigils large at the border, smaller and sparser toward the middle.
  inward,
}

/// Which back the cards wear (a switch for pictures and tests).
final ValueNotifier<TowerBackLook> towerBackLook =
    ValueNotifier(TowerBackLook.diamonds);

/// The pixel the patterns are drawn on, in logical px.
const double towerBackPixel = 3;

/// The cream of the picture panel (the art's own paper).
const Color towerBackCream = Color(0xFFE7E1CD);

/// The cream's shadow, for the sigils' soft pixels.
const Color towerBackCreamShade = Color(0xFFC9C2A6);

// Sigils: '#' ink, 'r' red, 's' shade of the cream, '.' nothing.
const List<List<String>> _sigils = [
  // A diamond with a red heart.
  [
    '...#...',
    '..#s#..',
    '.#sss#.',
    '#ssrss#',
    '.#sss#.',
    '..#s#..',
    '...#...',
  ],
  // A cross.
  [
    '...#...',
    '...#...',
    '..s#s..',
    '#######',
    '..s#s..',
    '...#...',
    '...#...',
  ],
  // An eye.
  [
    '.......',
    '..###..',
    '.#sss#.',
    '#s#r#s#',
    '.#sss#.',
    '..###..',
    '.......',
  ],
  // A crossed rune.
  [
    '#.....#',
    '.#...#.',
    '..#.#..',
    '...r...',
    '..#.#..',
    '.#...#.',
    '#.....#',
  ],
  // Three drops.
  [
    '...#...',
    '..#s#..',
    '...#...',
    '.......',
    '#.....#',
    's#...#s',
    '#.....#',
  ],
];

// A corner ornament: nested brackets and a red pixel.
const List<String> _corner = [
  '#########',
  '#s.s.s.s#',
  '#.#####..',
  '#s#...#.#',
  '#.#.r.#..',
  '#s#...#.#',
  '#.#####..',
  '#s.s.s.s#',
  '#########',
];

class TowerBackPainter extends CustomPainter {
  const TowerBackPainter(this.look);

  final TowerBackLook look;

  @override
  void paint(Canvas canvas, Size size) {
    if (look == TowerBackLook.diamonds) return;
    final cols = (size.width / towerBackPixel).floor();
    final rows = (size.height / towerBackPixel).floor();
    final paint = Paint()..isAntiAlias = false;
    canvas.drawRect(Offset.zero & size, paint..color = towerBackCream);

    final cx = cols / 2, cy = rows / 2;
    // The heart stays clear: an ellipse round the picture.
    double heart(int x, int y) {
      final dx = (x - cx) / (cols * 0.47), dy = (y - cy) / (rows * 0.30);
      return math.sqrt(dx * dx + dy * dy);
    }

    int hash(int x, int y, [int salt = 0]) {
      var h = x * 374761393 + y * 668265263 + salt * 2246822519;
      h = (h ^ (h >> 13)) * 1274126177;
      return (h ^ (h >> 16)) & 0x7fffffff;
    }

    void px(int x, int y, Color c) {
      if (x < 0 || y < 0 || x >= cols || y >= rows) return;
      if (heart(x, y) < 1) return;
      canvas.drawRect(
          Rect.fromLTWH(x * towerBackPixel, y * towerBackPixel, towerBackPixel,
              towerBackPixel),
          paint..color = c);
    }

    Color colourOf(String ch) => switch (ch) {
          '#' => inkOnPaper,
          'r' => inkRed,
          's' => towerBackCreamShade,
          _ => Colors.transparent,
        };

    void glyph(List<String> g, int gx, int gy,
        {bool flipX = false, bool flipY = false}) {
      final h = g.length, w = g.first.length;
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final ch = g[flipY ? h - 1 - y : y][flipX ? w - 1 - x : x];
          if (ch == '.') continue;
          px(gx + x, gy + y, colourOf(ch));
        }
      }
    }

    void corners() {
      glyph(_corner, 1, 1);
      glyph(_corner, cols - 1 - _corner.first.length, 1, flipX: true);
      glyph(_corner, 1, rows - 1 - _corner.length, flipY: true);
      glyph(_corner, cols - 1 - _corner.first.length, rows - 1 - _corner.length,
          flipX: true, flipY: true);
    }

    // Sigils along the four edges, [step] apart, [margin] in; [keep] decides
    // which are drawn (index along the edge, its distance from a corner).
    void along(int margin, int step, bool Function(int k, double t) keep,
        {int salt = 0}) {
      const w = 7;
      final across = ((cols - 2 * margin - w) / step).floor();
      for (var k = 0; k <= across; k++) {
        final x =
            margin + k * step + ((cols - 2 * margin - w) - across * step) ~/ 2;
        final t = (k < across / 2 ? k : across - k) / math.max(1, across / 2);
        if (!keep(k, t)) continue;
        final g = _sigils[hash(k, margin, salt) % _sigils.length];
        glyph(g, x, margin);
        glyph(g, x, rows - margin - w, flipY: true);
      }
      final down = ((rows - 2 * margin - w) / step).floor();
      for (var k = 0; k <= down; k++) {
        final y =
            margin + k * step + ((rows - 2 * margin - w) - down * step) ~/ 2;
        final t = (k < down / 2 ? k : down - k) / math.max(1, down / 2);
        if (!keep(k, t)) continue;
        final g = _sigils[hash(margin, k, salt + 1) % _sigils.length];
        glyph(g, margin, y);
        glyph(g, cols - margin - w, y, flipX: true);
      }
    }

    switch (look) {
      case TowerBackLook.diamonds:
        return;
      case TowerBackLook.corners:
        corners();
        // Sigils close to a corner, thinning out along the edge.
        along(1, 8,
            (k, t) => t < 0.55 && hash(k, 3, 9) % 100 < 100 * (1 - t * 1.4),
            salt: 4);
        // Single pixels drift in from each corner.
        for (var y = 0; y < rows; y++) {
          for (var x = 0; x < cols; x++) {
            final d = math.min(x, cols - 1 - x) + math.min(y, rows - 1 - y);
            if (d > 5 && d < 16 && hash(x, y, 5) % 100 < (16 - d) * 3) {
              px(x, y, hash(x, y, 6) % 7 == 0 ? inkRed : towerBackCreamShade);
            }
          }
        }
      case TowerBackLook.band:
        corners();
        along(1, 8, (k, t) => t > 0.0 || k.isEven, salt: 8);
        // A dotted line inside the band.
        for (var x = 9; x < cols - 9; x += 2) {
          px(x, 9, inkOnPaper);
          px(x, rows - 10, inkOnPaper);
        }
        for (var y = 9; y < rows - 9; y += 2) {
          px(9, y, inkOnPaper);
          px(cols - 10, y, inkOnPaper);
        }
      case TowerBackLook.inward:
        // The first ring: full sigils; the second: every other one, drawn in
        // the cream's shade; then single ink pixels thinning to nothing.
        along(1, 8, (k, t) => true, salt: 12);
        along(9, 8, (k, t) => k.isOdd, salt: 14);
        for (var y = 0; y < rows; y++) {
          for (var x = 0; x < cols; x++) {
            final d =
                math.min(math.min(x, cols - 1 - x), math.min(y, rows - 1 - y));
            if (d > 12 && d < 24 && hash(x, y, 20) % 100 < (24 - d) * 2) {
              px(x, y, hash(x, y, 21) % 6 == 0 ? inkRed : inkSlate);
            }
          }
        }
    }
  }

  @override
  bool shouldRepaint(TowerBackPainter old) => old.look != look;
}
