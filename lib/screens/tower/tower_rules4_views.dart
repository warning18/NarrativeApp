// Rules 4's screens: the stat choice after taking the stat-pick card, and the
// gamble card's reveal. (The cards themselves are drawn by
// towerStyledCardFor; the "No turning back" confirm is TowerPickConfirm's.)
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../widgets/fit_words_text.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/stat_pick_text.dart' show statPickPreview;
import '../../data/tower/tower_hero.dart' show TowerData, towerHeroOf;
import '../../data/tower/tower_rules4.dart'
    show towerGambleIsGood, towerStatPickStats;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_session.dart' show towerSessionOf;
import '../../data/tower/tower_tables.dart' show TowerGambleOutcome;
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/motion.dart';
import '../../theme/stitched_ink.dart' show inkDisplay, inkProse;
import '../../widgets/ability_radar.dart' show abilityAbbrevKey;
import '../../widgets/pixel_glyph.dart';
import '../../widgets/level_up_art.dart' show LevelUpStatsArea;
import 'ink/ink_palette.dart';
import 'tower_bookmarks.dart' show towerAbilitiesOf;
import 'tower_styled_card.dart';

/// The stat choice after the stat-pick card is taken: a ribbon, the radar with
/// the +1 ghosted on the stat touched, what it moves, the eight stats, then
/// Confirm (only once a stat is chosen) and Change (back to the cards).
class TowerStatChoice extends ConsumerStatefulWidget {
  const TowerStatChoice({
    super.key,
    required this.run,
    required this.data,
    required this.onConfirm,
    required this.onChange,
    this.stats,
  });

  final TowerRun run;
  final TowerData data;
  final void Function(String stat) onConfirm;
  final VoidCallback onChange;

  /// The stats offered (a clan's stat card: towerClanStatChoices); null,
  /// every stat (the Level Up's own stat pick).
  final List<String>? stats;

  @override
  ConsumerState<TowerStatChoice> createState() => _StatChoiceState();
}

class _StatChoiceState extends ConsumerState<TowerStatChoice> {
  String? _stat;

  @override
  Widget build(BuildContext context) {
    final hero = towerHeroOf(widget.run, widget.data);
    final before = towerAbilitiesOf(hero);
    final stat = _stat;
    final after = stat == null ? null : {...before, stat: before[stat]! + 1};
    final preview = stat == null
        ? null
        : statPickPreview(
            towerSessionOf(widget.run, widget.data),
            stat,
            1,
            tower: true,
            items: widget.data.items,
          );
    return ListView(
      key: const Key('tower_stat_choice'),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 20),
      children: [
        // The bookmarks hang over the top right: the ribbon starts below them.
        const SizedBox(height: 52),
        Container(
          height: 40,
          alignment: Alignment.center,
          color: inkRed,
          child: Text(
            tr(ref, 'tower_stat_choose').toUpperCase(),
            style: inkDisplay(15, inkPaper),
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 360,
          child: LevelUpStatsArea(
            before: before,
            after: after,
            label: (k) => tr(ref, abilityAbbrevKey(k)),
            dark: true,
          ),
        ),
        if (preview != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              preview.rows.isEmpty
                  ? tr(ref, 'stat_preview_no_tower_effect')
                  : [
                      for (final r in preview.rows)
                        '${tr(ref, r.labelKey)} ${r.before}${r.unit} → ${r.after}${r.unit}',
                    ].join('\n'),
              key: const Key('tower_stat_preview'),
              textAlign: TextAlign.center,
              style: inkProse(12, inkGrey, height: 1.25),
            ),
          ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final s in widget.stats ?? towerStatPickStats)
              GestureDetector(
                key: Key('tower_stat_$s'),
                onTap: () => setState(() => _stat = s),
                child: Container(
                  width: 74,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: s == stat ? inkPaper : Colors.transparent,
                    border: Border.all(
                      color: s == stat ? inkPaper : inkGrey,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${tr(ref, abilityAbbrevKey(s))} ${before[s]}',
                    style: inkProse(
                      13,
                      s == stat ? inkBlack : inkPaper,
                      height: 1.25,
                      weight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                key: const Key('tower_stat_confirm'),
                style: FilledButton.styleFrom(
                  backgroundColor: inkRed,
                  foregroundColor: inkPaper,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: stat == null ? null : () => widget.onConfirm(stat),
                child: FitWordsText(
                  stat == null
                      ? tr(ref, 'tower_confirm')
                      : tr(
                          ref,
                          'tower_stat_confirm',
                        ).replaceAll('{stat}', tr(ref, abilityAbbrevKey(stat))),
                  maxLines: 2,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(width: 10),
            TextButton(
              key: const Key('tower_change'),
              onPressed: widget.onChange,
              child: Text(
                tr(ref, 'tower_change'),
                style: inkProse(
                  14,
                  inkGold,
                  height: 1.25,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A gamble's outcome as a card: the tarot frame, Art's picture, its name and
/// its line. The good ones are paper with a gold band, the bad ones ink with a
/// red one.
Widget _towerOutcomeCard(
  WidgetRef ref,
  TowerGambleOutcome outcome, {
  Key? key,
}) {
  final good = towerGambleIsGood(outcome);
  return TowerStyledCard(
    key: key,
    style: good ? TowerCardStyle.skill : TowerCardStyle.die,
    kind: tr(ref, 'tower_kind_gamble'),
    name: tr(ref, 'tower_gamble_${outcome.name}'),
    text: tr(ref, 'tower_gamble_${outcome.name}_line'),
    hue: good ? inkGold : inkRed,
    darkBadge: !good,
    vignette: 'assets/visuals/tower_cards/gamble_${outcome.name}.png',
    // Art's 24-pixel boon star and warning in the 22-pixel badge, whole pixels.
    badge: OverflowBox(
      maxWidth: IconSize.s24,
      maxHeight: IconSize.s24,
      child: PixelGlyph(
        good ? PixelGlyphs.towerBoon : PixelGlyphs.towerWarning,
        size: IconSize.s24,
      ),
    ),
  );
}

/// The reveal after a gamble card is taken: the card's back turns over (a flip
/// of Motion.slow; reduce motion: it is simply face up) and lands on the
/// outcome card. A tap closes it.
Future<void> towerShowGambleReveal(
  BuildContext context,
  WidgetRef ref,
  TowerGambleOutcome outcome,
) {
  final reduced = MediaQuery.of(context).disableAnimations;
  const width = 216.0;
  const height = width * towerStyledCardHeight / towerStyledCardWidth;
  Widget sized(Widget card) => SizedBox(
        width: width,
        height: height,
        child: FittedBox(child: card),
      );
  final face = sized(
    _towerOutcomeCard(ref, outcome, key: const Key('tower_gamble_reveal')),
  );
  return showDialog<void>(
    context: context,
    barrierColor: inkBlack.withValues(alpha: 0.78),
    builder: (ctx) => GestureDetector(
      onTap: () => Navigator.of(ctx).pop(),
      child: Material(
        type: MaterialType.transparency,
        child: Center(
          child: reduced
              ? face
              : TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Motion.slow,
                  curve: Curves.easeInOut,
                  builder: (context, v, _) {
                    // 0 to .5 the back turns edge-on, .5 to 1 the face opens.
                    final back = v < .5;
                    final angle = back ? v * math.pi : (v - 1) * math.pi;
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(angle),
                      child: back ? sized(const TowerCardBack()) : face,
                    );
                  },
                ),
        ),
      ),
    ),
  );
}
