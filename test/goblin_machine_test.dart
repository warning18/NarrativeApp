// The goblin's machine (rules 40, goblin_machine.dart): the rule, the save,
// and the app's own fight playing it.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'dec_fight_harness.dart';
import 'support/tower_data.dart';

const _faces = {
  'warrior': 'warrior_goblin_hammer',
  'ranger': 'ranger_goblin_arrows',
  'rogue': 'rogue_goblin_stink',
  'cleric': 'cleric_goblin_machine',
  'mage': 'mage_goblin_spark',
};

Future<DecFight> _enter(WidgetTester tester, String calling,
        {int parts = 0,
        bool on = true,
        GoblinKit kit = const GoblinKit(),
        int coins = 0,
        int foes = 1}) =>
    enterDecFight(tester,
        modifiers: EncounterModifiers(
            tower: true,
            calmOpening: true,
            towerFloor: 20,
            goblinMachine: on,
            goblinParts: parts,
            goblinKit: kit,
            goblinCoins: coins),
        professionId: calling,
        faces: const [
          {'faceName': 'People', 'type': 'Skill', 'value': 0}
        ],
        foes: [
          for (var i = 0; i < foes; i++) sturdyFoe()
        ],
        session: {
          'raceId': 'dwarf',
          'unlockedSkillIds': [
            on ? '${_faces[calling]}_hit' : _faces[calling]!,
          ],
          'diceSkillAssignments': {
            'dec_die': {'0': on ? '${_faces[calling]}_hit' : _faces[calling]!},
          },
        });

