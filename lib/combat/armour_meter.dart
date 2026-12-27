// Armour as a fight meter (docs/proposals/armour-pool.md, the user's model
// of 6 December 2026), behind [armourMeterOn] (the Tower, on since
// v2.10.260) and [armourMeterStoryOn] (story fights, off).
//
// With it, a hero's armour is no longer cut from every foe blow:
// - as each fight opens, the meter fills from the hero's armour (its
//   people's base, every piece of gear, an armed Iron Skin; not the
//   elemental resists, which stay a cut on each blow of their element):
//   [armourMeterOpening], that armour times [armourMeterFillScale];
// - in the fight, the block of the hero's turn (a Defend face, a guard
//   skill, a block spell, a sign's shield) adds to it, times
//   [armourMeterBlockScale] ([armourMeterRaised]);
// - every foe blow that reaches the hero drains it first, after a parry and
//   before the Perception half-block ([armourMeterSoak]);
// - it carries from round to round, up to [armourMeterCap], and is gone
//   when the fight ends.
//
// Pure rules; the fight screen and the playthrough simulator play them.
// The numbers are PR 3's to tune (the Tower sweep).

import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;

/// In the Tower: on for everyone since v2.10.260 (the user's go).
const bool armourMeterLive = true;

/// In story fights: off (the user's choice of 8 December 2026). The meter's
/// numbers were tuned on the Tower sweep; turned on in the story it made the
/// bosses about 15 to 23 points kinder (boss_balance_test) and the clash
/// rules no longer a net plus (clash_balance_test). On once the story is
/// re-tuned for it.
const bool armourMeterStoryLive = false;

/// Tests, and the player's "Try the armour meter" setting
/// (screens/tower/tower_armour_try.dart): true plays it in every fight,
/// false in none, null follows [armourMeterLive] and [armourMeterStoryLive].
bool? armourMeterOverride;

/// Whether a Tower climb begun now plays the meter (the climb keeps the
/// switch as it began, TowerRun.armourMeter).
bool get armourMeterOn => armourMeterOverride ?? armourMeterLive;

/// Whether a story fight (or the playthrough simulator's) opened now plays
/// the meter.
bool get armourMeterStoryOn => armourMeterOverride ?? armourMeterStoryLive;

/// The opening fill: armour times this (S in the note). A late fight
/// lasts about 6 rounds, about 6 to 10 blows; 8 armour stops up to 8 on
/// each today, a meter of 32 about as much over the fight. v2.10.239 (the
/// unified armour, one rule for every calling): 2 (was 4), with the flat
/// cut, the heals' and the mana's shares below.
const int armourMeterFillScale = 2;

/// The share of the armour that still cuts every foe blow, on top of the
/// meter (the user's unified rule, PR 3): .78 since v2.10.239 (was 0, the
/// meter alone).
const double armourMeterFlatShare = .78;

/// The share of each heal that also goes into the meter (PR 3): .75 since
/// v2.10.239 (was 0, none).
const double armourMeterHealShare = .75;

/// The share of each Mana face's mana that also goes into the meter (a
/// ward; PR 3): 1.5 since v2.10.239 (was 0, none).
const double armourMeterManaShare = 1.5;

/// The sweep's tuning (qa_tower_sweep_test's TOWER_SWEEP_ARMOUR_TUNE), in
/// place of the constants.
@visibleForTesting
({
  int fill,
  int block,
  double cap,
  double flat,
  double heal,
  double mana
})? armourMeterTuning;

int get _fill => armourMeterTuning?.fill ?? armourMeterFillScale;
int get _blockScale => armourMeterTuning?.block ?? armourMeterBlockScale;
double get _capShare => armourMeterTuning?.cap ?? armourMeterCapShare;
double get _flatShare => armourMeterTuning?.flat ?? armourMeterFlatShare;
double get _healShare => armourMeterTuning?.heal ?? armourMeterHealShare;
double get _manaShare => armourMeterTuning?.mana ?? armourMeterManaShare;

/// What a Mana face's [mana] adds to the meter.
int armourMeterFromMana(int mana) => (max(0, mana) * _manaShare).floor();

/// What [armour] still cuts from every foe blow with the meter.
int armourMeterFlatCut(int armour) => (max(0, armour) * _flatShare).floor();

