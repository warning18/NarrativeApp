// The troll's sky on the Roll button (2.10.565, the user's yes of 31 December
// 2026: the sky turns when the troll's face appears, in the middle of a turn).
// The sun or the moon stands in place of the die; when the sky turns, the old
// one turns away and the new one turns in, and one soft ring of the new sky's
// colour widens from it and fades: a quiet sign, on the button only, that
// covers nothing of the fight. Reduced motion: the icon only changes.
import 'package:flutter/material.dart';

import '../../theme/icon_sizes.dart';
import '../../theme/palette.dart' show Palette;

class HeritageSkyIcon extends StatefulWidget {
  const HeritageSkyIcon(
      {super.key,
      required this.night,
      required this.dayColour,
      required this.nightColour});

  final bool night;
  final Color dayColour, nightColour;

  @override
  State<HeritageSkyIcon> createState() => _HeritageSkyIconState();
}

class _HeritageSkyIconState extends State<HeritageSkyIcon>
    with SingleTickerProviderStateMixin {
  // A turn seen arriving, then the ring: a choreography of its own.
  late final _turn = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900), value: 1);

  @override
  void didUpdateWidget(HeritageSkyIcon old) {
    super.didUpdateWidget(old);
    if (old.night != widget.night &&
        !MediaQuery.of(context).disableAnimations) {
      _turn.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  Widget _icon(bool night) => Icon(night ? Icons.dark_mode : Icons.wb_sunny,
      size: IconSize.s16, color: night ? widget.nightColour : widget.dayColour);

  @override
  Widget build(BuildContext context) {
    final night = widget.night;
    final colour = night ? widget.nightColour : widget.dayColour;
    return SizedBox.square(
        key: Key(night ? 'heritage_roll_night' : 'heritage_roll_day'),
        dimension: IconSize.s16,
        child: AnimatedBuilder(
            animation: _turn,
            builder: (context, _) {
              final t = _turn.value;
              if (t >= 1) return _icon(night);
              // The first half: the old sky turns away; the second: the new
              // one turns in. The ring widens over the whole turn.
              final swap = Curves.easeInOut.transform((t * 2).clamp(0.0, 1.0));
              final arrive =
                  Curves.easeOut.transform(((t - .5) * 2).clamp(0.0, 1.0));
              final ring = Curves.easeOut.transform(t);
              return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                        left: -12 * ring,
                        top: -12 * ring,
                        right: -12 * ring,
                        bottom: -12 * ring,
                        child: IgnorePointer(
                            child: DecoratedBox(
                                key: const Key('heritage_sky_turn'),
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: colour.withValues(
                                            alpha: .8 * (1 - ring)),
                                        width: 2))))),
                    if (t < .5)
                      Opacity(
                          opacity: 1 - swap,
                          child: Transform.rotate(
                              angle: swap * 1.6, child: _icon(!night)))
                    else
                      Opacity(
                          opacity: arrive,
                          child: Transform.rotate(
                              angle: (arrive - 1) * 1.6,
                              child: Transform.scale(
                                  scale: .6 + .4 * arrive,
                                  child: _icon(night)))),
                  ]);
            }));
  }
}

/// The troll's night over the scene's picture only (the user's yes of 31
/// December 2026; by day the scene stays as it is). An overlay blend: the
/// dark stone goes darker and bluer while the bright pixels (lanterns,
/// candles, a giant's flame) keep their light. One rectangle drawn with a
/// blend mode, no filter over the screen.
const Color _nightBlend = Color(0xFF1A2448);

/// The night over the scene's picture, below everything else on the page.
/// It fades in about a second when the sky turns (reduced motion: at once).
class HeritageSkyTint extends StatelessWidget {
  const HeritageSkyTint({super.key, required this.night});

  final bool night;

  @override
  Widget build(BuildContext context) => IgnorePointer(
      child: TweenAnimationBuilder<double>(
          tween: Tween(end: night ? 1 : 0),
          duration: MediaQuery.of(context).disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 1000),
          curve: Curves.easeInOut,
          builder: (context, t, _) {
            if (t <= 0) return const SizedBox.expand();
            Color at(double top) =>
                _nightBlend.withValues(alpha: (.35 + .4 * top) * t);
            return DecoratedBox(
                key: const Key('heritage_tint_night'),
                decoration: BoxDecoration(
                    backgroundBlendMode: BlendMode.overlay,
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [at(1), at(.7), at(.35)],
                        stops: const [0, .55, 1])));
          }));
}

// The naga's swell on the Roll button (the user's yes of 1 January 2027): a
// small dark cup that fills with teal by level, in pixel steps, the level's
// digit on top; full, a pale crest. When it breaks it drops back to 1 and
// one teal ring widens from it, as the troll's sky does when it turns.
// Reduced motion: the cup only changes.
const Color heritageSwellTeal = Palette.swellTeal;
const Color _swellInside = Color(0xFF0B1114), _swellEdge = Color(0xFFBFD8D0);
const Color _swellDeep = Color(0xFF1E8F78), _swellCrest = Color(0xFFD8FFF0);
const Color _swellInk = Color(0xFF05080A), _swellDigit = Color(0xFFF4F1E0);

