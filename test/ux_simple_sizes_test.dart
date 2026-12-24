// The simple fight page's sizes (the user, 24 Dec 2026): under 700 dp high the
// hero is drawn at 0.83 of today's size (2.0 against 2.4 dp per image pixel)
// and the die is smaller; larger phones keep today's sizes.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleDieSizeOf, simpleDieZoneOf, simpleFoeLiftOf, simpleHeroPxOf;

void main() {
  test('screens under 700 dp: the hero at 0.83, the die smaller', () {
    for (final h in [568.0, 640.0, 699.0]) {
      expect(simpleHeroPxOf(h), 2.0, reason: '$h');
      expect(simpleHeroPxOf(h) / 2.4, closeTo(0.83, 0.01));
      expect(simpleDieSizeOf(h), 76.0, reason: '$h');
      expect(simpleDieZoneOf(h), 208.0, reason: '$h');
    }
  });

  test('larger phones keep today\'s sizes', () {
    for (final h in [700.0, 800.0, 860.0, 932.0]) {
      expect(simpleHeroPxOf(h), 2.4, reason: '$h');
      expect(simpleDieSizeOf(h), 96.0, reason: '$h');
      expect(simpleDieZoneOf(h), greaterThanOrEqualTo(228.0), reason: '$h');
    }
  });

  test('tall screens lift the foes so the hero keeps a gap', () {
    expect(simpleFoeLiftOf(640), 0.0);
    expect(simpleFoeLiftOf(800), closeTo(20, 0.5));
    expect(simpleFoeLiftOf(900), closeTo(32, 0.5));
  });
}
