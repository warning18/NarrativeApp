// The Tower's practice fight for the cleric (lib/tutorial/practice_fight.dart),
// played through: support/practice_walk.dart.
import 'package:flutter_test/flutter_test.dart';

import 'support/practice_walk.dart';

void main() {
  testWidgets(
    'the cleric\'s practice fight plays through and saves nothing',
    (tester) => walkPractice(tester, 'cleric'),
  );
}
