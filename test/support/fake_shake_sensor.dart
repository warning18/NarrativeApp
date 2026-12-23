// A made-up accelerometer for the shake-to-throw tests (v2.10.450).
import 'dart:async';

import 'package:narrative_data_app/data/shake_detector.dart';
import 'package:narrative_data_app/providers/shake_sensor_provider.dart';

/// Readings sent by the test ([shake]); [listening] while the fight or the
/// setting listens.
class FakeShakeSensor implements ShakeSensor {
  final StreamController<ShakeSample> _readings =
      StreamController<ShakeSample>.broadcast();
  int _ms = 0;

  /// Whether anything listens now.
  bool get listening => _readings.hasListener;

  /// How many times something started to listen.
  int listens = 0;

  @override
  Stream<ShakeSample> samples() {
    listens++;
    return _readings.stream;
  }

  /// A clear shake: three swings of 3 g, 150 ms apart, after a pause long
  /// enough that the last shake's rest is over.
  void shake() {
    _ms += 5000;
    for (var i = 0; i < shakeJolts; i++) {
      _ms += 150;
      _readings.add(
          ShakeSample(0, 0, 3 * shakeGravity, Duration(milliseconds: _ms)));
    }
  }

  /// The sensor fails (no sensor on this phone).
  void fail() => _readings.addError(StateError('no sensor'));
}
