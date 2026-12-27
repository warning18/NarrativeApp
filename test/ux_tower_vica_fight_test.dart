// Vica in the Tower fight (2.10.416): docked at the top, she says a fight
// first only while the fight is calm and only for what is on the screen (a
// gold frame on it); Got it reads it away.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_vica.dart';

import 'support/pump.dart';

void main() {
  setUp(() => towerDiscoveryOn = true);
  tearDown(() => towerDiscoveryOn = false);

  Finder key(String k) => find.byKey(Key(k));

  testWidgets('calm only, on screen only, Got it reads it', (tester) async {
    SharedPreferences.setMockInitialValues({
      'tower_discovery_v1': '{"unlocked":[]}',
    });
    usePhone(tester, const Size(412, 892));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final calm = ValueNotifier(false);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: ValueListenableBuilder<bool>(
              valueListenable: calm,
              builder: (_, c, __) => Stack(
                children: [
                  const Positioned(
                    top: 300,
                    left: 20,
                    child: TowerVicaTarget(
                      id: 'kept',
                      child: SizedBox(width: 200, height: 48),
                    ),
                  ),
                  TowerVicaDock(calm: c),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    final d = container.read(towerDiscoveryProvider.notifier);
    // The odds' pips are not on this screen: their line waits.
    d.reach('odds');
    d.reach('kept');
    await tester.pump();
    await tester.pump();
    expect(key('tower_reveal_kept'), findsNothing, reason: 'not calm');
    calm.value = true;
    await tester.pump();
    await tester.pump();
    expect(key('tower_reveal_odds'), findsNothing, reason: 'no pips here');
    expect(key('tower_reveal_kept'), findsOneWidget);
    expect(key('tower_vica_light'), findsOneWidget);
    await tester.tap(key('tower_vica_ok'));
    await tester.pump();
    await tester.pump();
    expect(key('tower_reveal_kept'), findsNothing);
    expect(container.read(towerDiscoveryProvider).pending, ['odds']);
  });
}
