// The backs of the Tower's face-down cards in pixel art (UX-2). The user's
// answers: "the colour the same as the centre, in cream, and then maybe sigils
// from the borders", then "better the art of the sigils; remove the top
// colours and add a small light from behind the card, to show rarity".
//
// The field is the cream of the picture panel at the card's heart. A few
// emblems, each a clear little drawing on an 11 x 11 grid of 3 px pixels (an
// eye, a key, a flame, an anchor, a tower), come in from the borders in the
// ink, with a red accent; the middle is left to the pouch's picture. Three
// ways to lay them until the user picks: [towerBackLook] chooses (pictures,
// tests). The rarity is a soft light round the card ([towerBackGlowOf]).
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'ink/ink_palette.dart';

enum TowerBackLook {
  /// Today's: concentric diamonds in paper and red on black stock.
  diamonds,

  /// A: a bracket in each corner and one emblem at the head and the foot.
  corners,

  /// B: a row of three emblems at the head and the foot, a line down each side.
  band,

  /// C: three emblems at the head, a fainter pair under them, and as many at
  /// the foot, fading toward the picture.
  inward,
}

/// Which back the cards wear (a switch for pictures and tests).
final ValueNotifier<TowerBackLook> towerBackLook =
    ValueNotifier(TowerBackLook.diamonds);

/// The pixel the patterns are drawn on, in logical px.
const double towerBackPixel = 3;

/// The cream of the picture panel (the art's own paper).
const Color towerBackCream = Color(0xFFE7E1CD);

/// The cream's shadow, for the emblems' soft pixels.
const Color towerBackCreamShade = Color(0xFFC9C2A6);

// Emblems on 11 x 11: '#' ink, 'r' red, 's' the cream's shade, '.' nothing.
const List<String> _eye = [
  '...........',
  '...........',
  '...#####...',
  '.##sssss##.',
  '#ss##r##ss#',
  '#s#rrrrr#s#',
  '#ss##r##ss#',
  '.##sssss##.',
  '...#####...',
  '...........',
  '...........',
];
const List<String> _key = [
  '....###....',
  '...#sss#...',
  '...#srs#...',
  '...#sss#...',
  '....###....',
  '.....#.....',
  '.....#.....',
  '.....###...',
  '.....#.....',
  '.....###...',
  '.....#.....',
];
const List<String> _flame = [
  '.....#.....',
  '....#r#....',
  '....#r#.#..',
  '...#rrr#r#.',
  '..#rrsrrr#.',
  '..#rssssr#.',
  '..#rsssr##.',
  '..#rrssrr#.',
  '...#rrrr#..',
  '....####...',
  '...........',
];
const List<String> _anchor = [
  '....###....',
  '....#s#....',
  '....###....',
  '..#######..',
  '.....#.....',
  '.....#.....',
  '#....#....#',
  '##...#...##',
  '.##..#..##.',
  '..#######..',
  '....###....',
];
const List<String> _tower = [
  '#.#.#.#.#.#',
  '#########.#',
  '.#sssss#...',
  '.#s#r#s#...',
  '.#sssss#...',
  '.#######...',
  '#sssssss#..',
  '#ss###ss#..',
  '#ss#r#ss#..',
  '#ss#r#ss#..',
  '#########..',
];

/// How the light behind a card is drawn: its colour and strength, and whether
/// it breathes.
typedef TowerBackGlow = ({Color color, double strength, bool pulse});

/// The light round a pouch's back for its chest tier (0 wooden, the common;
/// 1 iron; 2 silver, a rare; 3 gold; 4 void, the top). Wooden none, so the
/// common stays plain.
TowerBackGlow? towerBackGlowOf(int tier) {
  final t = towerBackTierOverride?.call(tier) ?? tier;
  return switch (t) {
    <= 0 => null,
    1 => (color: const Color(0xFF8FA3AD), strength: 0.35, pulse: false),
    2 => (color: const Color(0xFF3F8FE0), strength: 0.6, pulse: false),
    3 => (color: const Color(0xFFE0A93A), strength: 0.7, pulse: false),
    _ => (color: const Color(0xFFB04BE0), strength: 0.8, pulse: true),
  };
}

