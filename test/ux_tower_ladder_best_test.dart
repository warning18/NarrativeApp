// The best-floor pennant on the Tower's rail (Maps' design, option A): a small
// gold pennant in the margin left of the best floor's notch, gone once the
// party is above it; none with no best yet or a best of 30.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_ladder.dart';

void main() {
  Widget app(int floor, int best) => MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: SizedBox(
              height: 600,
              child: TowerLadder(floor: floor, best: best),
            ),
          ),
        ),
      );

  double opacity(WidgetTester t) => t
      .widget<AnimatedOpacity>(find.byKey(const Key('tower_ladder_best')))
      .opacity;

  testWidgets('shown ahead of and on the best floor, gone above it', (
    tester,
  ) async {
    await tester.pumpWidget(app(7, 14));
    expect(opacity(tester), 1);
    await tester.pumpWidget(app(14, 14));
    expect(opacity(tester), 1);
    await tester.pumpWidget(app(15, 14));
    await tester.pump(const Duration(milliseconds: 500));
    expect(opacity(tester), 0);
  });

  testWidgets('none with no best yet, or a best of 30', (tester) async {
    await tester.pumpWidget(app(7, 0));
    expect(find.byKey(const Key('tower_ladder_best')), findsNothing);
    await tester.pumpWidget(app(7, 30));
    expect(find.byKey(const Key('tower_ladder_best')), findsNothing);
    await tester.pumpWidget(app(7, 29));
    expect(find.byKey(const Key('tower_ladder_best')), findsOneWidget);
  });
}
