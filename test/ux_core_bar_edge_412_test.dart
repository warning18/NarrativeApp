// the rogue Edge bar fits 412 wide (widgets/core_bars.dart).
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/inker_core.dart';

import 'support/core_bar_check.dart';

void main() {
  testWidgets('rogue Edge bar is on the bottom bar at 412 wide',
      (tester) async {
    inkerCoreOverride = true;
    addTearDown(() => inkerCoreOverride = null);
    await checkCoreBar(tester,
        professionId: 'rogue', barKey: 'edge_bar', width: 412);
  });
}
