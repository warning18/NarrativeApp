// The foe's banner by the fire says what it does and whom it leads to (QA's
// L3 of 2.10.498, finding 6): "Fight" (or "Go up" on a cleared floor) and the
// foes' names, small, above the banner; a tap shows the plate in their place,
// and the taps are those of before.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_foe_banner.dart';

void main() {
  Future<int> pump(WidgetTester tester, {required bool climb}) async {
    var entered = 0;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomRight,
              child: TowerFoeBanner(
                climb: climb,
                readable: true,
                onEnter: () => entered++,
                foes: const [
                  TowerFoeInfo('street_thug', 'Street Thug'),
                  TowerFoeInfo('dock_rat', 'Dock Rat'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return entered;
  }

  for (final climb in [false, true]) {
    testWidgets(climb ? 'a cleared floor: Go up' : 'a fight: Fight', (
      tester,
    ) async {
      await pump(tester, climb: climb);
      final word = find.byKey(const Key('tower_foe_banner_word'));
      final names = find.byKey(const Key('tower_foe_banner_names'));
      expect(tester.widget<Text>(word).data, climb ? 'Go up' : 'Fight');
      expect(tester.widget<Text>(names).data, 'Street Thug, Dock Rat');
      // Above the banner, the word over the names.
      final banner = tester.getRect(find.byKey(const Key('tower_foe_banner')));
      expect(tester.getRect(names).bottom, lessThanOrEqualTo(banner.top));
      expect(
        tester.getRect(word).bottom,
        lessThanOrEqualTo(tester.getRect(names).top + 1),
      );
      // The long press shows the plate in their place (a tap enters,
      // 2.10.523).
      await tester.longPress(find.byKey(const Key('tower_foe_banner')));
      await tester.pump();
      expect(word, findsNothing);
      expect(find.byKey(const Key('tower_foe_banner_caption')), findsOneWidget);
    });
  }
}
