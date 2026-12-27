// The practice on the new fight page, a Drawer who rerolls twice a round
// and never casts (QA's replay, 384x832): the lesson still reaches its last
// step, End practice always there, never a dead page (one fight per file).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/practice_page_walk.dart';

void main() {
  testWidgets(
    'practice page, a mage who only rerolls: never a dead page',
    (tester) => walkPracticePage(
      tester,
      'mage',
      const Size(384, 832),
      rerollAlways: true,
    ),
    timeout: const Timeout(Duration(minutes: 6)),
  );
}
