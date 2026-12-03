// Heat à la carte (H2; the user's go of 3 December 2026 on UX's drawing and
// Core's sketch): after a win at Heat 2 or more with any calling, a climb may
// pick 2 or 3 of the five Heat rules instead of a ladder level. The picks
// are fixed at the start for the whole climb, like a ladder level. Its marks
// are raised by the picked rules' weights (towerCarteWeights), and its best
// floor and wins are kept per set of picks (TowerProgress.carteBest,
// carteWon); it never opens a ladder level nor pays a first-win bonus.
//
// A climb's picks live in TowerRun.heat (towerCarteBase plus a bit a rule,
// tower_tables.dart), so the rules read them through towerHeatHas.

import 'tower_progress.dart';
import 'tower_run.dart';
import 'tower_tables.dart';

/// The five Heat rules, Embers (level 1) to Ash (level 5).
enum TowerHeatRule {
  embers,
  smoke,
  flame,
  pyre,
  ash;

  /// Its Heat level (1..towerHeatMax).
  int get level => index + 1;

  /// Its marks weight à la carte.
  double get weight => towerCarteWeights[index];
}

/// The ladder level whose win opens à la carte (with any calling).
const int towerCarteOpenHeat = 2;

/// Whether [picks] make an à la carte climb (2 or 3 rules).
bool towerCarteValid(Set<TowerHeatRule> picks) =>
    picks.length >= towerCartePicksMin && picks.length <= towerCartePicksMax;

/// The TowerRun.heat of a climb picking [picks], or null when they are not
/// [towerCarteValid].
int? towerCarteHeatOf(Set<TowerHeatRule> picks) => towerCarteValid(picks)
    ? towerCarteBase +
        picks.fold<int>(0, (mask, rule) => mask | 1 << rule.index)
    : null;

/// The rules [heat] picks, Embers first; empty on the ladder.
List<TowerHeatRule> towerCartePicksOf(int heat) => [
      if (towerIsCarte(heat))
        for (final rule in TowerHeatRule.values)
          if (towerHeatHas(heat, rule.level)) rule,
    ];

/// The marks multiplier of [picks] (1 plus their weights).
double towerCarteMarksFactor(Set<TowerHeatRule> picks) =>
    1 + picks.fold<double>(0, (sum, rule) => sum + rule.weight);

/// The record key of [heat]'s picks: their ids, Embers first, joined by
/// '+' ("smoke+ash"); empty on the ladder.
String towerCarteKey(int heat) =>
    towerCartePicksOf(heat).map((rule) => rule.name).join('+');

/// Whether [progress] has opened à la carte: a win at Heat
/// [towerCarteOpenHeat] or more, any calling.
bool towerCarteOpen(TowerProgress progress) =>
    progress.heatWon >= towerCarteOpenHeat;

/// Whether [run] is an à la carte climb.
extension TowerRunCarte on TowerRun {
  bool get carte => towerIsCarte(heat);
}
