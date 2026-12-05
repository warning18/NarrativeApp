// The Tower's doll theatre (v2.10.20x): the flats are bundled under their
// names, the layer shows only while a scene's anchor is on the screen, takes no
// tap, and keeps still under Reduce Motion.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_theatre.dart';

import 'support/pump.dart';

Widget _app(
        {required bool still, TowerTheatreScene? scene, VoidCallback? tap}) =>
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: Scaffold(
          body: Stack(children: [
            Center(
                child: ElevatedButton(
                    key: const Key('under'),
                    onPressed: tap,
                    child: const Text('Take'))),
            if (scene != null) TowerTheatreAnchor(scene),
            const Positioned.fill(child: TowerTheatre()),
          ]),
        ),
      ),
    );

void main() {
  test('every flat is a file under its name', () {
    for (final name in towerTheatreFlats) {
      expect(
          File('assets/visuals/tower_theatre/$name.png').existsSync(), isTrue,
          reason: name);
    }
  });

  testWidgets('no scene, no props; a scene, its props; they take no tap',
      (tester) async {
    usePhone(tester, const Size(412, 860));
    var taps = 0;
    await tester.pumpWidget(_app(still: false, tap: () => taps++));
    await tester.pump();
    expect(find.byKey(const Key('tower_theatre')), findsNothing);
    for (final scene in TowerTheatreScene.values) {
      await tester
          .pumpWidget(_app(still: false, scene: scene, tap: () => taps++));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const Key('tower_theatre')), findsOneWidget,
          reason: scene.name);
      expect(find.byType(Image), findsWidgets);
    }
    // A tap on the button under the props still reaches it.
    await tester.tap(find.byKey(const Key('under')));
    expect(taps, 1);
    // The scene leaves with its anchor.
    await tester.pumpWidget(_app(still: false, tap: () => taps++));
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('tower_theatre')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Reduce Motion: the props stand still', (tester) async {
    usePhone(tester, const Size(412, 860));
    await tester.pumpWidget(_app(still: true, scene: TowerTheatreScene.fight));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    Offset at() => tester.getTopLeft(find.byType(Image).first);
    final a = at();
    await tester.pump(const Duration(seconds: 3));
    expect(at(), a);
    await tester.pumpWidget(const SizedBox());
  });
}
