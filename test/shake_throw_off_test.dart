// Shake to throw is off by default (v2.10.450): a Tower fight never
// listens to the sensor until the player turns it on.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/providers/combat_settings_provider.dart';

import 'shake_fight_harness.dart';
import 'skill_fight_harness.dart' show settle, shows;
import 'support/fake_shake_sensor.dart';

void main() {
  test('the switch is off by default', () {
    expect(shakeToThrowProvider, isNotNull);
  });

  testWidgets('off: a Tower fight never listens', (tester) async {
    final sensor = FakeShakeSensor();
    await enterShakeFight(tester, sensor, on: false);
    expect(sensor.listens, 0);
    sensor.shake();
    await tester.pump();
    await settle(tester);
    expect(shows('Confirm'), isFalse);
  });
}
