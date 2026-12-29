// The fight's spells sit behind one "Spells n/m" button (v2.10.368): a test
// that casts one opens the list, then taps the spell's row.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Opens the Spells list and taps the row of [spellId] (a spells.json id).
Future<void> tapSpell(WidgetTester tester, String spellId) async {
  await tester.tap(find.byKey(const Key('spells_button')));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  final row = find.byKey(Key('spell_row_$spellId'));
  expect(row, findsOneWidget, reason: 'the list has no row for $spellId');
  await tester.tap(row);
}
