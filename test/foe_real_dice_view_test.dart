// The foes' own dice in a Tower fight, as the screen reads them
// (foe_real_dice.dart's FoeRealDiceApi, v2.10.393): each foe's throw, its die
// from the set and the face it landed on, in turn order; the foe acting now;
// and the player's Roll waits until the foes' turn is over. A story fight
// throws none.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/combat/foe_real_dice.dart';

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  testWidgets('a Tower foe throws its own die, acts, and only then the Roll', (
    tester,
  ) async {
    await enterCarverFight(
      tester,
      modifiers: const EncounterModifiers(
        forcedCondition: BattlefieldCondition.highGround,
        forcedGoal: FightGoal.slay,
        tower: true,
        // As every Tower fight: the foes' phase, paced one by one.
        foeDice: true,
        foeRealDice: true,
      ),
    );
    final api = foeRealDiceApi;
    expect(api, isNotNull, reason: 'the hooks are up in a foe-dice fight');
    // Its first throw has landed: the slum thug's die, a face of it.
    final first = api!.throws();
    expect(first, hasLength(1));
    expect(first.single.enemyId, 'slum_thug');
    expect(foeDieFaces.containsKey(first.single.dieId), isTrue);
    expect(
      first.single.face,
      inInclusiveRange(0, foeDieFaces[first.single.dieId]!.length - 1),
    );
    expect(first.single.step, FoeDieStep.landed);
    // The round opens with the foes' phase (their dice thrown): the Roll
    // waits for it.
    for (var i = 0; i < 60 && api.foesTurn(); i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(api.foesTurn(), isFalse, reason: "the player's turn");

    // The round: the player's die, then the foe's turn.
    final seen = <FoeDieStep>{};
    var rollWhileFoes = false;
    void watch() {
      final t = api.throws();
      if (t.isNotEmpty) seen.add(t.single.step);
      if (api.foesTurn() &&
          find
              .widgetWithText(ElevatedButton, 'Roll Dice')
              .evaluate()
              .any((e) => (e.widget as ElevatedButton).onPressed != null)) {
        rollWhileFoes = true;
      }
    }

    api.changes.addListener(watch);
    addTearDown(() => api.changes.removeListener(watch));
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await tapWhenEnabled(tester, 'Confirm');
    for (var i = 0; i < 40 && !api.foesTurn(); i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    while (api.foesTurn()) {
      watch();
      await tester.pump(const Duration(milliseconds: 100));
    }
    await settle(tester);
    expect(
      seen,
      contains(FoeDieStep.acting),
      reason: 'the foe acted on its throw',
    );
    expect(
      rollWhileFoes,
      isFalse,
      reason: 'no Roll while the foes throw or act',
    );
    // The next round's throw has landed again.
    await pumpUntil(tester, () => shows('Roll Dice'));
    expect(api.throws().single.step, FoeDieStep.landed);
    await tester.pump(const Duration(seconds: 3));
  });
}
