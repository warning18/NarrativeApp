// The goblin's weapon on the fight page (UX, 2.10.567): a small stone
// machine beside the hero that grows a part for every face kept, a row of
// squares over it (one a part), the flat red Trigger button with the figure
// firing now would give, and a pie with the risk of a backfire. A tap says
// what it would do now, a long press gives the table by parts.
//
// This file only draws: the rule (parts, risk, figures) is Core's
// (lib/combat/goblin_machine.dart) and comes in as [GoblinBenchData]; the
// pictures are Art's (assets/visuals/goblin_weapons/<weapon>_<n>.png, 96 x 96
// art px at 1 dp, the mass centred on column 48, resting on row 92).
import 'dart:math';

import 'package:flutter/material.dart';

import '../combat/goblin_machine.dart' show goblinPartPrice;
import '../screens/fight/fight_page_style.dart';
import '../utils/game_icons.dart' show manaColor, manaIcon;
import '../utils/pixel_icons/item_icons.dart' show ItemIcons;
import '../utils/pixel_icons/pixel_icon.dart';

/// What firing the weapon now gives, for the mark beside the figure.
enum GoblinShotKind { damage, arrows, poison, heal, ink, spell }

/// One line of the tap popover or of the long-press table.
typedef GoblinBenchRow = ({
  String label,
  String value,
  String value2,
  String note,
  bool lit,
  GoblinShotKind? mark
});

/// What the bench draws; the fight page builds it from the rule's record.
class GoblinBenchData {
  const GoblinBenchData({
    required this.weaponId,
    required this.parts,
    required this.maxParts,
    required this.riskNow,
    required this.canFire,
    required this.kind,
    required this.figure,
    this.figureText,
    this.needMoreText,
    this.spellBonus = 0,
    this.gainSerial = 0,
    this.lastGain = 1,
    this.shotParts = 1,
    this.shotSerial = 0,
    this.lastBackfired = false,
  });

  /// boom_hammer, auto_crossbow, stink_bomb, healing_machine or ink_pump.
  final String weaponId;

  /// The parts built (0 to [maxParts]) and the most it can hold (4 to 7).
  final int parts, maxParts;

  /// The chance of a backfire now, in percent.
  final int riskNow;

  /// The Trigger button is live (the hero's turn, a part or more, once a turn).
  final bool canFire;

  /// The one figure the button prints, and what it is.
  final GoblinShotKind kind;
  final int figure;

  /// What the button prints for the figure when it is not the bare number
  /// (the crossbow's "5 × 4": arrows × damage each).
  final String? figureText;

  /// Said when parts are still missing before the weapon can do anything
  /// (the Healing Machine and the Ink Pump need 2), instead of a figure.
  final String? needMoreText;

  /// The next spell's bonus beside an ink figure (shown when it fits).
  final int spellBonus;

  /// Counters that go up when a part is gained / the weapon fires, so each
  /// moment plays once; [lastBackfired] says how the last shot went.
  final int gainSerial, shotSerial, lastGain;

  /// The parts the last shot spent (the picture that comes down).
  final int shotParts;
  final bool lastBackfired;
}

/// The risk's colour: cream, amber from 20, red from 40.
Color goblinRiskColour(int risk) => risk >= 40
    // Lightened: the plain red is hard to read as text on the dark chip.
    ? Color.lerp(fxRed, Colors.white, .4)!
    : risk >= 20
        ? fxAffliction
        : fxPaper;

/// The pie: a disc with the risk's share filled from twelve o'clock.
class GoblinRiskPie extends StatelessWidget {
  const GoblinRiskPie(
      {super.key, required this.risk, this.size = 13, this.atLeast = 0});
  final int risk;
  final double size;

  /// A share always shown (a part on the bench: the pie is never empty).
  final int atLeast;

  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size.square(size),
      painter: _PiePainter(
          max(risk, atLeast).clamp(0, 100) / 100, goblinRiskColour(risk)));
}

class _PiePainter extends CustomPainter {
  const _PiePainter(this.share, this.colour);
  final double share;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawOval(rect, Paint()..color = fxOutline);
    if (share > 0) {
      canvas.drawArc(rect.deflate(1), -pi / 2, 2 * pi * share, true,
          Paint()..color = colour);
    }
    canvas.drawOval(
        rect.deflate(.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = fxPaper.withValues(alpha: .55));
  }

  @override
  bool shouldRepaint(_PiePainter old) =>
      old.share != share || old.colour != colour;
}

