import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_tables.dart' show towerOathStep;
import '../../l10n/app_strings.dart';
import 'ink/ink_palette.dart';

/// The one place that says what a clan's line on a card or a panel reads
/// (v2.10.447, UX): before any oath is sworn the line is the OATH's way
/// ("Serment 2/4", on a card with four pips); once one is sworn it is the
/// clan's skill rank ("Estime 3/6"). Never both on one screen. To change how
/// the line reads, change this file.
bool towerOathSworn(TowerRun run) => run.clanIds.isNotEmpty;

/// "Serment 2/4": [n] of the oath's [max].
String towerOathLabel(WidgetRef ref, int n, int max) =>
    tr(ref, 'tower_oath_progress')
        .replaceAll('{n}', '$n')
        .replaceAll('{max}', '$max');

/// "Estime 3/6": a clan's skill rank.
String towerRankLabel(WidgetRef ref, int n, int max) =>
    tr(ref, 'tower_standing_line')
        .replaceAll('{n}', '$n')
        .replaceAll('{max}', '$max');

/// The line about [clan] for [run]: the oath's way before the oath, the rank
/// after it.
String towerClanLine(WidgetRef ref, TowerRun run, TowerData data, String clan) {
  if (towerOathSworn(run)) {
    return towerRankLabel(
        ref, towerStandingOf(run, data)[clan] ?? 0, towerOathStep);
  }
  return towerOathLabel(
      ref, towerOathStandingOf(run, data)[clan] ?? 0, towerOathStepOf(run));
}

/// The pips of a gift card of [clan]: [now] filled, [gain] lit (what this
/// gift adds, at most two and never past the oath), out of [max]; null once
/// an oath is sworn (the card then says the rank).
({int now, int gain, int max})? towerOathPipsFor(
    TowerRun run, TowerData data, String clan) {
  if (towerOathSworn(run)) return null;
  final max = towerOathStepOf(run);
  final now = (towerOathStandingOf(run, data)[clan] ?? 0).clamp(0, max);
  return (now: now, gain: (max - now).clamp(0, 2), max: max);
}

/// "Serment" and four pips: the word, then the pips (paper for the progress, gold for
/// what the gift adds, an outline for the rest).
class TowerOathPips extends StatelessWidget {
  const TowerOathPips({
    super.key,
    required this.word,
    required this.now,
    required this.gain,
    required this.max,
    required this.color,
  });

  final String word;
  final int now, gain, max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // A size down rather than past the card's edge when room is short.
    return FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          key: const Key('tower_oath_pips'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(word, style: TextStyle(fontSize: 8, color: color)),
            const SizedBox(width: 4),
            for (var i = 0; i < max; i++)
              Container(
                key: Key('tower_oath_pip_$i'),
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(right: 2),
                // What the card adds reads as new, not as won: a gold outline
                // round a hollow, and "+2" after the pips (2.10.520: two lit
                // pips beside "Serment 0/6" read as a contradiction).
                decoration: BoxDecoration(
                    color: i < now ? color : Colors.transparent,
                    border: Border.all(
                        color: i < now
                            ? color
                            : i < now + gain
                                ? inkGold
                                : color.withValues(alpha: .5),
                        width: i >= now && i < now + gain ? 1.5 : 1)),
              ),
            if (gain > 0)
              Text('+$gain',
                  key: const Key('tower_oath_gain'),
                  style: const TextStyle(
                      fontSize: 8,
                      color: inkGold,
                      fontWeight: FontWeight.w800)),
          ],
        ));
  }
}
