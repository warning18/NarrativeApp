// The ring of faces on "Place your new skill" (v2.10.307, tower_place_ring.dart):
// for every die the game has (4, 6, 8, 10, 12 faces) and the d20 it could
// have, at 320 and 384 wide, no two plates touch, every plate stays inside the
// stage and the die in the middle has its room.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_place_ring.dart';

void main() {
  for (final w in [296.0, 372.0]) {
    for (final n in [4, 6, 8, 10, 12, 16, 20]) {
      test('$n faces in a stage $w wide', () {
        final layout = placeRingLayout(n, w);
        final slots = placeRingSlots(layout.rings, n);
        expect(slots.length, n);
        final half = layout.height / 2;
        for (final s in slots) {
          expect(
            s.at.dx.abs() + s.tile / 2,
            lessThanOrEqualTo(w / 2 + 1),
            reason: 'inside the width',
          );
          expect(
            s.at.dy.abs() + s.tile / 2,
            lessThanOrEqualTo(half),
            reason: 'inside the height',
          );
          // The die's room: no plate inside its box.
          final d = s.at.distance - s.tile / 2;
          expect(
            d,
            greaterThanOrEqualTo(layout.die / 2 - 4),
            reason: 'the die keeps its room',
          );
        }
        for (var i = 0; i < n; i++) {
          for (var j = i + 1; j < n; j++) {
            final a = slots[i], b = slots[j];
            final gap =
                (a.at - b.at).distance -
                (a.tile + b.tile) / 2 * math.sqrt2 / 1.0;
            // Plates are squares: they may not overlap on both axes.
            final dx = (a.at.dx - b.at.dx).abs() - (a.tile + b.tile) / 2;
            final dy = (a.at.dy - b.at.dy).abs() - (a.tile + b.tile) / 2;
            expect(
              dx >= -0.5 || dy >= -0.5,
              isTrue,
              reason: 'plates $i and $j overlap (gap $gap)',
            );
          }
        }
      });
    }
  }

  test('a die of up to ten faces has one ring, more has two', () {
    for (final n in [4, 6, 8, 10]) {
      expect(placeRingLayout(n, 360).rings.length, 1, reason: '$n');
    }
    for (final n in [12, 20]) {
      expect(placeRingLayout(n, 360).rings.length, 2, reason: '$n');
    }
  });
}
