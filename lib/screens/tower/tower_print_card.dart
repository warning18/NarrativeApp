// The abstract-print card (the user's pick, 29 December 2026): a crisp edge
// with a hairline, one big brush gesture behind the item (Art's nine,
// assets/visuals/tower_print/), no boxes. Everything is set on one axis in a
// 216 x 400 art canvas that scales to the card's size; the type is Spectral
// Medium at fixed sizes (the words under the hand carry what does not fit).
// The gesture goes with the kind of card, never at random: ink for gear,
// Hokusai for skills and spells, Tonga for supplies, purses, dice and the
// gamble.
import 'package:flutter/material.dart';

import '../../widgets/fit_words_text.dart';
import '../../theme/palette.dart' show Palette;
import 'ink/ink_palette.dart';
import 'tower_halo.dart' show towerHaloTint;

/// Art's nine gestures.
enum TowerPrintGesture {
  inkCircle('card_ink_common'),
  inkSweep('card_ink_sweep'),
  inkDrop('card_ink_drop'),
  waveArc('card_wave_common'),
  waveCurl('card_wave_curl'),
  waveMoon('card_wave_moon'),
  waveSpray('card_wave_spray'),
  tongaPlanes('card_tonga_common'),
  tongaBand('card_tonga_band');

  const TowerPrintGesture(this.file);
  final String file;
  String get asset => 'assets/visuals/tower_print/$file.png';
}

/// The gesture of a card of [family] ('gear', 'skill', 'spell', 'supplies',
/// 'purse', 'die', 'gamble'); [variant] picks among the family's gestures
/// (a gear card's slot class, or a stable index of its id), always the same
/// for the same card. One table, easy to change.
TowerPrintGesture towerPrintGestureFor(String family, int variant) {
  switch (family) {
    case 'gear':
      // 0 weapon: the circle; 1 armour piece: the sweep; 2 anything else
      // worn: the drop.
      return const [
        TowerPrintGesture.inkCircle,
        TowerPrintGesture.inkSweep,
        TowerPrintGesture.inkDrop,
      ][variant.abs() % 3];
    case 'skill':
    case 'spell':
      return const [
        TowerPrintGesture.waveArc,
        TowerPrintGesture.waveCurl,
        TowerPrintGesture.waveMoon,
        TowerPrintGesture.waveSpray,
      ][variant.abs() % 4];
    default:
      return const [
        TowerPrintGesture.tongaPlanes,
        TowerPrintGesture.tongaBand,
      ][variant.abs() % 2];
  }
}

