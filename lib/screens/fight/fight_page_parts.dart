// The parts of the Tower's and the Descent's fight page that come from the
// framed version (B) of the user's choice of 24 December 2026, "a mix of B and
// C": the thin slanted cut, the foes' and the hero's plates, the written
// buttons round the die, the corner marks. Plain widgets: they take numbers,
// words and callbacks, and know nothing of the fight; the page (UX-2's
// fight_simple.dart) feeds them. Looks only.
import '../../widgets/fight_block.dart' show FightMark;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../theme/icon_sizes.dart';
import 'package:flutter/rendering.dart';

import '../../theme/palette.dart' show Palette;
import '../../widgets/fight_notice.dart';
import '../../widgets/ink_popup.dart'
    show InkPopupBorder, inkPopupFill, inkPopupPixel, inkPopupText;
import '../tower/ink/ink_palette.dart' show inkBlack, inkGold, inkIce;
import 'fight_page_style.dart';
import '../../theme/stitched_ink.dart' show InkFonts;

/// A foe's next blow on its plate: what its die shows (an icon and its
/// number), orange on a wind-up.
typedef FightNextBlow = ({IconData icon, String? text, bool windUp});

/// A status on a plate: its icon, how many (stacks or turns), its colour, what
/// a long press says.
class FightPlateStatus {
  const FightPlateStatus(
      {required this.icon,
      required this.count,
      required this.color,
      required this.tip,
      this.body = '',
      this.cap = 0,
      this.sign,
      this.prefix = '',
      this.custom});

  /// Oaths v2: how high it stacks ("2/4", the Mire's poison), 0 for no cap.
  final int cap;

  /// Oaths v2: the sworn clan's colour, a small diamond before the icon (the
  /// clan's sign), the icon and the count in it.
  final Color? sign;

  /// Before the count: "+" for the Riposte's bonus.
  final String prefix;

  /// A mark drawn its own way (the Crows' Momentum gauge).
  final Widget? custom;

  /// This mark with the oath's [cap] and [sign].
  FightPlateStatus withOath({int cap = 0, Color? sign}) => FightPlateStatus(
      icon: icon,
      count: count,
      color: color,
      tip: tip,
      body: body,
      cap: cap,
      sign: sign,
      prefix: prefix,
      custom: custom);

  final IconData icon;
  final int count;
  final Color color;
  final String tip;

  /// What it does, said with its name at the first tap ('' for none).
  final String body;
}

// --- The look ---------------------------------------------------------------

/// The plates' backing: solid enough to read on a pale sky, a lantern or snow
/// (QA: the third plate over a lantern; 90%).
const Color fightPlateBacking = Color(0xE5101014);

/// The plates' words: never under 11 dp (the page's [fightText]).
TextStyle fightPlateText(double size,
        {Color color = fxPaper, FontWeight weight = FontWeight.w600}) =>
    fightText(math.max(11, size), color)
        .copyWith(height: 1.1, fontWeight: weight);

// --- The cut ----------------------------------------------------------------

/// The manga cut, kept quiet: one pale line (1.25 dp at 60%) across the whole
/// width, rising to the right by [slantDeg], its middle at [midY] (just under
/// the foes' feet). A full-size overlay that never takes a touch.
class FightSlantCut extends StatelessWidget {
  const FightSlantCut({super.key, required this.midY, this.slantDeg = 6});

  final double midY;
  final double slantDeg;

  /// The cut's height at the left and right edges of a [width] wide page.
  static (double, double) edgesOf(double midY, double width,
      {double slantDeg = 6}) {
    final d = width / 2 * math.tan(slantDeg * math.pi / 180);
    return (midY + d, midY - d);
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: CustomPaint(
            key: const Key('fight_cut'),
            size: Size.infinite,
            painter: _CutPainter(midY, slantDeg)),
      );
}

class _CutPainter extends CustomPainter {
  const _CutPainter(this.midY, this.slant);
  final double midY, slant;

  @override
  void paint(Canvas canvas, Size size) {
    final (l, r) = FightSlantCut.edgesOf(midY, size.width, slantDeg: slant);
    canvas.drawLine(
        Offset(0, l),
        Offset(size.width, r),
        Paint()
          ..color = fxPaper.withValues(alpha: 0.6)
          ..strokeWidth = 1.25);
  }

  @override
  bool shouldRepaint(_CutPainter old) => old.midY != midY || old.slant != slant;
}

// --- The plates -------------------------------------------------------------

/// The thin health bar: red on dark blood, the blow on its way pale.
class _Bar extends StatelessWidget {
  const _Bar(
      {required this.hp,
      required this.maxHp,
      this.preview = 0,
      this.previewMax = 0,
      this.debt = 0});
  final int hp, maxHp, preview;

