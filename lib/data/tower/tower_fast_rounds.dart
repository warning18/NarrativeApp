// The Tower's fast rounds (the F8 note's C, docs/proposals/tower-fight-taps.md;
// UX's picture, docs/proposals/tower-fight-taps/option-c-fast-rounds.png): on
// an easy floor the fight's rounds can play themselves, the hero keeping or
// rerolling as the simulator's bot does (sim_fight_party_turn's
// rerollWeakFaces: a face worth less than the die's mean is rolled again,
// the round's last roll kept), until the fight ends, the player turns it
// off, or the hero falls to half health. Its rules, here; the fight screen
// plays them (fight_fast_rounds.dart). Read-only: no rule of the fight
// changes, only who taps.

import '../sim_policy.dart' show simDieValue, simFaceValue;
import 'tower_tables.dart' show TowerFloorKind, towerHeatHas, towerHeatMax;

/// The highest Heat whose floors offer fast rounds.
const int towerFastRoundsMaxHeat = 3;

/// The share of the hero's max health fast rounds need: at or under it,
/// they are not offered, and a running one stops.
const double towerFastRoundsMinHealth = 0.5;

/// Whether a floor of [kind] at [heat] offers fast rounds (its fight's
/// FAST pill): an ordinary fight or an Elite, never a warden or a boss, at
/// Heat [towerFastRoundsMaxHeat] or less (à la carte, with neither Pyre
/// nor Ash picked). The hero's health is checked as the fight goes
/// ([towerFastRoundsStopOf]).
bool towerFastRoundsOffered(TowerFloorKind kind, int heat) =>
    kind == TowerFloorKind.fight &&
    ![
      for (var level = towerFastRoundsMaxHeat + 1;
          level <= towerHeatMax;
          level++)
        towerHeatHas(heat, level),
    ].contains(true);

/// Why fast rounds stopped and handed the fight back.
enum TowerFastStop {
  /// The hero fell to half health or under.
  hurt,

  /// The blows the foes have telegraphed could fell the hero: the player
  /// decides how to meet them.
  danger,

  /// The player turned them off.
  player,
}

/// Whether running fast rounds stop now: [TowerFastStop.hurt] when the
/// hero's health is at or under [towerFastRoundsMinHealth] of the max;
/// [TowerFastStop.danger] when the blows telegraphed at the hero
/// ([incoming], after armour and block) could fell them; null, they go on.
TowerFastStop? towerFastRoundsStopOf(int health, int maxHealth,
    {int incoming = 0}) {
  if (maxHealth <= 0 || health <= maxHealth * towerFastRoundsMinHealth) {
    return TowerFastStop.hurt;
  }
  return incoming >= health ? TowerFastStop.danger : null;
}

/// Whether fast rounds reroll the face [index] of [faces] just rolled: a
/// face worth less than the die's mean (simFaceValue, simDieValue, as the
/// bot weighs them), while [rollsLeft] allow it.
bool towerFastRerolls(
  List<Map<String, dynamic>> faces,
  int index,
  Map<String, String> assignments,
  Map<String, dynamic> skills, {
  required int rollsLeft,
  required int damage,
  bool caster = false,
  int maxHealth = 0,
}) {
  if (rollsLeft <= 0 || index < 0 || index >= faces.length) return false;
  final mean = simDieValue(faces, assignments, skills,
      damage: damage, caster: caster, maxHealth: maxHealth);
  return simFaceValue(faces, index, assignments, skills,
          damage: damage, caster: caster, maxHealth: maxHealth) <
      mean;
}
