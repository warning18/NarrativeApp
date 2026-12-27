// The caster's "no Mana face" line (#1861) reads on every ground it stands
// on, at 4.5:1 or more: light sand on its own dark chip (the floor's brick,
// a clan's colour behind the oath), a dark rust on a card's paper.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_no_ink.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('on its chip, whatever is behind it', () {
    expect(
      _contrast(towerNoInkText, towerNoInkChip),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('on a card\'s paper (the die and oath panels, D7B594)', () {
    // The parchment's main tone, measured on the drawn panel.
    const paper = Color(0xFFD7B594);
    expect(_contrast(towerNoInkOnPaper, paper), greaterThanOrEqualTo(4.5));
  });

  testWidgets('the chip is solid: no ground shows through', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: TowerNoInkChip('No Mana face'))),
      ),
    );
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(TowerNoInkChip),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect((box.decoration as BoxDecoration).color!.a, 1.0);
  });
}
