// Vica's iron line (the user's yes of 26 December): one sentence beside her
// portrait at whole pixels, a thin gold ring round what it names and no dim;
// a tap anywhere closes it and does nothing else on the page under it; where
// it waits for a gesture (the flag), a tap on the ring goes through in ONE
// tap and a tap elsewhere closes.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_vica_line.dart';
import 'package:narrative_data_app/tutorial/guide_tour.dart';

void main() {
  Future<({List<String> log, List<bool> open})> pump(WidgetTester t,
      {bool pass = true}) async {
    final log = <String>[];
    final open = [true];
    await t.binding.setSurfaceSize(const Size(384, 832));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, set) => Stack(children: [
            // The page under the line: a button at the foot (the flag).
            Positioned(
                left: 250,
                top: 600,
                width: 120,
                height: 160,
                child: GestureDetector(
                    key: const Key('page_flag'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => log.add('flag'))),
            Positioned(
                left: 10,
                top: 300,
                width: 100,
                height: 100,
                child: GestureDetector(
                    key: const Key('page_other'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => log.add('other'))),
            if (open[0])
              TowerVicaLine(
                text: 'Touchez le drapeau pour combattre.',
                portrait: guidePortraitAsset('Neutral'),
                top: 120,
                ring: const Rect.fromLTWH(250, 600, 120, 160),
                onClose: () {
                  log.add('closed');
                  set(() => open[0] = false);
                },
              ),
          ]),
        ),
      ),
    ));
    await t.pump();
    return (log: log, open: open);
  }

  testWidgets('a tap anywhere closes the line and does nothing else',
      (t) async {
    final s = await pump(t, pass: false);
    expect(find.byKey(const Key('tower_vica_line_ring')), findsOneWidget);
    // Whole pixels: the 64 px portrait at 64 dp.
    expect(t.getSize(find.byKey(const Key('tower_vica_line_portrait'))),
        const Size(64, 64));
    await t.tap(find.byKey(const Key('page_other')), warnIfMissed: false);
    await t.pump();
    expect(s.log, ['closed'], reason: 'the page under never saw the tap');
    expect(find.byKey(const Key('tower_vica_line_text')), findsNothing);
    // The line gone, the page answers again.
    await t.tap(find.byKey(const Key('page_other')));
    expect(s.log, ['closed', 'other']);
  });

  testWidgets('a tap on the ringed thing does it, once, and closes the line',
      (t) async {
    var s = await pump(t, pass: true);
    await t.tap(find.byKey(const Key('page_flag')));
    await t.pump();
    expect(s.log, unorderedEquals(['flag', 'closed']),
        reason: 'one tap does it and closes');
    expect(find.byKey(const Key('tower_vica_line_text')), findsNothing);
    // A tap elsewhere only closes the line and goes no further.
    s = await pump(t, pass: true);
    await t.tap(find.byKey(const Key('page_other')), warnIfMissed: false);
    await t.pump();
    expect(s.log, ['closed']);
  });

  testWidgets('a ring on the page edge makes no box of negative size',
      (t) async {
    await t.binding.setSurfaceSize(const Size(384, 832));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Stack(children: [
      TowerVicaLine(
        text: 'x',
        portrait: guidePortraitAsset('Neutral'),
        top: 300,
        ring: const Rect.fromLTWH(0, 0, 60, 60),
        onClose: () {},
      ),
    ]))));
    await t.pump();
    expect(t.takeException(), isNull);
    expect(find.byKey(const Key('tower_vica_line_ring')), findsOneWidget);
  });
}
