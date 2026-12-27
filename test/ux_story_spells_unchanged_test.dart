// The story's fight keeps its spells list as it was (the user, 26 December
// 2026): no effect sign and number on its rows. The Tower's list has them.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/encounter.dart';

import 'dec_fight_harness.dart';
import 'skill_fight_harness.dart' show settle;

void main() {
  for (final tower in [false, true]) {
    testWidgets(
        '${tower ? 'a Tower' : 'a story'} fight: the spells list '
        '${tower ? 'tells each effect' : 'has no effect sign'}', (
      tester,
    ) async {
      final fight = await enterDecFight(
        tester,
        professionId: 'cleric',
        faces: [
          {'faceName': 'Guard', 'type': 'Guard', 'value': 1},
        ],
        foes: [
          sturdyFoe({'damage': 1}),
        ],
        modifiers: tower
            ? const EncounterModifiers(
                tower: true,
                calmOpening: true,
                towerFloor: 20,
              )
            : EncounterModifiers.none,
        session: {
          'knownSpellIds': ['spell_mending_light'],
          'mana': 9,
          'maxMana': 9,
        },
      );
      await tester.tap(find.byKey(const Key('spells_button')));
      await settle(tester);
      expect(
        find.byKey(const Key('spell_row_spell_mending_light')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('spell_effect')),
        tower ? findsWidgets : findsNothing,
      );
      await fight.end();
    }, timeout: const Timeout(Duration(minutes: 2)));
  }
}