  /// A voidkin's debt: health already paid out, drawn in the empty part
  /// just right of his health (the user's yes of 1 January 2027).
  final int debt;

  /// The most the blow can take when a resistance is not known yet: the part
  /// above [preview] is drawn paler (bright = sure, pale = possible).
  final int previewMax;

  @override
  Widget build(BuildContext context) {
    final frac = maxHp <= 0 ? 0.0 : (hp / maxHp).clamp(0.0, 1.0);
    final after = maxHp <= 0 ? 0.0 : ((hp - preview) / maxHp).clamp(0.0, 1.0);
    final least = maxHp <= 0
        ? 0.0
        : ((hp - math.max(preview, previewMax)) / maxHp).clamp(0.0, 1.0);
    return SizedBox(
      height: 6,
      child: DecoratedBox(
        decoration: BoxDecoration(
            color: fxBlood, border: Border.all(color: fxOutline, width: 1)),
        child: LayoutBuilder(
          builder: (context, box) => Stack(children: [
            Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: box.maxWidth * frac,
                child: const ColoredBox(color: fxRed)),
            if (debt > 0 && maxHp > 0 && frac < 1)
              Positioned(
                  key: const Key('heritage_debt'),
                  left: box.maxWidth * frac,
                  width: box.maxWidth * math.min(debt / maxHp, 1 - frac),
                  top: 0,
                  bottom: 0,
                  child: const CustomPaint(painter: _DebtPainter())),
            if (previewMax > preview && after > least)
              Positioned(
                  key: const Key('fight_plate_preview_possible'),
                  left: box.maxWidth * least,
                  width: box.maxWidth * (after - least),
                  top: 0,
                  bottom: 0,
                  child: ColoredBox(color: fxRedPale.withValues(alpha: .42))),
            if (preview > 0 && frac > after)
              Positioned(
                  key: const Key('fight_plate_preview'),
                  left: box.maxWidth * after,
                  width: box.maxWidth * (frac - after),
                  top: 0,
                  bottom: 0,
                  child: const ColoredBox(color: fxRedPale)),
          ]),
        ),
      ),
    );
  }
}

/// The exact number: the health after the blow on its way, when one is.
class _HpNumber extends StatelessWidget {
  const _HpNumber(
      {required this.hp,
      required this.maxHp,
      this.preview = 0,
      this.showLoss = false,
      this.ko = false,
      this.unsure = false,
      this.previewMax = 0,
      this.gain = 0,
      this.eased = false});
  final int hp, maxHp, preview, gain;

  /// The most the blow can take (a resistance not met yet): the health after
  /// it is told as a range, "25 \u2192 9\u201317", in place of "17 ?".
  final int previewMax;

  /// The loss told is the least it can be: "?" after the health left (#1918).
  final bool unsure;

  /// The blow fells it for certain: "KO" where the health after it stands.
  final bool ko;

  /// Says what is about to be lost, small and red ("−8"), after the numbers.
  final bool showLoss;

  /// The loss lowered by the rogue's swell: told in teal (2.10.566).
  final bool eased;

  @override
  Widget build(BuildContext context) {
    // What he will have after the round: the blow taken, the heal given.
    final after = (hp - preview + gain).clamp(0, maxHp);
    // While a blow is aimed: "23 → 18" (the health now, then after); at
    // rest the plain "23/23".
    final style = fightPlateText(11,
        weight: preview > 0 ? FontWeight.w800 : FontWeight.w700);
    Widget plus() => Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Text('+$gain',
            key: const Key('fight_plate_gain'),
            maxLines: 1,
            softWrap: false,
            style: fightPlateText(11,
                color: const Color(0xFF8FD694), weight: FontWeight.w800)));
    if (preview <= 0 && gain <= 0) {
      return Text('$hp/$maxHp',
          key: const Key('fight_plate_hp'),
          maxLines: 1,
          softWrap: false,
          style: style);
    }
    // The pixel font has no arrow: an icon between the two numbers.
    final row = Row(mainAxisSize: MainAxisSize.min, children: [
      Text('$hp',
          key: const Key('fight_plate_hp'),
          maxLines: 1,
          softWrap: false,
          style: style),
      Icon(Icons.arrow_forward, size: 12, color: style.color),
      Text(
          ko
              ? 'KO'
              : (previewMax > preview && unsure)
                  ? '${(hp - previewMax + gain).clamp(0, maxHp)}\u2013$after'
                  : '$after',
          // The range stands where the "?" stood: the sign of a loss not sure.
          key: ko
              ? const Key('fight_plate_ko')
              : (previewMax > preview && unsure && preview > 0)
                  ? const Key('fight_plate_unsure')
                  : null,
          maxLines: 1,
          softWrap: false,
          style: ko
              ? fightPlateText(11, color: fxRedPale, weight: FontWeight.w800)
              : style),
      // In the digits' font: the pixel font's "?" reads as a 9 beside them.
      if (unsure && !ko && preview > 0 && !(previewMax > preview))
        Padding(
            padding: const EdgeInsets.only(left: 2),
            child: Text('?',
                key: const Key('fight_plate_unsure'),
                style:
                    fightPlateText(12, color: inkGold, weight: FontWeight.w800)
                        .copyWith(fontFamily: InkFonts.prose))),
      if (showLoss && preview > 0)
        Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text('\u2212${math.min(preview, hp)}',
                key: const Key('fight_plate_loss'),
                maxLines: 1,
                softWrap: false,
                style: fightPlateText(11,
                    color: eased ? fightEasedTeal : fxRedPale,
                    weight: FontWeight.w800))),
      if (gain > 0) plus(),
    ]);
    // A range is wider than a number: it scales down whole, never cut.
    return previewMax > preview && unsure
        ? FittedBox(
            fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: row)
        : row;
  }
}

