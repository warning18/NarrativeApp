// A story fight with the ranger plays as before (v2.10.375: the reworked
// callings are Tower only). See story_callings_unchanged_test.dart.
import 'package:flutter_test/flutter_test.dart';

import 'support/story_calling_check.dart';

void main() {
  testWidgets(
    'a story fight with the ranger plays as before',
    (tester) => storyFightUnchanged(tester, 'ranger'),
  );
}
