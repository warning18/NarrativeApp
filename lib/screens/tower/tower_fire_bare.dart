// The fire page, emptied (fire B, the less-is-more review the user approved,
// 2.10.521): no title bar and no rail; a floating back arrow and the floor's
// number, small, at the top left; the weather in one chip at the top right
// (a guardian's storm: its red sign and the floor in white); the four tabs
// folded behind a small bag by the hero; the hero's health just over his head,
// only when hurt. The bag and the weather wear a soft ring until first tapped.
// Layout and look only: every number comes from the run.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_sky_news.dart' show towerSkiesAhead;
import '../../data/tower/tower_tables.dart' show towerTop;
import '../../feedback/feedback_ui.dart' show FeedbackSlot;
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../widgets/pixel_glyph.dart';
import '../../providers/tutorial_provider.dart' show towerLessonsProvider;
import 'descent_words.dart' show towerKeyFor;
import '../../theme/stitched_ink.dart' show inkDisplay;
import 'ink/ink_palette.dart';
import 'tower_discovery.dart';
import 'tower_sky_view.dart' show TowerSkyChip;

/// The discovery ids of the fire's one-time hints: the ring on the bag and on
/// the weather chip goes for good at the first tap.
const String towerFireBagSeen = 'fire_bag';
const String towerFireSkySeen = 'fire_sky';

/// Whether the hint [id] still shows (not tapped yet on this save).
bool _hintOn(WidgetRef ref, String id) =>
    ref.watch(towerLessonsProvider) &&
    !ref.watch(towerDiscoveryProvider.select((d) => d.unlocked.contains(id)));

/// The fire page's top strip: the back arrow and the floor's number at the
/// left, the weather chip and the feedback button at the right.
class TowerFireTop extends ConsumerWidget {
  const TowerFireTop({
    super.key,
    required this.run,
    required this.onBack,
    required this.onSky,
  });

  final TowerRun run;

  /// Back (it leaves the climb, saved, as the title bar's button did); null
  /// while it may not (a check rolling, an ambush's banner up).
  final VoidCallback? onBack;

  /// Opens the forecast; null: no weather here (placing a skill).
  final VoidCallback? onSky;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const shade = [Shadow(color: inkBlack, blurRadius: 4)];
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 2, 4, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            key: const Key('tower_leave'),
            tooltip: tr(
              ref,
              towerKeyFor('tower_leave', descent: run.isDescent),
            ),
            onPressed: onBack,
            icon: const Icon(
              Icons.arrow_back,
              color: inkPaper,
              shadows: [Shadow(color: inkBlack, blurRadius: 4)],
            ),
          ),
          // The floor's number large, in the title's letters; "/30" small.
          if (!run.isDescent)
            Text.rich(
              key: const Key('tower_fire_floor'),
              TextSpan(
                children: [
                  TextSpan(
                    text: '${run.floor}',
                    style: inkDisplay(
                      26,
                      inkPaper,
                      height: 1,
                    ).copyWith(shadows: shade),
                  ),
                  TextSpan(
                    text: ' / $towerTop',
                    style: inkDisplay(
                      13,
                      inkGrey,
                      height: 1,
                    ).copyWith(shadows: shade),
                  ),
                ],
              ),
            ),
          // The weather takes the room left, smaller when a storm and the
          // next sky need more (a cleared floor's chip ran over, Core's test).
          Expanded(
            child: onSky == null
                ? const SizedBox.shrink()
                : Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: TowerFireSky(run: run, onTap: onSky!),
                    ),
                  ),
          ),
          const FeedbackSlot(),
        ],
      ),
    );
  }
}

/// The weather in one chip (the Descent's TowerSkyChip): the sky in force;
/// the next one and the floor it begins on, always; a guardian's storm, its
/// sign and its floor in white; in the order of the floors. A tap opens the
/// forecast, a clear sky's too.
class TowerFireSky extends ConsumerWidget {
  const TowerFireSky({super.key, required this.run, required this.onTap});

  final TowerRun run;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (towerSkiesAhead(run).isEmpty) return const SizedBox.shrink();
    void open() {
      ref
          .read(towerDiscoveryProvider.notifier)
          .reach(towerFireSkySeen, tell: false);
      onTap();
    }

    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: inkBlack.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(3),
      ),
      child: TowerSkyChip(
        run: run,
        onOpen: open,
        soon: towerTop,
        floorWord: true,
        stormColor: inkPaper,
      ),
    );
    final hint = _hintOn(ref, towerFireSkySeen);
    return Semantics(
      container: true,
      label: tr(ref, 'tower_fire_sky'),
      child: KeyedSubtree(
        key: const Key('tower_fire_sky'),
        child: Center(child: hint ? TowerHintRing(child: chip) : chip),
      ),
    );
  }
}

/// The bag by the hero: the four tabs folded behind it (a tap opens them).
class TowerFireBag extends ConsumerWidget {
  const TowerFireBag({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bag = Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: inkBlack.withValues(alpha: 0.7),
        border: Border.all(color: inkGold, width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.center,
      child: const PixelGlyph(
        PixelGlyphs.slotBag,
        size: IconSize.s16,
        color: inkGold,
      ),
    );
    final hint = _hintOn(ref, towerFireBagSeen);
    return Semantics(
      button: true,
      label: tr(ref, 'tower_fire_bag'),
      child: GestureDetector(
        key: const Key('tower_fire_bag'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          ref
              .read(towerDiscoveryProvider.notifier)
              .reach(towerFireBagSeen, tell: false);
          onTap();
        },
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(child: hint ? TowerHintRing(child: bag) : bag),
        ),
      ),
    );
  }
}

/// The hero's health over his head, only when hurt: a thin red bar and its
/// numbers ("13/29", the fact that decides rest or go) on a small dark plate,
/// so it reads on any ground.
class TowerFireHealth extends StatelessWidget {
  const TowerFireHealth({super.key, required this.now, required this.max});

  final int now, max;

  @override
  Widget build(BuildContext context) {
    final share = max <= 0 ? 0.0 : (now / max).clamp(0.0, 1.0);
    return Container(
      key: const Key('tower_fire_health'),
      padding: const EdgeInsets.fromLTRB(5, 3, 6, 3),
      decoration: BoxDecoration(
        color: inkBlack.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 6,
            // The empty part shows, its end too (the manager: the fill read
            // as less than its share on a black track).
            decoration: BoxDecoration(
              color: inkIron,
              border: Border.all(color: inkGrey, width: 1),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: share,
              heightFactor: 1,
              child: const ColoredBox(color: inkRed),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            '$now/$max',
            key: const Key('tower_fire_health_text'),
            style: inkDisplay(12, inkPaper, height: 1),
          ),
        ],
      ),
    );
  }
}

/// A soft gold ring that breathes around a control the player has not tapped
/// yet (still under Reduce Motion).
class TowerHintRing extends StatefulWidget {
  const TowerHintRing({super.key, required this.child});

  final Widget child;

  @override
  State<TowerHintRing> createState() => _TowerHintRingState();
}

class _TowerHintRingState extends State<TowerHintRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _c.value = 0.5;
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        key: const Key('tower_hint_ring'),
        animation: _c,
        builder: (context, child) => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: inkGold.withValues(alpha: 0.25 + 0.35 * _c.value),
                blurRadius: 4 + 6 * _c.value,
                spreadRadius: math.max(0, 1 + 2 * _c.value),
              ),
            ],
          ),
          child: child,
        ),
        child: widget.child,
      );
}
