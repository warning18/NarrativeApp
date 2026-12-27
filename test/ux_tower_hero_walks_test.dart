// The user's "sometimes the animation sprite of the player disappears, only the
// shadow is left" (18 December): the humans have no walk sheet, so while the
// hero walked in (and when he leaves) nothing was drawn but his shadow. He is
// drawn whenever he walks, with his standing frame when no walk sheet exists,
// and his shadow is never drawn alone.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';

Future<dynamic> _painter(WidgetTester tester, String race) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: TowerBonfireStage(
          key: ValueKey(race),
          band: 1,
          raceId: race,
          professionId: 'warrior',
        ),
      ),
    ),
  );
  await tester.runAsync(() async {
    for (var i = 0; i < 40; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 25));
      await tester.pump();
    }
  });
  // He has been walking in for under a second or two of the stage's clock.
  await tester.pump(const Duration(milliseconds: 100));
  return tester
      .widget<CustomPaint>(find.byKey(const Key('tower_bonfire')))
      .painter;
}

void main() {
  setUp(() => towerBonfireOn = true);
  tearDown(() => towerBonfireOn = false);

  for (final race in ['human', 'elf']) {
    testWidgets('a $race is drawn while he walks in, not only his shadow', (
      tester,
    ) async {
      final painter = await _painter(tester, race);
      // ignore: avoid_dynamic_calls
      expect(
        painter.hero,
        isNotNull,
        reason:
            'the hero sheet is drawn (the walk sheet or his standing frame)',
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