/// Tests' and pictures' override of the tier a back shows.
@visibleForTesting
int Function(int tier)? towerBackTierOverride;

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
      final dx = (x - cx) / (cols * 0.5), dy = (y - cy) / (rows * 0.21);
      return math.sqrt(dx * dx + dy * dy);
    }

    void px(int x, int y, Color c) {
      if (x < 0 || y < 0 || x >= cols || y >= rows) return;
      if (heart(x, y) < 1) return;
      canvas.drawRect(
          Rect.fromLTWH(x * towerBackPixel, y * towerBackPixel, towerBackPixel,
              towerBackPixel),
          paint..color = c);
    }

    // [faint]: the emblem seen through the cream, for the second row.
    Color colourOf(String ch, bool faint) => switch (ch) {
          '#' => faint ? const Color(0xFF9C957C) : inkOnPaper,
          'r' => faint ? const Color(0xFFC98A86) : inkRed,
          's' => towerBackCreamShade,
          _ => Colors.transparent,
        };

    void emblem(List<String> g, int gx, int gy, {bool faint = false}) {
      for (var y = 0; y < g.length; y++) {
        for (var x = 0; x < g[y].length; x++) {
          final ch = g[y][x];
          if (ch == '.') continue;
          px(gx + x, gy + y, colourOf(ch, faint));
        }
      }
    }

    // A bracket in a corner: an ink L and a shade one inside it, a red pixel
    // where they meet. [fx], [fy] turn it toward the card's heart.
    void bracket(int ox, int oy, bool fx, bool fy) {
      const n = 9;
      int sx(int i) => fx ? ox - i : ox + i;
      int sy(int i) => fy ? oy - i : oy + i;
      for (var i = 0; i < n; i++) {
        px(sx(i), oy, inkOnPaper);
        px(ox, sy(i), inkOnPaper);
      }
      for (var i = 2; i < n - 2; i++) {
        px(sx(i), fy ? oy - 2 : oy + 2, towerBackCreamShade);
        px(fx ? ox - 2 : ox + 2, sy(i), towerBackCreamShade);
      }
      px(sx(2), sy(2), inkRed);
    }

    void brackets() {
      bracket(1, 1, false, false);
      bracket(cols - 2, 1, true, false);
      bracket(1, rows - 2, false, true);
      bracket(cols - 2, rows - 2, true, true);
    }

    // The foot's rows sit above the name plate (about 11 rows).
    final footY = rows - 12 - 11;
    int centre(int n, int step) => ((cols - ((n - 1) * step + 11)) / 2).round();

    switch (look) {
      case TowerBackLook.diamonds:
        return;
      case TowerBackLook.corners:
        brackets();
        emblem(_eye, (cols - 11) ~/ 2, 5);
        emblem(_tower, (cols - 11) ~/ 2, footY);
      case TowerBackLook.band:
        brackets();
        final x0 = centre(3, 12);
        for (var i = 0; i < 3; i++) {
          emblem([_eye, _flame, _key][i], x0 + i * 12, 4);
          emblem([_anchor, _tower, _eye][i], x0 + i * 12, footY);
        }
        // A line down each side, a red bead every so often.
        for (var y = 14; y < rows - 14; y++) {
          px(1, y, inkOnPaper);
          px(cols - 2, y, inkOnPaper);
          if (y % 9 == 0) {
            px(2, y, inkRed);
            px(cols - 3, y, inkRed);
          }
        }
      case TowerBackLook.inward:
        final x0 = centre(3, 12);
        for (var i = 0; i < 3; i++) {
          emblem([_key, _eye, _flame][i], x0 + i * 12, 3);
        }
        final x1 = centre(2, 12);
        for (var i = 0; i < 2; i++) {
          emblem([_anchor, _tower][i], x1 + i * 12, 3 + 13, faint: true);
        }
        for (var i = 0; i < 3; i++) {
          emblem([_tower, _anchor, _eye][i], x0 + i * 12, footY);
        }
    }
  }

  @override
  bool shouldRepaint(TowerBackPainter old) => old.look != look;
}

/// The light behind a card: a soft halo round its outline in [glow]'s colour,
/// slowly breathing for the top tier; nothing when [glow] is null.
class TowerBackGlowBox extends StatefulWidget {
  const TowerBackGlowBox({super.key, required this.glow, required this.child});

  final TowerBackGlow? glow;
  final Widget child;

  @override
  State<TowerBackGlowBox> createState() => _TowerBackGlowBoxState();
}

class _TowerBackGlowBoxState extends State<TowerBackGlowBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void initState() {
    super.initState();
    if (widget.glow?.pulse ?? false) _c.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(TowerBackGlowBox old) {
    super.didUpdateWidget(old);
    final pulse = widget.glow?.pulse ?? false;
    if (pulse && !_c.isAnimating) {
      _c.repeat(reverse: true);
    } else if (!pulse && _c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.glow;
    if (g == null) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final k = g.pulse ? 0.7 + 0.3 * _c.value : 1.0;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                  color: g.color.withValues(alpha: g.strength * k),
                  blurRadius: 16,
                  spreadRadius: 2),
              BoxShadow(
                  color: g.color.withValues(alpha: g.strength * 0.5 * k),
                  blurRadius: 34,
                  spreadRadius: 4),
            ],
          ),
          child: child,
        );
      },
    );
  }
}