class HeritageSwellIcon extends StatefulWidget {
  const HeritageSwellIcon({super.key, required this.level});

  /// 1 to 4 (0: an empty cup).
  final int level;

  @override
  State<HeritageSwellIcon> createState() => _HeritageSwellIconState();
}

class _HeritageSwellIconState extends State<HeritageSwellIcon>
    with SingleTickerProviderStateMixin {
  late final _break = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900), value: 1);

  @override
  void didUpdateWidget(HeritageSwellIcon old) {
    super.didUpdateWidget(old);
    if (widget.level < old.level && !MediaQuery.of(context).disableAnimations) {
      _break.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _break.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cup = Stack(alignment: Alignment.center, children: [
      Positioned.fill(child: CustomPaint(painter: _SwellPainter(widget.level))),
      // The digit keeps its size under large text: the cup does not grow.
      Text('${widget.level}',
          textScaler: TextScaler.noScaling,
          style: const TextStyle(
              fontSize: 12,
              height: 1,
              fontWeight: FontWeight.w700,
              color: _swellDigit,
              shadows: [
                Shadow(color: _swellInk, offset: Offset(1, 1)),
                Shadow(color: _swellInk, offset: Offset(-1, -1)),
                Shadow(color: _swellInk, offset: Offset(1, -1)),
                Shadow(color: _swellInk, offset: Offset(-1, 1)),
              ])),
    ]);
    return SizedBox.square(
        key: Key('heritage_swell_${widget.level}'),
        dimension: 18,
        child: AnimatedBuilder(
            animation: _break,
            child: cup,
            builder: (context, child) {
              final t = _break.value;
              if (t >= 1) return child!;
              final ring = Curves.easeOut.transform(t);
              return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                        left: -12 * ring,
                        top: -12 * ring,
                        right: -12 * ring,
                        bottom: -12 * ring,
                        child: IgnorePointer(
                            child: DecoratedBox(
                                key: const Key('heritage_swell_break'),
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: heritageSwellTeal.withValues(
                                            alpha: .8 * (1 - ring)),
                                        width: 2))))),
                    child!,
                  ]);
            }));
  }
}

class _SwellPainter extends CustomPainter {
  _SwellPainter(this.level);
  final int level;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 9; // a 9 x 9 pixel cup
    void px(int x, int y, Color c, [int w = 1, int h = 1]) => canvas.drawRect(
        Rect.fromLTWH(x * u, y * u, w * u, h * u),
        Paint()
          ..color = c
          // Hard squares: no seams between them (the manager, 1 January).
          ..isAntiAlias = false);
    px(0, 0, _swellEdge, 9, 9);
    px(1, 1, _swellInside, 7, 7);
    final lv = level.clamp(0, 4);
    if (lv == 0) return;
    final rows = const [0, 2, 4, 5, 7][lv];
    final top = 8 - rows;
    px(1, top, heritageSwellTeal, 7, rows);
    px(1, 7, _swellDeep, 7, 1);
    // A pixel wave on the surface: one step up on the left.
    if (top > 1) px(1, top - 1, heritageSwellTeal, 3, 1);
    if (lv >= 4) px(1, top, _swellCrest, 7, 1);
  }

  @override
  bool shouldRepaint(_SwellPainter old) => old.level != level;
}

// The human's promise (the user's yes of 1 January 2027): a small pixel
// sword, the warrior's "I will strike"; struck through the turn it breaks.
const Color _swordBlade = Color(0xFFE8E0CC), _swordGuard = Color(0xFFD9A441);
const Color _swordHilt = Palette.woodLight, _swordStrike = Color(0xFFFF6B5E);

class HeritageSwordIcon extends StatelessWidget {
  const HeritageSwordIcon({super.key, this.struck = false, this.size = 16});

  final bool struck;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
      dimension: size, child: CustomPaint(painter: _SwordPainter(struck)));
}

