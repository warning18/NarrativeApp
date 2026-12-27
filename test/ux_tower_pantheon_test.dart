// The Level Up's clan choice as a pantheon (v2.10.19x): the clans' banners
// between the temple's columns with their plates and words, a tap that lifts
// one and opens its pouch after the camera comes in (at once under Reduce
// Motion), and the layouts for one to four clans.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/screens/tower/tower_pantheon.dart';

import 'support/fonts.dart';
import 'support/pump.dart';

TowerPouch clan(String id) => TowerPouch(
      kind: TowerPouchKind.clan,
      id: id,
      spec: towerClanPouchSpecs[id],
    );

void main() {
  test('which pouches hang in the pantheon, and where', () {
    expect(towerPantheonFits([clan('dominion'), clan('crows')]), isTrue);
    expect(
      towerPantheonFits([
        for (final c in ['dominion', 'crows', 'penitents', 'vigil']) clan(c),
      ]),
      isTrue,
    );
    expect(
      towerPantheonFits([for (var i = 0; i < 5; i++) clan('dominion')]),
      isFalse,
    );
    expect(towerPantheonFits(const []), isFalse);
    expect(
      towerPantheonFits([
        clan('dominion'),
        const TowerPouch(kind: TowerPouchKind.gear, id: 'gear'),
      ]),
      isFalse,
    );
    // Three bays, banners 16 wide in 18-wide voids: never over a column.
    expect(towerPantheonCentres(3), towerPantheonBays);
    expect(towerPantheonCentres(1), [towerPantheonBays[1]]);
    expect(towerPantheonCentres(4), towerPantheonColumns);
    expect(towerPantheonBannerWidth, lessThan(18));
  });

  Future<void> boot(
    WidgetTester tester,
    List<TowerPouch> pouches,
    void Function(int) onOpen, {
    bool reduce = false,
    double width = 368,
  }) async {
    await tester.runAsync(loadAppFonts);
    usePhone(tester, Size(width, 700));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: Size(width, 700),
              disableAnimations: reduce,
            ),
            child: Scaffold(
              body: TowerPantheon(pouches: pouches, onOpen: onOpen),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('three clans: a tap zooms on one, Open opens it, Back does not', (
    tester,
  ) async {
    final opened = <int>[];
    await boot(
        tester,
        [
          clan('dominion'),
          clan('crows'),
          clan('penitents'),
        ],
        opened.add);
    expect(find.byKey(const Key('tower_pantheon')), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      expect(find.byKey(Key('tower_pouch_$i')), findsOneWidget);
      // Each banner named at rest, under it, inside the temple (#1947).
      final name = find.byKey(Key('tower_pantheon_name_$i'));
      expect(name, findsOneWidget);
      expect(
        find.descendant(of: name, matching: find.byType(Text)),
        findsOneWidget,
      );
      final banner = tester.getRect(find.byKey(Key('tower_pouch_$i')));
      final plate = tester.getRect(name);
      expect(
        plate.top,
        greaterThanOrEqualTo(banner.bottom - 1),
        reason: 'under its banner',
      );
      expect((plate.center.dx - banner.center.dx).abs(), lessThan(2));
      expect(plate.left >= 0 && plate.right <= 368, isTrue, reason: '$plate');
    }
    expect(find.byKey(const Key('tower_pantheon_title')), findsOneWidget);
    // Alone, the temple shows no info.
    expect(find.byKey(const Key('tower_pantheon_info')), findsNothing);
    await tester.tap(find.byKey(const Key('tower_pouch_1')));
    await tester.pump(const Duration(milliseconds: 100));
    // The camera is coming in: nothing opened; a second banner's tap is ignored.
    expect(opened, isEmpty);
    await tester.tap(
      find.byKey(const Key('tower_pouch_2')),
      warnIfMissed: false,
    );
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.byKey(const Key('tower_pantheon_info')), findsOneWidget);
    expect(opened, isEmpty, reason: 'a tap alone commits nothing');
    // The arrows slide to the next banner; still nothing opened.
    await tester.tap(find.byKey(const Key('tower_pantheon_next')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(opened, isEmpty);
    await tester.tap(find.byKey(const Key('tower_pantheon_prev')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('tower_pantheon_info')), findsOneWidget);
    expect(opened, isEmpty);
    // Back: the whole temple again, still nothing opened.
    await tester.tap(find.byKey(const Key('tower_pantheon_back')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.byKey(const Key('tower_pantheon_info')), findsNothing);
    expect(opened, isEmpty);
    // Zoom again and open: the clan the camera is on (the first, 0).
    await tester.tap(find.byKey(const Key('tower_pouch_0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.tap(find.byKey(const Key('tower_pantheon_open')));
    await tester.pump();
    expect(opened, [0]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Reduce Motion: the info shows at once, Open opens', (
    tester,
  ) async {
    final opened = <int>[];
    await boot(
      tester,
      [clan('dominion'), clan('crows')],
      opened.add,
      reduce: true,
    );
    await tester.tap(find.byKey(const Key('tower_pouch_0')));
    await tester.pump();
    expect(opened, isEmpty);
    expect(find.byKey(const Key('tower_pantheon_info')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_pantheon_open')));
    await tester.pump();
    expect(opened, [0]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('four clans hang on the columns', (tester) async {
    await boot(
      tester,
      [
        for (final c in ['dominion', 'crows', 'penitents', 'vigil']) clan(c),
      ],
      (_) {},
      width: 320,
    );
    for (var i = 0; i < 4; i++) {
      expect(find.byKey(Key('tower_pouch_$i')), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
