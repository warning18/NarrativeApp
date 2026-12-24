// The December review, #1812: once Confirm is tapped the round is played, so
// Bastion's arts, Blood Price and the spells wait for the next round. Before,
// the Fury (or the mana) was paid for a strike already resolved.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/widgets/spells_panel.dart';

import 'dec_fight_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  testWidgets('no Fury art between Confirm and the foes\' turn',
      (tester) async {
    final fight = await enterDecFight(tester,
        professionId: 'warrior', faces: [slashFace], foes: [sturdyFoe()]);
    final api = carverFuryApi!;
    await fight.roll();
    await tapWhenEnabled(tester, 'Reroll (2)');
    await pumpUntil(tester, () => shows('Reroll (1)'));
    await settle(tester);
    expect(api.fury(), 2);
    expect(api.canUseArt('shoulderIn'), isTrue, reason: 'before Confirm');
    await tapWhenEnabled(tester, 'Confirm');
    await tester.pump();
    expect(api.canUseArt('shoulderIn'), isFalse, reason: 'after Confirm');
    api.useArt('shoulderIn');
    expect(api.fury(), 2, reason: 'nothing paid');
    await fight.nextRound(1);
    expect(api.canUseArt('shoulderIn'), isTrue, reason: 'the next round');
    await fight.end();
  });

  testWidgets('no spell between Confirm and the foes\' turn', (tester) async {
    final fight = await enterDecFight(tester, professionId: 'mage', faces: [
      guardFace
    ], foes: [
      sturdyFoe()
    ], session: {
      'knownSpellIds': ['spell_mana_bolt'],
      'mana': 6,
      'maxMana': 6,
    });
    SpellsButton button() => tester.widget(find.byType(SpellsButton));
    await fight.roll();
    expect(button().onTap, isNotNull, reason: 'before Confirm');
    await tapWhenEnabled(tester, 'Confirm');
    await tester.pump();
    expect(button().onTap, isNull, reason: 'after Confirm');
    await fight.nextRound(1);
    expect(button().onTap, isNotNull, reason: 'the next round');
    await fight.end();
  });
}
