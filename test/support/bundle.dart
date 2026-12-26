// A test file that has more than one testWidgets and opens the Tower (or
// anything else that loads its pages lazily through the shared rootBundle)
// calls this at the top of main(): the bundle is emptied before each test.
// Without it a loadString started in the first test's fake-async zone stays
// cached and the next test waits on it for ever ("Still gathering the
// pages..."). Not in test/flutter_test_config.dart: for every test it made
// each one reload its assets, which timed out test/city_chart_live_test.dart
// on CI's slower runners.
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart' show setUp;

void freshBundlePerTest() => setUp(rootBundle.clear);
