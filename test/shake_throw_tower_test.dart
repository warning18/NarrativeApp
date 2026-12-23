// Shake to throw in a Tower fight (v2.10.450): a shake throws as the
// "Roll Dice" button does, once; never a reroll; never with a dialog over
// the fight.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shake_fight_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows;
import 'support/fake_shake_sensor.dart';

void main() {
  testWidgets('a shake throws once; a second one never rerolls',
      (tester) async {
    final sensor = FakeShakeSensor();
    await enterShakeFight(tester, sensor);
    expect(sensor.listening, isTrue, reason: 'a throw is possible');
    expect(shows('Confirm'), isFalse);

    sensor.shake();
    await tester.pump();
    await pumpUntil(tester, () => shows('Confirm'));
    // Thrown: the round waits for Confirm or Reroll, and the sensor stops.
    final rerolls = rerollLabel();
    expect(rerolls, isNotNull);
    await tester.pump();
    expect(sensor.listening, isFalse, reason: 'no reroll by a shake');

    sensor.shake();
    await tester.pump();
    await settle(tester);
    expect(rerollLabel(), rerolls, reason: 'the shake spent no reroll');

    // Confirmed: the foes' turn, then the next round's first throw.
    await tester.tap(find.text('Confirm'));
    await settle(tester);
    await pumpUntil(tester, () => shows('Roll Dice'));
    for (var i = 0; i < 40 && !sensor.listening; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(sensor.listening, isTrue);

    // A dialog over the fight: the sensor stops, a shake throws nothing.
    final context = tester.element(find.text('Roll Dice'));
    unawaited(showDialog<void>(
        context: context,
        builder: (_) => const AlertDialog(content: Text('over the fight'))));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(sensor.listening, isFalse);
    sensor.shake();
    await tester.pump();
    expect(shows('Confirm'), isFalse);
    Navigator.of(tester.element(find.text('over the fight'))).pop();
    await settle(tester);
    expect(sensor.listening, isTrue);

    // The app paused: the sensor stops; back in front, it listens again.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(sensor.listening, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(sensor.listening, isTrue);

    // The sensor fails: it stops for the fight, and the button still throws.
    sensor.fail();
    await tester.pump();
    expect(sensor.listening, isFalse);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Roll Dice'));
    await tester.pump();
    await pumpUntil(tester, () => shows('Confirm'));
  });
}
