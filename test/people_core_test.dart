// The peoples' rules (rules 39, people_core.dart; the user's go of 31
// December 2026): one rule per people, the numbers the user approved.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;

void main() {
  test('the peoples and the warrior\'s five', () {
    expect(peopleRuleOfRace('orc'), PeopleRule.troll);
    expect(peopleRuleOfRace('dwarf'), PeopleRule.goblin);
    expect(peopleRuleOfRace('elf'), PeopleRule.naga);
    expect(peopleRuleOfRace('human'), PeopleRule.human);
    expect(peopleRuleOfRace('voidkin'), PeopleRule.voidkin);
    expect(peopleSkillFor('orc', 'warrior'), 'warrior_troll_rite');
    expect(peopleSkillFor('voidkin', 'warrior'), 'warrior_voidkin_blow');
    // The other callings keep their people's technique until their turn.
    for (final calling in ['mage', 'rogue', 'cleric', 'ranger']) {
      expect(peopleSkillFor('orc', calling), isNull);
    }
    expect(peopleBaseSkillId('warrior_troll_rite_day'), 'warrior_troll_rite');
    expect(
        peopleBaseSkillId('warrior_goblin_hammer_3'), 'warrior_goblin_hammer');
    expect(peopleBaseSkillId('fireball'), isNull);
  });

  test('the troll: a fight opens by day, 4 rolls by day and 2 by night', () {
    final p = PeopleFight(PeopleRule.troll);
    p.openTurn(foesStanding: 1);
    expect(p.day, isTrue);
    expect(p.rollsFor(3), 4);
    expect(p.faceSkillId('warrior_troll_rite'), 'warrior_troll_rite_day');
    p.openTurn(foesStanding: 1);
    expect(p.night, isTrue);
    expect(p.rollsFor(3), 2);
    expect(p.faceSkillId('warrior_troll_rite'), 'warrior_troll_rite');
    // The Dominion's roll fewer: never under one.
    expect(p.rollsFor(2), 1);
    p.openTurn(foesStanding: 1);
    expect(p.day, isTrue);
    // Another people's rolls are its own.
    expect(PeopleFight(PeopleRule.human).rollsFor(3), 3);
  });

  test('the goblin: 1, 2, 3 then 1 again; the third explodes 1 in 3', () {
    final p = PeopleFight(PeopleRule.goblin);
    final ids = <String>[];
    final explosions = <int>[];
    for (var i = 0; i < 6; i++) {
      ids.add(p.faceSkillId('warrior_goblin_hammer'));
      explosions.add(p.cast(foesStanding: 2, roll: () => 0.1).explosion);
    }
    expect(ids, [
      'warrior_goblin_hammer',
      'warrior_goblin_hammer_2',
      'warrior_goblin_hammer_3',
      'warrior_goblin_hammer',
      'warrior_goblin_hammer_2',
      'warrior_goblin_hammer_3',
    ]);
    // A draw under 1/3 explodes the third version only, for 3.
    expect(explosions, [0, 0, 3, 0, 0, 3]);
    // The count stays in 0..2: after the third, the first again.
    expect(p.goblinUses, 0);
    final safe = PeopleFight(PeopleRule.goblin)..goblinUses = 2;
    expect(safe.cast(foesStanding: 2, roll: () => 0.5).explosion, 0);
  });

  test('the naga: the wave as the next turn opens, the sky\'s extra', () {
    final p = PeopleFight(PeopleRule.naga);
    p.openTurn(foesStanding: 1);
    expect(p.cast(foesStanding: 1, roll: () => 0).wave, isTrue);
    expect(p.wavePending, isTrue);
    expect(p.openTurn(foesStanding: 1).wave, isTrue);
    expect(p.wavePending, isFalse);
    expect(p.openTurn(foesStanding: 1).wave, isFalse);
    // 9 for a hero of 4 damage.
    expect(peopleWaveDamage(4), 9);
    expect(peopleWaveExtraOf(WeatherKind.rain), PeopleWaveExtra.rainHeal);
    expect(peopleWaveExtraOf(WeatherKind.fog), PeopleWaveExtra.fogWeaken);
    expect(peopleWaveExtraOf(WeatherKind.dust), PeopleWaveExtra.dustStrip);
    expect(peopleWaveExtraOf(WeatherKind.ash), PeopleWaveExtra.ashBurn);
    expect(peopleWaveExtraOf(WeatherKind.snow), PeopleWaveExtra.snowChill);
    expect(peopleWaveExtraOf(WeatherKind.clear), PeopleWaveExtra.none);
    expect(peopleWaveExtraOf(null), PeopleWaveExtra.none);
  });

  test('the human: the vow for the next turn, kept +5, broken 2', () {
    final p = PeopleFight(PeopleRule.human);
    p.openTurn(foesStanding: 1);
    p.cast(foesStanding: 1, roll: () => 0);
    // Not judged on the turn it is made.
    expect(p.judgeVow(strikes: false), isNull);
    p.openTurn(foesStanding: 1);
    final kept = p.judgeVow(strikes: true)!;
    expect((kept.kept, kept.bonus), (true, 5));
    p.cast(foesStanding: 1, roll: () => 0);
    p.openTurn(foesStanding: 1);
    final broken = p.judgeVow(strikes: false)!;
    expect((broken.kept, broken.cost), (false, 2));
    // Its target gone: kept.
    p.cast(foesStanding: 1, roll: () => 0);
    p.openTurn(foesStanding: 1);
    expect(p.judgeVow(strikes: false, targetGone: true)!.kept, isTrue);
  });

  test('the human: a stunned turn keeps the vow for the next', () {
    final p = PeopleFight(PeopleRule.human);
    p.openTurn(foesStanding: 1);
    p.cast(foesStanding: 1, roll: () => 0);
    // Stunned: no face is played, nothing is judged.
    expect(p.openTurn(foesStanding: 1, lost: true).vowWaits, isTrue);
    expect(p.vowArmed, isTrue);
    p.openTurn(foesStanding: 1);
    expect(p.judgeVow(strikes: true)!.kept, isTrue);
  });

  test('the voidkin: 3 health, back if a foe falls before the next turn', () {
    final p = PeopleFight(PeopleRule.voidkin);
    p.openTurn(foesStanding: 2);
    expect(p.cast(foesStanding: 2, roll: () => 0).cost, 3);
    // The blow killed: back at once.
    expect(p.refundNow(1), 3);
    expect(p.refundNow(0), 0);
    // A foe falls in the foes' turn: back as the next turn opens.
    p.cast(foesStanding: 2, roll: () => 0);
    expect(p.refundNow(2), 0);
    expect(p.openTurn(foesStanding: 1).refund, 3);
    // None fell: gone.
    p.cast(foesStanding: 2, roll: () => 0);
    expect(p.openTurn(foesStanding: 2).refund, 0);
    expect(p.refundPending, 0);
  });
}
