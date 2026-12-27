// The icons of Chill, Charge and Frozen on a fighter's plate (v2.10.327): a
// snowflake, a spark and a block of ice, their own look instead of the Weaken
// arrow and the Stun bolt, and the stacks as "n/3" next to them.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_look.dart';
import 'package:narrative_data_app/widgets/fight_effect_icons.dart';

import 'support/pump.dart';

void main() {
  Widget row({required bool inked}) {
    const chips = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FightEffectChip(
          effect: FightEffect.chill,
          label: 'Chill',
          badge: '1/3',
        ),
        FightEffectChip(
          effect: FightEffect.chill,
          label: 'Chill',
          badge: '2/2',
        ),
        FightEffectChip(
          effect: FightEffect.shock,
          label: 'Charge',
          badge: '2/3',
        ),
        FightEffectChip(
          effect: FightEffect.frozen,
          label: 'Frozen',
          badge: '1',
        ),
      ],
    );
    return MaterialApp(
      home: Material(
        child: Center(
          child: inked ? const TowerPanelStyle(child: chips) : chips,
        ),
      ),
    );
  }

  for (final inked in [true, false]) {
    testWidgets('the stacks read n/max, ${inked ? 'inked' : 'coloured'}', (
      tester,
    ) async {
      usePhone(tester, const Size(412, 860));
      await tester.pumpWidget(row(inked: inked));
      expect(find.text('1/3'), findsOneWidget);
      expect(find.text('2/2'), findsOneWidget, reason: 'under snow: 2 freezes');
      expect(find.text('2/3'), findsOneWidget);
      expect(find.byType(FightEffectChip), findsNWidgets(4));
      // Their own labels for a screen reader, with the stacks.
      expect(find.bySemanticsLabel('Chill 1/3'), findsOneWidget);
      expect(find.bySemanticsLabel('Charge 2/3'), findsOneWidget);
    });
  }
}
