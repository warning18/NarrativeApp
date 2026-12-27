// Every kind of Tower door has a sign that shows (v2.10.153): Art's picture
// file for each kind, and a "?" when a picture cannot be loaded, never a
// broken image. Pictures with UX_SHOTS=<folder>.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/screens/tower/tower_door_signs.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];

  test('every kind of door has its picture file', () {
    for (final kind in TowerDoorKind.values) {
      expect(
        File(towerDoorAsset(kind)).existsSync(),
        isTrue,
        reason: '${kind.name}: no picture file (${towerDoorAsset(kind)})',
      );
    }
  });

  testWidgets('every kind shows a sign, and a missing picture falls back', (
    tester,
  ) async {
    final boundary = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFF05060A),
          body: Center(
            child: RepaintBoundary(
              key: boundary,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final kind in TowerDoorKind.values)
                          Padding(
                            padding: const EdgeInsets.all(6),
                            child: TowerDoorIcon(kind, scale: 4),
                          ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final kind in TowerDoorKind.values)
                          Padding(
                            padding: const EdgeInsets.all(6),
                            child: TowerDoorIcon(kind, scale: 1),
                          ),
                        // A picture that cannot be loaded: the "?".
                        const Padding(
                          padding: EdgeInsets.all(6),
                          child: TowerDoorIcon(
                            TowerDoorKind.rest,
                            scale: 4,
                            assetOverride:
                                'assets/visuals/tower_doors/none.png',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(
      find.byType(TowerDoorIcon),
      findsNWidgets(TowerDoorKind.values.length * 2 + 1),
    );
    // The picture that cannot be loaded falls back to the painted "?".
    expect(
      find.descendant(
        of: find.byType(TowerDoorIcon),
        matching: find.byType(CustomPaint),
      ),
      findsWidgets,
    );
    if (shots != null) {
      await tester.runAsync(() async {
        final b =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await b.toImage(pixelRatio: 3);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/door_signs.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  });
}
