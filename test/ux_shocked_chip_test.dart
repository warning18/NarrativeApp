// The stun a Shock set wears its own electric chip (v2.10.334, the user's pick
// of option 1: the stun bolt with sparks, sky blue in colour); a stun from a
// bash keeps the plain bolt. Core's source flag is StatusEffect.source.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/status_effect.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart';
import 'package:narrative_data_app/widgets/fight_effect_icons.dart';
import 'package:narrative_data_app/widgets/fight_effect_info.dart';

import 'support/pump.dart';

void main() {
  const bash = StatusEffect(type: StatusEffectType.stun, remainingTurns: 1);
  const shock = StatusEffect(
    type: StatusEffectType.stun,
    remainingTurns: 1,
    source: statusSourceElectricity,
  );

  test('a Shock stun picks the electric chip, a bash stun the plain bolt', () {
    expect(stunChipOf(shock), FightEffect.shocked);
    expect(stunChipOf(bash), FightEffect.stun);
    expect(isShockStunned(const [shock]), isTrue);
    expect(isShockStunned(const [bash]), isFalse);
  });

  test('the electric stun says the same rule: one turn lost', () {
    for (final lang in AppLanguage.values) {
      expect(fightEffectRule(lang, FightEffect.shocked), isNotEmpty);
      expect(
        fightEffectImpact(lang, FightEffect.shocked, turns: 1),
        fightEffectImpact(lang, FightEffect.stun, turns: 1),
      );
    }
  });

  for (final inked in [true, false]) {
    testWidgets('the chips read apart, ${inked ? 'inked' : 'coloured'}', (
      tester,
    ) async {
      usePhone(tester, const Size(412, 860));
      const chips = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FightEffectChip(effect: FightEffect.stun, label: 'Stun', badge: '1'),
          FightEffectChip(
            effect: FightEffect.shocked,
            label: 'Shocked',
            badge: '1',
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: Center(
              child: inked ? const TowerPanelStyle(child: chips) : chips,
            ),
          ),
        ),
      );
      expect(find.byType(FightEffectChip), findsNWidgets(2));
      expect(find.bySemanticsLabel('Stun 1'), findsOneWidget);
      expect(find.bySemanticsLabel('Shocked 1'), findsOneWidget);
    });
  }
}
