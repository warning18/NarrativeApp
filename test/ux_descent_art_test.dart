// Art's Green Descent set, as wired (v2.10.244): the six plates by depth, the
// seven foe drawings in place of the Tower icons they borrowed, and the
// Gardener who breathes in his fight band.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/ink/ink_bands.dart';
import 'package:narrative_data_app/screens/tower/tower_backdrop.dart';
import 'package:narrative_data_app/utils/pixel_icons/enemy_icons.dart';

import 'support/pump.dart';

void main() {
  (int, int) sizeOf(String path) {
    final bytes = File(path).readAsBytesSync();
    final d = ByteData.sublistView(Uint8List.fromList(bytes));
    return (d.getUint32(16), d.getUint32(20));
  }

  test('a plate for each stretch of depths, each a 180 x 320 file', () {
    // Core's reading: the gate at 6 in the stair, the Bone Keeper at 12 closing
    // the nave, the Waking Finger at 18 in the hand, the Gardener at 24 only.
    const want = {
      1: 'hall',
      4: 'hall',
      5: 'rootstair',
      6: 'rootstair',
      9: 'nave',
      12: 'nave',
      13: 'hand',
      18: 'hand',
      19: 'cistern',
      23: 'cistern',
      24: 'gardener',
    };
    want.forEach((depth, name) {
      final path = descentPlate(depth);
      expect(
        path,
        'assets/visuals/descent/descent_$name.png',
        reason: 'depth $depth',
      );
      expect(sizeOf(path), (180, 320), reason: path);
    });
  });

  test('the seven drawn foes have their own 32 x 32 icon', () {
    for (final id in const [
      'descent_howler_pack',
      'descent_jaguar',
      'descent_strangler_fig',
      'descent_moss_warden',
      'descent_stone_sentinel',
      'descent_waking_finger',
      'descent_gardener',
    ]) {
      expect(
        EnemyIcons.pathFor(id),
        'assets/icons/enemies/$id.png',
        reason: '$id is no longer borrowed',
      );
      expect(sizeOf(EnemyIcons.pathFor(id)), (32, 32), reason: id);
    }
  });

  testWidgets('the Gardener breathes, and stands still without motion', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 800));
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: DescentGardenerFigure())),
      ),
    );
    expect(find.byKey(const Key('descent_gardener_figure_0')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.byKey(const Key('descent_gardener_figure_1')),
      findsOneWidget,
      reason: 'the next frame',
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(body: Center(child: DescentGardenerFigure())),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(
      find.byKey(const Key('descent_gardener_figure_0')),
      findsOneWidget,
      reason: 'no animation asked: frame 0',
    );
  });
}
