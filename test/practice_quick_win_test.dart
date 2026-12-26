// The Tower's practice fight, won fast: the page closed by itself before the
// coach's last word. It waits for it now: the coach goes to its last step, the
// page stays, and End practice leaves. (The new page's last step is
// practice_close_page, its own words.)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';

import 'skill_fight_harness.dart' show settle;
import 'support/practice_open.dart';

void main() {
  testWidgets('a quick win waits for the last word', (tester) async {
    await openPractice(tester, 'warrior');
    expect(practiceStepOnScreen(), 'practice_intro');
    int foe() => tester.widget<FightFoePlate>(find.byType(FightFoePlate)).hp;
    for (var i = 0; i < 80 && practiceIsOpen(); i++) {
      if (practiceStepOnScreen() == 'practice_close_page') break;
      await practicePress(tester);
    }
    expect(practiceIsOpen(), isTrue, reason: 'closed before the last word');
    expect(practiceStepOnScreen(), 'practice_close_page');
    expect(foe(), lessThanOrEqualTo(0));
    // However long the player reads, and a tap on the battle, it stays.
    await tester.pump(const Duration(seconds: 10));
    await settle(tester);
    // (The empty edge of the scene: a tap on a figure opens its sheet.)
    await tester.tapAt(const Offset(6, 200));
    await settle(tester);
    expect(practiceIsOpen(), isTrue);
    expect(practiceStepOnScreen(), 'practice_close_page');
    await tester.tap(find.byKey(const Key('practice_next')).first);
    await settle(tester);
    expect(practiceIsOpen(), isFalse);
    expect(find.byKey(const Key('host')), findsOneWidget);
  });
}