/// The small mark for what the figure is (none for a blow).
class GoblinKindMark extends StatelessWidget {
  const GoblinKindMark({super.key, required this.kind, this.size = 9});
  final GoblinShotKind kind;
  final double size;

  @override
  Widget build(BuildContext context) => switch (kind) {
        GoblinShotKind.damage => const SizedBox.shrink(),
        // Ink has one look on the page: the mana counter's own mark.
        GoblinShotKind.ink => Icon(manaIcon, size: size + 5, color: manaColor),
        _ => CustomPaint(size: Size.square(size), painter: _KindPainter(kind)),
      };
}

class _KindPainter extends CustomPainter {
  const _KindPainter(this.kind);
  final GoblinShotKind kind;

  // Poison and heal are the goblin's green; arrows and the spell spray the
  // paper's bone; ink is the counter's own icon (see the mark above).
  static const _green = Color(0xFF78DC78);

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()..color = kind == GoblinShotKind.spell ? fxPaper : _green;
    final u = s.width / 9;
    switch (kind) {
      case GoblinShotKind.heal:
        canvas.drawRect(Rect.fromLTWH(3 * u, 0, 3 * u, 9 * u), p);
        canvas.drawRect(Rect.fromLTWH(0, 3 * u, 9 * u, 3 * u), p);
      case GoblinShotKind.poison:
      case GoblinShotKind.ink:
        canvas.drawOval(Rect.fromLTWH(u, 3 * u, 7 * u, 6 * u), p);
        canvas.drawPath(
            Path()
              ..moveTo(4.5 * u, 0)
              ..lineTo(1.5 * u, 4 * u)
              ..lineTo(7.5 * u, 4 * u)
              ..close(),
            p);
      case GoblinShotKind.spell:
        // The spray: three strokes fanning out from a dot (not the ink drop).
        final stroke = Paint()
          ..color = fxPaper
          ..strokeWidth = u * 1.2
          ..strokeCap = StrokeCap.square;
        canvas.drawCircle(Offset(1.5 * u, 7.5 * u), 1.4 * u, p);
        canvas.drawLine(Offset(3.5 * u, 6 * u), Offset(8 * u, 1.5 * u), stroke);
        canvas.drawLine(Offset(4 * u, 7.5 * u), Offset(9 * u, 5.5 * u), stroke);
        canvas.drawLine(Offset(3 * u, 4.5 * u), Offset(6 * u, 0.5 * u), stroke);
      case GoblinShotKind.arrows:
        canvas.drawRect(Rect.fromLTWH(0, 4 * u, 7 * u, u), p..color = fxPaper);
        canvas.drawPath(
            Path()
              ..moveTo(9 * u, 4.5 * u)
              ..lineTo(6 * u, 2 * u)
              ..lineTo(6 * u, 7 * u)
              ..close(),
            p);
      case GoblinShotKind.damage:
        break;
    }
  }

  @override
  bool shouldRepaint(_KindPainter old) => old.kind != kind;
}

/// The bench: the machine, its squares, Trigger and the risk.
class GoblinBench extends StatefulWidget {
  const GoblinBench({
    super.key,
    required this.data,
    required this.trigger,
    required this.onTrigger,
    required this.onTap,
    required this.onLongPress,
    this.pipsBelow = true,
    this.machineKey,
    this.buyLabel,
    this.onBuy,
    this.compact = false,
  });

  /// A short screen: Spare Parts stands beside the risk chip, as "+1" and the
  /// price, not under it (the stack stays clear of the hero's plate).
  final bool compact;

  /// Spare Parts: a small button under the risk ("+1 part, 2 coins"), shown
  /// only while a part can be bought; null hides it.
  final String? buyLabel;
  final VoidCallback? onBuy;

  final GoblinBenchData data;

  /// The button's word ("Trigger" / "Déclencher").
  final String trigger;
  final VoidCallback onTrigger, onTap, onLongPress;

  /// The squares stand in a fixed row just under the machine, the same place
  /// on every screen (over it they floated at the foes' feet).
  final bool pipsBelow;

  /// Lets the page find the machine's place (for the card).
  final Key? machineKey;

  /// The picture's square (art px = dp) and the column the mass is centred on.
  static const double picture = 96;

  /// The weapon's picture square on a short screen, at most (dp).
  static const double pictureCompact = 56;

  /// On a short screen the weapon stands this much lower (its foot over the
  /// free top-left of the hero's plate), leaving the foes' feet clear.
  static const double dropCompact = 12;