/// The meter [meter] with [gain] added (heals, a Mana face), up to the cap
/// of [maxHealth]; never lowered (a meter past the cap is kept). The fight
/// screen's Confirm and its preview of the foes' blows both add this way,
/// so the bar's read before Confirm is the round's.
int armourMeterGained(int meter, int gain, int maxHealth, {int? cap}) =>
    gain <= 0
        ? meter
        : max(meter, min(cap ?? armourMeterCap(maxHealth), meter + gain));

/// What a heal of [healed] adds to the meter.
int armourMeterFromHeal(int healed) => (max(0, healed) * _healShare).floor();

/// The block of the hero's turn times this into the meter (D in the
/// note): a Defend face of 2 raises it by 2 (1 since v2.10.239, was 3:
/// the flat cut takes the rest).
const int armourMeterBlockScale = 1;

/// The meter's most, a share of max health.
const double armourMeterCapShare = .5;

/// The meter's most for a hero of [maxHealth].
int armourMeterCap(int maxHealth) => max(0, (maxHealth * _capShare).round());

/// The meter as a fight opens for a hero of [armour] (gear, people, Iron
/// Skin) and [maxHealth].
int armourMeterOpening(int armour, int maxHealth) =>
    min(armourMeterCap(maxHealth), max(0, armour) * _fill);

/// The meter [meter] raised by a turn's [block], for a hero of [maxHealth]:
/// never past the cap, and never lowered by it.
int armourMeterRaised(int meter, int block, int maxHealth, {int? cap}) {
  if (block <= 0) return meter;
  return max(
    meter,
    min(cap ?? armourMeterCap(maxHealth), meter + block * _blockScale),
  );
}

/// A blow of [damage] met by the meter [meter]: what gets through, and the
/// meter left.
({int damage, int meter}) armourMeterSoak(int damage, int meter) {
  if (damage <= 0 || meter <= 0) return (damage: max(0, damage), meter: meter);
  final soaked = min(meter, damage);
  return (damage: damage - soaked, meter: meter - soaked);
}

// --- The fight styles with the meter (PR 2, docs/proposals/armour-pool.md,
// the user's "warrior twists as a set") -------------------------------------
//
// - Fury (every warrior): a blow the meter stops whole adds 1 Fury.
// - Briar Guard: [briarMeterRegen] armour back at the start of each of its
//   turns, up to the meter it opened with.
// - Standfast: no single blow drains more than half the meter
//   ([standfastSoak]).
// - Berserker: a Pain strike's cost comes off the meter first, then life
//   ([painFromMeter]).
// - Lantern Vanguard: the heavy blow adds [vanguardMeterShare] of its damage
//   to the meter.
// - Long Vigil (cleric): [longVigilMeterPerRound] armour each round while
//   above half health.
// - Glacial Ward (mage): its block counts double into the meter.
// - The ranger's Verdict: a Defend face dealt as the Verdict counts double.
// - Bastion Slam (damage from armour) reads the meter as it stands.

/// The Briar Guard's armour back at the start of each of its turns.
const int briarMeterRegen = 2;

/// [meter] after the Briar Guard's turn opens: [briarMeterRegen] back, up
/// to [opening] (never lowered).
int briarMeterRegained(int meter, int opening) =>
    meter >= opening ? meter : min(opening, meter + briarMeterRegen);

/// A blow of [damage] on the Standfast's [meter]: the meter soaks what it
/// can, but loses at most half of itself (rounded up) to one blow.
({int damage, int meter}) standfastSoak(int damage, int meter) {
  if (damage <= 0 || meter <= 0) return (damage: max(0, damage), meter: meter);
  final soaked = min(meter, damage);
  final drained = min(soaked, (meter + 1) ~/ 2);
  return (damage: damage - soaked, meter: meter - drained);
}

/// A Pain strike's [cost] paid by the Berserker: from [meter] first, the
/// rest from life.
({int life, int meter}) painFromMeter(int cost, int meter) {
  final fromMeter = min(max(0, cost), max(0, meter));
  return (life: max(0, cost) - fromMeter, meter: meter - fromMeter);
}

/// The share of the Lantern Vanguard's heavy blow that goes into the meter.
const double vanguardMeterShare = .25;

/// The Long Vigil's armour each round above half health.
const int longVigilMeterPerRound = 1;

/// The skill whose block counts double into the meter (the mage's ward).
const String glacialWardSkillId = 'mage_glacial_ward';
