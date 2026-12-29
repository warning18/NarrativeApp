// The foes' dice thrown across the arena (v2.10.184, the user's "fix both to
// match the storyboard"): each die is dropped in from the foes' side, flung
// across the board, tumbles and bounces and lands, with the player's own
// throw's plan (dice_throw.dart) and its shadows and dust (dice_ground.dart);
// a "Foe's turn" banner first; then each die turns up its face and is read
// by the party's tier. Looks only: the faces are the rules'. Reduced motion
// keeps the quiet tray (foe_die.dart's FoeDieTray).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../combat/combat_engine.dart' show TelegraphTier;
import '../combat/foe_die.dart';
import '../l10n/app_strings.dart';
import '../screens/tower/ink/ink_palette.dart';
import 'dice_ground.dart';
import 'dice_throw.dart';
import 'foe_die.dart';

class FoeDieThrow extends ConsumerStatefulWidget {
  const FoeDieThrow({
    super.key,
    required this.views,
    this.trayKeys = const {},
    this.lead = const Duration(milliseconds: 400),
    this.tumble = const Duration(milliseconds: 950),
    this.seed = 0,
    this.ambush = false,
  });

  final List<FoeDieView> views;

  /// Each die's key (by foe), so the flight to the icons can find it.
  final Map<String, GlobalKey> trayKeys;

  /// The banner alone first, then the throw lasts [tumble].
  final Duration lead, tumble;

  /// Varies the throw from one round to the next.
  final int seed;

  /// An ambush: the foes strike first, and the banner says so.
  final bool ambush;

  @override
  ConsumerState<FoeDieThrow> createState() => _FoeDieThrowState();
}

class _FoeDieThrowState extends ConsumerState<FoeDieThrow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.lead + widget.tumble,
  )..forward();
  DiceThrowPlan? _plan;
  Size? _planSize;
  int _planCount = 0;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  DiceThrowPlan _planFor(Size board, int n) {
    if (_plan != null && _planSize == board && _planCount == n) return _plan!;
    const r = 24.0;
    final seats = [
      for (var i = 0; i < n; i++)
        DiceThrowSeat(
          Offset(board.width * (i + 1) / (n + 1), board.height * .5),
          r,
        ),
    ];
    _planSize = board;
    _planCount = n;
    // Dropped in from the foes' side (above) and rolling across.
    return _plan = DiceThrowPlan.build(
      seats: seats,
      board: board,
      seed: widget.seed,
      kinds: List.filled(n, DiceThrowKind.dropRoll),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final throwing = [
      for (final v in widget.views)
        if (!v.locked && !v.gone) v,
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final board = Size(box.maxWidth, box.maxHeight);
        if (throwing.isEmpty || board.isEmpty) return const SizedBox.shrink();
        final plan = _planFor(board, throwing.length);
        final total = (widget.lead + widget.tumble).inMicroseconds;
        return AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final elapsed = _c.value * total;
            final u = ((elapsed - widget.lead.inMicroseconds) /
                    widget.tumble.inMicroseconds)
                .clamp(0.0, 1.0);
            final thrown = elapsed >= widget.lead.inMicroseconds;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: ColoredBox(color: inkBlack.withValues(alpha: .35)),
                ),
                if (thrown)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(painter: DiceGroundPainter(plan, u)),
                    ),
                  ),
                Positioned(
                  top: 8,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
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
                  ),
                ),
                if (widget.ambush)
                  const Positioned(
                    top: 52,
                    left: 0,
                    right: 0,
                    child: FoeAmbushTag(),
                  ),
                for (final (k, v) in throwing.indexed)
                  () {
                    final lift = plan.lift(k, u);
                    final pos = plan.position(k, u) - Offset(0, lift);
                    final a = plan.angles(k, u);
                    const side = 48.0;
                    final landed = u >= 1;
                    final glyph = FoeDieGlyph(
                      key: widget.trayKeys[v.enemyKey],
                      face: v.live || !landed ? null : foeLandedFaceOf(v),
                      size: side,
                    );
                    return Positioned(
                      left: pos.dx - side / 2,
                      top: pos.dy - side / 2,
                      width: side,
                      child: Opacity(
                        opacity: thrown ? 1 : 0,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Transform(
                              alignment: Alignment.center,
                              transform: a == null
                                  ? Matrix4.identity()
                                  : (Matrix4.identity()
                                    ..setEntry(3, 2, 0.002)
                                    ..rotateX(a.x)
                                    ..rotateY(a.y)
                                    ..rotateZ(a.z)),
                              child: glyph,
                            ),
                            if (v.tier == TelegraphTier.full &&
                                !v.live &&
                                landed)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                // A box of its own height: an OverflowBox in a
                                // Column got an unbounded one (a layout error on
                                // every frame of the throw).
                                child: SizedBox(
                                  height: 20,
                                  child: OverflowBox(
                                    maxWidth: 110,
                                    maxHeight: 20,
                                    child: Text(
                                      foeFaceLabel(ref, foeLandedFaceOf(v)),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(color: inkPaper),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }(),
                if (throwing.any(
                  (v) => v.tier == TelegraphTier.none && !v.live,
                ))
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 8,
                    child: Text(
                      tr(ref, 'tower_perception_dice_hint'),
                      key: const Key('foe_perception_hint'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: inkGrey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

/// "Ambush!" under the foes' banner: they strike first this fight.
class FoeAmbushTag extends ConsumerWidget {
  const FoeAmbushTag({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
        child: Container(
          key: const Key('foe_ambush_tag'),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          color: inkRed,
          child: Text(
            tr(ref, 'tower_check_ambush').toUpperCase(),
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(color: inkPaper, fontWeight: FontWeight.w800),
          ),
        ),
      );
}