  /// A taller screen: the weapon is at most 72 dp, stands 40 lower (the foes'
  /// feet are lower than the old weapon's top), and the right-hand column 22.
  static const double pictureTall = 72, dropTall = 40, tailTall = 22;

  /// The weapon's square in dp: whole device pixels per art pixel (the art is
  /// 96 x 96), the largest that fits the room between the foes' feet and the
  /// hero's health bar (72 dp on a tall screen, 56 on a short one). Where no
  /// whole number fits (a low pixel ratio), the room itself, unevenly.
  static double pictureFor(BuildContext context, bool compact) {
    final room = compact ? pictureCompact : pictureTall;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final n = (room * 1.05 * dpr / 96).floor();
    if (n >= 1) {
      final dp = 96 * n / dpr;
      if (dp >= room * .85) return dp;
    }
    return room;
  }

  static double dropOf(bool compact, [double k = 0]) =>
      compact ? dropCompact : dropTall + 9 * k;

  /// 0 at the normal text size, 1 at x1.3 and over: how far the hero's plate
  /// has grown (a taller screen: the bench stands higher, the column shrinks).
  static double growOf(BuildContext context) =>
      ((MediaQuery.textScalerOf(context).scale(10) / 10 - 1) / .3)
          .clamp(0.0, 1.0);
  static double tailOf(bool compact) => compact ? 0 : tailTall;

  /// How far the bench box's bottom goes below where the first (96 dp)
  /// design's stood, so that its top, Trigger and the risk stay in place.
  static double boxShift(BuildContext context, bool compact) {
    final pic = pictureFor(context, compact);
    return compact
        ? dropCompact + (pic - pictureCompact)
        : pic + dropOf(false, growOf(context)) + tailOf(false) - 96;
  }

  /// The button's left edge: just off the mass (64 wide at most 4 parts).
  static const double pillLeft = 94;
  static const double pillLeftCompact = 66;

  /// The widest the button may be: the room to its right at 360 dp.
  static const double maxPill = 140;

  @override
  State<GoblinBench> createState() => _GoblinBenchState();
}