/// A stable index from [text] (the same card, the same gesture).
int towerPrintHash(String text) {
  var h = 0;
  for (final c in text.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h;
}

/// One number under the picture and the word that names it.
typedef TowerPrintNumber = ({String value, String word});

const double _w = 216, _h = 400;

/// The print card's ink and paper.
const Color towerPrintInk = Color(0xFF2B2320);
const Color towerPrintPaper = Palette.strokeCore;
const Color _ink = towerPrintInk;
const Color _paper = towerPrintPaper;

TextStyle _type(double size, Color color,
        {FontWeight weight = FontWeight.w500,
        double spacing = 0,
        double? height}) =>
    TextStyle(
        fontFamily: 'Spectral',
        fontSize: size,
        fontWeight: weight,
        letterSpacing: spacing,
        height: height,
        color: color,
        decoration: TextDecoration.none);

class TowerPrintCard extends StatelessWidget {
  const TowerPrintCard({
    super.key,
    required this.gesture,
    required this.slot,
    required this.name,
    required this.item,
    this.numbers = const [],
    this.lines,
    this.below,
    this.rarity = 0,
    this.width = 112,
    this.height = 207,
    this.itemSize = 160,
    this.coverLeft = 0,
    this.coverRight = 0,
  });

  /// The picture's box, 160 art px for a sprite, smaller for a framed plate.
  final double itemSize;

  /// The share of the card's width a neighbour in a fanned hand covers at
  /// the left and the right: the type keeps to what is left of it.
  final double coverLeft, coverRight;

  /// The slot the card is drawn in (the print is fitted whole, centred).
  final double width, height;

  final TowerPrintGesture gesture;

  /// The slot word (WEAPON, SKILL...), upper-cased here.
  final String slot;
  final String name;

  /// The picture, whole, centred in the window (160 x 160 art px).
  final Widget item;

  /// One to three numbers (a piece of gear's ATK, ARM...), each with its word.
  final List<TowerPrintNumber> numbers;

  /// Effect words, at most two lines, when there is no number to show.
  final String? lines;

  /// A widget in the place of the numbers (a purse's or supplies' icons, a
  /// die's faces), centred, at most 160 x 56 art px.
  final Widget? below;

  /// 0 common to 4 legendary.
  final int rarity;

  // The visible part of the card, on the axis: [_l, _r] in art px.
  double get _l => coverLeft * _w;
  double get _r => _w - coverRight * _w;
  double get _axis => (_l + _r) / 2;
  double _span(double width) => (_r - _l - 40).clamp(60.0, width);

  @override
  Widget build(BuildContext context) {
    final tint = towerHaloTint(rarity);
    return SizedBox(
      width: width,
      height: height,
      child: FittedBox(
        fit: BoxFit.contain,
        child: MediaQuery(
          // The type is fixed: the words under the hand carry the rest.
          data:
              MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
          child: SizedBox(
            width: _w,
            height: _h,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                  child: Image.asset(gesture.asset,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.medium,
                      errorBuilder: (_, __, ___) =>
                          const ColoredBox(color: _paper))),
              // A pale wash behind the item, so a dark sprite keeps its shape.
              Positioned(
                left: _axis - 85,
                top: 148 - 85,
                width: 170,
                height: 170,
                child: const IgnorePointer(
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                            gradient: RadialGradient(colors: [
                  Color.fromRGBO(255, 246, 224, 0.85),
                  Color.fromRGBO(255, 246, 224, 0.5),
                  Color.fromRGBO(255, 246, 224, 0),
                ], stops: [
                  0,
                  0.5,
                  0.95
                ])))),
              ),
              // The rarity's edge line, beyond the common's own hairline.
              if (tint != null)
                Positioned(
                  left: 7,
                  top: 7,
                  right: 7,
                  bottom: 7,
                  child: IgnorePointer(
                      child: DecoratedBox(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: tint.withValues(alpha: 0.9),
                                  width: 2)))),
                ),
              // The dots: their count is the rarity.
              Positioned(
                left: 0,
                right: 0,
                top: 11,
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (var i = 0; i <= rarity.clamp(0, 4); i++)
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 2.5),
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: rarity >= 4 ? inkGold : _ink),
                    ),
                ]),
              ),
              // The slot word.
              Positioned(
                left: _axis - _span(120) / 2,
                width: _span(120),
                top: 24,
                height: 26,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(slot.toUpperCase(),
                        maxLines: 1,
                        style: _type(21, _ink.withValues(alpha: 0.72),
                            spacing: 2)),
                  ),
                ),
              ),
              // The item, whole, on the axis.
              Positioned(
                left: _axis - itemSize / 2,
                top: 148 - itemSize / 2,
                width: itemSize,
                height: itemSize,
                child: FittedBox(fit: BoxFit.contain, child: item),
              ),
              // The name: one line of 26, or two of 22.
              Positioned(
                left: _axis - _span(168) / 2,
                width: _span(168),
                top: 247,
                height: 62,
                child: Center(
                  child: FitWordsText(name,
                      textAlign: TextAlign.center,
                      maxLines: coverLeft + coverRight > 0 ? 3 : 2,
                      minScale: 0.6,
                      style: _type(25, _ink, height: 1.08)),
                ),
              ),
              // The fine line.
              Positioned(
                left: _axis - 24,
                width: 48,
                top: 313,
                height: 2,
                child: ColoredBox(color: _ink.withValues(alpha: 0.55)),
              ),
              ..._lower(),
            ]),
          ),
        ),
      ),
    );
  }

  List<Widget> _lower() {
    if (below != null) {
      return [
        Positioned(
          left: 28,
          width: 160,
          top: 322,
          height: 58,
          child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: below)),
        ),
      ];
    }
    if (numbers.isNotEmpty) {
      final n = numbers.length.clamp(1, 3);
      final cell = n == 1 ? _span(120) : _span(168) / n;
      return [
        for (var i = 0; i < n; i++)
          Positioned(
            left: _axis - (n * cell) / 2 + i * cell,
            width: cell,
            top: 318,
            height: 62,
            child: Column(children: [
              SizedBox(
                height: 38,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(numbers[i].value,
                      maxLines: 1,
                      style: _type(n == 1 ? 44 : 36, _ink,
                          weight: FontWeight.w700, height: 1)),
                ),
              ),
              SizedBox(
                height: 22,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(numbers[i].word.toUpperCase(),
                      maxLines: 1,
                      style: _type(21, _ink.withValues(alpha: 0.72),
                          spacing: 1.5)),
                ),
              ),
            ]),
          ),
      ];
    }
    return [
      Positioned(
        left: _axis - _span(160) / 2,
        width: _span(160),
        top: 326,
        height: 54,
        child: Center(
          child: FitWordsText(lines ?? '',
              textAlign: TextAlign.center,
              maxLines: 2,
              minScale: 0.9,
              style: _type(18, _ink, height: 1.2)),
        ),
      ),
    ];
  }
}
