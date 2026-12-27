// The practice on the new fight page, warrior on a 320x640 phone: the guide's
// words never cover a figure or a plate (one fight per file).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/practice_page_walk.dart';

void main() {
  testWidgets(
    'practice page, warrior 320x640: nothing covered',
    (tester) => walkPracticePage(tester, 'warrior', const Size(320, 640)),
    timeout: const Timeout(Duration(minutes: 4)),
  );
}
