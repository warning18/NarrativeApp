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
