// The Core lines of #1842 (the December review's low entries): the fight.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/enemy_affix.dart';
import 'package:narrative_data_app/combat/inker_core.dart';
import 'package:narrative_data_app/combat/status_effect.dart';
import 'package:narrative_data_app/combat/tracker_core.dart';
import 'package:narrative_data_app/providers/fight_snapshot_provider.dart';

import 'dec_fight_harness.dart';

const _echoStrike = {
  'faceName': 'Echo',
  'type': 'Attack',
  'value': 1,
  'keywords': ['echo'],
};
const _echoGuard = {
  'faceName': 'Echo',
  'type': 'Defend',
  'value': 1,
  'keywords': ['echo'],
};

Map<String, dynamic> _skillFace(String id) => {
      'faceName': id,
      'type': 'Skill',
      'value': 0,
      'linkedSkillID': id,
    };

/// The foes' health, in their order.
List<int> _foes(DecFight fight) => [
      for (final m in RegExp(r' (\d+)/\d+').allMatches(
          fight.container.read(fightSnapshotProvider).read()!['foes']!))
        int.parse(m.group(1)!),
    ];

void main() {
  group('an Echo feeds the Edge as the face it plays', () {
    Future<int> edgeAfter(WidgetTester tester, Map<String, dynamic> first,
        Map<String, dynamic> echo,
        {bool decFixes = true}) async {
      final fight = await enterDecFight(tester,
          professionId: 'rogue',
          faces: [first, echo],
          foes: [sturdyFoe()],
          modifiers: EncounterModifiers(
              tower: true,
              calmOpening: true,
              towerDecFixes: decFixes,
              practiceFaces: const [0, 1]));
      await fight.roll();
      await fight.confirm();
      final before = inkerEdgeApi!.edge();
      await fight.roll();
      final gained = inkerEdgeApi!.edge() - before;
      await fight.end();
      return gained;
    }

    testWidgets('a strike printed, last round\'s Guard played: none',
        (tester) async {
      expect(await edgeAfter(tester, guardFace, _echoStrike), 0);
    });

    testWidgets('a Guard printed, last round\'s strike played: one',
        (tester) async {
      expect(await edgeAfter(tester, slashFace, _echoGuard), 1);
    });

    testWidgets('a climb begun before keeps the printed type', (tester) async {
      expect(
          await edgeAfter(tester, guardFace, _echoStrike, decFixes: false), 1);
    });
  });

  testWidgets('the Aim warns of a Guard a Curse turned into a strike',
      (tester) async {
    final fight = await enterDecFight(tester, professionId: 'ranger', faces: [
      guardFace,
      guardFace
    ], foes: [
      sturdyFoe({
        'skillMoves': [always('rotting_mark')],
      })
    ]);
    var warned = false;
    for (var turn = 0; turn < 9 && !warned; turn++) {
      await fight.roll();
      warned = trackerAimApi!.aim() == trackerAimTop &&
          trackerAimApi!.nextScatters();
      if (!warned) await fight.confirm();
    }
    expect(warned, isTrue);
    await fight.end();
  });

  testWidgets('the spare die\'s Guard holds after an ambush', (tester) async {
    Future<int> taken(List<Map<String, dynamic>> spare) async {
      final fight = await enterDecFight(tester,
          professionId: 'cleric',
          faces: [manaFace],
          foes: [
            sturdyFoe({'damage': 30})
          ],
          modifiers: EncounterModifiers(
              tower: true,
              calmOpening: true,
              forcedCondition: BattlefieldCondition.ambush,
              openingDieFaces: spare));
      await fight.roll();
      final before = fight.health;
      await fight.confirm();
      final lost = before - fight.health;
      await fight.end();
      return lost;
    }

    final bare = await taken([]);
    final guarded = await taken([
      {...guardFace, 'value': 9}
    ]);
    expect(bare, greaterThan(0));
    expect(guarded, bare - 9);
  });

  testWidgets('a Pack Leader dead on its own turn pushes no one',
      (tester) async {
    Future<int> taken(List<EnemyAffix> affixes) async {
      final fight = await enterDecFight(tester,
          professionId: 'mage',
          // No blow, all Burn: the leader falls as it burns, on its turn.
          faces: [_skillFace('mage_emberwife_coal')],
          foes: [
            sturdyFoe({'maxHealth': 1, 'damage': 0}),
            sturdyFoe({'damage': 40}),
          ],
          modifiers: EncounterModifiers(
              tower: true, calmOpening: true, forcedAffixes: affixes));
      await fight.roll();
      await fight.confirm();
      expect(_foes(fight).first, 0, reason: 'burnt down');
      final lost = 400 - fight.health;
      await fight.end();
      return lost;
    }

    final alone = await taken(const [EnemyAffix.venomous]);
    expect(alone, greaterThan(0));
    expect(await taken(const [EnemyAffix.packLeader]), alone);
  });

  testWidgets('Thornwall poisons for its two turns', (tester) async {
    final fight = await enterDecFight(tester,
        professionId: 'warrior',
        faces: [_skillFace('warrior_thornwall'), manaFace],
        foes: [
          sturdyFoe({'damage': 5})
        ],
        modifiers: const EncounterModifiers(
            tower: true, calmOpening: true, practiceFaces: [0, 1, 1, 1]));
    await fight.roll();
    await fight.confirm();
    final from = _foes(fight).first;
    for (var i = 0; i < 3; i++) {
      await fight.roll();
      await fight.confirm();
    }
    expect(from - _foes(fight).first, 2);
    await fight.end();
  });

  group('Low Blow and Hobble over a Weaken still running', () {
    const strong = StatusEffect(
        type: StatusEffectType.weaken, remainingTurns: 1, magnitude: 20);
    StatusEffect after(StatusEffect held, StatusEffect laid) =>
        applyWeakenOver([held], laid).single;

    test('the stronger stays, the longer turn count too', () {
      const low = StatusEffect(
          type: StatusEffectType.weaken,
          remainingTurns: 1,
          magnitude: inkerLowBlowPercent);
      expect(after(strong, low).magnitude, 20);
      expect(after(strong, pitchSlowOf2).magnitude, 20);
      expect(after(strong, pitchSlowOf2).remainingTurns, 2);
      expect(after(low, strong).magnitude, 20);
      expect(
          applyWeakenOver(const [], low).single.magnitude, inkerLowBlowPercent);
    });
  });
}

const pitchSlowOf2 = StatusEffect(
    type: StatusEffectType.weaken, remainingTurns: 2, magnitude: 15);
