// Armour as a fight meter (docs/proposals/armour-pool.md, the user's model
// of 6 December 2026), behind [armourMeterOn], off until the user tries it.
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

/// Off until the user has tried it in Settings.
const bool armourMeterLive = false;

/// Tests, and the player's "try the armour meter" setting (Settings, set
/// as tower_descent_try.dart sets descentOverride): true to play it, null
/// to follow [armourMeterLive].
bool? armourMeterOverride;

/// Whether a fight opened now plays the meter (a Tower climb keeps the
/// switch as it began, TowerRun.armourMeter).
bool get armourMeterOn => armourMeterOverride ?? armourMeterLive;

/// The opening fill: armour times this (S in the note). A late fight
/// lasts about 6 rounds, about 6 to 10 blows; 8 armour stops up to 8 on
/// each today, a meter of 32 about as much over the fight.
const int armourMeterFillScale = 4;

/// The block of the hero's turn times this into the meter (D in the
/// note): a Defend face of 2 raises it by 6.
const int armourMeterBlockScale = 3;

/// The meter's most, a share of max health.
const double armourMeterCapShare = .5;

/// The meter's most for a hero of [maxHealth].
int armourMeterCap(int maxHealth) =>
    max(0, (maxHealth * armourMeterCapShare).round());

/// The meter as a fight opens for a hero of [armour] (gear, people, Iron
/// Skin) and [maxHealth].
int armourMeterOpening(int armour, int maxHealth) =>
    min(armourMeterCap(maxHealth), max(0, armour) * armourMeterFillScale);

/// The meter [meter] raised by a turn's [block], for a hero of [maxHealth]:
/// never past the cap, and never lowered by it.
int armourMeterRaised(int meter, int block, int maxHealth) {
  if (block <= 0) return meter;
  return max(meter,
      min(armourMeterCap(maxHealth), meter + block * armourMeterBlockScale));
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
