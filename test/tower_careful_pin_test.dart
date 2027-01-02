// The careful player's pin (v2.10.321, the user's "a careful player wins
// sometimes, not always"). The careful player casts every spell its mana
// pays for each round (the fight screen sets no limit a round:
// sim_spell_cast.dart's simSpellFirst), and is the better of two players for
// each calling: one taking the bot's cards, one taking every spell card. On
// rules 21 with every unlock, at Heat 0, its top win rate is about 15 % at
// most (the retune's table, docs in the PR); before it, the cleric's
// Smite-the-Wicked loop won 51 %.
//
// The numbers are pinned on seeds 1 to 60 for the two casters (the callings
// a spell loop could break again), so a change to a spell, a cost or the
// upper floors shows here. When it changes ON PURPOSE, the new numbers go in
// this file in the same PR, with the reason; a band keeps the intent readable.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/sim_combat.dart' show simSpellFirst;
import 'package:narrative_data_app/data/tower/tower_progress.dart'
    show towerAllUnlocked;

import 'support/tower_data.dart';
import 'support/tower_sweep.dart';

const _seeds = 60;

/// The careful mage's seeds (v2.10.447): on 60 its top moved 14 to 16 with
/// the fourth clan while 240 seeds put it at 21-22 % with or without it, so
/// its ceiling reads 240 seeds (the same 25 %, not looser). 2.10.564: 2,400
/// seeds, as the cleric's (QA: 240 are too few for a limit this close).
const _mageSeeds = 2400;

/// The careful mage's ceiling: 26 % (the user's decision of 30 December 2026,
/// with rules 38's counterweight; it was 25 %), then 27 %, the cleric's (the
/// user's decision of 2 January 2027, with the goblin's machine, rules 40:
/// on 12,000 seeds 25.1 -> 26.2 %).
const _mageCeiling = 0.27;

/// (won the top, sum of the floors reached) of [calling]'s careful player
/// on seeds 1 to [seeds].
({int top, int floorSum}) _careful(String calling, {int seeds = _seeds}) {
  final data = towerDataFromAssets();
  ({int top, int floorSum}) play(String policy) {
    var top = 0, floorSum = 0;
    for (var seed = 1; seed <= seeds; seed++) {
      final climb = sweepClimb(
          seed, 0, policy, 'all', towerAllUnlocked, calling, data, false);
      if (climb['status'] == 'won') top++;
      floorSum += climb['floorReached'] as int;
    }
    return (top: top, floorSum: floorSum);
  }

  final greedy = play('greedy');
  final spell = play('spell');
  return greedy.top >= spell.top ? greedy : spell;
}

