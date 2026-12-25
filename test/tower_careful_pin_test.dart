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
/// its ceiling reads 240 seeds (the same 25 %, not looser).
const _mageSeeds = 240;

/// The careful cleric's seeds (v2.10.440): on 60 its top reached 16, one
/// over its ceiling, while 240 seeds put it at 18 % (43 of 240), so its
/// ceiling reads 240 seeds (the same 25 %, not looser).
const _clericSeeds = 240;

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

  test('the careful cleric, every unlock, Heat 0', () {
    final pin = _careful('cleric', seeds: _clericSeeds);
    expect(pin.top, lessThanOrEqualTo(_clericSeeds * 0.25),
        reason: 'the careful cleric wins far more than the retune allows');
    // v2.10.326 (proposal A, Smite ×1.15): was 10 / 1415.
    // v2.10.335 (rules 22): was 7 / 1355.
    // v2.10.375 (the Kindler live for the cleric in the Tower): was 10 / 1372.
    // v2.10.382 (the skill pools' guard put the cleric at 17 of 60, over
    // the ceiling; its foes ×1.10, was 1.035, towerR11ProfessionScale): was
    // 13 / 1425.
    // v2.10.393 (the foes roll their own dice in new climbs, their blow
    // matched per calling; on 3,000 seeds the cleric's top within 0.8 of
    // the move lists'): was 15 / 1436.
    // v2.10.399 (the person bosses throw the tempest die): was 12 / 1343.
    // v2.10.406, rules 23 (the rare merchants): was 12 / 1352.
    // v2.10.440 (the preselected face rates a skill on a plain face; read
    // on 240 seeds from here): was 13 / 1356 on 60 seeds (440 won 16 of
    // them).
    // v2.10.443, rules 24 (the Kindler's spells, its foes 1.11): was
    // 43 / 5593 (50 of 240 now, under the 60 of the ceiling).
    // v2.10.447 (the clans by oath): was 50 / 5988.
    // v2.10.454 (the merged skills' rules, Core's check): was 48 / 6001.
    // The December review's climb fixes (#1801 to #1838): was 46 / 6033.
    // The December review's low entries (#1842: Low Blow, the Pack Leader): was
    // 47 / 6045. Rules 25 (a failed test replays one floor): was 47 / 6047
    // with those, 49 / 6043 without.
    // The December review's rule fixes (#1791, #1792, #1797, #1800): was
    // 49 / 6045.
    // Rules 26 (the giants on floors 15 and 25, the old wardens as Elites of
    // 11-14 and 21-24; on 2.10.465, every average within 0.5): was 52 / 6049.
    expect(pin, (top: 49, floorSum: 5982));
  });

  test('the careful mage, every unlock, Heat 0', () {
    final pin = _careful('mage', seeds: _mageSeeds);
    expect(pin.top, lessThanOrEqualTo(_mageSeeds * 0.25),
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
    expect(pin, (top: 45, floorSum: 5799));
  });
}
