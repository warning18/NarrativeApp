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
import '../../widgets/weather_holes.dart' show NoWeather;
import '../../widgets/pixel_banner.dart' show ClanFlag;
import '../../theme/palette.dart' show Palette;
import 'ink/ink_palette.dart';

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

/// The colour of rarity [rarity] on the card's hairline and its dots (Art's:
/// slate, green, blue, violet, gold; the shapes carry the brighter tones).
Color towerPrintRarityColor(int rarity) => switch (rarity.clamp(0, 4)) {
      0 => inkSlate,
      1 => Palette.apolloGreen,
      2 => Palette.apolloBlueDeep,
      3 => const Color(0xFF7A367B),
      _ => Palette.strokeOrange,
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
    this.shapeScale = 1,
    this.shapeDown = 0,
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
    this.chip,
    this.chipBanner,
    this.cost,
    this.numberKey,
    this.outline = 3,
    this.outlineInk = false,
    this.edgeTint,
    this.bigNumber = false,
    this.coverLeft = 0,
    this.coverRight = 0,
  });

  /// The picture's box, 160 art px high for a sprite; [itemWidth] when wider.
  final double itemSize;
  final double? itemWidth;

  /// A small chip between the picture and the name (the stat a skill raises:
  /// "+1 INT"), and the key of the first number's text.
  final String? chip;

  /// A clan banner drawn small before the chip's words.
  final String? chipBanner;

  /// What taking the card costs (the large purse's "\u22128 health"): the same
  /// place, in red.
  final String? cost;
  final Key? numberKey;

  /// The hard vellum outline round the item, in art px; [outlineInk] adds a
  /// dark 2 px line inside it (a pale item, a scroll, on the vellum).
  final double outline;
  final bool outlineInk;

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

  /// The shape drawn wider (a picture that covers it: the clan cubes).
  final double shapeScale;

  /// The shape moved down by this many dp (its top kept under the word).
  final double shapeDown;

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
  Widget build(BuildContext context) => NoWeather(child: _build(context));

  Widget _build(BuildContext context) {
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
                  child: Transform.translate(
                      offset: Offset(0, shapeDown),
                      child: Transform.scale(
                        scale: shapeScale,
                        alignment: const Alignment(0, -0.26),
                        child: Transform.scale(
                          // The armour's sweep is drawn wider (a heavier stroke).
                          scaleY: shape == TowerPrintShape.inkSweep ? 1.7 : 1,
                          alignment: const Alignment(0, -0.26),
                          child: Image.asset(shape!.asset(rarity),
                              fit: BoxFit.fill,
                              filterQuality: FilterQuality.none,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox.shrink()),
                        ),
                      )),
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
                      decoration:
                          BoxDecoration(shape: BoxShape.circle, color: tint),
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
                child: FittedBox(
                    fit: BoxFit.contain,
                    child: _Outlined(item, outline, outlineInk)),
              ),
              if (chip != null || cost != null)
                Positioned(
                  left: _axis - 75,
                  width: 150,
                  top: 219,
                  height: 26,
                  child: Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                          color: _paper,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                              color: cost != null ? inkRed : tint, width: 1.5)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              if (chipBanner != null && cost == null)
                                Padding(
                                  padding: const EdgeInsets.only(right: 5),
                                  child: SizedBox(
                                      width: 20,
                                      height: 26,
                                      child: OverflowBox(
                                          maxHeight: 44,
                                          child: ClanFlag(
                                              factionId: chipBanner!,
                                              height: 40))),
                                ),
                              Text(cost ?? chip!,
                                  key: cost != null
                                      ? const Key('tower_card_cost')
                                      : null,
                                  maxLines: 1,
                                  style: _type(19, cost != null ? inkRed : _ink,
                                      weight: FontWeight.w700)),
                            ])),
                      ),
                    ),
                  ),
                ),
              // The name: one line of 26, or two of 22 (none when the number is
              // the name).
              if (!bigNumber)
                Positioned(
                  left: _axis - _span(168) / 2,
                  width: _span(168),
                  top: 254,
                  height: 54,
                  child: Center(
                    // The card is a drawing scaled as a whole: the phone's
                    // text size would only push the name out of its box.
                    child: MediaQuery(
                      data: MediaQuery.of(context)
                          .copyWith(textScaler: TextScaler.noScaling),
                      child: _NameFit(name, _type(25, _ink, height: 1.08), 54),
                    ),
                  ),
                ),
              // The fine line.
              if (!bigNumber)
                Positioned(
                  left: _axis - 24,
                  width: 48,
                  top: 309,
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
                key: numberKey,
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
            top: 316,
            height: 68,
            child: Column(children: [
              SizedBox(
                height: 46,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(numbers[i].value,
                      key: i == 0 ? numberKey : null,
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

/// [child] with a hard vellum outline round its drawn shape (the item stands
/// out of the gesture crisply, no wash): the shape's copies in the paper
/// colour, shifted every way, under it. [ink]: a dark 2 px line between the
/// item and the vellum.
class _Outlined extends StatelessWidget {
  const _Outlined(this.child, this.radius, this.ink);
  final Widget child;
  final double radius;
  final bool ink;

  Widget _ring(double r, Color color) =>
      Stack(clipBehavior: Clip.none, children: [
        for (final d in [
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
                colorFilter: ColorFilter.mode(color, BlendMode.srcATop),
                child: child),
          ),
      ]);

  @override
  Widget build(BuildContext context) =>
      Stack(clipBehavior: Clip.none, children: [
        _ring(radius + (ink ? 2 : 0), _paper),
        if (ink) _ring(2, inkBlack),
        child,
      ]);
}

/// A card's name, whole: the largest size (down to 45% of [style]'s) at which
/// no word breaks and every line fits the box [height] tall; centred, never
/// cut with an ellipsis.
class _NameFit extends StatelessWidget {
  const _NameFit(this.name, this.style, this.height);

  final String name;
  final TextStyle style;
  final double height;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final size = style.fontSize ?? 25;
        var best = 0.45;
        for (final step in const [
          1.0,
          .92,
          .85,
          .78,
          .72,
          .66,
          .62,
          .56,
          .5,
          .45
        ]) {
          final p = TextPainter(
              text: TextSpan(
                  text: name, style: style.copyWith(fontSize: size * step)),
              textDirection: Directionality.of(context),
              textAlign: TextAlign.center)
            ..layout(maxWidth: box.maxWidth);
          final words = [
            for (final w in name.split(RegExp(r'\s+')))
              if (w.isNotEmpty)
                (TextPainter(
                        text: TextSpan(
                            text: w,
                            style: style.copyWith(fontSize: size * step)),
                        textDirection: Directionality.of(context))
                      ..layout())
                    .width
          ];
          final fits = p.height <= height + 0.5 &&
              words.every((w) => w <= box.maxWidth + 0.5);
          p.dispose();
          if (fits) {
            best = step;
            break;
          }
        }
        return Text(name,
            textAlign: TextAlign.center,
            style: style.copyWith(fontSize: size * best));
      });
}
