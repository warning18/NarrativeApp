// Shake to throw (v2.10.450): the phone's accelerometer behind a small
// interface, so the fight listens to it only while a throw is possible and
// the tests feed it made-up shakes (FakeShakeSensor in the tests).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../data/shake_detector.dart' show ShakeSample;

/// The accelerometer's readings, while listened to.
abstract class ShakeSensor {
  /// The readings, gravity included; an error when the phone has none.
  Stream<ShakeSample> samples();
}

/// The phone's accelerometer (sensors_plus), read every 20 ms: listened to
/// only while subscribed, so it stops with the subscription.
class DeviceShakeSensor implements ShakeSensor {
  const DeviceShakeSensor();

  @override
  Stream<ShakeSample> samples() {
    final clock = Stopwatch()..start();
    return accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
        .map((e) => ShakeSample(e.x, e.y, e.z, clock.elapsed));
  }
}

/// The sensor the fight listens to (the tests override it).
final shakeSensorProvider = Provider<ShakeSensor>((ref) {
  return const DeviceShakeSensor();
});

/// Whether the phone gives accelerometer readings: the first reading within
/// [shakeProbeTimeout] says yes; an error or none says no (the setting then
/// says it is not available here).
final shakeAvailableProvider = FutureProvider<bool>((ref) async {
  final sensor = ref.watch(shakeSensorProvider);
  try {
    await sensor.samples().first.timeout(shakeProbeTimeout);
    return true;
  } catch (_) {
    return false;
  }
});

/// How long the setting waits for a first reading.
const Duration shakeProbeTimeout = Duration(seconds: 2);
