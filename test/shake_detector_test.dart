// Shake to throw (v2.10.450): what counts as a shake, and what never does.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/shake_detector.dart';

/// A reading of [g] along one axis at [ms].
ShakeSample at(int ms, double g) =>
    ShakeSample(0, 0, g * shakeGravity, Duration(milliseconds: ms));

/// How many shakes [samples] make.
int shakes(Iterable<ShakeSample> samples) {
  final d = ShakeDetector();
  return samples.where(d.add).length;
}

void main() {
  test('three swings past 2.7 g within the window: one shake', () {
    expect(shakes([at(0, 1), at(100, 3), at(250, 3.1), at(400, 2.9)]), 1);
  });

  test('walking, a brisk step, the phone at rest: never', () {
    expect(
        shakes([
          for (var t = 0; t < 20000; t += 20) at(t, t % 500 < 40 ? 1.6 : 1)
        ]),
        0);
    expect(shakes([for (var t = 0; t < 10000; t += 400) at(t, 2.2)]), 0);
    expect(shakes([for (var t = 0; t < 5000; t += 20) at(t, 1)]), 0);
  });

  test('the phone put down: one hard bump (a burst) is not a shake', () {
    expect(shakes([at(0, 1), at(20, 3.5), at(40, 4.0), at(60, 3.2), at(80, 1)]),
        0);
    // Two bumps far apart: neither.
    expect(shakes([at(0, 3.5), at(2000, 3.5), at(4000, 3.5)]), 0);
  });

  test('one shake, one throw: none counts during the rest after it', () {
    final d = ShakeDetector();
    final first = [at(0, 3), at(150, 3), at(300, 3)].where(d.add).length;
    final during = [at(600, 3), at(750, 3), at(900, 3)].where(d.add).length;
    final after = [at(1900, 3), at(2050, 3), at(2200, 3)].where(d.add).length;
    expect([first, during, after], [1, 0, 1]);
  });

  test('a reset forgets the jolts already seen', () {
    final d = ShakeDetector();
    expect(d.add(at(0, 3)), isFalse);
    expect(d.add(at(150, 3)), isFalse);
    d.reset();
    expect(d.add(at(300, 3)), isFalse);
  });

  test('the strength reads alike whatever the phone\'s angle', () {
    const s = ShakeSample(5.66, 5.66, 5.66, Duration.zero);
    expect(s.g, closeTo(1.0, .01));
  });
}
