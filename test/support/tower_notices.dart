// The Tower's notices wait for a tap (2.10.551): a test that plays the floor
// closes them first, as a player does.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump.dart';

/// Taps away the floor's arrival (its weather, its warden, its Elite...) while
/// one is up. That tap is the notice's own: it goes no further.
Future<void> closeTowerArrival(WidgetTester tester) async {
  final notice = find.byKey(const Key('tower_arrival'));
  for (var i = 0; i < 5 && notice.evaluate().isNotEmpty; i++) {
    await tester.tapAt(tester.getCenter(notice.first));
    await settleRounds(tester, rounds: 8, realMs: 20);
  }
  expect(notice, findsNothing, reason: 'a tap closes the arrival');
}
