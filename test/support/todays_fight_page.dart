// The page of the fights before the Tower had its own (story fights keep it):
// a test about its panels stays on it whatever the switch's default.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;

/// Called first in `main`: every test of the file plays on today's page.
/// `--dart-define=QA_UNPIN=true` plays them on the new one, to see which of
/// their promises it does not keep.
void pinTodaysFightPage() {
  if (const bool.fromEnvironment('QA_UNPIN')) return;
  final was = simpleFightPage;
  setUp(() => simpleFightPage = false);
  tearDown(() => simpleFightPage = was);
}
