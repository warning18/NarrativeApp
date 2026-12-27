// The health by the fire with large text (QA's recount of fire B): its plate
// over the hero never runs over its room, at 1.3x and 2x, numbers in full.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_fire_bare.dart';

import 'support/fonts.dart';

void main() {
  setUpAll(loadAppFonts);
  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('the fire health at ${scale}x stays in its 128 dp', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: const Center(
              child: SizedBox(
                width: 128,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: TowerFireHealth(now: 113, max: 129),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      final plate = tester.getRect(find.byKey(const Key('tower_fire_health')));
      expect(plate.width, lessThanOrEqualTo(128.5), reason: '$plate');
      expect(find.text('113/129'), findsOneWidget);
    });
  }
}
