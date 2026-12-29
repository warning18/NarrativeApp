// Vica presents the Tower's firsts (2.10.415): she walks to what has just
// arrived and says its line in the practice bubble, one at a time; the tab she
// presents stays tappable under her and a tap on it reads her line away; with
// reduced motion she is there at once. One line a floor at most (#1863).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_vica.dart'
    show towerVicaNewVisit;

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart' show climb152, runPrefs152;
import 'support/tower_panel.dart';

void main() {
  setUp(() => towerDiscoveryOn = true);
  tearDown(() => towerDiscoveryOn = false);

  Finder key(String k) => find.byKey(Key(k));

  // One test for every case (a second one in a file leaks the first's state).
  testWidgets('one line at a time, the tab stays tappable, reduced motion',
      (tester) async {
    mockTts();
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      'tower_inventory_hint_seen': true,
      ...runPrefs152(climb152(5, events: 0)),
      // The flag's line (floor 1, 2.10.445) already said: this case is the
      // tabs' lines.
      'tower_discovery_v1': '{"unlocked":["gold","marks","weather","kept",'
          '"fast","odds","flag"]}',
    });
    usePhone(tester, const Size(384, 832));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MediaQuery(
            data: MediaQueryData(size: Size(384, 832), disableAnimations: true),
            child: MaterialApp(home: TowerFloorScreen()))));
    await settleRounds(tester, rounds: 30, realMs: 30);
    final d = container.read(towerDiscoveryProvider.notifier);
    d.reach('stats');
    d.reach('gear');
    await settleRounds(tester, rounds: 6, realMs: 20);
    // Reduced motion: she sits by the tab at once, one bubble only.
    expect(key('tower_vica_line_portrait'), findsOneWidget);
    expect(key('tower_reveal_stats'), findsOneWidget);
    expect(key('tower_reveal_gear'), findsNothing, reason: 'one at a time');
    // The Stats tab under her still opens, and that reads her line.
    await openTowerTab(tester, 'stats');
    await settleRounds(tester, rounds: 6, realMs: 20);
    expect(key('tower_reveal_stats'), findsNothing);
    // A tap on the ringed tab does what the line says, in one tap.
    expect(key('tower_bookmark_panel_stats'), findsOneWidget);
    expect(container.read(towerDiscoveryProvider).pending, ['gear']);
    await tester.tap(key('tower_bookmark_close'));
    await settleRounds(tester, rounds: 6, realMs: 20);
    // One line a floor (#1863): the Gear's waits for the next floor.
    expect(key('tower_reveal_gear'), findsNothing, reason: 'one line a floor');
    expect(key('tower_vica_line_portrait'), findsNothing);
    // On the next floor (a new visit here), the next line, and Got it sends
    // her away.
    towerVicaNewVisit();
    await openTowerTab(tester, 'stats');
    await settleRounds(tester, rounds: 6, realMs: 20);
    await tester.tap(key('tower_bookmark_close'));
    await settleRounds(tester, rounds: 6, realMs: 20);
    expect(key('tower_reveal_gear'), findsOneWidget);
    await tester.tap(key('tower_vica_line_tap'));
    await settleRounds(tester, rounds: 6, realMs: 20);
    expect(key('tower_vica_line_portrait'), findsNothing);
    expect(container.read(towerDiscoveryProvider).pending, isEmpty);
  });
}
