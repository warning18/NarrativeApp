// The careful cleric's ceiling (tower_careful_pin_test.dart's careful
// player: the better of the bot's cards and every spell card, every spell
// its mana pays cast each round, every unlock, Heat 0).
//
// The user's decision of 25 December 2026 (rules 28, the Empty Face): on
// 2,400 seeds the careful cleric wins 25.04 % (601, ±0.88), where 240 seeds
// read 61 of 240 against a ceiling of 60 by chance either way. The cleric's
// foes stay x1.05 (x1.06 would hold it at 23.75 % but cost the plain cleric
// 1.25 points), so its ceiling is 27 %, read on 2,400 seeds to be steady.
// The careful mage keeps 25 % (tower_careful_pin_test.dart). Was 25 % on
// 240 seeds (v2.10.440).
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/sim_combat.dart' show simSpellFirst;
import 'package:narrative_data_app/data/tower/tower_progress.dart'
    show towerAllUnlocked;

import 'support/tower_data.dart';
import 'support/tower_sweep.dart';

const _seeds = 2400;
const _ceiling = 0.27;

void main() {
  setUp(() => simSpellFirst = true);
  tearDown(() => simSpellFirst = false);

  test('the careful cleric, every unlock, Heat 0, 2,400 seeds', () {
    final data = towerDataFromAssets();
    ({int top, int floorSum}) play(String policy) {
      var top = 0, floorSum = 0;
      for (var seed = 1; seed <= _seeds; seed++) {
        final climb = sweepClimb(
            seed, 0, policy, 'all', towerAllUnlocked, 'cleric', data, false);
        if (climb['status'] == 'won') top++;
        floorSum += climb['floorReached'] as int;
      }
      return (top: top, floorSum: floorSum);
    }

    final greedy = play('greedy');
    final spell = play('spell');
    final pin = greedy.top >= spell.top ? greedy : spell;
    expect(pin.top, lessThanOrEqualTo(_seeds * _ceiling),
        reason: 'the careful cleric wins ${pin.top} of $_seeds, over the '
            '${(100 * _ceiling).round()} % the user allows');
    // On 240 seeds, before (tower_careful_pin_test.dart):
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
    // Rules 27 (#1854) with the simulator placing a skill as the app's
    // offer does: was 40 / 5940 on 240 seeds. Rules 28: 61 / 5982 on 240.
    // Read on 2,400 seeds from 2.10.487.
    // 2.10.494 (rules 29: the weather in stretches of five floors; the
    // simulated hero rolling the Empty Face again as a player does): was
    // 601 / 59174 (25.0 -> 24.6 %).
    // 2.10.506, rules 31 (#1917: no anomaly on an ordinary floor; 24.58 ->
    // 24.67 %): was 590 / 60029.
    // 2.10.510 (#1795: a placed skill takes its face alone, for new climbs; on
    // 4,000 seeds the cleric 19.50 -> 19.48 %): was 592 / 60068.
    // The simulator plays the skills' extras (#1798; Dawn Lance pierces):
    // was 593 / 60071.
    // The merchant of floor 9 (#1241, tower_floor9_stall.dart; 24.75 ->
    // 25.33 %): was 594 / 60087.
    // 2.10.530, rules 33 (the Elite told before its fight, its XP unpaid;
    // every rank gains at least one): was 608 / 59967.
    // 2.10.538, rules 34 (the stun rule: no second round lost in a row, foes'
    // health x1.01 to x1.03 from floor 6 by calling, the user's yes; on
    // rules 33 still the old pin; this player, who casts every spell, loses
    // 1.6 points to the x1.03): was 602 / 60005.
    // 2.10.543 (the simulator plays the app's fight: momentum, Echo, the
    // shield's ward, Windwalker; the user's yes of 28 December 2026; QA's OK):
    // was 555 / 60202.
    // 2.10.544 (#1978: a gear pouch holds what it says late in a climb; QA's OK): was 580 / 60184.
    // 2.10.564, rules 38 and its counterweight (the oaths, then the foes'
    // health by calling from floor 6, the user's option 1; QA's OK): was
    // 582 / 60189.
    // 2.10.565, rules 39 live (the peoples' skills; QA's sign): was
    // 617 / 59942.
    // Then the user's changes to the 25: was 565 / 59842.
    // 2.10.570, rules 40 live (the goblin's machine): was 559 / 59864.
    expect(pin, (top: 559, floorSum: 60096));
  }, timeout: const Timeout(Duration(minutes: 10)));
}
