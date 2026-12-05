// A fighter's odds as the fight rolls them (hero_combat_odds.dart): the same
// rules as the roll (dodgeChanceFor, criticalChanceFor, blockChanceWith,
// perceptionCritBonus), so the passive display never disagrees with it.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/combat_engine.dart';
import 'package:narrative_data_app/combat/hero_combat_odds.dart';

void main() {
  test('the odds are the roll\'s own numbers', () {
    for (final calling in ['warrior', 'rogue', 'ranger', 'mage', 'cleric']) {
      final odds = heroCombatOddsFor(
          professionId: calling,
          dexterity: 6,
          luck: 4,
          perception: 5,
          nudgesLeft: 1,
          gearDodge: 2,
          gearCrit: 3,
          gearBlock: 1);
      expect(odds.dodge,
          dodgeChanceFor(6, perception: 5, professionId: calling) + 2,
          reason: calling);
      expect(
          odds.crit, criticalChanceFor(4) + 3 + perceptionCritBonus(calling, 5),
          reason: calling);
      expect(odds.block, blockChanceWith(calling, 5, 1), reason: calling);
      expect(odds.nudgesLeft, 1);
    }
    // Only a warrior's Perception blocks; a ranger's and a rogue's dodge.
    expect(
        heroCombatOddsFor(
                professionId: 'warrior',
                dexterity: 0,
                luck: 0,
                perception: 5,
                nudgesLeft: 0)
            .block,
        greaterThan(0));
    expect(
        heroCombatOddsFor(
                professionId: 'mage',
                dexterity: 0,
                luck: 0,
                perception: 5,
                nudgesLeft: 0)
            .block,
        0);
  });

  test('the caps, the lucky coin, the Briar Guard', () {
    final lucky = heroCombatOddsFor(
        professionId: 'rogue',
        dexterity: 0,
        luck: 40,
        perception: 20,
        nudgesLeft: 3,
        gearCrit: 30,
        luckBonus: 10);
    expect(lucky.crit, heroCritChanceCap);
    final coin = heroCombatOddsFor(
        professionId: 'mage',
        dexterity: 0,
        luck: 2,
        perception: 0,
        nudgesLeft: 0,
        luckBonus: 10);
    expect(coin.crit, criticalChanceFor(12));
    final briar = heroCombatOddsFor(
        professionId: 'warrior',
        dexterity: 9,
        luck: 0,
        perception: 0,
        nudgesLeft: 0,
        gearDodge: 5,
        cannotDodge: true);
    expect(briar.dodge, 0);
    expect(
        heroOddsLine(const HeroCombatOdds(
            dodge: 17.4, crit: 12.5, block: 0, nudgesLeft: 1)),
        'dodge 17%, crit 13%, block 0%, nudges 1');
  });
}
