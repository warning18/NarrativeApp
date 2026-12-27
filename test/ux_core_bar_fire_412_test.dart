// the cleric Fire bar fits 412 wide (widgets/core_bars.dart).
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/kindler_core.dart';

import 'support/core_bar_check.dart';
import 'support/todays_fight_page.dart';

void main() {
  pinTodaysFightPage();
  testWidgets('cleric Fire bar is on the bottom bar at 412 wide', (
    tester,
  ) async {
    kindlerCoreOverride = true;
    addTearDown(() => kindlerCoreOverride = null);
    await checkCoreBar(
      tester,
      professionId: 'cleric',
      barKey: 'fire_bar',
      width: 412,
    );
  });
}
