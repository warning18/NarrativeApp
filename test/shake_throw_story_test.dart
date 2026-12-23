// Shake to throw stays out of the story's fights (v2.10.450): the sensor is
// never listened to there, the setting on.
import 'package:flutter_test/flutter_test.dart';

import 'shake_fight_harness.dart';
import 'skill_fight_harness.dart' show settle, shows;
import 'support/fake_shake_sensor.dart';

void main() {
  testWidgets('a story fight: no listening, a shake throws nothing',
      (tester) async {
    final sensor = FakeShakeSensor();
    await enterShakeFight(tester, sensor, tower: false);
    expect(sensor.listens, 0);
    sensor.shake();
    await tester.pump();
    await settle(tester);
    expect(shows('Confirm'), isFalse);
    expect(shows('Roll Dice'), isTrue);
  });
}
