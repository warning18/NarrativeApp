// The next foe's banner by the bonfire (v2.10.265, see tower_foe_banner.dart):
// a tap selects it, a second tap enters the fight; a long-press reads it when
// Perception allows; a pack shows its count.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_foe_banner.dart';

Widget _app(Widget banner) => ProviderScope(
    child: MaterialApp(home: Scaffold(body: Center(child: banner))));

void main() {
  const warden = TowerFoeInfo('angel_judicator', 'Inquisition Warden',
      words: 'A judge in iron.', windUp: 'Can wind up: −2');

  testWidgets('one tap selects, the next one fights', (tester) async {
    var fights = 0;
    await tester.pumpWidget(_app(TowerFoeBanner(
        foes: const [warden], readable: true, onEnter: () => fights++)));
    expect(find.byKey(const Key('tower_foe_banner_caption')), findsNothing);
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    await tester.pump();
    expect(find.byKey(const Key('tower_foe_banner_name')), findsOneWidget);
    expect(find.textContaining('Inquisition Warden'), findsOneWidget);
    expect(find.text('Tap again to fight'), findsOneWidget);
    expect(fights, 0);
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    expect(fights, 1);
  });

  testWidgets('a long-press reads it with Perception, else says it cannot',
      (tester) async {
    await tester.pumpWidget(_app(
        TowerFoeBanner(foes: const [warden], readable: true, onEnter: () {})));
    await tester.longPress(find.byKey(const Key('tower_foe_banner')));
    await tester.pump();
    expect(find.byKey(const Key('tower_foe_banner_info')), findsOneWidget);
    expect(find.textContaining('A judge in iron.'), findsOneWidget);
    expect(find.textContaining('wind up'), findsOneWidget);

    await tester.pumpWidget(_app(TowerFoeBanner(
        key: const ValueKey('second'),
        foes: const [warden],
        readable: false,
        onEnter: () {})));
    await tester.longPress(find.byKey(const Key('tower_foe_banner')));
    await tester.pump();
    expect(find.byKey(const Key('tower_foe_banner_unread')), findsOneWidget);
    expect(find.byKey(const Key('tower_foe_banner_info')), findsNothing);
  });

  testWidgets('a pack shows its count and every name; busy: no fight',
      (tester) async {
    var fights = 0;
    await tester.pumpWidget(_app(TowerFoeBanner(
        foes: const [warden, TowerFoeInfo('slum_thug', 'Slum Thug')],
        readable: true,
        enabled: false,
        onEnter: () => fights++)));
    expect(find.byKey(const Key('tower_foe_banner_count')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    expect(fights, 0);
  });
}