class _GoblinBenchState extends State<GoblinBench>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 520));

  @override
  void didUpdateWidget(GoblinBench old) {
    super.didUpdateWidget(old);
    if (widget.data.gainSerial != old.data.gainSerial) _pulse.forward(from: 0);
    // The shot: the "+2" of a part just gained ends before the swing starts.
    if (widget.data.shotSerial != old.data.shotSerial) _pulse.value = 0;
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  /// Whether the spell bonus fits beside the ink figure (the text as the
  /// player reads it, at their text size); if not, the card has both.
  bool _bonusFits(BuildContext context, GoblinBenchData d) {
    if (d.kind != GoblinShotKind.ink || d.spellBonus <= 0) return false;
    final tp = TextPainter(
        text: TextSpan(
            text: '${widget.trigger} ${d.figure} +${d.spellBonus}',
            style: fightText(14, Colors.white)),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context))
      ..layout();
    // Two marks (9 + 9), their gaps and the button's padding.
    return tp.width + 9 + 9 + 5 + 6 + 4 + 18 <= GoblinBench.maxPill;
  }

  String _picture(GoblinBenchData d) =>
      'assets/visuals/goblin_weapons/${d.weaponId}_${d.parts.clamp(1, 7)}.png';

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final lit = d.canFire && d.parts > 0;
    final pic = GoblinBench.pictureFor(context, widget.compact);
    final pill =
        widget.compact ? GoblinBench.pillLeftCompact : GoblinBench.pillLeft;
    // A short screen: the weapon stands lower, Trigger and the risk are a
    // little shorter and below the foes' feet (large text grows the plate).
    final k = widget.compact ? 1.0 : GoblinBench.growOf(context);
    final drop = GoblinBench.dropOf(widget.compact, k);
    final tail = GoblinBench.tailOf(widget.compact);
    // A taller screen at a large text size: the plate grows and the bench
    // stands higher, so Trigger and the risk shrink toward the short screen's
    // (k: 0 at the normal size, 1 at x1.3) and Trigger's top stays put.
    final trigH = 30 - 8 * k;
    final riskH = 22 - 7 * k;
    final trigTop = widget.compact ? 14.0 + 18 : 14.0 + 24 + tail + 9 * k;
    final riskTop = trigTop + trigH + (6 - 5 * k);
    const pipSize = 6.0, pipGap = 3.0;
    final pipsWidth = d.maxParts * pipSize + (d.maxParts - 1) * pipGap;
    return SizedBox(
        key: const Key('goblin_bench'),
        width: pill + 130,
        // At least down to Spare Parts' 32 dp of tap area.
        height: max(
            pic + 14 + drop + tail + (widget.pipsBelow ? 10 : 0), riskTop + 32),
        child: Stack(clipBehavior: Clip.none, children: [
          // The squares, centred over the weapon (column 48).
          Positioned(
              left: max(3.0, pic / 2 - pipsWidth / 2),
              top: widget.pipsBelow ? 14 + drop + pic - 2 : 0,
              child: Row(key: const Key('goblin_pips'), children: [
                for (var i = 0; i < d.maxParts; i++)
                  Padding(
                      padding: EdgeInsets.only(
                          right: i == d.maxParts - 1 ? 0 : pipGap),
                      child: _Pip(
                          on: i < d.parts,
                          fresh: i == d.parts - 1,
                          pulse: _pulse)),
              ])),
          // "+1" (or "+2") rising off the squares when a part clicks in.
          Positioned(
              left: pic / 2 - 14,
              top: -14 + drop,
              child: IgnorePointer(
                  child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (context, _) {
                        final t = _pulse.value;
                        return Opacity(
                            opacity: t == 0 || t == 1 ? 0 : 1 - t,
                            child: Transform.translate(
                                offset: Offset(0, -10 * t),
                                child: SizedBox(
                                    width: 28,
                                    child: Text('+${d.lastGain}',
                                        key: const Key('goblin_gain'),
                                        textAlign: TextAlign.center,
                                        style: fightText(13, fxPaper)))));
                      }))),
          // The machine: a tap, a long press, a flash when a part clicks in.
          Positioned(
              left: 0,
              top: 14 + drop,
              width: pic,
              height: pic,
              child: KeyedSubtree(
                  key: widget.machineKey,
                  child: GestureDetector(
                      key: const Key('goblin_machine'),
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onTap,
                      onLongPress: widget.onLongPress,
                      child: AnimatedBuilder(
                          animation: _pulse,
                          builder: (context, _) {
                            final t = _pulse.value;
                            final flash = t == 0 || t == 1 ? 0.0 : sin(t * pi);
                            Widget img = Image.asset(_picture(d),
                                filterQuality: FilterQuality.none,
                                gaplessPlayback: true,
                                width: pic,
                                height: pic);
                            if (flash > 0) {
                              img = ColorFiltered(
                                  colorFilter: ColorFilter.mode(
                                      fxPaper.withValues(alpha: .55 * flash),
                                      BlendMode.srcATop),
                                  child: img);
                            }
                            return Opacity(
                                opacity: d.parts == 0 ? .2 : 1,
                                child: Transform.translate(
                                    offset: Offset(0, -2 * flash), child: img));
                          })))),
          if (d.parts > 0) ...[
            // Trigger: flat red, the figure and what it is; dim when it cannot.
            Positioned(
                left: pill,
                // The tap area: 2 dp above the drawing (no more: the foes' feet)
                // and no further down than it: the risk chip under it opens
                // the card, it never fires (a shot cannot be taken back).
                top: trigTop - 2,
                child: Opacity(
                    opacity: lit ? 1 : .45,
                    child: GestureDetector(
                        key: const Key('goblin_trigger'),
                        behavior: HitTestBehavior.opaque,
                        onTap: lit ? widget.onTrigger : null,
                        child: SizedBox(
                            height: trigH + 2,
                            child: Align(
                                alignment: Alignment.topLeft,
                                widthFactor: 1,
                                child: Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Container(
                                        height: trigH,
                                        constraints: const BoxConstraints(
                                            maxWidth: GoblinBench.maxPill),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 9),
                                        color: fxRed,
                                        // Scaled down rather than cut at the page's edge
                                        // (French at a large text size).
                                        child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  // A figure of 0 is not shown (a pump's first
                                                  // part may give only the spell bonus).
                                                  Text(
                                                      d.needMoreText ??
                                                          (d.figure > 0
                                                              ? '${widget.trigger} ${d.figureText ?? d.figure}'
                                                              : widget.trigger),
                                                      style: fightText(
                                                          14, Colors.white)),
                                                  if (d.needMoreText == null &&
                                                      d.kind !=
                                                          GoblinShotKind
                                                              .damage &&
                                                      !(d.kind ==
                                                              GoblinShotKind
                                                                  .arrows &&
                                                          d.figureText !=
                                                              null) &&
                                                      d.figure > 0) ...[
                                                    const SizedBox(width: 5),
                                                    GoblinKindMark(
                                                        kind: d.kind),
                                                    if (_bonusFits(
                                                        context, d)) ...[
                                                      const SizedBox(width: 6),
                                                      Text('+${d.spellBonus}',
                                                          style: fightText(14,
                                                              Colors.white)),
                                                      const SizedBox(width: 4),
                                                      const GoblinKindMark(
                                                          kind: GoblinShotKind
                                                              .spell),
                                                    ],
                                                  ],
                                                ]))))))))),
            // The risk: a pie and the percentage.
            Positioned(
                left: pill,
                top: riskTop,
                child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: widget.onTap,
                          child: Container(
                              key: const Key('goblin_risk'),
                              height: riskH,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                  color: fxBacking,
                                  border: Border.all(
                                      color: fxPaper.withValues(alpha: .4)),
                                  borderRadius: BorderRadius.circular(6)),
                              // Every part steps the risk up: the pie and the figure
                              // count up to it, the chip swells as a part clicks in.
                              child: AnimatedBuilder(
                                  animation: _pulse,
                                  builder: (context, child) => Transform.scale(
                                      scale: 1 +
                                          .16 *
                                              sin(pi *
                                                  _pulse.value.clamp(0, 1)),
                                      child: child),
                                  child: TweenAnimationBuilder<double>(
                                      tween: Tween(end: d.riskNow.toDouble()),
                                      duration:
                                          const Duration(milliseconds: 380),
                                      curve: Curves.easeOut,
                                      builder: (context, v, _) {
                                        final shown = v.round();
                                        return FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  GoblinRiskPie(
                                                      risk: shown,
                                                      size: widget.compact
                                                          ? 11
                                                          : 13,
                                                      atLeast:
                                                          d.parts > 0 ? 4 : 0),
                                                  const SizedBox(width: 6),
                                                  Text('$shown%',
                                                      style: fightText(
                                                          widget.compact
                                                              ? 11
                                                              : 13,
                                                          goblinRiskColour(
                                                              shown))),
                                                ]));
                                      })))),
                      if (widget.buyLabel != null) ...[
                        GestureDetector(
                            key: const Key('goblin_buy'),
                            behavior: HitTestBehavior.opaque,
                            onTap: widget.onBuy,
                            // 4 dp of room on each side to tap, and 32 dp tall: the
                            // drawn chip on top, the rest over the hero's plate
                            // (below it, never toward Trigger).
                            child: SizedBox(
                                height: 32,
                                child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 4),
                                        child: Semantics(
                                            label: widget.buyLabel,
                                            button: true,
                                            excludeSemantics: true,
                                            child: Container(
                                                height: riskH,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 6),
                                                decoration: BoxDecoration(
                                                    color: fxBacking,
                                                    border: Border.all(
                                                        color: Colors.white,
                                                        width: 1),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6)),
                                                alignment: Alignment.center,
                                                child: FittedBox(
                                                    fit: BoxFit.scaleDown,
                                                    child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Text('+1',
                                                              style: fightText(
                                                                  11, fxPaper)),
                                                          const SizedBox(
                                                              width: 3),
                                                          PixelIcon(
                                                              ItemIcons.pathFor(
                                                                  'fate_coin'),
                                                              size: 12),
                                                          const SizedBox(
                                                              width: 2),
                                                          Text(
                                                              '$goblinPartPrice',
                                                              style: fightText(
                                                                  11, fxPaper)),
                                                        ])))))))),
                      ],
                    ])),
          ],
        ]));
  }
}

