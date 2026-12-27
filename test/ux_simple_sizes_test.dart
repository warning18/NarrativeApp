// The simple fight page's sizes (the user, 24 Dec 2026): under 700 dp high the
// hero is drawn at 0.83 of today's size (2.0 against 2.4 dp per image pixel)
// and the die is smaller; larger phones keep today's sizes.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/fight_screen.dart'
    show
        simpleDieSizeOf,
        simpleDieZoneOf,
        simpleFoeLiftOf,
        simpleHeroPxOf,
        simpleSceneStep,
        simpleStripShare;

void main() {
  // The base sizes are the scene's step 0; steps 1 and 2 (v2.10.501) draw the
  // figures smaller and give the die strip back what they free.
  late int was;
  setUp(() {
    was = simpleSceneStep;
    simpleSceneStep = 0;
  });
  tearDown(() => simpleSceneStep = was);

  test('the figure steps give the die strip back what they free (dp)', () {
    final base = simpleDieZoneOf(640);
    simpleSceneStep = 1;
    // The strip is 0.75 of its old height (26 December): so is what it gets.
    expect(simpleDieZoneOf(640) - base, closeTo(14.0 * simpleStripShare, .01));
    simpleSceneStep = 2;
    expect(simpleDieZoneOf(640) - base, closeTo(26.0 * simpleStripShare, .01));
    expect(
      simpleDieZoneOf(832) - 228.0 * simpleStripShare,
      closeTo(26.0 * simpleStripShare, .01),
    );
  });

  test('screens under 700 dp: the hero at 0.83, the die smaller', () {
    for (final h in [568.0, 640.0, 699.0]) {
      expect(simpleHeroPxOf(h), 2.0, reason: '$h');
      expect(simpleHeroPxOf(h) / 2.4, closeTo(0.83, 0.01));
      expect(simpleDieSizeOf(h), 76.0, reason: '$h');
      expect(simpleDieZoneOf(h), 208.0 * simpleStripShare, reason: '$h');
    }
  });

  test('larger phones keep today\'s sizes', () {
    for (final h in [700.0, 800.0, 860.0, 932.0]) {
      expect(simpleHeroPxOf(h), 2.4, reason: '$h');
      expect(simpleDieSizeOf(h), 96.0, reason: '$h');
      expect(
        simpleDieZoneOf(h),
        greaterThanOrEqualTo(228.0 * simpleStripShare),
        reason: '$h',
      );
    }
  });

  test('tall screens lift the foes so the hero keeps a gap', () {
    expect(simpleFoeLiftOf(640), 0.0);
    expect(simpleFoeLiftOf(800), closeTo(20, 0.5));
    expect(simpleFoeLiftOf(900), closeTo(32, 0.5));
  });
}