/// A long-press tip over a plate's mark, in the iron frame like the page's
/// notices and sheets (the Tower's pop-up kit, tooltip piece).
class FightIronTip extends StatelessWidget {
  const FightIronTip(
      {super.key,
      required this.message,
      required this.child,
      this.trigger = TooltipTriggerMode.tap});
  final String message;
  final Widget child;

  /// A tap names a mark; a long press is never the tip's: on a plate it
  /// opens the hero's or the foe's sheet, wherever it lands (QA, 2.10.567).
  final TooltipTriggerMode trigger;

  @override
  Widget build(BuildContext context) {
    final px = inkPopupPixel(context);
    return Tooltip(
      message: message,
      triggerMode: trigger,
      decoration: ShapeDecoration(
          color: inkPopupFill, shape: InkPopupBorder.tooltip(pixel: px)),
      textStyle: (Theme.of(context).tooltipTheme.textStyle ??
              Theme.of(context).textTheme.bodySmall ??
              const TextStyle())
          .copyWith(color: inkPopupText, fontSize: 12),
      padding: EdgeInsets.all(5 * px + 3),
      // Never to the screen's very edge, as the Tower's own tips.
      margin: const EdgeInsets.symmetric(horizontal: 12),
      child: child,
    );
  }
}

/// A status: its icon and its count, a tap says what it is.
class _Status extends StatelessWidget {
  const _Status(this.s);
  final FightPlateStatus s;

  @override
  Widget build(BuildContext context) => GestureDetector(
        // The first tap says what it is and what it does.
        behavior: HitTestBehavior.opaque,
        onTap: s.body.isEmpty
            ? null
            : () => showFightNotice(context,
                icon: s.icon,
                message: '${s.tip}: ${s.body.replaceAll('\n\n', ' ')}'),
        child: FightIronTip(
          message: s.tip,
          // A mark with its notice says it on a tap (above); one without is
          // named by the tip.
          trigger: s.body.isEmpty
              ? TooltipTriggerMode.tap
              : TooltipTriggerMode.manual,
          child: Padding(
            padding: const EdgeInsets.only(right: 4),
            child: s.custom ??
                Row(mainAxisSize: MainAxisSize.min, children: [
                  if (s.sign case final sign?)
                    Padding(
                        padding: const EdgeInsets.only(right: 2),
                        child: FightOathSign(sign)),
                  Icon(s.icon, size: 12, color: s.sign ?? s.color),
                  if (s.count > 0)
                    Text(
                        '${s.prefix}${s.count}'
                        '${s.cap > 0 ? '/${s.cap}' : ''}',
                        style: s.sign == null
                            ? fightPlateText(11)
                            : fightPlateText(11,
                                color: s.sign!, weight: FontWeight.w800)),
                ]),
          ),
        ),
      );
}

/// A sworn clan's sign on a plate (oaths v2): a small diamond in its colour,
/// [filled] or only drawn round (an empty step of the Crows' gauge).
class FightOathSign extends StatelessWidget {
  const FightOathSign(this.colour, {super.key, this.filled = true});
  final Color colour;
  final bool filled;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: math.pi / 4,
        child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
                color: filled ? colour : Colors.transparent,
                border:
                    Border.all(color: filled ? fxPaper : colour, width: 1))),
      );
}

/// The tile while the foes' dice turn over: a small die spinning in the
/// tile's frame.
class _RollingTile extends StatefulWidget {
  const _RollingTile();

  @override
  State<_RollingTile> createState() => _RollingTileState();
}

