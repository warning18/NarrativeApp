// The rule of pinned event answers (under 700) counts the room between the
// phone's bars, not the whole screen: a 360 x 740 phone with its status and
// navigation bars has 668 to draw in, so its answers are pinned.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_event_card.dart';

void main() {
  const bars = FakeViewPadding(top: 24, bottom: 48);
  for (final (size, withBars, pinned) in const [
    (Size(360, 740), true, true),
    (Size(360, 740), false, false),
    (Size(360, 640), true, true),
    (Size(412, 892), true, false),
  ]) {
    testWidgets('$size, bars $withBars: pinned $pinned', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      if (withBars) {
        tester.view.padding = bars;
        tester.view.viewPadding = bars;
      }
      addTearDown(tester.view.reset);
      late bool pin;
      // Under a SafeArea, as on the floor page: it must not hide the bars.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SafeArea(
              child: Builder(
                builder: (c) {
                  pin = towerEventPinned(c);
                  return const SizedBox.expand();
                },
              ),
            ),
          ),
        ),
      );
      expect(pin, pinned);
    });
  }
}