class _Pip extends StatelessWidget {
  const _Pip({required this.on, required this.fresh, required this.pulse});
  final bool on, fresh;
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: pulse,
      builder: (context, _) {
        final hot = fresh && on && pulse.value > 0 && pulse.value < 1;
        return Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
                color: on ? fxPaper.withValues(alpha: .8) : fxBacking,
                border: Border.all(
                    width: 1,
                    color: hot
                        ? Colors.white
                        : on
                            ? fxOutline
                            : fxPaper.withValues(alpha: .4))));
      });
}

/// The popover and the table: a small dark card with a title and rows, the
/// lit rows picked out. A table has two small column heads ([heads]: the
/// figure's and the risk's) and a row's [GoblinBenchRow.note] under it (what
/// joins at 3, 5 and 7 parts).
class GoblinBenchCard extends StatelessWidget {
  const GoblinBenchCard(
      {super.key,
      required this.title,
      required this.rows,
      this.heads,
      this.width = 310});
  final String title;
  final List<GoblinBenchRow> rows;
  final (String, String, String)? heads;
  final double width;

  @override
  Widget build(BuildContext context) {
    final dim = fightText(11, fxPaper.withValues(alpha: .6));
    return Container(
        width: width,
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        decoration: BoxDecoration(
            color: fxShadow.withValues(alpha: .96),
            border: Border.all(color: fxPaper.withValues(alpha: .6), width: 2),
            borderRadius: BorderRadius.circular(8)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Align(
              alignment: Alignment.centerLeft,
              child: Text(title, style: fightText(16, fxPaper))),
          const SizedBox(height: 4),
          // The lines scroll when the card is taller than the room above the
          // bench (French at a large text size).
          Flexible(
              child: SingleChildScrollView(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (heads case final h?)
              Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(children: [
                    Expanded(child: Text(h.$1, style: dim)),
                    SizedBox(
                        width: 70,
                        child:
                            Text(h.$2, textAlign: TextAlign.right, style: dim)),
                    SizedBox(
                        width: 56,
                        child:
                            Text(h.$3, textAlign: TextAlign.right, style: dim)),
                  ])),
            for (final r in rows)
              _Reveal(
                  lit: r.lit && heads != null,
                  child: Container(
                      color: r.lit ? fxBlood : null,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 2),
                      child: Column(children: [
                        Row(children: [
                          if (r.value2.isEmpty) ...[
                            // Label column, then the figures and the effect lines,
                            // all left-aligned on one edge.
                            SizedBox(
                                width: 112,
                                child: Text(r.label,
                                    style: fightText(13, fxPaper))),
                            Expanded(
                                child: Text.rich(
                                    TextSpan(children: [
                                      TextSpan(text: r.value),
                                      if (r.mark != null)
                                        WidgetSpan(
                                            alignment:
                                                PlaceholderAlignment.middle,
                                            child: Padding(
                                                padding: const EdgeInsets.only(
                                                    left: 5),
                                                child: GoblinKindMark(
                                                    kind: r.mark!))),
                                    ]),
                                    style: fightText(
                                        13, r.lit ? fxWindUp : fxPaper)))
                          ] else ...[
                            Expanded(
                                child: Text(r.label,
                                    style: fightText(13, fxPaper))),
                            SizedBox(
                                width: 70,
                                child: Text(r.value,
                                    textAlign: TextAlign.right,
                                    style: fightText(
                                        13, r.lit ? fxWindUp : fxPaper))),
                            SizedBox(
                                width: 56,
                                child: Text(r.value2,
                                    textAlign: TextAlign.right,
                                    style: fightText(
                                        13, r.lit ? fxWindUp : fxPaper))),
                          ],
                        ]),
                        if (r.note.isNotEmpty)
                          Align(
                              alignment: Alignment.centerLeft,
                              child: Text('+ ${r.note}',
                                  style: fightText(11, fxAffliction))),
                      ]))),
          ])))
        ]));
  }
}