class _RollingTileState extends State<_RollingTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 420))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
        key: const Key('fight_plate_rolling'),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
            color: inkBlack.withValues(alpha: 0.5),
            border: Border.all(color: fxPaper.withValues(alpha: 0.8)),
            borderRadius: BorderRadius.circular(3)),
        child: RotationTransition(
            turns: _c,
            child: const Icon(Icons.casino, size: 12, color: fxPaper)),
      );
}

/// The next blow's tile: the die's mark and its number, orange on a wind-up.
class _NextBlow extends StatelessWidget {
  const _NextBlow(this.next,
      {this.turns, this.stopped = false, this.eased = false});

  /// The blow lowered by the rogue's swell (2.10.566): its number in teal.
  final bool eased;
  final FightNextBlow next;

  /// The armour stops this blow whole: a small shield in the box.
  final bool stopped;

  /// A heavy blow's count: rounds before it lands (1: next round, 0: this
  /// round). One box: the fist and its number, then a small hourglass and the
  /// count; at 0 the hourglass goes and the box turns red.
  final int? turns;

  @override
  Widget build(BuildContext context) {
    final now = next.windUp && turns == 0;
    final c = now
        ? fxRedPale
        : next.windUp
            ? fxWindUp
            : eased
                ? fightEasedTeal
                : fxPaper;
    return Container(
      key: Key(eased ? 'fight_plate_next_eased' : 'fight_plate_next'),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
          color: now
              ? fxRed.withValues(alpha: 0.45)
              : next.windUp
                  ? fxWindUp.withValues(alpha: 0.18)
                  : inkBlack.withValues(alpha: 0.5),
          border: Border.all(color: c.withValues(alpha: 0.8), width: 1),
          borderRadius: BorderRadius.circular(3)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        // The heavy-blow hammer for a wind-up, the move's own icon else.
        Icon(next.windUp ? Icons.hardware : next.icon, size: 12, color: c),
        if (next.text != null) ...[
          const SizedBox(width: 2),
          Text(next.text!, style: fightPlateText(12, color: c)),
        ],
        // Markers the tests read: the blow lands this round / in how many.
        if (next.windUp && turns == 0)
          const SizedBox.shrink(key: Key('fight_plate_heavy_now')),
        if (stopped) ...[
          const SizedBox(width: 3),
          Icon(Icons.shield, size: IconSize.inline, color: c),
        ],
        if (next.windUp && turns != null && turns! > 0) ...[
          const SizedBox(width: 3),
          Icon(Icons.hourglass_top, size: IconSize.inline, color: c),
          Text('$turns',
              key: const Key('fight_plate_heavy_turns'),
              style: fightPlateText(10, color: c)),
        ],
      ]),
    );
  }
}

/// The iron edge of a guardian's plate.
const Color fightGuardianEdge = Color(0xFF8C919B);

/// The backing every plate stands on, a rim when a die is aimed at it.
Widget _plate(
        {required Widget child,
        Color? rim,
        double? width,
        bool thick = false,
        Color? ring,
        double minHeight = 44}) =>
    Container(
      width: width,
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 5),
      decoration: BoxDecoration(
          color: fightPlateBacking,
          borderRadius: BorderRadius.circular(4),
          boxShadow:
              ring == null ? null : [BoxShadow(color: ring, spreadRadius: 1.5)],
          border: Border.all(
              color: rim ?? Colors.transparent, width: thick ? 3 : 1.5)),
      child: child,
    );

/// A foe's plate: its name (it gives way to an ellipsis, never the number),
/// its exact health, a thin bar with the aimed blow pale on it, its next blow,
/// its statuses and its guard; a gold rim when a die is aimed at it, faint
/// once it has fallen. [narrow]: the form three plates take side by side.
class FightFoePlate extends StatelessWidget {
  const FightFoePlate({
    super.key,
    required this.name,
    required this.hp,
    required this.maxHp,
    this.preview = 0,
    this.ko = false,
    this.unsure = false,
    this.previewMax = 0,
    this.stopped = false,
    this.eased = false,
    this.next,
    this.statuses = const [],
    this.guard = 0,
    this.guardTip = '',
    this.aimed = false,
    this.guardian = false,
    this.dead = false,
    this.narrow = false,
    this.tag,
    this.affixes,
    this.heavy = false,
    this.heavyLabel = '',
    this.elements = const [],
    this.inlineElements = false,
    this.rolling = false,
    this.onNextTap,
    this.onTap,
    this.onLongPress,
  });

  final String name;

  /// A short rank word before the name ("Elite"), gold; null for none.
  final String? tag;

  /// The foe's affixes, one short line under the name, ellipsised: the whole
  /// title is in the sheet (a tap or a long press opens it, as ever).
  final String? affixes;

  /// The foe's coming blow is its heavy one: [heavyLabel] ("Heavy") is said
  /// beside its damage.
  final bool heavy;
  final String heavyLabel;

