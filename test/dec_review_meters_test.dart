// The December review, #1824 and #1814: the callings' meters follow the face
// on the table. A Luck nudge pays them as a roll does; a foe's Hex pays them
// once, for the face that stays; the Tracker's CALLED SHOT sign shows only
// while the face on the table would fire it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/inker_core.dart';
import 'package:narrative_data_app/combat/tracker_core.dart';

import 'dec_fight_harness.dart';
import 'skill_fight_harness.dart' show settle, shows;
import 'support/todays_fight_page.dart';

void main() {
  pinTodaysFightPage();
  testWidgets('a nudge onto a strike carves the Edge', (tester) async {
    final fight = await enterDecFight(tester,
        professionId: 'rogue',
        faces: [guardFace, guardFace, slashFace, slashFace],
        foes: [sturdyFoe()],
        session: {'luck': 6},
        modifiers: const EncounterModifiers(
            tower: true, calmOpening: true, practiceFaces: [0]));
    await fight.roll();
    expect(inkerEdgeApi!.edge(), 0, reason: 'a Guard');
    await tester.longPress(find.byKey(const ValueKey('die_cube_player')));
    await settle(tester);
    await tester.tap(find.textContaining('Nudge to'));
    await settle(tester);
    expect(fight.dice, contains('Attack'));
    expect(inkerEdgeApi!.edge(), 1);
    await fight.end();
  });

  Future<DecFight> hexed(WidgetTester tester, String professionId,
      List<Map<String, dynamic>> faces,
      {bool decFixes = true}) async {
    final fight = await enterDecFight(tester,
        professionId: professionId,
        faces: faces,
        foes: [
          sturdyFoe({
            'skillMoves': [always('hex_of_ill_luck')],
          })
        ],
        modifiers: EncounterModifiers(
            tower: true,
            calmOpening: true,
            towerDecFixes: decFixes,
            practiceFaces: const [0, 0]));
    // Round one: the Hex is laid on the next throw.
    await fight.roll();
    await fight.confirm();
    return fight;
  }

  testWidgets('a Hex carves one Fury, not two', (tester) async {
    final fight = await hexed(tester, 'warrior', [slashFace]);
    final before = carverFuryApi!.fury();
    await fight.roll();
    expect(carverFuryApi!.fury(), before + 1);
    await fight.end();
  });

  testWidgets('a climb begun before keeps its Hex', (tester) async {
    final fight = await hexed(tester, 'warrior', [slashFace], decFixes: false);
    final before = carverFuryApi!.fury();
    await fight.roll();
    expect(carverFuryApi!.fury(), before + 2);
    await fight.end();
  });

  testWidgets('a Guard hexed into a strike carves the Edge', (tester) async {
    final fight = await hexed(tester, 'rogue', [
      guardFace,
      for (var i = 0; i < 9; i++) slashFace,
    ]);
    final before = inkerEdgeApi!.edge();
    await fight.roll();
    expect(fight.dice, contains('Attack'), reason: 'the Hex turned the Guard');
    expect(inkerEdgeApi!.edge(), before + 1);
    await fight.end();
  });

  testWidgets('CALLED SHOT shows only over a face that fires it',
      (tester) async {
    final fight = await enterDecFight(tester,
        professionId: 'ranger',
        faces: [slashFace, guardFace],
        foes: [sturdyFoe()],
        // Five Guards (Steady Breath), a strike that scatters to 2
        // (Patience), two Guards more, then the strike that fills it.
        modifiers: const EncounterModifiers(
            tower: true,
            calmOpening: true,
            towerFloor: 20,
            practiceFaces: [1, 1, 1, 1, 1, 0, 1, 1, 0]));
    var overGuard = 0, overStrike = 0;
    for (var turn = 0;
        turn < 9 && (overGuard == 0 || overStrike == 0);
        turn++) {
      await fight.roll();
      if (trackerAimApi!.aim() == trackerAimTop) {
        final strike = fight.dice.contains('Attack');
        expect(shows('CALLED SHOT'), strike, reason: fight.dice);
        strike ? overStrike++ : overGuard++;
      }
      await fight.confirm();
    }
    expect(overGuard, greaterThan(0));
    expect(overStrike, greaterThan(0));
    await fight.end();
  });
}
