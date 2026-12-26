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

  testWidgets(
      'nothing on arrival; a tap elsewhere puts the plate away, the flag '
      'shows it again; a double tap fights (v2.10.391)', (tester) async {
    var fights = 0;
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
            home: Scaffold(
                body: Stack(children: [
      const Positioned(
          left: 0,
          top: 0,
          width: 80,
          height: 80,
          child: ColoredBox(key: Key('elsewhere'), color: Colors.black)),
      Center(
          child: TowerFoeBanner(
              foes: const [warden], readable: true, onEnter: () => fights++)),
    ])))));
    expect(find.byKey(const Key('tower_foe_banner_caption')), findsNothing);
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    await tester.pump();
    expect(find.byKey(const Key('tower_foe_banner_caption')), findsOneWidget);
    await tester.tap(find.byKey(const Key('elsewhere')));
    await tester.pump();
    expect(find.byKey(const Key('tower_foe_banner_caption')), findsNothing);
    expect(fights, 0);
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    await tester.pump();
    expect(find.byKey(const Key('tower_foe_banner_caption')), findsOneWidget);
    expect(fights, 0);
    // A double tap from rest: the first shows, the second fights.
    await tester.tap(find.byKey(const Key('elsewhere')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    await tester.pump();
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
