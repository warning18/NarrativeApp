// The dice that are not cubes: the shape for every size, how long each rolls,
// and the fight's die on any shape.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/die_3d.dart';
import 'package:narrative_data_app/widgets/die_poly3d.dart';
import 'package:narrative_data_app/widgets/die_art.dart';
import 'package:narrative_data_app/widgets/die_skins.dart';
import 'package:narrative_data_app/widgets/poly_die.dart';

final Map<String, dynamic> _dice = jsonDecode(
  File('assets/gamedata/dice.json').readAsStringSync(),
) as Map<String, dynamic>;

void main() {
  test('every die size has its shape, a d7 reads as the next size up', () {
    expect([4, 6, 8, 10, 12, 20].map(dieShapeOf), [
      DieShape.d4,
      DieShape.d6,
      DieShape.d8,
      DieShape.d10,
      DieShape.d12,
      DieShape.d20,
    ]);
    expect(dieShapeOf(7), DieShape.d8);
    expect(dieShapeOf(3), DieShape.d4);
    // No die has two faces: the coin is no shape a count gives any more.
    expect(dieShapeOf(2), DieShape.d4);
    expect(dieShapeOf(16), DieShape.d20);
  });

  test('larger dice roll longer, a d20 clearly longer than a d4', () {
    var last = Duration.zero;
    for (final n in [2, 4, 6, 8, 10, 12, 20]) {
      expect(dieRollDuration(n), greaterThanOrEqualTo(last), reason: 'd$n');
      last = dieRollDuration(n);
    }
    expect(
      dieRollDuration(20).inMilliseconds,
      greaterThan(2 * dieRollDuration(4).inMilliseconds),
    );
  });

  testWidgets('the fight\'s die takes any shape and bursts on landing', (
    tester,
  ) async {
    for (final shape in DieShape.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: Die3D(
              faces: [
                for (var i = 0; i < 6; i++)
                  DieCubeFace(glyph: Text('$i'), color: Colors.primaries[i]),
              ],
              accent: Colors.amber,
              size: 46,
              shape: shape,
              skin: dieSkinOf('tearglass_die'),
              fx: DieFx.strike,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      // The solids (d4, d8, d10, d12, d20) are real 3D from v1.903 and the d6
      // the cube (a coin falls to a d4).
      expect(
        find.byType(PolyDie3D),
        shape == DieShape.d6 ? findsNothing : findsOneWidget,
        reason: shape.name,
      );
      expect(tester.takeException(), isNull, reason: shape.name);
    }
  });

  test('every die of dice.json has art, bar the plain first one', () {
    expect(dieHasArt('starter_die'), isFalse);
    expect(dieHasArt('tearglass_die'), isTrue);
    final ids = _dice.keys;
    final missing = [
      for (final id in ids)
        if (!dieHasArt(id)) id,
    ];
    expect(missing, ['starter_die']);
  });
}
