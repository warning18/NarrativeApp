// The "New" stamp (v2.10.56x, the user's idea of 30 December 2026): a small
// ox-blood ink label, slightly tilted, on the corner of a card the player has
// never been shown (Core's TowerProgress.cardIsNew). Drawn in code from a
// 4 or 5 pixel letter font, one art pixel = one dp, so it stays crisp and
// small on any phone; ox-blood is in no rarity's colours and is not the
// gold of a rank-up. No animation: it appears with the card.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/palette.dart' show ApolloTones;

final Color _ink = Color(ApolloTones.fire[3]); // Apollo fire, the darkest
final Color _line = Color(ApolloTones.fire[2]); // its inner hairline
final Color _paper = Color(ApolloTones.light[0]); // the cards' paper

/// The letters the two languages' words use ("NEW", "NOUVEAU"): 5 px wide for
/// a short word, 4 px wide for a long one.
const Map<String, List<String>> _glyphs5 = {
  'N': ['10001', '11001', '10101', '10011', '10001'],
  'E': ['11111', '10000', '11110', '10000', '11111'],
  'W': ['10001', '10001', '10101', '11011', '10001'],
};
const Map<String, List<String>> _glyphs4 = {
  'N': ['1001', '1101', '1011', '1001', '1001'],
  'O': ['0110', '1001', '1001', '1001', '0110'],
  'U': ['1001', '1001', '1001', '1001', '0110'],
  'V': ['1001', '1001', '1001', '0110', '0110'],
  'E': ['1111', '1000', '1110', '1000', '1111'],
  'A': ['0110', '1001', '1111', '1001', '1001'],
  'W': ['1001', '1001', '1001', '1011', '0110'],
};

/// The stamp's size in dp for [word] (a pixel is one dp).
Size newStampSize(String word) {
  final glyphs = word.length <= 3 ? _glyphs5 : _glyphs4;
  final w = glyphs[word[0]]?[0].length ?? 4;
  return Size((word.length * (w + 1) - 1 + 10).toDouble(), 13);
}

/// The "New" stamp saying [word] (upper case, the letters above); [angle] its
/// tilt in radians. Read out by screen readers as [label].
class NewStamp extends StatelessWidget {
  const NewStamp(
      {super.key, required this.word, required this.label, this.angle = 0.12});

  final String word;
  final String label;
  final double angle;

  @override
  Widget build(BuildContext context) {
    final size = newStampSize(word);
    return Semantics(
        label: label,
        excludeSemantics: true,
        child: Transform.rotate(
            angle: angle,
            child: CustomPaint(size: size, painter: _StampPainter(word))));
  }
}

class _StampPainter extends CustomPainter {
  _StampPainter(this.word);

  final String word;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..isAntiAlias = false;
    void px(double x, double y, Color c, [double w = 1, double h = 1]) {
      p.color = c;
      canvas.drawRect(Rect.fromLTWH(x, y, w, h), p);
    }

    final w = size.width, h = size.height;
    // The body with notched corners, a hairline inside it.
    px(0, 1, _ink, w, h - 2);
    px(1, 0, _ink, w - 2, h);
    px(1, 2, _line, w - 2, 1);
    px(1, h - 3, _line, w - 2, 1);
    px(1, 2, _line, 1, h - 4);
    px(w - 2, 2, _line, 1, h - 4);
    px(1, 2, _ink);
    px(w - 2, 2, _ink);
    px(1, h - 3, _ink);
    px(w - 2, h - 3, _ink);
    final glyphs = word.length <= 3 ? _glyphs5 : _glyphs4;
    var x = 5.0;
    for (final ch in word.split('')) {
      final rows = glyphs[ch];
      if (rows == null) continue;
      for (var y = 0; y < rows.length; y++) {
        for (var i = 0; i < rows[y].length; i++) {
          if (rows[y][i] == '1') px(x + i, 4.0 + y, _paper);
        }
      }
      x += rows[0].length + 1;
    }
  }

  @override
  bool shouldRepaint(_StampPainter old) => old.word != word;
}

/// [card] with the stamp on its top corner: [left] the top-left corner (the
/// outer card of a fan, whose right corner a neighbour covers), else the
/// top-right; half of it above the card's edge, clear of the rarity dots and
/// the kind word. [stamp] null: [card] as it is.
Widget withNewStamp(Widget card, NewStamp? stamp, {bool left = false}) {
  if (stamp == null) return card;
  final size = newStampSize(stamp.word);
  final tilt = left ? -math.pi * 0.039 : math.pi * 0.039;
  return Stack(clipBehavior: Clip.none, fit: StackFit.expand, children: [
    card,
    Positioned(
        key: const Key('new_stamp'),
        top: -size.height * 0.45,
        left: left ? 0 : null,
        right: left ? null : -size.width * 0.12,
        child: IgnorePointer(
            child:
                NewStamp(word: stamp.word, label: stamp.label, angle: tilt))),
  ]);
}
