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

/// Art's nine shapes: the form behind the item, one per type of card.
enum TowerPrintShape {
  inkCircle('ink_circle'),
  inkSweep('ink_sweep'),
  inkDrop('ink_drop'),
  waveArc('wave_arc'),
  waveCurl('wave_curl'),
  waveMoon('wave_moon'),
  waveSpray('wave_spray'),
  tongaPlanes('tonga_planes'),
  tongaBand('tonga_band');

  const TowerPrintShape(this.file);
  final String file;

  /// The shape drawn in rarity [rarity]'s colours (0 common, ink black, to 4
  /// legendary, gold; generated from Art's clean layers).
  String asset(int rarity) =>
      'assets/visuals/tower_print/shape_${file}_${rarity.clamp(0, 4)}.png';
}

/// The shape of a type of card, never picked by name: one table. The types:
/// weapon, shield, armour (body, head, legs, feet), charm (a ring, a diadem,
/// an artefact, a banner: anything else worn), skill, spell, supplies, die,
/// purse.
const Map<String, TowerPrintShape> towerPrintShapes = {
  'weapon': TowerPrintShape.inkCircle,
  'armour': TowerPrintShape.inkSweep,
  'shield': TowerPrintShape.waveCurl,
  'charm': TowerPrintShape.waveMoon,
  'skill': TowerPrintShape.waveArc,
  'spell': TowerPrintShape.waveSpray,
  'supplies': TowerPrintShape.inkDrop,
  'die': TowerPrintShape.tongaPlanes,
  'purse': TowerPrintShape.tongaBand,
};

/// The colour of rarity [rarity] on the card's hairline and its dots: common
/// ink black, uncommon green, rare Hokusai blue, epic violet, legendary gold.
Color towerPrintRarityColor(int rarity) => switch (rarity.clamp(0, 4)) {
      0 => inkBlack,
      1 => inkPoison,
      2 => Palette.apolloMid,
      3 => towerHaloTint(3)!,
      _ => inkGold,
    };

/// Pictures only: today's smoky halo and thick edge, to compare with the
/// hairline in the rarity's colour.
bool towerPrintHalo = false;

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
    this.shape,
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
    this.itemWidth,
    this.edgeTint,
    this.bigNumber = false,
    this.coverLeft = 0,
    this.coverRight = 0,
  });

  /// The picture's box, 160 art px high for a sprite; [itemWidth] when wider.
  final double itemSize;
  final double? itemWidth;

  /// An edge colour of its own (a gamble card's hint), else the rarity's.
  final Color? edgeTint;

  /// The number is the card's name (a purse: 12 / PIÈCES): large, no name.
  final bool bigNumber;

  /// The share of the card's width a neighbour in a fanned hand covers at
  /// the left and the right: the type keeps to what is left of it.
  final double coverLeft, coverRight;

  /// The slot the card is drawn in (the print is fitted whole, centred).
  final double width, height;

  /// The form behind the item (null: none, a card back).
  final TowerPrintShape? shape;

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
    final tint = towerPrintRarityColor(rarity);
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
              // The card: vellum, a crisp dark edge, a hairline in the rarity's
              // colour (today's thick edge for the comparison picture).
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _paper,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: inkBlack, width: 3),
                  ),
                ),
              ),
              if (shape != null)
                Positioned.fill(
                  child: Image.asset(shape!.asset(rarity),
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.none,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                ),
              Positioned(
                left: towerPrintHalo ? 7 : 9,
                top: towerPrintHalo ? 7 : 9,
                right: towerPrintHalo ? 7 : 9,
                bottom: towerPrintHalo ? 7 : 9,
                child: IgnorePointer(
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: edgeTint ?? tint,
                                width: towerPrintHalo ? 3 : 1.5)))),
              ),
              // The dots: their count is the rarity.
              Positioned(
                left: 0,
                right: 0,
                top: 22,
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (var i = 0; i <= rarity.clamp(0, 4); i++)
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 2.5),
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: rarity >= 4 ? inkGold : tint),
                    ),
                ]),
              ),
              // The slot word.
              Positioned(
                left: _axis - _span(120) / 2,
                width: _span(120),
                top: 31,
                height: 24,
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
                left: _axis - (itemWidth ?? itemSize) / 2,
                top: 148 - itemSize / 2,
                width: itemWidth ?? itemSize,
                height: itemSize,
                child: FittedBox(fit: BoxFit.contain, child: _Outlined(item)),
              ),
              // The name: one line of 26, or two of 22 (none when the number is
              // the name).
              if (!bigNumber)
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
              if (!bigNumber)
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
    if (bigNumber && numbers.isNotEmpty) {
      return [
        Positioned(
          left: _axis - _span(150) / 2,
          width: _span(150),
          top: 262,
          height: 72,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(numbers.first.value,
                maxLines: 1,
                style: _type(68, _ink, weight: FontWeight.w700, height: 1)),
          ),
        ),
        Positioned(
          left: _axis - _span(160) / 2,
          width: _span(160),
          top: 340,
          height: 30,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(numbers.first.word.toUpperCase(),
                maxLines: 1,
                style: _type(24, _ink.withValues(alpha: 0.72), spacing: 2)),
          ),
        ),
      ];
    }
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

/// [child] with a hard 3 px vellum outline round its drawn shape (the item
/// stands out of the gesture crisply, no wash): the shape's copies in the
/// paper colour, shifted every way, under it.
class _Outlined extends StatelessWidget {
  const _Outlined(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const r = 3.0;
    return Stack(clipBehavior: Clip.none, children: [
      for (final d in const [
        Offset(r, 0),
        Offset(-r, 0),
        Offset(0, r),
        Offset(0, -r),
        Offset(r, r),
        Offset(-r, -r),
        Offset(r, -r),
        Offset(-r, r),
      ])
        Transform.translate(
          offset: d,
          child: ColorFiltered(
              colorFilter: const ColorFilter.mode(_paper, BlendMode.srcATop),
              child: child),
        ),
      child,
    ]);
  }
}
