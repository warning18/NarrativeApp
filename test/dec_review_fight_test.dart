// The December review's fight bugs, each on the fight screen of the Tower:
// #1813, #1839, #1840, #1828, #1825.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/field_anomaly.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/widgets/foe_die.dart';

import 'dec_fight_harness.dart';
import 'skill_fight_harness.dart' show settle, tapWhenEnabled;
import 'support/todays_fight_page.dart';

void main() {
  pinTodaysFightPage();
  testWidgets('#1813: last round\'s block is not counted twice',
      (tester) async {
    final fight = await enterDecFight(tester,
        professionId: 'warrior',
        faces: [guardFace, slashFace],
        // Winds up, then the blow lands: the guard meets no blow.
        foes: [
          sturdyFoe({
            'damage': 30,
            'skillMoves': [always('heavy_windup')],
          })
        ],
        modifiers: const EncounterModifiers(
            tower: true,
            calmOpening: true,
            towerFloor: 1,
            armourMeter: true,
            foeDice: true,
            foeDiceRead: 100,
            practiceFaces: [0, 1]));
    await fight.roll();
    await fight.confirm();
    expect(fight.health, 400, reason: 'it wound up');
    await fight.roll();
    final shown = tester
        .widgetList<Text>(find.descendant(
            of: find.byKey(const Key('incoming_player')),
            matching: find.byType(Text)))
        .map((t) => t.data)
        .whereType<String>()
        .firstWhere((t) => t.startsWith('-'));
    await fight.confirm();
    expect('-${400 - fight.health}', shown,
        reason: 'the blow takes what the bar said');
    await fight.end();
  });

  testWidgets('#1839: the Phoenix Sigil holds through the ice shatter',
      (tester) async {
    final fight = await enterDecFight(tester,
        professionId: 'warrior',
        faces: [slashFace],
        foes: [
          sturdyFoe({
            'damage': 3,
            'skillMoves': [always('mage_rime_lance')],
          }),
          sturdyFoe({'damage': 2000}),
        ],
        session: {
          'ownedItemIds': ['phoenix_sigil'],
          'equippedItemIds': ['phoenix_sigil'],
        },
        modifiers: const EncounterModifiers(
            tower: true,
            calmOpening: true,
            towerFloor: 21,
            sky: WeatherKind.snow));
    await fight.roll();
    await fight.confirm();
    expect(fight.won, isNull, reason: 'the Sigil left the hero standing');
    expect(fight.health, 1);
    await fight.end();
  });

  testWidgets('#1840: a foe burnt down as the round closes falls that round',
      (tester) async {
    final fight = await enterDecFight(tester, professionId: 'cleric', faces: [
      manaFace
    ], foes: [
      sturdyFoe({
        'maxHealth': 1,
        'skillMoves': [always('brace')],
      })
    ]);
    await fight.roll();
    await fight.confirm();
    expect(fight.won, isTrue, reason: 'the Watchfire burnt it down');
    expect(fight.rounds.last, 1);
    await fight.end();
  });

  testWidgets('#1825: a boss that changes phase shows its new move',
      (tester) async {
    final fight = await enterDecFight(tester,
        professionId: 'warrior',
        faces: [slashFace],
        foes: [
          sturdyFoe({
            'damage': 3,
            'phases': [
              {
                'healthThreshold': 100,
                'name': 'Turn',
                'message': 'It turns.',
                'damageMultiplier': 1.0,
                'healPercent': 0,
                'cleanse': false,
                'addMoves': [always('brace')],
                'replaceMoves': true,
              }
            ],
          })
        ],
        modifiers: const EncounterModifiers(
            tower: true,
            calmOpening: true,
            towerFloor: 5,
            foeDice: true,
            foeDiceRead: 100));
    String? move() {
      final view = tester.widget<FoeDieChip>(find.byType(FoeDieChip)).view;
      final at = view.landedFace;
      return at == null ? null : view.faces[at].skillId;
    }

    await fight.roll();
    expect(move(), '', reason: 'a plain strike');
    await tapWhenEnabled(tester, 'Confirm');
    await tester.pump();
    expect(move(), 'brace', reason: 'the move it will make');
    await fight.nextRound(1);
    await fight.end();
  });

  testWidgets('#1828: an anomaly cuts what a spell hits for, not its heal',
      (tester) async {
    Future<int> healed({required bool sinking}) async {
      final fight = await enterDecFight(tester,
          professionId: 'cleric',
          faces: [guardFace],
          foes: [
            sturdyFoe({'damage': 1})
          ],
          session: {
            'currentHealth': 100,
            'knownSpellIds': ['spell_mending_light'],
            'mana': 9,
            'maxMana': 9,
            'wisdom': 12,
          },
          modifiers: EncounterModifiers(
              tower: true,
              calmOpening: true,
              towerDecFixes: true,
              forcedAnomaly: sinking
                  ? FieldAnomalyPlan(
                      anomaly: fieldAnomalyById('sinking_ground')!,
                      side: AnomalySide.party,
                      onset: 1,
                      rounds: 9)
                  : null));
      await tester.tap(find.byKey(const Key('spells_button')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('spell_row_spell_mending_light')));
      await settle(tester);
      final gain = fight.health - 100;
      await fight.end();
      return gain;
    }

    final plain = await healed(sinking: false);
    expect(plain, greaterThan(4));
    expect(await healed(sinking: true), plain);
  });
}