  /// The foe's known weakness ("×3") and resistance ("×½"): a small element
  /// icon and its number each, on the plate's second line.
  final List<FightMark> elements;

  /// The marks sit beside the health number (a crowded short screen) rather
  /// than on a line of their own.
  final bool inlineElements;

  /// The foes' dice are being thrown: the next-blow tile turns over (a small
  /// die flickers in it) before it shows the result.
  final bool rolling;
  final int hp, maxHp;

  /// The blow the aimed die will land (drawn pale, the number shows after).
  final int preview;

  /// The blow fells it for certain: its number says "KO" after the arrow.
  final bool ko;

  /// [preview] is the least it loses (a resistance not met yet): "?" after.
  final bool unsure;

  /// With [unsure]: the most the blow can take (the range's far end).
  final int previewMax;

  /// The armour stops the coming blow whole (a shield beside its number).
  final bool stopped;

  /// Its coming blow lowered by the rogue's swell: told in teal.
  final bool eased;
  final FightNextBlow? next;
  final List<FightPlateStatus> statuses;
  final int guard;
  final String guardTip;
  final bool aimed, dead, narrow;

  /// A guardian's plate (a warden that is not a giant): an iron edge, a
  /// little larger (the caller widens it); its gold word is the [tag].
  final bool guardian;
  final VoidCallback? onTap, onLongPress;

  /// A tap on the next-blow tile: one line on what it shows.
  final VoidCallback? onNextTap;

  /// A normal plate's width, and a narrow one's.
  static const double normalWidth = 150, narrowWidth = 104;

  /// Whether [foes] plates must be narrow on a page [width] wide: they never
  /// touch (4 dp between them, 6 at the edges).
  static bool narrowFor(int foes, double width) =>
      foes * normalWidth + (foes - 1) * 4 + 12 > width;

  /// The width of each of [foes] plates on a page [width] wide.
  static double widthFor(int foes, double width) {
    if (!narrowFor(foes, width)) return normalWidth;
    return math.min(narrowWidth + 20, (width - 12 - (foes - 1) * 4) / foes);
  }