void main() {
  setUp(() => simSpellFirst = true);
  tearDown(() => simSpellFirst = false);

  // The careful cleric reads 2,400 seeds in its own file
  // (tower_careful_cleric_cap_test.dart, the user's decision of 25
  // December 2026).

  test('the careful mage, every unlock, Heat 0', () {
    final pin = _careful('mage', seeds: _mageSeeds);
    expect(pin.top, lessThanOrEqualTo(_mageSeeds * _mageCeiling),
        reason: 'the careful mage wins far more than the retune allows');
    // v2.10.326 (proposal A): was 6 / 1234.
    // v2.10.335 (rules 22): was 5 / 1262.
    // v2.10.352 (the Drawer live for the mage: the pour, the starters, Rime;
    // 60 seeds, the large sweeps put it near 16 %): was 5 / 1216.
    // v2.10.382 (the skill pools no longer deal the skills a hero never
    // earns that way): was 11 / 1482.
    // v2.10.393 (the foes roll their own dice in new climbs, their blow
    // matched per calling; on 3,000 seeds the mage's top within 0.8 of the
    // move lists'): was 12 / 1414.
    // v2.10.399 (the person bosses throw the tempest die): was 15 / 1416.
    // v2.10.406, rules 23 (the rare merchants): was 14 / 1414.
    // v2.10.430 (floor 21 as a slope): was 14 / 1418.
    // v2.10.440 (the preselected face rates a skill on a plain face): was
    // 14 / 1412.
    // v2.10.447 (the clans by oath, read on 240 seeds from here, the same
    // 25 %): was 13 / 1441 on 60 seeds (51 of 240 now, under the 60 of the
    // ceiling).
    // v2.10.450 (the Drawer's Intelligence card, the clan's stat chosen):
    // was 51 / 5766.
    // v2.10.454: was 45 / 5589.
    // The December review's climb fixes (#1801 to #1838): was 44 / 5594.
    // The December review's low entries (#1842: Low Blow, the Pack Leader): was
    // 44 / 5587 (49 of 240, under the 60 of the ceiling; the greedy
    // Drawer's 600 seeds: 20.00 -> 19.83 %).
    // Rules 25: was 49 / 5595 with those, 45 / 5625 without.
    // The December review's rule fixes (#1791, #1792, #1797, #1800): was
    // 50 / 5633.
    // Rules 26 (the giants on floors 15 and 25, the old wardens as Elites of
    // 11-14 and 21-24; on 2.10.465, every average within 0.5): was 50 / 5637.
    // 2.10.487 (rules 28's Empty Face with the mage's late foes x1.10; the
    // simulator placing a skill as the app's offer does): was 44 / 5804
    // (45 of 240 now; 63 on rules 27 with that simulator, over the 60).
    // 2.10.494 (rules 29: the weather in stretches of five floors, the fight's
    // condition told before it): was
    // 45 / 5799 (53 of 240 now, under the 60; on 2,400 seeds 22.5 -> 22.0 %, the
    // simulated hero rolling the Empty Face again as a player does).
    // 2.10.506, rules 31 (#1917: no anomaly on an ordinary floor; on 2,400
    // seeds 21.96 -> 22.12 %): was 53 / 5835.
    // 2.10.510 (#1795: a placed skill takes its face alone, for new climbs; on
    // 4,000 seeds the mage 21.57 -> 21.62 %): was 52 / 5842.
    // The simulator plays the skills' extras (#1798: a pierce, a splash, a
    // status on every foe): was 51 / 5839.
    // The merchant of floor 9 (#1241, tower_floor9_stall.dart): was 50 / 5828.
    // 2.10.530, rules 33 (the Elite told before its fight, its XP unpaid;
    // every rank gains at least one): was 52 / 5815.
    // 2.10.538, rules 34 (the stun rule: no second round lost in a row, foes'
    // health x1.01 to x1.03 from floor 6 by calling, the user's yes):
    // was 51 / 5809.
    // 2.10.543 (the simulator plays the app's fight: momentum, Echo, the
    // shield's ward, Windwalker; the user's yes of 28 December 2026; QA's OK):
    // was 50 / 5825 (on 8,000 seeds the careful mage 24.55 % ± 0.94).
    // 2.10.544 (#1978: a gear pouch holds what it says late in a climb; QA's OK): was 57 / 5837
    // (on 8,000 seeds 24.55 -> 24.62 %).
    // 2.10.550, rules 37 (floors 1 to 5 under a clear sky; QA's OK): was
    // 57 / 5843.
    // 2.10.564, rules 38 and its counterweight (the oaths, then the foes'
    // health by calling from floor 6, the user's option 1), read on 2,400
    // seeds against 26 %, the user's decision (QA's OK): was 57 / 5839 on 240
    // seeds.
    // 2.10.565, rules 39 live (the peoples' skills; QA's sign): was
    // 584 / 58940.
    // Then the user's changes to the 25: was 574 / 59291.
    // 2.10.570, rules 40 live (the goblin's machine): was 578 / 59364.
    expect(pin, (top: 610, floorSum: 59630));
  }, timeout: const Timeout(Duration(minutes: 10)));
}
