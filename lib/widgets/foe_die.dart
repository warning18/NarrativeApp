// The foes' dice on the Tower's fight screen (version B, drawn by UX and
// approved 4 Dec 2026): a die per foe thrown into the tray at the round's
// opening ("Foe's turn"), flown to a small icon under that foe's bar, which a
// tap opens as a pop-in. What a die shows follows the party's read of the
// foe (FoeDieView strips the rest): none and target a face-down "?", category
// the move's icon, full its name and number. This file only draws; the
// views, the odds and the tiers are Core's (combat/foe_die.dart).
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../combat/combat_engine.dart' show MoveCategory, TelegraphTier;
import '../combat/dice_faces.dart' show foeSkillDisplayName;
import '../combat/foe_die.dart';
import '../l10n/app_locale.dart';
import '../l10n/app_strings.dart';
import '../screens/tower/ink/ink_palette.dart';
import 'ink_confirm.dart';
import 'foe_die_throw.dart' show FoeAmbushTag;

/// The foes' colour on their dice and icons (violet: the hero's die is red).
const Color foeDieColor = Color(0xFF6B46C1);

IconData foeCategoryIcon(MoveCategory c) => switch (c) {
      MoveCategory.attack => Icons.bolt,
      MoveCategory.healSelf => Icons.healing,
      MoveCategory.statusDebuff => Icons.sick,
      MoveCategory.guard => Icons.shield_outlined,
      MoveCategory.charge => Icons.hourglass_top,
      MoveCategory.rally => Icons.campaign,
      MoveCategory.tamper => Icons.auto_fix_off,
      MoveCategory.mirror => Icons.flip,
    };

String foeCategoryKey(MoveCategory c) => switch (c) {
      MoveCategory.attack => 'telegraph_category_attack',
      MoveCategory.healSelf => 'telegraph_category_heal',
      MoveCategory.statusDebuff => 'telegraph_category_debuff',
      MoveCategory.guard => 'telegraph_category_guard',
      MoveCategory.charge => 'telegraph_category_charge',
      MoveCategory.rally => 'telegraph_category_rally',
      MoveCategory.tamper => 'telegraph_category_tamper',
      MoveCategory.mirror => 'tamper_mirror',
    };

/// The face a [view]'s die landed on, as the read shows it; null while it
/// shows nothing (face down: none, target, a foe rolled at its own turn).
FoeDieFaceView? foeLandedFaceOf(FoeDieView view) {
  final at = view.landedFace;
  if (at == null || at < 0 || at >= view.faces.length) return null;
  return view.faces[at];
}

/// A face's words: its move's name and number at full ("Strike −4",
/// "Windup −18"), its kind at category, "?" below.
String foeFaceLabel(WidgetRef ref, FoeDieFaceView? face) {
  if (face == null || face.category == null) return '?';
  final category = face.category!;
  final kind = tr(ref, foeCategoryKey(category));
  if (face.skillId == null) return kind;
  final String name;
  if (category == MoveCategory.charge) {
    name = kind;
  } else if (face.skillId!.isEmpty) {
    name = tr(ref, 'foe_die_strike');
  } else {
    name = foeSkillDisplayName(
      face.skillId!,
      language: ref.read(appLanguageProvider),
    );
  }
  final damage = face.damage ?? 0;
  return damage > 0 ? '$name −$damage' : name;
}

/// One face of a die: a rounded square in the foes' colour, a "?" when it
/// shows nothing, its move's icon otherwise. [state]: grey and struck when
/// the charge is broken, a "zz" when stunned.
class FoeDieGlyph extends StatelessWidget {
  const FoeDieGlyph({
    super.key,
    this.face,
    this.size = 28,
    this.hot = false,
    this.broken = false,
    this.stunned = false,
    this.frozen = false,
  });

  /// What the face shows; null is face down ("?").
  final FoeDieFaceView? face;
  final double size;

  /// A wind-up: the die glows red.
  final bool hot;
  final bool broken;
  final bool stunned;

  /// A Frozen foe: the die wears a crust of ice (Art's ice_crust_24).
  final bool frozen;

