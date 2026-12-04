// The signs of the Tower's four door kinds (rules 12), shared by the door
// step's cards and the rail's fork marks: Art's 16 px PixelLab set (a "?" for
// an Event, a gold coin for a Market, a campfire for a Rest, a red skull for
// an Elite), drawn at 1x on the rail and 2x on a card, never smoothed.
import 'package:flutter/material.dart';

import '../../data/tower/tower_doors.dart' show TowerDoorKind;
import 'ink/ink_palette.dart';

/// The picture of a door kind's sign (16x16, its own colours).
String towerDoorAsset(TowerDoorKind kind) =>
    'assets/visuals/tower_doors/door_${kind.name}.png';

/// The signs Art has not drawn yet (v2.10.153): the Shrine and the Cache are
/// drawn in code, 16 x 16, from the ink palette, until their pictures come.
/// A letter is a colour, a dot nothing.
const Map<TowerDoorKind, List<String>> _drawnSigns = {
  // A flame on a stone altar.
  TowerDoorKind.shrine: [
    '................',
    '.......y........',
    '......yyy.......',
    '......yly.......',
    '.......y........',
    '....gggggggg....',
    '....gggggggg....',
    '.....ssssss.....',
    '.....ssssss.....',
    '.....ssssss.....',
    '.....ssssss.....',
    '....gggggggg....',
    '...ssssssssss...',
    '...ssssssssss...',
    '...dddddddddd...',
    '................',
  ],
  // A banded chest with a gold lock.
  TowerDoorKind.cache: [
    '................',
    '................',
    '................',
    '....wwwwwwww....',
    '...wwwwwwwwww...',
    '...yyyyyyyyyy...',
    '...wwwwyywwww...',
    '...wwwwyywwww...',
    '...yyyyyyyyyy...',
    '...wwwwwwwwww...',
    '...wwwwwwwwww...',
    '...yyyyyyyyyy...',
    '...dddddddddd...',
    '................',
    '................',
    '................',
  ],
};

/// What a picture that fails to load shows (a "?"): never a broken image.
const List<String> _unknownSign = [
  '................',
  '................',
  '.....gggggg.....',
  '....gg....gg....',
  '....gg....gg....',
  '..........gg....',
  '.........gg.....',
  '........gg......',
  '.......gg.......',
  '.......gg.......',
  '................',
  '.......gg.......',
  '.......gg.......',
  '................',
  '................',
  '................',
];

const Map<String, Color> _signColours = {
  'y': inkGold,
  'w': inkSand,
  'l': inkPaper,
  'g': inkGrey,
  's': inkSlate,
  'd': inkDark,
};

/// Whether [kind]'s sign is drawn in code today (no picture file yet).
bool towerDoorSignDrawn(TowerDoorKind kind) => _drawnSigns.containsKey(kind);

class _PixelSign extends StatelessWidget {
  const _PixelSign(this.rows, this.scale);

  final List<String> rows;
  final double scale;

  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size(16 * scale, 16 * scale), painter: _SignPainter(rows));
}

class _SignPainter extends CustomPainter {
  _SignPainter(this.rows);
  final List<String> rows;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 16;
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        final colour = _signColours[rows[y][x]];
        if (colour == null) continue;
        paint.color = colour;
        canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SignPainter old) => old.rows != rows;
}

/// A door kind's sign, [scale] times its 16 px: Art's picture, or the sign
/// drawn in code for a kind with none yet; a picture that cannot be loaded
/// shows a "?" instead of a broken image.
class TowerDoorIcon extends StatelessWidget {
  const TowerDoorIcon(this.kind,
      {super.key, this.scale = 1, @visibleForTesting this.assetOverride});

  final TowerDoorKind kind;
  final double scale;

  /// Tests only: the file to load in place of the kind's own.
  final String? assetOverride;

  @override
  Widget build(BuildContext context) {
    final drawn = _drawnSigns[kind];
    if (drawn != null && assetOverride == null) return _PixelSign(drawn, scale);
    return Image.asset(
      assetOverride ?? towerDoorAsset(kind),
      width: 16 * scale,
      height: 16 * scale,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.none,
      isAntiAlias: false,
      excludeFromSemantics: true,
      errorBuilder: (_, __, ___) => _PixelSign(_drawn(kind), scale),
    );
  }

  List<String> _drawn(TowerDoorKind kind) => _drawnSigns[kind] ?? _unknownSign;
}
