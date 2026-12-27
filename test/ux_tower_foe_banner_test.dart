// The next foe's banner by the bonfire (v2.10.265, see tower_foe_banner.dart):
// one tap enters the fight (2.10.523); a long-press reads it when Perception
// allows; a pack shows its count; a setback is told under Fight.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_foe_banner.dart';

Widget _app(Widget banner) => ProviderScope(
      child: MaterialApp(
        home: Scaffold(body: Center(child: banner)),
      ),
    );

void main() {
  const warden = TowerFoeInfo(
    'angel_judicator',
    'Inquisition Warden',
    words: 'A judge in iron.',
    windUp: 'Can wind up: −2',
  );

  testWidgets('one tap fights (2.10.523: the first tap said nothing new)', (
    tester,
  ) async {
    var fights = 0;
    await tester.pumpWidget(
      _app(
        TowerFoeBanner(
          foes: const [warden],
          readable: true,
          onEnter: () => fights++,
        ),
      ),
    );
    expect(find.byKey(const Key('tower_foe_banner_caption')), findsNothing);
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    await tester.pump();
    expect(fights, 1);
    expect(find.byKey(const Key('tower_foe_banner_caption')), findsNothing);
  });

  testWidgets(
    'nothing on arrival; a long press opens the plate, a tap elsewhere or '
    'a second long press puts it away',
    (tester) async {
      var fights = 0;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  const Positioned(
                    left: 0,
                    top: 0,
                    width: 80,
                    height: 80,
                    child: ColoredBox(
                      key: Key('elsewhere'),
                      color: Colors.black,
                    ),
                  ),
                  Center(
                    child: TowerFoeBanner(
                      foes: const [warden],
                      readable: true,
                      onEnter: () => fights++,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('tower_foe_banner_caption')), findsNothing);
      await tester.longPress(find.byKey(const Key('tower_foe_banner')));
      await tester.pump();
      expect(find.byKey(const Key('tower_foe_banner_caption')), findsOneWidget);
      expect(find.byKey(const Key('tower_foe_banner_name')), findsOneWidget);
      await tester.tap(find.byKey(const Key('elsewhere')));
      await tester.pump();
      expect(find.byKey(const Key('tower_foe_banner_caption')), findsNothing);
      await tester.longPress(find.byKey(const Key('tower_foe_banner')));
      await tester.pump();
      await tester.longPress(find.byKey(const Key('tower_foe_banner')));
      await tester.pump();
      expect(find.byKey(const Key('tower_foe_banner_caption')), findsNothing);
      expect(fights, 0);
    },
  );

  testWidgets(
    "the setback's line under Fight; the long press says the fall and prize",
    (tester) async {
      var fights = 0;
      await tester.pumpWidget(
        _app(
          TowerFoeBanner(
            foes: const [warden],
            readable: true,
            after: 'DEX 65%',
            afterDetail:
                'After the fight, a DEX test. Fail: back to floor 1. Pass: +1 potions.',
            onEnter: () => fights++,
          ),
        ),
      );
      expect(find.text('DEX 65%'), findsOneWidget);
      expect(
        find.byKey(const Key('tower_foe_banner_after_detail')),
        findsNothing,
      );
      await tester.longPress(find.byKey(const Key('tower_foe_banner')));
      await tester.pump();
      expect(
        find.byKey(const Key('tower_foe_banner_after_detail')),
        findsOneWidget,
      );
      expect(fights, 0, reason: 'the long press reads, it does not fight');
    },
  );

  testWidgets('a long-press reads it with Perception, else says it cannot', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        TowerFoeBanner(foes: const [warden], readable: true, onEnter: () {}),
      ),
    );
    await tester.longPress(find.byKey(const Key('tower_foe_banner')));
    await tester.pump();
    expect(find.byKey(const Key('tower_foe_banner_info')), findsOneWidget);
    expect(find.textContaining('A judge in iron.'), findsOneWidget);
    expect(find.textContaining('wind up'), findsOneWidget);

    await tester.pumpWidget(
      _app(
        TowerFoeBanner(
          key: const ValueKey('second'),
          foes: const [warden],
          readable: false,
          onEnter: () {},
        ),
      ),
    );
    await tester.longPress(find.byKey(const Key('tower_foe_banner')));
    await tester.pump();
    expect(find.byKey(const Key('tower_foe_banner_unread')), findsOneWidget);
    expect(find.byKey(const Key('tower_foe_banner_info')), findsNothing);
  });

  testWidgets("an Elite: its word under Fight, its traits in the long press", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        TowerFoeBanner(
          foes: const [warden],
          readable: true,
          elite: true,
          traits: 'Venomous · Armoured',
          onEnter: () {},
        ),
      ),
    );
    expect(find.byKey(const Key('tower_foe_banner_elite')), findsOneWidget);
    expect(find.byKey(const Key('tower_foe_banner_traits')), findsNothing);
    await tester.longPress(find.byKey(const Key('tower_foe_banner')));
    await tester.pump();
    expect(find.byKey(const Key('tower_foe_banner_traits')), findsOneWidget);
    expect(find.text('Venomous · Armoured'), findsOneWidget);
  });

  testWidgets('a pack shows its count and every name; busy: no fight', (
    tester,
  ) async {
    var fights = 0;
    await tester.pumpWidget(
      _app(
        TowerFoeBanner(
          foes: const [warden, TowerFoeInfo('slum_thug', 'Slum Thug')],
          readable: true,
          enabled: false,
          onEnter: () => fights++,
        ),
      ),
    );
    expect(find.byKey(const Key('tower_foe_banner_count')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    expect(fights, 0);
  });
}