  @override
  Widget build(BuildContext context) {
    final elementWidgets = [
      for (final (i, m) in elements.indexed)
        Padding(
            key: Key('fight_plate_element_$i'),
            padding: const EdgeInsets.only(right: 6),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(m.icon,
                  size: 12,
                  color: m.weak ? inkGold : fxPaper.withValues(alpha: .8)),
              Text(m.text,
                  maxLines: 1,
                  softWrap: false,
                  style: fightPlateText(11,
                      color: m.weak ? inkGold : fxPaper.withValues(alpha: .8),
                      weight: FontWeight.w800)),
            ])),
    ];
    final marks = [
      if (!inlineElements) ...elementWidgets,
      if (guard > 0)
        _Status(FightPlateStatus(
            icon: Icons.shield, count: guard, color: inkIce, tip: guardTip)),
      for (final s in statuses) _Status(s),
    ];
    // The name on its own line, two at most: it is read, not guessed
    // ("Gardien de l'Inquisition" at 320 dp, French, 1.3x).
    final nameText = Text.rich(
        TextSpan(children: [
          if (tag != null && tag!.isNotEmpty)
            TextSpan(
                text: '${tag!.toUpperCase()} ',
                style: fightPlateText(11,
                    color: inkGold, weight: FontWeight.w800)),
          TextSpan(text: name),
        ]),
        key: const Key('fight_plate_name'),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: fightPlateText(12));
    final hpText = _HpNumber(
        hp: hp,
        maxHp: maxHp,
        preview: preview,
        ko: ko,
        unsure: unsure,
        previewMax: previewMax);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: dead ? null : onTap,
      onLongPress: onLongPress,
      child: Opacity(
        opacity: dead ? 0.4 : 1,
        child: _plate(
          rim: guardian ? fightGuardianEdge : (aimed ? inkGold : null),
          // An aimed guardian: its iron edge, ringed in gold.
          ring: guardian && aimed ? inkGold : null,
          thick: guardian,
          // Every foe's plate stands as tall as the one with its marks line:
          // the tops sit on one line.
          minHeight: 76,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              nameText,
              if (affixes != null && affixes!.isNotEmpty)
                Text(affixes!,
                    key: const Key('fight_plate_affixes'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: fightPlateText(11,
                        color: fxPaper.withValues(alpha: 0.75),
                        weight: FontWeight.w400)),
              const SizedBox(height: 3),
              _Bar(
                  hp: hp,
                  maxHp: maxHp,
                  preview: preview,
                  previewMax: unsure ? previewMax : 0),
              const SizedBox(height: 3),
              // The number and the next blow: side by side when
              // they fit, else one under the other, never cut.
              Wrap(
                  spacing: 4,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    hpText,
                    if (inlineElements) ...elementWidgets,
                    if (next != null)
                      GestureDetector(
                          key: const Key('fight_plate_next_tap'),
                          behavior: HitTestBehavior.opaque,
                          onTap: onNextTap ?? onTap,
                          child: rolling
                              ? const _RollingTile()
                              : _NextBlow(next!,
                                  stopped: stopped,
                                  eased: eased,
                                  turns:
                                      heavy ? int.tryParse(heavyLabel) : null)),
                  ]),
              if (marks.isNotEmpty) ...[
                const SizedBox(height: 3),
                Wrap(runSpacing: 2, children: marks),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Parry chip when there is one; a gold rim when his die is picked, pink when
/// a heal is aimed at him.
class FightHeroPlate extends StatelessWidget {
  const FightHeroPlate({
    super.key,
    required this.hp,
    required this.maxHp,
    this.incoming = 0,
    this.armour = 0,
    this.armourTip = '',
    this.block = 0,
    this.blockTip = '',
    this.gain = 0,
    this.armourMax = 0,
    this.armourAfter = -1,
    this.statuses = const [],
    this.debt = 0,
    this.tick,
    this.parry,
    this.picked = false,
    this.healed = false,
    this.eased = false,
    this.onTap,
    this.onLongPress,
  });

  final int hp, maxHp, incoming, armour, block;

  /// The heal the picked face will give him ("+4", green).
  final int gain;

  /// The armour meter's full mark ("12/16"), 0 for a flat armour; and what
  /// it will be after the blows read ("12 → 8"), -1 for no change shown.
  final int armourMax, armourAfter;
  final String blockTip;
  final String armourTip;

  /// A voidkin's debt on the bar (2.10.566).
  final int debt;

  final List<FightPlateStatus> statuses;

  /// The poison or the burn that ticks as the round opens, counted in
  /// [incoming]: its icon and its number before "19 → 16", so the sum reads
  /// (QA's newcomer review, finding 5; the foes' plates tell their blows
  /// alone). Null when nothing ticks.
  final FightPlateStatus? tick;
  final Widget? parry;
  final bool picked, healed;

  /// The blows coming at him lowered by the rogue's swell: the loss in teal.
  final bool eased;
  final VoidCallback? onTap, onLongPress;

  @override
  Widget build(BuildContext context) {
    final marks = [
      // The guard held (a raised block), for as long as it holds.
      if (block > 0)
        _Status(FightPlateStatus(
            icon: Icons.shield, count: block, color: inkIce, tip: blockTip)),
      if (armourMax > 0 || armour > 0)
        FightArmourChip(
            armour: armour, max: armourMax, after: armourAfter, tip: armourTip),
      for (final s in statuses) _Status(s),
    ];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      child: _plate(
        minHeight: 0,
        width: FightFoePlate.normalWidth,
        rim: picked
            ? inkGold
            : healed
                ? Palette.healAim
                : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The tick before the numbers, on one line whatever they hold:
            // at their widest (large health, a big burn, a heal, large text)
            // the line scales down whole, never cut, and the plate keeps
            // its height (nothing on the page moves when a tick comes).
            SizedBox(
              // The line's own height (the digits at the reader's text
              // size, never under the 12 dp icons), scaled or not.
              height: math.max(
                  12, MediaQuery.textScalerOf(context).scale(11) * 1.1),
              child: Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (tick case final t? when incoming > 0) ...[
                        KeyedSubtree(
                            key: const Key('hero_plate_tick'),
                            child: _Status(t)),
                        const SizedBox(width: 4),
                      ],
                      _HpNumber(
                          hp: hp,
                          maxHp: maxHp,
                          preview: incoming,
                          showLoss: true,
                          eased: eased,
                          gain: gain),
                    ])),
              ),
            ),
            const SizedBox(height: 3),
            _Bar(hp: hp, maxHp: maxHp, preview: incoming, debt: debt),
            if (marks.isNotEmpty || parry != null) ...[
              const SizedBox(height: 3),
              Row(children: [
                Flexible(child: Wrap(runSpacing: 2, children: marks)),
                if (parry != null) parry!,
              ]),
            ],
          ],
        ),
      ),
    );
  }
}

// --- The die's row ----------------------------------------------------------

/// The written buttons round the die: Reroll (n) on its left and Confirm on
/// its right while a roll waits for a decision, else Roll on its right. Each
/// button 44 dp tall at least, 12 dp from the screen's edges; the die keeps
/// [dieSize] in the middle. [onGreyTap]: a tap on a greyed button (the
/// Tower's hurry), the page's own rule.
class FightDieRow extends StatelessWidget {
  const FightDieRow({
    super.key,
    required this.die,
    required this.dieSize,
    required this.deciding,
    required this.rerollLabel,
    required this.confirmLabel,
    required this.rollLabel,
    this.onReroll,
    this.onConfirm,
    this.onRoll,
    this.onGreyTap,
    this.underRoll,
    this.rollIcon,
  });

