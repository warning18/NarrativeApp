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
    // Every calling has its five now (the cleric's and the mage's last, 1
    // January 2027); a calling unknown to it keeps its people's technique.
    expect(peopleSkillFor('orc', 'mage'), 'mage_troll_rite');
    expect(peopleSkillFor('orc', 'cleric'), 'cleric_troll_song');
    expect(peopleSkillFor('orc', 'nobody'), isNull);
    expect(peopleBaseSkillId('warrior_troll_rite_day'), 'warrior_troll_rite');
    expect(
        peopleBaseSkillId('warrior_goblin_hammer_3'), 'warrior_goblin_hammer');
    expect(peopleBaseSkillId('fireball'), isNull);
  });

  test('the troll: the face turns the sky; the rolls are fixed at the open',
      () {
    final p = PeopleFight(PeopleRule.troll);
    p.openTurn();
    expect(p.day, isTrue);
    expect(p.rollsFor(3), 4);
    expect(p.faceSkillId('warrior_troll_rite'), 'warrior_troll_rite_day');
    expect(p.nightNext, isFalse);
    // The face lands: night at once, the turn's rolls unchanged.
    expect(p.turnSky(), isTrue);
    expect(p.night, isTrue);
    expect(p.rollsFor(3), 4);
    expect(p.faceSkillId('warrior_troll_rite'), 'warrior_troll_rite');
    expect(p.nightNext, isTrue);
    p.openTurn();
    expect(p.rollsFor(3), 2);
    // The Dominion's roll fewer: never under one.
    expect(p.rollsFor(2), 1);
    // Rolled away and back: the sky turns each time the face lands.
    p.turnSky();
    p.turnSky();
    expect(p.night, isTrue);
    // Another people's rolls are its own, and it has no sky.
    final human = PeopleFight(PeopleRule.human);
    expect(human.rollsFor(3), 3);
    expect(human.turnSky(), isFalse);
    expect(human.skyTurnsLeft, isNull);
  });

  test('the troll: the sky turns by itself after 3 turns unchanged', () {
    final p = PeopleFight(PeopleRule.troll);
    final skies = <bool>[];
    final left = <int?>[];
    for (var i = 0; i < 7; i++) {
      p.openTurn();
      skies.add(p.night);
      left.add(p.skyTurnsLeft);
    }
    expect(skies, [false, false, false, true, true, true, false]);
    expect(left, [3, 2, 1, 3, 2, 1, 3]);
    // On the third turn, the next opens under the other sky.
    final q = PeopleFight(PeopleRule.troll);
    for (var i = 0; i < 3; i++) {
      q.openTurn();
    }
    expect(q.nightNext, isTrue);
  });

  test('the troll: a covered face, the sky turns as each turn opens', () {
    final p = PeopleFight(PeopleRule.troll)
      ..covered = true
      ..skyNight = true;
    final skies = <bool>[];
    for (var i = 0; i < 4; i++) {
      p.openTurn();
      skies.add(p.night);
    }
    // It opens under the sky carried in.
    expect(skies, [true, false, true, false]);
    expect(p.nightNext, isTrue);
  });

  test('the troll: night strikes, day guards, the rite readies the night', () {
    final p = PeopleFight(PeopleRule.troll);
    p.openTurn();
    expect(p.dayGuardNow, peopleTrollDayGuard);
    expect(p.strikeBonus(5), 0);
    // The rite's day side readies the next night strike.
    expect(p.cast(roll: () => 0.5).night, isFalse);
    p.turnSky();
    expect(p.dayGuardNow, 0);
    expect(p.nightStrikeNow, peopleTrollNightStrike + peopleTrollNightPrep);
    // A blow that deals nothing spends nothing.
    expect(p.strikeBonus(0), 0);
    expect(p.strikeBonus(5), peopleTrollNightStrike + peopleTrollNightPrep);
    expect(p.strikeBonus(5), peopleTrollNightStrike);
  });

  test('the goblin: 1, 2, 3 then 1 again; the third explodes 1 in 3', () {
    final p = PeopleFight(PeopleRule.goblin);
    final ids = <String>[];
    final explosions = <int>[];
    for (var i = 0; i < 6; i++) {
      ids.add(p.faceSkillId('warrior_goblin_hammer'));
      explosions.add(p.cast(roll: () => 0.1).explosion);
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
    expect(safe.cast(roll: () => 0.5).explosion, 0);
  });

  test('the naga: the swell rises each turn, breaks and falls back to 1', () {
    final p = PeopleFight(PeopleRule.naga);
    p.openTurn();
    expect(p.swell, 1);
    expect(p.swellHitNow, 4);
    final levels = <int>[];
    for (var i = 0; i < 5; i++) {
      p.openTurn();
      levels.add(p.swell);
    }
    // +1 as each turn opens, never above 4.
    expect(levels, [2, 3, 4, 4, 4]);
    expect(p.swellHitNow, 13);
    final cast = p.cast(roll: () => 0);
    expect((cast.swellHit, cast.swellLevel), (13, 4));
    expect(p.swell, 1);
    p.openTurn();
    final second = p.cast(roll: () => 0);
    expect((second.swellHit, second.swellLevel), (7, 2));
    expect(peopleSwellHits, [4, 7, 10, 13]);
    // A new fight opens at 1.
    expect(PeopleFight(PeopleRule.naga).swell, 1);
    expect(PeopleFight(PeopleRule.human).swellHitNow, 0);
    // The sky's small extras on its foe; rain adds none.
    expect(peopleSwellExtraOf(WeatherKind.fog), PeopleSwellExtra.fogWeaken);
    expect(peopleSwellExtraOf(WeatherKind.dust), PeopleSwellExtra.dustStrip);
    expect(peopleSwellExtraOf(WeatherKind.ash), PeopleSwellExtra.ashBurn);
    expect(peopleSwellExtraOf(WeatherKind.snow), PeopleSwellExtra.snowChill);
    expect(peopleSwellExtraOf(WeatherKind.rain), PeopleSwellExtra.none);
    expect(peopleSwellExtraOf(null), PeopleSwellExtra.none);
  });

  test('the human: the promise made as the face shows, for the next turn', () {
    final p = PeopleFight(PeopleRule.human);
    p.openTurn();
    expect(p.makePromise(), isTrue);
    // One at a time.
    expect(p.makePromise(), isFalse);
    expect(p.promisePending, isTrue);
    // Not judged on the turn it is made.
    expect(p.judgeVow(strikes: false), isNull);
    p.openTurn();
    expect(p.promiseArmed, isTrue);
    // While it is judged, no new one.
    expect(p.makePromise(), isFalse);
    // The warrior's: +4, +6, +8 (the user's call of 1 January 2027).
    expect(p.wordBonusNext, 4);
    final first = p.judgeVow(strikes: true)!;
    expect((first.kept, first.bonus), (true, 4));
    final bonuses = <int>[];
    for (var i = 0; i < 3; i++) {
      p.makePromise();
      p.openTurn();
      bonuses.add(p.judgeVow(strikes: true)!.bonus);
    }
    // +4, then +6, then +8 for promises kept in a row.
    expect(bonuses, [6, 8, 8]);
    expect(p.wordStep, 2);
    // Broken: 2 health and the streak starts over.
    p.makePromise();
    p.openTurn();
    final broken = p.judgeVow(strikes: false)!;
    expect((broken.kept, broken.cost), (false, 2));
    expect(p.wordStreak, 0);
    expect(p.wordBonusNext, 4);
    // Another calling's: +3, +5, +7.
    expect(PeopleFight(PeopleRule.human, calling: 'ranger').wordBonusNext, 3);
    // Its target gone: kept.
    p.makePromise();
    p.openTurn();
    expect(p.judgeVow(strikes: false, targetGone: true)!.kept, isTrue);
    // Another people makes none.
    expect(PeopleFight(PeopleRule.naga).makePromise(), isFalse);
  });

  test('the human: a stunned turn keeps the promise for the next', () {
    final p = PeopleFight(PeopleRule.human);
    p.openTurn();
    p.makePromise();
    // Stunned: no face is played, nothing is judged.
    expect(p.openTurn(lost: true).vowWaits, isTrue);
    expect(p.vowArmed, isTrue);
    p.openTurn();
    expect(p.judgeVow(strikes: true)!.kept, isTrue);
  });

  test(
      'the voidkin: borrows 3 up to 9, its blow by the debt, 3 back on a '
      'win', () {
    final p = PeopleFight(PeopleRule.voidkin);
    p.openTurn();
    expect(p.debtBlowNow, 7);
    expect(p.cast(roll: () => 0).debtBlow, 7);
    expect(p.borrow(30), 3);
    expect(p.debtBlowNow, 9);
    expect(p.debtBorrowNext, 3);
    p.borrow(30);
    p.borrow(30);
    expect(p.debt, 9);
    expect(p.debtBlowNow, 13);
    // At the top the face still strikes, borrowing nothing.
    expect(p.debtBorrowNext, 0);
    expect(p.cast(roll: () => 0).debtBlow, 13);
    expect(p.borrow(30), 0);
    // A won fight pays 3 back.
    expect(p.repayWon(), 3);
    expect(p.debt, 6);
    // Never the last point of health.
    final low = PeopleFight(PeopleRule.voidkin);
    expect(low.borrow(2), 1);
    expect(low.borrow(1), 0);
    expect(low.debt, 1);
    expect(low.debtBlowNow, 7);
    expect(low.repayWon(), 1);
    expect(low.repayWon(), 0);
    expect(peopleDebtBlowAt(6), 11);
  });
}