void main() {
  group('the rule', () {
    test('a part a turn, two for the goblin\'s face, the maximum held', () {
      final m = GoblinMachine(calling: 'warrior');
      expect(m.canFire, isFalse);
      expect(m.fire(() => 0), isNull);
      expect(m.assemble(ownFace: false), 1);
      expect(m.assemble(ownFace: true), 2);
      expect((m.parts, m.partsBefore, m.gainSerial), (3, 1, 2));
      expect(m.assemble(ownFace: true), 1);
      expect((m.parts, m.full), (goblinMaxParts, true));
      // Full: nothing gained, nothing told.
      expect(m.assemble(ownFace: false), 0);
      expect(m.gainSerial, 3);
    });

    test('firing spends every part, once a turn', () {
      final m = GoblinMachine(calling: 'warrior', parts: 3);
      final shot = m.fire(() => .999)!;
      expect(shot.backfired, isFalse);
      expect((m.parts, m.shotSerial, m.lastShot), (0, 1, shot));
      m.add(2);
      expect(m.canFire, isFalse);
      m.openTurn();
      expect(m.canFire, isTrue);
    });

    test('the risk: drawn as shown, bigger with every part', () {
      final m = GoblinMachine(calling: 'warrior', parts: 1);
      expect(m.riskNow, 5);
      for (var n = 1; n <= goblinTopParts; n++) {
        final at = GoblinMachine(calling: 'warrior', parts: n, maxParts: 7);
        final risk = at.riskNow / 100;
        expect(at.fire(() => risk - .001)!.backfired, isTrue);
        final again = GoblinMachine(calling: 'warrior', parts: n, maxParts: 7);
        expect(again.fire(() => risk)!.backfired, isFalse);
      }
      // Every part is riskier than the one before, whatever the clans cut.
      for (final cut in [0, 1, 2]) {
        final at =
            GoblinMachine(calling: 'warrior', maxParts: 7, steadyHands: cut);
        for (var n = 1; n <= goblinTopParts; n++) {
          expect(at.riskAt(n), greaterThan(at.riskAt(n - 1)), reason: '$cut');
        }
      }
    });

    test('a backfire: half the work, no extra, the malus', () {
      for (final calling in _faces.keys) {
        final m = GoblinMachine(calling: calling, parts: 7, maxParts: 7);
        final good = m.shotOf(backfired: false);
        final bad = m.shotOf(backfired: true);
        expect(bad.headline.$1, good.headline.$1);
        expect(bad.headline.$2, lessThan(good.headline.$2));
        expect(bad.headline.$2, greaterThan(0));
        expect(good.hurt + good.selfPoison + good.foesHealed + good.inkLost, 0);
        expect(bad.hurt + bad.selfPoison + bad.foesHealed + bad.inkLost,
            greaterThan(0));
        expect(bad.breaksGuard || bad.stuns || bad.pierces || bad.cleanses,
            isFalse);
        expect((bad.block, bad.weaken, bad.spellBonus), (0, 0, 0));
      }
    });
  });

  test('a climb on rules 40 keeps the parts; rules 39 know none', () {
    final data = towerDataFromAssets();
    TowerRun start(int rules) => towerStart(
        data: data,
        seed: 1,
        raceId: 'dwarf',
        professionId: 'warrior',
        rules: rules);
    expect(towerGoblinMachineLive, isFalse);
    expect(towerRulesLive, lessThan(towerGoblinMachineRules));
    final old = start(39);
    expect(old.goblinMachine, isFalse);
    expect(old.toJson().keys, isNot(contains('goblinMachine')));
    final run = start(40);
    expect(run.goblinMachine, isTrue);
    expect(run.toJson().keys, isNot(contains('goblinParts')));
    // The face every page shows: the machine's record, the old one on 39.
    expect(towerHeroOf(run, data).diceSkillAssignments.values,
        contains('warrior_goblin_hammer_hit'));
    expect(towerHeroOf(old, data).diceSkillAssignments.values,
        contains('warrior_goblin_hammer'));
    final kept = TowerRun.fromJson(run.copyWith(goblinParts: 3).toJson());
    expect((kept.goblinMachine, kept.goblinParts), (true, 3));
  });

  test('a descent plays it as the Tower does', () {
    TowerRun start(int rules) => descentStart(
        data: towerDataFromAssets(),
        seed: 1,
        raceId: 'dwarf',
        professionId: 'warrior',
        rules: rules);
    expect(start(39).goblinMachine, isFalse);
    expect(start(40).goblinMachine, isTrue);
  });

  testWidgets('the fight: the goblin\'s face adds two, the climb keeps them',
      (tester) async {
    final fight = await _enter(tester, 'warrior', parts: 1);
    final m = peopleFightApi!.state.machine!;
    expect((m.parts, peopleFightApi!.canFire()), (1, true));
    await fight.roll();
    await fight.confirm();
    expect(m.parts, 3);
    expect(takeGoblinParts(), 3);
    await fight.end();
  });

  testWidgets('rules 39\'s fight has no machine', (tester) async {
    final fight = await _enter(tester, 'warrior', on: false);
    expect(peopleFightApi!.state.machine, isNull);
    expect(peopleFightApi!.canFire(), isFalse);
    expect(takeGoblinParts(), isNull);
    await fight.end();
  });

  testWidgets('Spare Parts: a part bought once a fight, its coins owed',
      (tester) async {
    final fight = await _enter(tester, 'rogue',
        kit: const GoblinKit(spareParts: true), coins: 9);
    final api = peopleFightApi!;
    expect(api.canBuyPart(), isTrue);
    api.buyPart();
    await tester.pump();
    expect((api.state.machine!.parts, api.canBuyPart()), (1, false));
    expect(takeGoblinParts(), 1);
    expect(takeGoblinSpent(), goblinPartPrice);
    expect(takeGoblinSpent(), 0);
    await fight.end();
  });

  testWidgets('Heavier Head: the other foe takes half, the looks are told',
      (tester) async {
    final fight = await _enter(tester, 'warrior',
        parts: 4, kit: const GoblinKit(heavierHead: true), foes: 2);
    final m = peopleFightApi!.state.machine!;
    peopleFightApi!.fire();
    await tester.pump();
    expect(m.landed, hasLength(2));
    expect(m.landed.first.amount, greaterThan(m.landed.last.amount));
    expect(m.landed.last.amount, greaterThan(0));
    await fight.end();
  });

  test('the machine\'s own record reads as the goblin\'s face', () {
    expect(peopleHeldSkillId('mage_goblin_spark_hit'), 'mage_goblin_spark');
    expect(peopleHeldSkillId('basic_strike'), 'basic_strike');
  });

  for (final calling in _faces.keys) {
    testWidgets('the $calling fires in the app\'s fight', (tester) async {
      final fight = await _enter(tester, calling, parts: 4);
      final api = peopleFightApi!;
      final m = api.state.machine!;
      var ticks = 0;
      api.changes.addListener(() => ticks++);
      final before = fight.health;
      api.fire();
      await tester.pump();
      final shot = m.lastShot!;
      expect((m.parts, m.shotSerial, api.canFire()), (0, 1, false));
      expect(goblinPartsLeft, 0);
      expect(ticks, greaterThan(0));
      // Nothing more this turn.
      api.fire();
      expect(m.shotSerial, 1);
      // The malus is the shot's, no more.
      expect(fight.health, before - shot.hurt);
      expect(tester.takeException(), isNull);
      // The turn plays on, and the next one may fire again.
      await fight.roll();
      await fight.confirm();
      expect((m.parts, api.canFire()), (goblinFaceParts, true));
      await fight.end();
    });
  }
}
