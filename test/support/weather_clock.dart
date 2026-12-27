// QA: the Tower's weather clock put back to a stated time, for the guards
// that measure what the weather paints (test/qa_tower_weather_layer_test.dart)
// and must give the same numbers whatever ran before.
//
// The clock of a screen's pieces (how long they have been under the sky: the
// height of their caps, the rain's wet, the time of the snow's field) does
// not start from a number a test can set once:
//
// - a scope that mounts starts from InkWeatherStore, LESS the real seconds
//   since the store was written (InkWeatherStore.restore: the time away, by
//   DateTime.now, in whole seconds). A test that boots slowly (the first of
//   a process, a busy runner) starts half a second or a second earlier;
// - a change of sky carries the clock on (WeatherScope._start, keepSeconds),
//   so a case starts from wherever the cases before it left it.
//
// The one way to start it again from outside lib/ is a frame of reduce
// motion: the scope takes a new clock when reduce motion changes, and with
// it off again it reads the store. So: a frame with reduce motion on, the
// store written at that instant (no real second goes by), and reduce motion
// off again; what the caller changes in between (a sky) is built on the
// second frame, with the clock at the stated time.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/ink/ink_weather.dart';

/// The seconds of the weather clock the screen's pieces read, or null when
/// no piece under a weather scope is on the screen.
double? weatherClockSeconds() {
  for (final e in find.byType(InkWeatherPiece).evaluate()) {
    final clock = inkWeatherClockOf(e);
    if (clock != null) return clock.seconds.value;
  }
  return null;
}

/// Starts the weather clock of the scopes on the screen again, at [seconds]
/// (those kept under [id], the Tower's). [change] is run between the two
/// frames: what it sets (a sky, a season) is built with the new clock. Two
/// frames of no time; the layers that move start again with it.
Future<void> restartWeatherClock(
  WidgetTester tester,
  double seconds, {
  String id = 'tower',
  VoidCallback? change,
}) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pump();
  InkWeatherStore.reset();
  InkWeatherStore.save(id, seconds);
  tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
  change?.call();
  await tester.pump();
}