  /// Roll's icon in place of the die (a troll's sun or moon, 2.10.565).
  final Widget? rollIcon;

  final Widget die;

  /// One line under Roll, before the first roll (quick resolve, 2.10.522);
  /// the row keeps its height.
  final Widget? underRoll;
  final double dieSize;
  final bool deciding;

  /// "Reroll (2)", "Confirm", "Roll": the page's words.
  final String rerollLabel, confirmLabel, rollLabel;
  final VoidCallback? onReroll, onConfirm, onRoll, onGreyTap;

  @override
  Widget build(BuildContext context) {
    Widget written(Widget button) => GestureDetector(
          key: const Key('fight_grey_row'),
          behavior: HitTestBehavior.translucent,
          onTap: onGreyTap,
          child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Center(child: button)),
        );
    const style = ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(0, 44)),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8)));
    Widget label(String s) => FittedBox(
        fit: BoxFit.scaleDown, child: Text(s, maxLines: 1, softWrap: false));
    final left = deciding
        ? written(OutlinedButton.icon(
            key: const Key('colossus_reroll'),
            style: style,
            onPressed: onReroll,
            icon: const Icon(Icons.refresh, size: 16),
            label: label(rerollLabel)))
        : const SizedBox.shrink();
    final right = written(deciding
        ? ElevatedButton.icon(
            key: const Key('colossus_keep'),
            style: style,
            onPressed: onConfirm,
            icon: const Icon(Icons.check, size: 16),
            label: label(confirmLabel))
        : ElevatedButton.icon(
            key: const Key('colossus_roll'),
            style: style,
            onPressed: onRoll,
            icon: rollIcon ?? const Icon(Icons.casino, size: 16),
            label: label(rollLabel)));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(children: [
        Expanded(child: Align(alignment: Alignment.centerLeft, child: left)),
        SizedBox(width: dieSize + 16, height: dieSize + 16, child: die),
        Expanded(
            child: Align(
                alignment: Alignment.centerRight,
                child: underRoll == null || deciding
                    ? right
                    // Roll in the middle of the row's height, the line
                    // 10 dp under the button (44 dp tall).
                    : SizedBox(
                        height: dieSize + 16,
                        child: Stack(
                            alignment: Alignment.centerRight,
                            clipBehavior: Clip.none,
                            children: [
                              right,
                              Positioned(
                                  right: 0,
                                  top: (dieSize + 16) / 2 + 22 + 6,
                                  child: underRoll!),
                            ])))),
      ]),
    );
  }
}

// --- The corner marks -------------------------------------------------------

/// The fight-wide marks (the place, the weather, the tide, the round, the
/// log) in the corner, each on its own small dark chip: no band across the
/// page. The marks are the page's own tiles, drawn at [scale] with their
/// words scaled back up so a badge reads at 11 dp or more.
class FightCornerMarks extends StatelessWidget {
  const FightCornerMarks({super.key, required this.marks, this.scale = 0.75});

  final List<Widget> marks;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final text = MediaQuery.textScalerOf(context);
    return Wrap(spacing: 4, runSpacing: 4, children: [
      for (final m in marks)
        DecoratedBox(
          decoration: BoxDecoration(
              color: fightPlateBacking, borderRadius: BorderRadius.circular(4)),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                  textScaler:
                      TextScaler.linear(text.scale(1) * 11 / (9 * scale))),
              child: _Scaled(scale: scale, child: m),
            ),
          ),
        ),
    ]);
  }
}

/// [child] laid out at its own size and drawn at [scale], taking the scaled
/// room (so the Wrap places it as it looks).
class _Scaled extends SingleChildRenderObjectWidget {
  const _Scaled({required this.scale, required Widget super.child});
  final double scale;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderScaled(scale);

  @override
  void updateRenderObject(BuildContext context, _RenderScaled r) =>
      r.scale = scale;
}

class _RenderScaled extends RenderProxyBox {
  _RenderScaled(this._scale);
  double _scale;
  set scale(double v) {
    if (v == _scale) return;
    _scale = v;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    c.layout(constraints.loosen() * (1 / _scale), parentUsesSize: true);
    size = constraints.constrain(c.size * _scale);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final c = child;
    if (c == null) return;
    context.pushTransform(
        needsCompositing, offset, Matrix4.diagonal3Values(_scale, _scale, 1),
        (context, o) {
      context.paintChild(c, o);
    });
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
          transform: Matrix4.diagonal3Values(_scale, _scale, 1),
          position: position,
          hitTest: (result, p) => child?.hitTest(result, position: p) ?? false);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.multiply(Matrix4.diagonal3Values(_scale, _scale, 1));
}

