// the ranger Aim bar fits 412 wide (widgets/core_bars.dart).
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/tracker_core.dart';

import 'support/core_bar_check.dart';
import 'support/todays_fight_page.dart';

void main() {
  pinTodaysFightPage();
  testWidgets('ranger Aim bar is on the bottom bar at 412 wide', (
    tester,
  ) async {
    trackerCoreOverride = true;
    addTearDown(() => trackerCoreOverride = null);
    await checkCoreBar(
      tester,
      professionId: 'ranger',
      barKey: 'aim_bar',
      width: 412,
    );
  });
}
