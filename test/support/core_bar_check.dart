// The callings' bars (widgets/core_bars.dart) on the fight's bottom bar: the
// bar shows only when its calling's core is live, fits the screen (nothing
// cut, nothing to swipe) and keeps its pips on one row. One fight per file.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../carver_harness.dart';

Future<void> checkCoreBar(
  WidgetTester tester, {
  required String professionId,
  required String barKey,
  required double width,
}) async {
  await enterCarverFight(
    tester,
    professionId: professionId,
    size: Size(width, 860),
  );
  final bar = find.byKey(Key(barKey));
  expect(bar, findsOneWidget);
  final r = tester.getRect(bar);
  expect(r.left, greaterThanOrEqualTo(0));
  expect(r.right, lessThanOrEqualTo(width));
  expect(r.height, lessThan(90), reason: 'the row and its two quiet lines');
  // The pips (or Fire's meter) and the starters stay on one row by themselves;
  // only the quiet lines under it make the bar taller.
  final row = tester.getRect(find.byKey(Key('${barKey}_row')));
  expect(row.height, lessThan(48), reason: 'the pips keep one row');
  expect(row.right, lessThanOrEqualTo(width));
  expect(tester.takeException(), isNull);
  await tester.pump(const Duration(seconds: 2));
}