// --- Small pieces, for a page that draws its own plates (the giants') ------

/// The exact health, "120 → 113" while a blow is aimed, else "120/120".
class FightHpText extends StatelessWidget {
  const FightHpText(
      {super.key,
      required this.hp,
      required this.maxHp,
      this.preview = 0,
      this.ko = false,
      this.unsure = false,
      this.previewMax = 0,
      this.showLoss = false,
      this.gain = 0,
      this.tick});
  final int hp, maxHp, preview, previewMax;
  final bool unsure;
  final bool showLoss;

  /// The blow fells it for certain: "KO" after the arrow.
  final bool ko;

  /// What a healing face gives ("+4"), and the burn or poison that the
  /// coming loss holds, told before the numbers while a loss comes: as on
  /// [FightHeroPlate] (the giants' page, 2.10.551).
  final int gain;
  final FightPlateStatus? tick;

  @override
  Widget build(BuildContext context) {
    final number = _HpNumber(
        hp: hp,
        maxHp: maxHp,
        preview: preview,
        showLoss: showLoss,
        ko: ko,
        previewMax: previewMax,
        unsure: unsure,
        gain: gain);
    if (tick case final t? when preview > 0) {
      return Row(mainAxisSize: MainAxisSize.min, children: [
        KeyedSubtree(key: const Key('hero_plate_tick'), child: _Status(t)),
        const SizedBox(width: 4),
        number,
      ]);
    }
    return number;
  }
}

/// A foe's next blow: its die's mark and its number, orange on a wind-up.
class FightNextBlowTile extends StatelessWidget {
  const FightNextBlowTile(this.next,
      {super.key, this.turns, this.stopped = false, this.eased = false});
  final FightNextBlow next;
  final int? turns;
  final bool stopped, eased;

  @override
  Widget build(BuildContext context) =>
      _NextBlow(next, turns: turns, stopped: stopped, eased: eased);
}

/// A status: its icon and its count; a long press names it.
/// The hero's shield: the armour meter ("12/16", "12 → 8" with what the
/// blows leave of it) or, with no meter ([max] 0), the flat armour.
class FightArmourChip extends StatelessWidget {
  const FightArmourChip(
      {super.key,
      required this.armour,
      this.max = 0,
      this.after = -1,
      this.tip = ''});
  final int armour, max, after;
  final String tip;

  @override
  Widget build(BuildContext context) => FightIronTip(
      message: tip,
      child: Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.shield_outlined, size: 12, color: fxPaper),
            // The pixel font has no arrow: an icon between the two numbers,
            // as on the health line.
            if (max > 0 && after >= 0 && after != armour) ...[
              Text('$armour',
                  key: const Key('fight_plate_armour'),
                  style: fightPlateText(11)),
              const Icon(Icons.arrow_forward, size: 12, color: fxPaper),
              Text('$after',
                  key: const Key('fight_plate_armour_after'),
                  style: fightPlateText(11)),
            ] else
              Text(max > 0 ? '$armour/$max' : '$armour',
                  key: const Key('fight_plate_armour'),
                  style: fightPlateText(11)),
          ])));
}

class FightStatusChip extends StatelessWidget {
  const FightStatusChip(this.status, {super.key});
  final FightPlateStatus status;

  @override
  Widget build(BuildContext context) => _Status(status);
}

/// A voidkin's debt (2.10.566): violet, outlined and lightly hatched in the
/// bar's empty part, so it never reads as health he still has.
const Color heritageDebtColour = Color(0xFFB57BFF);

/// A blow lowered by the rogue's swell (2.10.566): the swell's teal.
const Color fightEasedTeal = Palette.swellTeal;

class _DebtPainter extends CustomPainter {
  const _DebtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(
        r, Paint()..color = heritageDebtColour.withValues(alpha: .18));
    canvas.save();
    canvas.clipRect(r);
    final hatch = Paint()
      ..color = heritageDebtColour.withValues(alpha: .75)
      ..strokeWidth = 1;
    for (var x = -size.height; x < size.width; x += 3) {
      canvas.drawLine(
          Offset(x, size.height), Offset(x + size.height, 0), hatch);
    }
    canvas.restore();
    canvas.drawRect(
        r.deflate(.5),
        Paint()
          ..color = heritageDebtColour
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(_DebtPainter old) => false;
}

/// The debt's piece, for the giant's page bar.
class FightDebtPiece extends StatelessWidget {
  const FightDebtPiece({super.key});

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(painter: _DebtPainter());
}
