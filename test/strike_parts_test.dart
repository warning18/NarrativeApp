// "14: 1 on the face + 13 from ...": the parts of the hero's strike
// (strike_parts.dart) always add up to the number the foe's bar shows, for
// the five callings, in the Tower and in the Green Descent.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/enemy_affix.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/combat/squad.dart';
import 'package:narrative_data_app/combat/strike_parts.dart';

import 'dec_fight_harness.dart';
import 'support/fight_bars.dart';

const _callings = ['warrior', 'rogue', 'ranger', 'mage', 'cleric'];

/// A fight as tower_fight_launcher.dart sets it: an Inker's Edge and a
/// Tracker's Aim sleep in the Descent.
EncounterModifiers _place({
  bool coreSleeps = false,
  List<EnemyAffix> affixes = const [],
  List<SquadRole?>? squad,
}) =>
    EncounterModifiers(
      tower: true,
      calmOpening: true,
      towerFloor: 20,
      towerCarver: !coreSleeps,
      towerCoreSleeps: coreSleeps,
      towerDecFixes: true,
      armourMeter: true,
      forcedSquad: squad,
      forcedAffixes: affixes,
      forcedCondition: BattlefieldCondition.highGround,
      forcedGoal: FightGoal.slay,
    );

Map<String, int> _read(String line) => {
      'total': int.parse(line.split(' ').first),
      for (final m in RegExp(r'(\w+) (-?\d+)(?: \+|$)').allMatches(line))
        m[1]!: int.parse(m[2]!),
    };

/// The number on the bar of the foe aimed at, and whether it says "?".
(int, bool) _shown(WidgetTester tester) {
  final bar = fightBars(tester).where((b) => b.max != 400).first;
  return (bar.pending, bar.unsure);
}

/// The parts as they stand: checked to add up to the number the die says, and
/// that one to be the bar's (under a "?", the half a resistance would leave,
/// within [rounding]: each blow of a volley is rounded on its own).
Map<String, int> _check(
  WidgetTester tester,
  DecFight fight, {
  double rounding = .5,
}) {
  final line = fight.strike!;
  final parts = _read(line);
  expect(parts, hasLength(7), reason: line);
  final (shown, unsure) = _shown(tester);
  final total = parts['total']!;
  expect(
    shown,
    unsure ? closeTo(total / 2, rounding) : equals(total),
    reason: line,
  );
  expect(
    [for (final p in StrikePart.values) parts[p.name]!].reduce((a, b) => a + b),
    parts['total'],
    reason: line,
  );
  return parts;
}

void main() {
  test('the ledger: each step is its part\'s, the sum is the last step', () {
    final sum = StrikeLedger()
      ..add(StrikePart.face, 1)
      ..add(StrikePart.rank, 8)
      ..add(StrikePart.gear, 3)
      ..reach(StrikePart.calling, 30)
      ..reach(StrikePart.foe, 15)
      ..reach(StrikePart.bonuses, 15);
    final parts = sum.parts;
    expect(
      [for (final p in StrikePart.values) parts[p]],
      [1, 8, 3, 0, 18, -15],
    );
    expect(parts.total, 15);
    expect(parts.total, sum.total);
  });

  for (final descent in [false, true]) {
    for (final calling in _callings) {
      testWidgets(
        'the parts add up: $calling, ${descent ? 'Descent' : 'Tower'}',
        (tester) async {
          final fight = await enterDecFight(
            tester,
            professionId: calling,
            faces: [
              {
                'faceName': 'Gleam',
                'type': 'Attack',
                'value': 4,
                'element': 'Light',
              },
              {'faceName': 'Cut', 'type': 'Attack', 'value': 1},
              {
                'faceName': 'Heavy',
                'type': 'Skill',
                'value': 0,
                'linkedSkillID': 'heavy_attack',
              },
            ],
            foes: [
              sturdyFoe({
                'damage': 1,
                'weakTo': ['Light'],
                'resists': <String>[],
              }),
            ],
            session: const {
              'baseDamage': 6,
              'strength': 8,
              'equippedItemIds': ['sword_001'],
              'inventoryItemIds': ['sword_001'],
              'unlockedSkillIds': ['heavy_attack'],
            },
            modifiers: _place(
              coreSleeps: descent && ['rogue', 'ranger'].contains(calling),
              affixes: const [EnemyAffix.armored],
            ),
          );
          final calls = <int>[];
          for (var round = 0; round < 8; round++) {
            await fight.roll();
            final line = '${fight.dice}: ${fight.strike}';
            final parts = _check(tester, fight);
            expect(parts['rank'], 6, reason: line);
            expect(parts['gear'], greaterThan(0), reason: line);
            if (line.contains('Gleam')) expect(parts['face'], 4, reason: line);
            if (line.contains('Cut')) expect(parts['face'], 1, reason: line);
            calls.add(parts['calling']!);
            await fight.confirm();
          }
          await fight.end();
          switch (calling) {
            // The full Fury, the Flurry (and its Edge), the full Aim.
            case 'warrior':
              expect(calls, contains(greaterThan(5)));
            case 'rogue':
              expect(calls, everyElement(greaterThan(0)));
              expect(calls.any((c) => c > 5), !descent);
            case 'ranger':
              expect(calls.any((c) => c > 5), !descent);
          }
        },
      );
    }
  }

  testWidgets('the parts add up: keywords, blows in number, a pack\'s guard', (
    tester,
  ) async {
    final fight = await enterDecFight(
      tester,
      professionId: 'mage',
      faces: [
        for (final word in ['Pain', 'Growth', 'Steady', 'Cleave', 'Pierce'])
          {
            'faceName': word,
            'type': 'Attack',
            'value': 3,
            'element': 'Light',
            'keywords': [word],
          },
        {
          'faceName': 'Storm',
          'type': 'Skill',
          'value': 0,
          'linkedSkillID': 'mage_stormcaller',
        },
      ],
      foes: [
        // A resistance not met yet: the number does not count it.
        sturdyFoe({
          'damage': 1,
          'resists': ['Light'],
        }),
        sturdyFoe({'damage': 1}),
      ],
      session: const {
        'baseDamage': 7,
        'unlockedSkillIds': ['mage_stormcaller'],
      },
      modifiers: _place(squad: [null, SquadRole.guard]),
    );
    final seen = <Map<String, int>>[];
    for (var round = 0; round < 14; round++) {
      await fight.roll();
      final parts = _check(tester, fight, rounding: 2);
      seen.add(parts);
      expect(parts['rank'], 7);
      await fight.confirm();
    }
    await fight.end();
    // The plain faces and the skill, a keyword's bonus, the guard's cover.
    expect({for (final p in seen) p['face']}, {3, 23});
    expect(seen.any((p) => p['bonuses']! > 0), isTrue);
    expect(seen.any((p) => p['foe']! < 0), isTrue);
  });
}
