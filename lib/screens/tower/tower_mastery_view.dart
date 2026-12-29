// Calling mastery on screen (v2.10.157, the user's go of 4 December 2026, the
// pictures in docs/ux-shots/round-mastery/): the end screen's mastery card
// (points earned, the bar, a rank-up seal, the title, what the rank opens),
// and the hero choice's rank strip, sidegrade die row and weapon-accent mark.
// Core's rules (tower_mastery.dart) and Narrative's words only; the points
// are always counted, the rewards (die, epithet, look) wait for the switch.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_mastery.dart';
import '../../data/tower/tower_progress.dart';
import '../../data/tower/tower_run.dart';
import '../../gamedata/db_schema.dart';
import '../../l10n/app_strings.dart';
import '../../providers/game_db_providers.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../widgets/pixel_glyph.dart';
import 'ink/ink_palette.dart';
import 'tower_end_style.dart';
import '../../data/tower/tower_calling_name.dart';

/// The rank's title, in the reader's language ('' for rank 0).
String towerMasteryTitle(WidgetRef ref, String calling, int rank) =>
    rank < 1 ? '' : tr(ref, 'tower_mastery_title_${calling}_$rank');

/// The calling's name as the Tower says it (tower_calling_name.dart).
String _calling(WidgetRef ref, String id) => towerCallingNameIn(
      ref.watch(localizedDbProvider(professionsSchema)).value ?? const {},
      id,
    );

String _people(WidgetRef ref, String id) {
  final row = (ref.watch(localizedDbProvider(racesSchema)).value ??
      const {})[id] as Map?;
  return '${row?['raceName'] ?? id}';
}

/// The bar of one rank's span: [before] (slate) and what was just earned
/// (gold) up to [after], between the rank's own points and the next's.
class TowerMasteryBar extends StatelessWidget {
  const TowerMasteryBar({
    super.key,
    required this.before,
    required this.after,
    this.light = false,
    this.rankSpan,
  });

  final int before, after;

  /// The rank span (its own points, the next rank's) the bar draws: the span
  /// of [after]'s rank when null.
  final (int, int)? rankSpan;

  /// On paper (the end screen) rather than on the night.
  final bool light;

