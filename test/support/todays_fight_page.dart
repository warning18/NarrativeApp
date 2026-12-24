// The page of the fights before the Tower had its own (story fights keep it):
// a test about its panels stays on it whatever the switch's default.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;

/// Called first in `main`: every test of the file plays on today's page.
void pinTodaysFightPage() {
  final was = simpleFightPage;
  setUp(() => simpleFightPage = false);
  tearDown(() => simpleFightPage = was);
}
