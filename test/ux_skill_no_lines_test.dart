// The skill effects draw no generated lines (the user: "remove the lines code
// generated triggered on almost every skill"): the slash strokes across the
// panel on every blow and the rays of the poison fist are gone from the
// Tower's panel effects (fight_panel_fx.dart); the frame flash, the bar's
// chunk, the number, the embers and the poison's drips stay. QA's painter
// guard plays every skill; this one keeps the file itself free of a stroke.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the panel effects have no line stroke', () {
    final source = File('lib/screens/fight/fight_panel_fx.dart')
        .readAsStringSync();
    expect(
      source.contains('drawLine('),
      isFalse,
      reason: 'a generated line is back in the panel effects',
    );
    expect(source.contains('_line('), isFalse);
    expect(
      source.contains('void slash('),
      isFalse,
      reason: 'the blow\'s slash strokes are back',
    );
  });
}
