import '../../widgets/tap_notice.dart' show noticeStay, noticesWaitForTap;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_rare_cards.dart' show towerFuseRecipeOf;
import '../../data/tower/tower_rewards.dart' show TowerReward;
import '../../data/tower/tower_tables.dart' show TowerRewardKind;
import '../../data/tower/tower_run.dart';
import '../../l10n/app_strings.dart';
import '../../theme/motion.dart';
import '../../theme/stitched_ink.dart' show inkDisplay;
import '../../theme/stitched_ink.dart' show InkFonts;
import 'ink/ink_palette.dart';
import 'tower_offer_view.dart' show towerStyledCardFor;
import 'tower_styled_card.dart';

/// The merge, once it is done: the two skills' real cards slide together,
/// a ring pulses where they meet, and the new skill's card stands under a
/// FUSION ribbon. A tap closes it (in the tests it also closes by itself
/// after a breath).
/// With reduced motion only the last still frame shows.
Future<void> towerShowFuseMoment(
  BuildContext context,
  WidgetRef ref,
  TowerRun run,
  TowerData data,
  String recipeId,
) {
  final recipe = towerFuseRecipeOf(recipeId, data);
  if (recipe == null) return Future.value();
  final reduced = MediaQuery.of(context).disableAnimations;
  TowerReward skill(String id) => TowerReward(TowerRewardKind.skill, id: id);
  return showDialog<void>(
    context: context,
    barrierColor: inkBlack.withValues(alpha: 0.78),
    builder: (ctx) => _FuseMoment(
      reduced: reduced,
      first: towerStyledCardFor(ref, run, data, skill(recipe.inputs[0])),
      second: towerStyledCardFor(ref, run, data, skill(recipe.inputs[1])),
      result: towerStyledCardFor(
        ref,
        run,
        data,
        skill(recipe.result),
        key: const Key('tower_fuse_result'),
      ),
      word: tr(ref, 'tower_fuse_done'),
      tap: tr(ref, 'tower_arrival_tap'),
    ),
  );
}

class _FuseMoment extends StatefulWidget {
  const _FuseMoment({
    required this.reduced,
    required this.first,
    required this.second,
    required this.result,
    required this.word,
    required this.tap,
  });

  /// "Tap to close", under the new card once it stands (2.10.551: it waits
  /// for the tap, and says so).
  final String tap;

  final bool reduced;
  final Widget first;
  final Widget second;
  final Widget result;
  final String word;

  @override
  State<_FuseMoment> createState() => _FuseMomentState();
}

class _FuseMomentState extends State<_FuseMoment>
    with SingleTickerProviderStateMixin {
  // Together (0 to .4), the ring (.3 to .7), the new card (.55 to 1), then
  // a breath held before it closes.
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Motion.slow * 4,
    value: widget.reduced ? 1 : 0,
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reduced) {
      // The new card stays until a tap (2.10.551: no timed pop-in); the
      // tests keep the old breath.
      _c.forward().then((_) async {
        final hold = noticeStay(Motion.slow * 3);
        if (hold == null) return;
        await Future<void>.delayed(hold);
        _close();
      });
    }
  }

  /// Closes the moment, only while its own route is the current one: a tap a
  /// breath before the timer starts the fade-out, and the timer must not then
  /// pop the floor screen under it.
  void _close() {
    if (!mounted) return;
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _sized(Widget card, double width) => SizedBox(
        width: width,
        height: width * towerStyledCardHeight / towerStyledCardWidth,
        child: FittedBox(child: card),
      );

  @override
  Widget build(BuildContext context) {
    const small = 140.0;
    const big = 216.0;
    return GestureDetector(
      onTap: _close,
      child: Material(
        type: MaterialType.transparency,
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = _c.value;
              final together = Curves.easeInOut.transform((t / .4).clamp(0, 1));
              final ring = ((t - .3) / .4).clamp(0.0, 1.0);
              final born = Curves.easeOutBack.transform(
                ((t - .55) / .45).clamp(0.0, 1.0),
              );
              final apart = (1 - together) * 150;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 320,
                    height: 440,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (born < 1) ...[
                          Transform.translate(
                            offset: Offset(-apart, 0),
                            child: Opacity(
                              opacity: (1 - born).clamp(0.0, 1.0),
                              child: _sized(widget.first, small),
                            ),
                          ),
                          Transform.translate(
                            offset: Offset(apart, 0),
                            child: Opacity(
                              opacity: (1 - born).clamp(0.0, 1.0),
                              child: _sized(widget.second, small),
                            ),
                          ),
                        ],
                        if (ring > 0 && ring < 1)
                          CustomPaint(
                            size: const Size(320, 320),
                            painter: _RingPainter(ring),
                          ),
                        if (born > 0)
                          Transform.scale(
                            scale: .8 + .2 * born,
                            child: Opacity(
                              opacity: born.clamp(0.0, 1.0),
                              child: _sized(widget.result, big),
                            ),
                          ),
                        if (born > .6)
                          Positioned(
                            bottom: 0,
                            child: Container(
                              key: const Key('tower_fuse_ribbon'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: inkPaper,
                                border: Border.all(color: inkBlack, width: 2),
                              ),
                              child: Text(
                                widget.word,
                                maxLines: 1,
                                style: inkDisplay(
                                  15,
                                  inkBlack,
                                ).copyWith(letterSpacing: 2),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (noticesWaitForTap && t >= 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        widget.tap,
                        key: const Key('tower_fuse_tap'),
                        style: const TextStyle(
                          fontFamily: InkFonts.prose,
                          fontSize: 12.5,
                          fontStyle: FontStyle.italic,
                          color: inkSand,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// One ring that swells from the meeting point and fades: no rays.
class _RingPainter extends CustomPainter {
  _RingPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final r = 30 + 110 * Curves.easeOut.transform(t);
    canvas.drawCircle(
      size.center(Offset.zero),
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * (1 - t) + 1
        ..color = inkGold.withValues(alpha: 1 - t),
    );
    canvas.drawCircle(
      size.center(Offset.zero),
      r * .7 + math.sin(t * math.pi) * 6,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = inkGold.withValues(alpha: .6 * (1 - t)),
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.t != t;
}
