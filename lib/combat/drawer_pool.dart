// The Drawer's pool (professions v2, docs/proposals/professions-v2.md §1):
// the mage, as a Drawer, steers the level of its mana pool. A die landing on
// a Mana face pours into the pool at once (on the roll or any reroll), and
// the pool's level itself does something:
// - Dry (0 or 1): a spell may be paid with life (drawerLifePerMana a mana),
//   and a spell cast dry is wild: ×drawerWildPower, a random foe, its
//   element shifted one step.
// - Steady: plain casting.
// - Brim (exactly full): a perfect line; the next spell is free and a sure
//   crit.
// - Overflow (past full): each point over is spill, aimed before the round
//   is confirmed (a foe, one of the Drawer's own faces turned to Mana for the
//   next roll, or a foe's next intent die blanked); spill left unaimed
//   backlashes, drawerBacklashPerSpill health a point.
// Each people bends the pool (the Drawer column of §6): no people is at home
// in drawing (the Open Hand's craft).
//
// A sketch: pure rules, every state behind its own switch, all off. Nothing
// in the fight or the simulator reads it yet.

import 'package:flutter/foundation.dart' show visibleForTesting;

/// Whether the Drawer's pool rules play at all.
const bool drawerLive = false;
@visibleForTesting
bool? drawerOverride;
bool get drawerOn => drawerOverride ?? drawerLive;

/// Each state's own switch (the sweep turns them on one by one).
@visibleForTesting
bool? drawerDryOverride, drawerBrimOverride, drawerSpillOverride;
bool get drawerDryOn => drawerOn && (drawerDryOverride ?? true);
bool get drawerBrimOn => drawerOn && (drawerBrimOverride ?? true);
bool get drawerSpillOn => drawerOn && (drawerSpillOverride ?? true);

/// The pool's level a Drawer counts as dry at or under.
const int drawerDryLevel = 1;

/// The health a mana costs when a dry Drawer draws from life.
const int drawerLifePerMana = 2;

/// A wild spell's power.
const double drawerWildPower = 1.5;

/// The damage a point of spill deals to the foe it is aimed at, and the
/// health a point left unaimed costs the Drawer.
const int drawerSpillDamagePerPoint = 2;
const int drawerBacklashPerSpill = 1;

/// The voidkin's torn pool: every this many points past full tear one
/// random effect.
const int drawerTearEvery = 3;

/// The elements a wild spell shifts through, in order (Fire becomes Ice,
/// and so on; an element outside the ring stays).
const List<String> drawerElementRing = [
  'Fire',
  'Ice',
  'Electricity',
  'Earth',
  'Water',
  'Wind',
];

/// The pool's states.
enum DrawerState { dry, steady, brim, overflow }

/// The state of a pool of [mana] out of [maxMana] for a Drawer of [raceId]:
/// the elf's fine line counts one below full as the brim too.
DrawerState drawerStateOf(int mana, int maxMana, {String raceId = ''}) {
  if (mana > maxMana) return DrawerState.overflow;
  if (mana == maxMana || (raceId == 'elf' && mana == maxMana - 1)) {
    return DrawerState.brim;
  }
  if (mana <= drawerDryLevel) return DrawerState.dry;
  return DrawerState.steady;
}

/// A pool after [gained] mana poured in: its level (it may pass full) and
/// the spill, the points over full. The voidkin's pool has no top: no spill,
/// but [tears] random effects, one every [drawerTearEvery] points past full.
class DrawerPour {
  const DrawerPour(this.mana, {this.spill = 0, this.tears = 0});
  final int mana;
  final int spill;
  final int tears;
}

DrawerPour drawerPour(int mana, int gained, int maxMana,
    {String raceId = '', int tornBefore = 0}) {
  final next = mana + gained;
  if (raceId == 'voidkin') {
    final past = next > maxMana ? next - maxMana : 0;
    return DrawerPour(next,
        tears: past ~/ drawerTearEvery - tornBefore ~/ drawerTearEvery);
  }
  return DrawerPour(next, spill: next > maxMana ? next - maxMana : 0);
}

/// What casting a spell of [cost] from a pool of [mana] (of [maxMana])
/// takes and gives.
class DrawerCast {
  const DrawerCast({
    required this.mana,
    this.life = 0,
    this.armour = 0,
    this.power = 1.0,
    this.crit = false,
    this.wild = false,
  });

  /// The mana paid from the pool.
  final int mana;

  /// The health (or, for a dwarf, the armour) paid for the mana short.
  final int life;
  final int armour;
  final double power;
  final bool crit;

  /// A wild spell: its target random among the foes (the strongest for a
  /// dwarf) and its element shifted (drawerShiftElement).
  final bool wild;
}

/// The cast of a spell of [cost] from a pool of [mana] out of [maxMana], or
/// null when it can't be paid (short and not dry, or the dry rule off).
DrawerCast? drawerCast(int cost, int mana, int maxMana, {String raceId = ''}) {
  final state = drawerStateOf(mana, maxMana, raceId: raceId);
  if (state == DrawerState.brim && drawerBrimOn) {
    return const DrawerCast(mana: 0, crit: true);
  }
  if (mana >= cost) return DrawerCast(mana: cost);
  if (state != DrawerState.dry || !drawerDryOn) return null;
  final short = cost - mana;
  final price = short * drawerLifePerMana;
  return DrawerCast(
    mana: mana,
    life: raceId == 'dwarf' ? 0 : price,
    armour: raceId == 'dwarf' ? price : 0,
    power: drawerWildPower,
    wild: true,
  );
}

/// [element] one step on in the ring (a wild spell's).
String drawerShiftElement(String element) {
  final i = drawerElementRing.indexOf(element);
  return i < 0
      ? element
      : drawerElementRing[(i + 1) % drawerElementRing.length];
}

/// Where a point of spill may go.
enum DrawerSpillAim {
  /// A foe: drawerSpillDamagePerPoint damage (an orc's also sets a Burn).
  foe,

  /// One of the Drawer's own faces turned to Mana for the next roll.
  ownFace,

  /// A foe's next intent die blanked.
  foeIntent,

  /// An ally's pool (the human's banner line).
  ally,
}

/// Whether a Drawer of [raceId] may aim spill at [aim].
bool drawerCanAim(DrawerSpillAim aim, {String raceId = ''}) =>
    aim != DrawerSpillAim.ally || raceId == 'human';

/// The health the [unaimed] points of spill left at confirm cost the Drawer.
int drawerBacklash(int unaimed) =>
    drawerSpillOn ? unaimed * drawerBacklashPerSpill : 0;

/// The damage [points] of spill aimed at a foe deal, and whether it burns
/// (the orc's ash line).
({int damage, bool burns}) drawerSpillOnFoe(int points, {String raceId = ''}) =>
    (damage: points * drawerSpillDamagePerPoint, burns: raceId == 'orc');