  @override
  Widget build(BuildContext context) {
    final rank = towerMasteryRankOf(after);
    final lo = rankSpan?.$1 ?? (rank > 0 ? towerMasteryRanks[rank - 1] : 0);
    final hi = rankSpan?.$2 ??
        (rank < towerMasteryRanks.length ? towerMasteryRanks[rank] : lo);
    final span = (hi - lo).clamp(1, 1 << 30);
    double part(int v) => ((v - lo) / span).clamp(0.0, 1.0);
    final old = part(before);
    final now = rankSpan == null && rank >= towerMasteryRanks.length
        ? 1.0
        : part(after);
    return LayoutBuilder(
      builder: (context, box) => Container(
        height: 14,
        width: box.maxWidth,
        decoration: BoxDecoration(
          color: light ? const Color(0xFFC8C6BE) : inkSlate,
          border: Border.all(color: light ? inkOnPaper : inkIron, width: 1),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: box.maxWidth * now,
              child: const ColoredBox(color: inkGold),
            ),
            if (old > 0 && old < now)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: box.maxWidth * old,
                child: ColoredBox(
                  color: light ? inkIron : const Color(0xFF8A6F2E),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The text under a bar: "have / need" toward the next rank, or the top.
String towerMasteryNextText(WidgetRef ref, int points) {
  final next = towerMasteryToNextOf(points);
  if (next == null) return tr(ref, 'tower_mastery_top');
  final rank = towerMasteryRankOf(points);
  return tr(ref, 'tower_mastery_next')
      .replaceAll('{n}', '${rank + 1}')
      .replaceAll('{have}', '$points')
      .replaceAll('{need}', '${towerMasteryRanks[rank]}');
}

/// The end screen's card: the calling's points this climb, the bar, the
/// rank-up seal, the title and what the new rank opens.
class TowerMasteryEndCard extends ConsumerWidget {
  const TowerMasteryEndCard({
    super.key,
    required this.run,
    required this.progress,
  });

  final TowerRun run;
  final TowerProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calling = run.professionId;
    final earned = towerMasteryPointsOf(run);
    final after = progress.masteryOf(calling);
    final before = (after - earned).clamp(0, after);
    final rankBefore = towerMasteryRankOf(before);
    final rank = towerMasteryRankOf(after);
    final up = rank > rankBefore;
    final on = run.mastery;
    final paper = towerEndText(context);
    final callingName = _calling(ref, calling);
    final title = towerMasteryTitle(ref, calling, rank);
    return TowerEndSlab(
      key: const Key('tower_mastery_card'),
      title: tr(ref, 'tower_mastery_tab').replaceAll('{calling}', callingName),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The hero's name, with the epithet under it from rank 3.
          Text(
            '${_people(ref, run.raceId)} $callingName',
            style: paper.titleLarge?.copyWith(fontFamily: InkFonts.display),
          ),
          if (on && rank >= 3)
            Text(
              tr(ref, 'tower_mastery_epithet_$calling'),
              key: const Key('tower_mastery_epithet'),
              style: paper.titleSmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: inkRed,
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Flexible(
                child: Container(
                  color: inkRedDeep,
                  padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
                  child: Text(
                    tr(
                      ref,
                      earned == 1
                          ? 'tower_mastery_earned_one'
                          : 'tower_mastery_earned',
                    ).replaceAll('{n}', '$earned'),
                    key: const Key('tower_mastery_earned'),
                    style: paper.titleMedium?.copyWith(color: inkPaper),
                  ),
                ),
              ),
              if (up) ...[
                const SizedBox(width: 10),
                Container(
                  key: const Key('tower_mastery_seal'),
                  padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
                  decoration: BoxDecoration(
                    color: inkGold,
                    border: Border.all(color: inkBlack, width: 2),
                  ),
                  child: Text(
                    tr(ref, 'tower_mastery_seal').replaceAll('{n}', '$rank'),
                    style: paper.titleSmall?.copyWith(
                      color: inkBlack,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          // A rank just reached: the span that was crossed, full; else the
          // span of the rank held, what came before and what was earned.
          TowerMasteryBar(
            key: const Key('tower_mastery_bar'),
            before: up ? 0 : before,
            after: up ? towerMasteryRanks[rank - 1] : after,
            rankSpan: up
                ? (
                    rank >= 2 ? towerMasteryRanks[rank - 2] : 0,
                    towerMasteryRanks[rank - 1],
                  )
                : null,
            light: false,
          ),
          const SizedBox(height: 4),
          Text(towerMasteryNextText(ref, after), style: paper.bodySmall),
          if (rank >= 1) ...[
            const SizedBox(height: 8),
            Text(
              tr(ref, 'tower_mastery_rank_line')
                  .replaceAll('{calling}', callingName)
                  .replaceAll('{title}', title),
              key: const Key('tower_mastery_title'),
              style: paper.titleMedium?.copyWith(
                fontFamily: InkFonts.display,
                color: inkRed,
              ),
            ),
          ],
          // What a rank just reached opens (the switch decides).
          if (on &&
              up &&
              rank >= towerMasteryDieRank &&
              rankBefore < towerMasteryDieRank)
            _OpenLine(
              key: const Key('tower_mastery_opens_die'),
              text: tr(
                ref,
                'tower_mastery_die_won',
              ).replaceAll('{name}', tr(ref, 'tower_mastery_die_$calling')),
            ),
          if (on && up && rank >= 4 && rankBefore < 4)
            _OpenLine(
              key: const Key('tower_mastery_opens_look'),
              text: tr(ref, 'tower_mastery_look_unlocked'),
            ),
        ],
      ),
    );
  }
}

class _OpenLine extends StatelessWidget {
  const _OpenLine({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: inkPaper, fontStyle: FontStyle.italic),
        ),
      );
}

/// The hero choice's rank strip under a calling's card: its rank and title,
/// the bar to the next rank and how far it is.
class TowerMasteryStrip extends ConsumerWidget {
  const TowerMasteryStrip({
    super.key,
    required this.calling,
    required this.points,
  });

  final String calling;
  final int points;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Nothing earned yet: no strip ("No rank yet" and an empty bar filled
    // the room the calling's card gave back; the manager's call, 548).
    if (points <= 0) return const SizedBox.shrink();
    final rank = towerMasteryRankOf(points);
    final theme = Theme.of(context);
    return Container(
      key: Key('tower_mastery_strip_$calling'),
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        color: inkDark.withValues(alpha: 0.6),
        border: Border.all(color: inkIron),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rank < 1
                ? tr(ref, 'tower_mastery_strip_none')
                : tr(ref, 'tower_mastery_strip')
                    .replaceAll('{n}', '$rank')
                    .replaceAll(
                      '{title}',
                      towerMasteryTitle(ref, calling, rank),
                    ),
            style: theme.textTheme.labelLarge?.copyWith(
              color: inkGold,
              fontFamily: InkFonts.system,
            ),
          ),
          const SizedBox(height: 6),
          TowerMasteryBar(before: points, after: points),
          const SizedBox(height: 4),
          Text(
            towerMasteryNextText(ref, points),
            style: theme.textTheme.bodySmall?.copyWith(color: inkGrey),
          ),
        ],
      ),
    );
  }
}

/// The "Starting die" row: the calling's sidegrade die (its name and line,
/// in the bag from the first floor) once rank 2 is reached, else locked.
class TowerMasteryDieRow extends ConsumerWidget {
  const TowerMasteryDieRow({
    super.key,
    required this.calling,
    required this.points,
  });

  final String calling;
  final int points;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Nothing earned yet: no locked die either, as no strip (548); the row
    // comes with the first point.
    if (points <= 0) return const SizedBox.shrink();
    final open = towerMasteryRankOf(points) >= towerMasteryDieRank;
    final theme = Theme.of(context);
    return Container(
      key: Key('tower_mastery_die_$calling'),
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        color: inkDark.withValues(alpha: 0.6),
        border: Border.all(color: open ? inkGold : inkIron),
      ),
      child: Row(
        children: [
          Opacity(
            opacity: open ? 1 : 0.4,
            child: const PixelGlyph(
              PixelGlyphs.towerDiceFallback,
              size: IconSize.s32,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(ref, 'tower_mastery_die_heading').toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(color: inkGrey),
                ),
                if (open) ...[
                  Text(
                    tr(ref, 'tower_mastery_die_$calling'),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: inkPaper,
                      fontFamily: InkFonts.system,
                    ),
                  ),
                  Text(
                    tr(ref, 'tower_mastery_die_${calling}_line'),
                    style: theme.textTheme.bodySmall?.copyWith(color: inkGrey),
                  ),
                  Text(
                    tr(ref, 'tower_mastery_die_in_bag'),
                    style: theme.textTheme.bodySmall?.copyWith(color: inkGold),
                  ),
                ] else
                  Row(
                    children: [
                      const PixelGlyph(PixelGlyphs.lock, size: IconSize.s16),
                      const SizedBox(width: 4),
                      Text(
                        tr(ref, 'tower_mastery_die_locked')
                            .replaceAll('{n}', '$towerMasteryDieRank')
                            .replaceAll(
                              '{pts}',
                              '${towerMasteryRanks[towerMasteryDieRank - 1]}',
                            ),
                        key: const Key('tower_mastery_die_locked'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: inkGold,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rank 4's look: the weapon accent. A mark on the doll's stage: gold when
/// it is yours, a padlock with what it needs when it is not.
String towerMasteryAccentText(WidgetRef ref, int points) {
  final need = towerMasteryRanks[3];
  return towerMasteryRankOf(points) >= 4
      ? tr(ref, 'tower_mastery_look_open')
      : tr(
          ref,
          'tower_mastery_look_locked',
        ).replaceAll('{n}', '4').replaceAll('{pts}', '$need');
}
