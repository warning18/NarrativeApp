// The practice on the new fight page, cleric on a 384x832 phone: the guide's
// words never cover a figure or a plate (one fight per file).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/practice_page_walk.dart';

void main() {
  testWidgets(
    'practice page, cleric 384x832: nothing covered',
    (tester) => walkPracticePage(tester, 'cleric', const Size(384, 832)),
    timeout: const Timeout(Duration(minutes: 4)),
  );
}
