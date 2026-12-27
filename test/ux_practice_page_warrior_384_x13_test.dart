// The practice on the new fight page with the phone's text at 1.3x: the
// guide's sheet at the top of the scene still fits its words and covers no
// figure or plate (one fight per file).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/practice_page_walk.dart';

void main() {
  testWidgets(
    'practice page, warrior 384x832, text x1.3: the sheet fits',
    (tester) => walkPracticePage(
      tester,
      'warrior',
      const Size(384, 832),
      textScale: 1.3,
    ),
    timeout: const Timeout(Duration(minutes: 4)),
  );
}