/// Shows [card] over the page, above the bench at [anchor] (global rect);
/// a tap anywhere closes it.
Future<void> showGoblinBenchCard(
        BuildContext context, Rect anchor, Widget card) =>
    showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'goblin',
        barrierColor: Colors.transparent,
        transitionDuration: const Duration(milliseconds: 120),
        pageBuilder: (ctx, _, __) {
          final size = MediaQuery.sizeOf(ctx);
          return Stack(children: [
            Positioned(
                left: anchor.left.clamp(8.0, max(8.0, size.width - 318)),
                bottom: size.height - anchor.top + 6,
                // No taller than the room above the bench (under the status
                // bar); the card's lines scroll past that.
                child: ConstrainedBox(
                    constraints: BoxConstraints(
                        maxHeight: max(
                            120.0,
                            anchor.top -
                                6 -
                                MediaQuery.paddingOf(ctx).top -
                                8)),
                    child: Material(
                        type: MaterialType.transparency, child: card))),
          ]);
        });

/// Brings the table's lit row into view when the table opens (7 parts on a
/// short phone: the row was below the fold).
class _Reveal extends StatefulWidget {
  const _Reveal({required this.lit, required this.child});
  final bool lit;
  final Widget child;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> {
  @override
  void initState() {
    super.initState();
    if (widget.lit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Scrollable.ensureVisible(context,
              alignment: .5, duration: Duration.zero);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