class _SwordPainter extends CustomPainter {
  _SwordPainter(this.struck);
  final bool struck;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 9;
    final blade = struck ? _swordBlade.withValues(alpha: .6) : _swordBlade;
    void px(int x, int y, Color c) => canvas.drawRect(
        Rect.fromLTWH(x * u, y * u, u, u),
        Paint()
          ..color = c
          ..isAntiAlias = false);
    for (var k = 0; k < 5; k++) {
      px(8 - k, k, blade);
      px(7 - k, k, blade);
    }
    for (final (x, y) in [(1, 3), (2, 4), (3, 5), (4, 6)]) {
      px(x, y, _swordGuard);
    }
    px(2, 6, _swordHilt);
    px(1, 7, _swordHilt);
    px(0, 8, _swordGuard);
    if (struck) {
      canvas.drawLine(
          Offset.zero,
          Offset(size.width, size.height),
          Paint()
            ..color = _swordStrike
            ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(_SwordPainter old) => old.struck != struck;
}

// The promise's icon by calling (the user's yes of 1 January 2027): the
// ranger's target ("It will be you"), the rogue's shield ("No one will
// touch me"), the cleric's open hand ("I will protect"), the mage's quill
// ("I will speak": he speaks by writing); pixel drawings in a 9 x 9 grid,
// like the sword.
const Color _glyphBone = Color(0xFFE8E0CC), _glyphGold = Color(0xFFD9A441);
const Color _glyphRed = Color(0xFFC8473C), _glyphSteel = Palette.steelPale;
const Color _glyphInk = Color(0xFF9B7BE0);

class HeritagePromiseIcon extends StatelessWidget {
  const HeritagePromiseIcon(
      {super.key, required this.calling, this.struck = false, this.size = 16});

  final String? calling;
  final bool struck;
  final double size;

  @override
  Widget build(BuildContext context) => switch (calling) {
        'ranger' || 'rogue' || 'cleric' || 'mage' => SizedBox.square(
            dimension: size,
            child: CustomPaint(
                painter: _GlyphPainter(
                    switch (calling) {
                      'ranger' => _target,
                      'rogue' => _shield,
                      'cleric' => _hand,
                      _ => _quill,
                    },
                    struck))),
        _ => HeritageSwordIcon(struck: struck, size: size),
      };
}

typedef _Px = (int, int, Color);

final List<_Px> _target = [
  // The outer ring, square-cut.
  for (final x in [3, 4, 5]) ...[(x, 0, _glyphRed), (x, 8, _glyphRed)],
  for (final y in [3, 4, 5]) ...[(0, y, _glyphRed), (8, y, _glyphRed)],
  (1, 1, _glyphRed), (2, 1, _glyphRed), (1, 2, _glyphRed),
  (6, 1, _glyphRed), (7, 1, _glyphRed), (7, 2, _glyphRed),
  (1, 6, _glyphRed), (1, 7, _glyphRed), (2, 7, _glyphRed),
  (7, 6, _glyphRed), (6, 7, _glyphRed), (7, 7, _glyphRed),
  // The inner ring and the bull.
  for (final x in [3, 4, 5]) ...[(x, 2, _glyphBone), (x, 6, _glyphBone)],
  (2, 3, _glyphBone), (2, 4, _glyphBone), (2, 5, _glyphBone),
  (6, 3, _glyphBone), (6, 4, _glyphBone), (6, 5, _glyphBone),
  (4, 4, _glyphRed),
];

final List<_Px> _shield = [
  for (var x = 1; x <= 7; x++) (x, 0, _glyphSteel),
  for (var y = 1; y <= 4; y++) ...[(0, y, _glyphSteel), (8, y, _glyphSteel)],
  (1, 5, _glyphSteel), (7, 5, _glyphSteel),
  (2, 6, _glyphSteel), (6, 6, _glyphSteel),
  (3, 7, _glyphSteel), (5, 7, _glyphSteel), (4, 8, _glyphSteel),
  // The face: bone, with a gold band.
  for (var y = 1; y <= 4; y++)
    for (var x = 1; x <= 7; x++) (x, y, y == 2 ? _glyphGold : _glyphBone),
  for (var x = 2; x <= 6; x++) (x, 5, _glyphBone),
  for (var x = 3; x <= 5; x++) (x, 6, _glyphBone),
  (4, 7, _glyphBone),
];

/// Rows of a 9 x 9 drawing: each letter one pixel of [colours], '.' none.
List<_Px> _rows(List<String> rows, Map<String, Color> colours) => [
      for (final (y, row) in rows.indexed)
        for (var x = 0; x < row.length; x++)
          if (colours[row[x]] case final c?) (x, y, c),
    ];

// The cleric's open hand, raised: bone, a gold cuff and a gold mark.
final List<_Px> _hand = _rows([
  '..b.b.b..',
  '..b.b.b.b',
  'b.b.b.b.b',
  'b.bbbbbbb',
  'bbbbgbbbb',
  '.bbbbbbb.',
  '..bbbbb..',
  '..bbbbb..',
  '...ggg...',
], {
  'b': _glyphBone,
  'g': _glyphGold
});

// The mage's quill over a line of runes: bone, ink violet.
final List<_Px> _quill = _rows([
  '......bbb',
  '.....bbvb',
  '....bbvb.',
  '...bbvb..',
  '..bvvb...',
  '..vbb....',
  '.v.......',
  'v...vvvv.',
  '.........',
], {
  'b': _glyphBone,
  'v': _glyphInk
});

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.pixels, this.struck);
  final List<_Px> pixels;
  final bool struck;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 9;
    for (final (x, y, c) in pixels) {
      canvas.drawRect(
          Rect.fromLTWH(x * u, y * u, u, u),
          Paint()
            ..color = struck ? c.withValues(alpha: .6) : c
            ..isAntiAlias = false);
    }
    if (struck) {
      canvas.drawLine(
          Offset.zero,
          Offset(size.width, size.height),
          Paint()
            ..color = _swordStrike
            ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.pixels != pixels || old.struck != struck;
}
