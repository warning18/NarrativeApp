// The backs of the Tower's face-down cards in pixel art (UX-2, for the user's
// "4 versions that belong to the ink Tower and the game's pixel-art look"):
// four patterns drawn by code on a grid of 2 px pixels, in the Tower's ink
// palette, each leaving the heart clear for the emblem. One of them becomes
// the back; until the user picks, [towerBackLook] chooses (pictures, tests).
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'ink/ink_palette.dart';

enum TowerBackLook {
  /// Today's: concentric diamonds in paper and red.
  diamonds,

  /// A: hatching in the ink's greys, a red pixel at each corner.
  hatch,

  /// B: the Tower's own stones in courses, darkening to the edges.
  brick,

  /// C: a diamond lattice with a pixel star at each crossing.
  lattice,

  /// D: embers rising from the foot, dithered, with a few stars.
  ember,
}

/// Which back the cards wear (a switch for pictures and tests).
final ValueNotifier<TowerBackLook> towerBackLook =
    ValueNotifier(TowerBackLook.diamonds);

/// The pixel the patterns are drawn on, in logical px.
const double towerBackPixel = 2;

class TowerBackPainter extends CustomPainter {
  const TowerBackPainter(this.look);

  final TowerBackLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final cols = (size.width / towerBackPixel).floor();
    final rows = (size.height / towerBackPixel).floor();
    final paint = Paint()..isAntiAlias = false;
    void px(int x, int y, Color c) {
      if (x < 0 || y < 0 || x >= cols || y >= rows) return;
      canvas.drawRect(
          Rect.fromLTWH(x * towerBackPixel, y * towerBackPixel, towerBackPixel,
              towerBackPixel),
          paint..color = c);
    }

    // The heart is left clear: an ellipse around the emblem.
    final cx = cols / 2, cy = rows / 2;
    double heart(int x, int y) {
      final dx = (x - cx) / (cols * 0.46), dy = (y - cy) / (rows * 0.30);
      return math.sqrt(dx * dx + dy * dy);
    }

    int hash(int x, int y, [int salt = 0]) {
      var h = x * 374761393 + y * 668265263 + salt * 2246822519;
      h = (h ^ (h >> 13)) * 1274126177;
      return (h ^ (h >> 16)) & 0x7fffffff;
    }

    switch (look) {
      case TowerBackLook.diamonds:
        return;
      case TowerBackLook.hatch:
        for (var y = 0; y < rows; y++) {
          for (var x = 0; x < cols; x++) {
            if (heart(x, y) < 1) continue;
            final d = (x + y) % 6;
            if (d == 0) px(x, y, ((x + y) ~/ 6).isEven ? inkSlate : inkDark);
            if (d == 1 && (x + y) % 12 == 1) px(x, y, inkDark);
          }
        }
        for (final (ax, ay) in [
          (1, 1),
          (cols - 2, 1),
          (1, rows - 2),
          (cols - 2, rows - 2)
        ]) {
          px(ax, ay, inkRed);
          px(ax + (ax < cx ? 1 : -1), ay, inkRedDeep);
          px(ax, ay + (ay < cy ? 1 : -1), inkRedDeep);
        }
      case TowerBackLook.brick:
        const bh = 5, bw = 12;
        for (var y = 0; y < rows; y++) {
          final course = y ~/ bh;
          final off = course.isOdd ? bw ~/ 2 : 0;
          for (var x = 0; x < cols; x++) {
            if (heart(x, y) < 1) continue;
            final inRow = y % bh;
            final bx = (x + off) % bw;
            if (inRow == bh - 1 || bx == 0) continue; // mortar: ink black
            final id = hash((x + off) ~/ bw, course);
            var c = [inkDark, inkSlate, inkIron][id % 3];
            if (inRow == 0) c = Color.lerp(c, inkGrey, 0.25)!;
            // Darker toward the edges.
            final edge =
                math.min(math.min(x, cols - 1 - x), math.min(y, rows - 1 - y));
            if (edge < 4) c = Color.lerp(c, inkBlack, 0.55 - edge * 0.12)!;
            px(x, y, c);
            if (id % 17 == 0 && inRow == 2 && bx > 3 && bx < 8) {
              px(x, y, inkBlack); // a crack
            }
          }
        }
      case TowerBackLook.lattice:
        const step = 14;
        for (var y = 0; y < rows; y++) {
          for (var x = 0; x < cols; x++) {
            if (heart(x, y) < 1) continue;
            final a = (x + y) % step, b = ((x - y) % step + step) % step;
            if (a == 0) px(x, y, ((x + y) ~/ step).isEven ? inkPaper : inkRed);
            if (b == 0) px(x, y, ((x - y) ~/ step).isEven ? inkRed : inkPaper);
          }
        }
        for (var y = 0; y < rows; y++) {
          for (var x = 0; x < cols; x++) {
            if (heart(x, y) < 1) continue;
            if ((x + y) % step == 0 && ((x - y) % step + step) % step == 0) {
              for (final (dx, dy) in [
                (0, 0),
                (1, 0),
                (-1, 0),
                (0, 1),
                (0, -1)
              ]) {
                px(x + dx, y + dy, inkGold);
              }
            }
          }
        }
      case TowerBackLook.ember:
        const bayer = [
          [0, 8, 2, 10],
          [12, 4, 14, 6],
          [3, 11, 1, 9],
          [15, 7, 13, 5],
        ];
        for (var y = 0; y < rows; y++) {
          final f = math.pow(y / rows, 1.6).toDouble();
          for (var x = 0; x < cols; x++) {
            if (heart(x, y) < 1) continue;
            final t = bayer[y % 4][x % 4] / 16;
            if (t < f * 0.75) px(x, y, inkRedDeep);
            if (t < f * 0.25) px(x, y, inkRed);
          }
        }
        for (var i = 0; i < 9; i++) {
          final sx = 4 + hash(i, 1) % (cols - 8);
          final sy = 4 + hash(i, 2) % (rows ~/ 2);
          if (heart(sx, sy) < 1.1) continue;
          px(sx, sy, inkPaper);
          for (final (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
            px(sx + dx, sy + dy, inkGrey);
          }
        }
    }
  }

  @override
  bool shouldRepaint(TowerBackPainter old) => old.look != look;
}
