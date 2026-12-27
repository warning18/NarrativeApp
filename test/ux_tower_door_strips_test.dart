// The door cards' painted strips (Art's, 168 x 32 art pixels drawn at 2x): one
// per door kind across the top of the card, the sign a stamp in its corner; on
// a narrow card the strip is cropped, not squeezed.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/screens/tower/tower_door_step.dart';

import 'support/pump.dart';

void main() {
  test('a 168 x 32 indexed picture for each door kind', () {
    for (final kind in TowerDoorKind.values) {
      final bytes = File('assets/visuals/tower_ink/door_strip_${kind.name}.png')
          .readAsBytesSync();
      final d = ByteData.sublistView(Uint8List.fromList(bytes));
      expect(d.getUint32(16), 168, reason: '${kind.name} width');
      expect(d.getUint32(20), 32, reason: '${kind.name} height');
      expect(bytes[25], 3, reason: '${kind.name}: an indexed (palette) PNG');
    }
  });

  for (final width in [336.0, 244.0]) {
    testWidgets('every kind has its strip, ${width.toInt()} px wide card', (
      tester,
    ) async {
      usePhone(tester, const Size(412, 900));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                child: Column(
                  children: [
                    for (final kind in TowerDoorKind.values)
                      TowerDoorStrip(kind),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      for (final kind in TowerDoorKind.values) {
        final f = find.byKey(Key('tower_door_strip_${kind.name}'));
        expect(f, findsOneWidget, reason: kind.name);
        expect(tester.getSize(f), Size(width, 64), reason: kind.name);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