  @override
  Widget build(BuildContext context) {
    final shown = face?.category;
    final fill = broken
        ? inkSlate
        : hot
            ? inkRed
            : Color.lerp(foeDieColor, inkBlack, .45)!;
    final edge = broken ? inkGrey : (hot ? inkPaper : foeDieColor);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(size * .22),
              border: Border.all(color: edge, width: 2),
            ),
            child: shown == null
                ? Text(
                    '?',
                    style: TextStyle(
                      color: inkPaper,
                      fontWeight: FontWeight.w800,
                      fontSize: size * .6,
                      height: 1,
                    ),
                  )
                : Icon(
                    foeCategoryIcon(shown),
                    size: size * .66,
                    color: broken ? inkGrey : inkPaper,
                  ),
          ),
          if (broken)
            Positioned.fill(child: CustomPaint(painter: _SlashPainter())),
          if (frozen)
            Positioned.fill(
              child: Image.asset(
                'assets/visuals/rime/ice_crust_24.png',
                key: const Key('foe_die_ice_crust'),
                fit: BoxFit.fill,
                filterQuality: FilterQuality.none,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          if (stunned)
            Positioned(
              right: -size * .18,
              top: -size * .22,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: inkGold,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'zz',
                  style: TextStyle(
                    color: inkBlack,
                    fontSize: size * .34,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SlashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) => canvas.drawLine(
        Offset(0, size.height),
        Offset(size.width, 0),
        Paint()
          ..color = inkPaper
          ..strokeWidth = 2,
      );

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// The icon under a foe's bar for the whole round: its face (the tray's die
/// shrunk), with the move's name at full. A wind-up waiting to be released is
/// a big red plate that cannot be missed. A tap opens [onTap]'s pop-in.
class FoeDieChip extends ConsumerWidget {
  const FoeDieChip({
    super.key,
    required this.view,
    this.onTap,
    this.acting = false,
    this.done = false,
    this.windUp = FoeWindUp.none,
    this.compact = false,
  });

  final FoeDieView view;
  final VoidCallback? onTap;

  /// A big hit on its way (the Tower, whatever the party reads): the
  /// [FoeWindUpChip] in the die's place.
  final FoeWindUp windUp;

  /// A narrow plate (three foes): the wind-up's sign without its words.
  final bool compact;

  /// The foe whose blow is being played (a gold ring), and a foe whose blow
  /// has landed this turn (dimmed): the foes' turn, one by one.
  final bool acting, done;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final face = foeLandedFaceOf(view);
    final theme = Theme.of(context);
    final windup = view.locked && !view.broken && face != null;
    final glyph = FoeDieGlyph(
      face: face,
      size: windup ? 34 : 26,
      hot: windup,
      broken: view.broken,
      stunned: view.stunned,
      frozen: view.frozen,
    );
    final label = view.live
        ? null
        : (view.tier == TelegraphTier.full ? foeFaceLabel(ref, face) : null);
    Widget body;
    if (windUp != FoeWindUp.none && !view.broken) {
      // At a full read the blow's number stays, as the die said it.
      final damage = view.tier == TelegraphTier.full && !view.live
          ? (face?.damage ?? 0)
          : 0;
      body = FoeWindUpChip(
        now: windUp == FoeWindUp.now,
        compact: compact,
        damage: damage > 0 ? damage : null,
        compactLabel: damage > 0 ? foeFaceLabel(ref, face) : null,
      );
    } else if (windup) {
      body = Container(
        padding: const EdgeInsets.fromLTRB(4, 3, 8, 3),
        decoration: BoxDecoration(
          color: inkBlack,
          border: Border.all(color: inkRed, width: 2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            glyph,
            const SizedBox(width: 6),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label ?? tr(ref, 'telegraph_category_charge'),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: inkRed,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    tr(ref, 'foe_die_releases'),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: inkPaper,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      body = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          glyph,
          if (label != null) ...[
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: view.broken ? inkGrey : inkPaper,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      );
    }
    return GestureDetector(
      key: Key('foe_die_chip_${view.enemyKey}'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Opacity(
        opacity: done ? 0.45 : 1,
        child: Container(
          key: acting ? Key('foe_die_acting_${view.enemyKey}') : null,
          margin: const EdgeInsets.only(right: 4, bottom: 3),
          padding: const EdgeInsets.all(2),
          decoration: acting
              ? BoxDecoration(
                  border: Border.all(color: inkGold, width: 2),
                  borderRadius: BorderRadius.circular(6),
                )
              : null,
          child: body,
        ),
      ),
    );
  }
}

/// Whether a foe's big hit is on its way: [next] (it winds up this round,
/// the blow lands on its next turn) or [now] (it holds the blow, which lands
/// this turn).
enum FoeWindUp { none, next, now }

/// A foe winding up a big hit (2.10.441, the user's pick: the hourglass of
/// the foe's die in a red frame with a "!", and "Big hit! / next turn" in
/// paper white). Shown in the Tower whatever the party reads of the foe, so
/// the hero can strike hard or guard in time. [compact]: the sign alone.
class FoeWindUpChip extends ConsumerWidget {
  const FoeWindUpChip({
    super.key,
    this.now = false,
    this.compact = false,
    this.damage,
    this.compactLabel,
  });

  final bool now;
  final bool compact;

  /// The blow, read in full: written after the title ("Big hit! −8").
  final int? damage;

  /// Beside the sign alone on a narrow plate, read in full ("Wind-up −8").
  final String? compactLabel;

  static const double _die = 30;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final sign = SizedBox(
      key: const Key('foe_windup_sign'),
      width: _die + 6,
      height: _die + 4,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: 4,
            child: Container(
              width: _die,
              height: _die,
              decoration: BoxDecoration(
                color: inkBlack,
                borderRadius: BorderRadius.circular(_die * .22),
                border: Border.all(color: inkRed, width: 2.5),
              ),
              child: Container(
                margin: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_die * .16),
                  border: Border.all(color: inkPaper, width: 1.2),
                ),
                child: Icon(
                  foeCategoryIcon(MoveCategory.charge),
                  size: _die * .6,
                  color: inkPaper,
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              width: 13,
              height: 13,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: inkPaper,
                shape: BoxShape.circle,
                border: Border.all(color: inkRed, width: 1.5),
              ),
              child: const Text(
                '!',
                style: TextStyle(
                  color: inkBlack,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (compact) {
      final label = compactLabel;
      if (label == null) return sign;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          sign,
          const SizedBox(width: 4),
          Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: theme.textTheme.labelSmall?.copyWith(
              color: inkPaper,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    }
    return Container(
      key: const Key('foe_windup_plate'),
      padding: const EdgeInsets.fromLTRB(3, 2, 8, 2),
      decoration: BoxDecoration(
        color: inkBlack,
        border: Border.all(color: inkRed, width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          sign,
          const SizedBox(width: 5),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  damage == null
                      ? tr(ref, 'foe_windup_title')
                      : '${tr(ref, 'foe_windup_title')} −$damage',
                  maxLines: 1,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: inkPaper,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                Text(
                  tr(ref, now ? 'foe_windup_now' : 'foe_windup_next'),
                  maxLines: 1,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: inkPaper,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The foes' phase in the tray: "Foe's turn" over the dice, all thrown
/// together, each landed on its face.
class FoeDieTray extends ConsumerWidget {
  const FoeDieTray({
    super.key,
    required this.views,
    this.trayKeys = const {},
    this.lead = Duration.zero,
    this.ambush = false,
    this.tumble = const Duration(milliseconds: 150),
  });

  /// How long the dice tumble before they show their faces (the dice speed
  /// divides it); reduced motion fades them in at rest instead.
  final Duration tumble;

  /// The banner alone first: the dice wait this long, then are thrown.
  final Duration lead;

  /// An ambush: the foes strike first, and the banner says so.
  final bool ambush;

  final List<FoeDieView> views;

  /// Each die's key (by foe), so the flight to the icons can find it.
  final Map<String, GlobalKey> trayKeys;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final still = MediaQuery.of(context).disableAnimations;
    final throwing = [
      for (final v in views)
        if (!v.locked && !v.gone) v,
    ];
    return ColoredBox(
      color: inkBlack.withValues(alpha: .9),
      child: Center(
        // A short board shrinks the banner and the dice to fit it.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                key: const Key('foe_turn_banner'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: inkBlack,
                  border: Border.all(color: inkPaper, width: 2),
                ),
                child: Text(
                  tr(ref, 'foe_turn_banner'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: inkPaper,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (ambush) ...[const SizedBox(height: 6), const FoeAmbushTag()],
              const SizedBox(height: 12),
              Wrap(
                spacing: 14,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  for (final v in throwing)
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: still
                              ? const Duration(milliseconds: 120)
                              : lead + tumble,
                          curve: still || lead == Duration.zero
                              ? (still ? Curves.linear : Curves.easeOut)
                              : Interval(
                                  lead.inMicroseconds /
                                      (lead + tumble).inMicroseconds,
                                  1,
                                  curve: Curves.easeOut,
                                ),
                          builder: (_, t, __) {
                            // Face down while it tumbles, up once it lands.
                            final glyph = FoeDieGlyph(
                              key: trayKeys[v.enemyKey],
                              face: v.live || t < 1 ? null : foeLandedFaceOf(v),
                              size: 56,
                            );
                            if (still) {
                              return Opacity(
                                opacity: t.clamp(0, 1),
                                child: glyph,
                              );
                            }
                            // Thrown from the edge, turning over and bouncing
                            // across the tray, then at rest.
                            final k = 1 - t;
                            return Transform.translate(
                              offset: Offset(
                                (v.enemyKey.hashCode.isEven ? 1 : -1) *
                                    40 *
                                    k *
                                    math.sin(t * math.pi * 3),
                                -36 * k * math.sin(t * math.pi * 4).abs(),
                              ),
                              child: Transform.rotate(
                                angle: k * math.pi * 5,
                                child: glyph,
                              ),
                            );
                          },
                        ),
                        if (v.tier == TelegraphTier.full && !v.live)
                          // Read when it lands, not before.
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: still
                                ? const Duration(milliseconds: 120)
                                : tumble,
                            builder: (_, t, __) => Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Opacity(
                                opacity: t < 1 ? 0 : 1,
                                child: Text(
                                  foeFaceLabel(ref, foeLandedFaceOf(v)),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: inkPaper,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
              // Dice the party cannot read at all: what lets it.
              if (throwing.any((v) => v.tier == TelegraphTier.none && !v.live))
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    tr(ref, 'tower_perception_dice_hint'),
                    key: const Key('foe_perception_hint'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: inkGrey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The pop-in of a foe's die: the move, its damage, element, target and the
/// die's faces, filled as far as the party's read goes; "?" for the rest.
Future<void> showFoeDieDetail(
  BuildContext context,
  WidgetRef ref, {
  required FoeDieView view,
  required String foeName,
  required String? Function(String id) targetName,
  FoeWindUp windUp = FoeWindUp.none,
}) {
  final face = foeLandedFaceOf(view);
  final full = view.tier == TelegraphTier.full && !view.live;
  final kind = (view.tier == TelegraphTier.category || full) && !view.live;
  final hasTarget = view.tier != TelegraphTier.none && !view.live;
  String q(String? v) => v ?? '?';
  final damage = full && face?.damage != null
      ? (face!.damage! > 0
          ? tr(
              ref,
              'foe_die_before_weaken',
            ).replaceAll('{n}', '${face.damage}')
          : '—')
      : '?';
  final element =
      full ? ((face?.element ?? '').isEmpty ? '—' : face!.element!) : '?';
  final target =
      hasTarget && view.targetId != null ? q(targetName(view.targetId!)) : '?';
  final move = kind && face?.category != null
      ? tr(ref, foeCategoryKey(face!.category!))
      : '?';
  final winding = windUp != FoeWindUp.none && !view.broken;
  final title = winding
      ? '$foeName · ${tr(ref, 'foe_windup_title')}'
      : '$foeName · ${full ? foeFaceLabel(ref, face) : kind ? foeFaceLabel(ref, face) : '?'}';
  Widget row(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 84,
              child: Text(
                k,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: inkGrey),
              ),
            ),
            Expanded(child: Text(v)),
          ],
        ),
      );
  // The die's faces: grouped by move, with their counts (full), by kind
  // (category), or three "?" below.
  final groups = <String, ({FoeDieFaceView face, int n})>{};
  if (kind) {
    for (final f in view.faces) {
      final k = full ? '${f.skillId}|${f.category}' : '${f.category}';
      final old = groups[k];
      groups[k] = (face: f, n: (old?.n ?? 0) + 1);
    }
  }
  final facesRow = Wrap(
    spacing: 10,
    runSpacing: 6,
    children: [
      if (!kind)
        for (var i = 0; i < 3; i++) const FoeDieGlyph(size: 24)
      else
        for (final g in groups.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FoeDieGlyph(face: g.face, size: 24),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  '${g.n} × ${foeFaceLabel(ref, full ? g.face : FoeDieFaceView(category: g.face.category))}',
                ),
              ),
            ],
          ),
    ],
  );
  return showInkChoice<void>(
    context,
    dialogKey: Key('foe_die_detail_${view.enemyKey}'),
    title: title,
    back: tr(ref, 'foe_die_close'),
    choices: const [],
    content: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (winding)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              tr(
                ref,
                windUp == FoeWindUp.now
                    ? 'foe_windup_line_now'
                    : 'foe_windup_line',
              ),
              key: Key('foe_windup_line_${view.enemyKey}'),
            ),
          ),
        row(tr(ref, 'foe_die_damage'), damage),
        row(tr(ref, 'foe_die_element'), element),
        row(tr(ref, 'foe_die_target'), target),
        row(tr(ref, 'foe_die_move'), move),
        if (view.next != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              tr(
                ref,
                'foe_die_then',
              ).replaceAll('{move}', foeFaceLabel(ref, view.next)),
              key: Key('foe_die_then_${view.enemyKey}'),
              style: const TextStyle(
                color: inkGold,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        const SizedBox(height: 6),
        Text(
          tr(ref, 'foe_die_faces'),
          style:
              Theme.of(context).textTheme.bodySmall?.copyWith(color: inkGrey),
        ),
        const SizedBox(height: 4),
        facesRow,
        if (view.tier == TelegraphTier.none && !view.live)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              tr(ref, 'tower_perception_dice_hint'),
              key: Key('foe_die_perception_hint_${view.enemyKey}'),
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: inkGold, fontStyle: FontStyle.italic),
            ),
          ),
      ],
    ),
  );
}
