// The dice's face plates (v2.10.186): Art's 48 x 48 pictures with their own
// material frame, drawn in place of the stone and its pattern; the face's kind
// is a 2 px border outside them; a die with no plate keeps today's pattern.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/die_3d.dart';
import 'package:narrative_data_app/widgets/die_skins.dart';

void main() {
  test('every die with a skin has a 48 x 48 plate; bamboo is not wired', () {
    for (final id in dieSkins.keys) {
      expect(diePlateIds, contains(id), reason: '$id has no plate');
      final file = File(diePlateOf(id)!);
      expect(file.existsSync(), isTrue, reason: '${file.path} is missing');
      final b = file.readAsBytesSync();
      // PNG: width and height are the two big-endian ints at byte 16.
      final w = b[18] << 8 | b[19], h = b[22] << 8 | b[23];
      expect([w, h], [48, 48], reason: '$id plate size');
    }
    expect(
      diePlateIds.every(dieSkins.containsKey),
      isTrue,
      reason: 'a plate for a die that has no skin',
    );
    expect(diePlateIds.any((i) => i.contains('bamboo')), isFalse);
    expect(diePlateOf('no_such_die'), isNull);
    expect(
      dieSkinOf('flame_die').plate,
      'assets/visuals/dice/plates/flame_die.png',
    );
    expect(
      dieSkinOf('no_such_die').plate,
      isNull,
      reason: 'the bone fallback keeps its pattern',
    );
  });

  DieFaceTile tile(DieSkin skin, {Color? ring}) => DieFaceTile(
    face: const DieCubeFace(glyph: Text('6'), color: Color(0xFFB71C1C)),
    size: 56,
    skin: skin,
    skinned: false,
    placement: CubeFacePlacement.of(0, Matrix4.identity(), 28),
    ring: ring,
  );

  testWidgets(
    'a plated die wears the Tower stone in a cream frame; one edge colour is its border',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: tile(dieSkinOf('flame_die')))),
        ),
      );
      expect(find.byKey(const Key('die_face_stone')), findsOneWidget);
      final border =
          tester
                  .widgetList<DecoratedBox>(find.byType(DecoratedBox))
                  .map((d) => d.decoration)
                  .whereType<BoxDecoration>()
                  .where((d) => d.border != null)
                  .single
                  .border!
              as Border;
      // v2.10.265: the die's own edge on every face, not the kind's colour.
      expect(border.top.color, dieSkinOf('flame_die').edge);
      expect(border.top.width, 2);
      // A picked face wears the ring, a little thicker.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: tile(dieSkinOf('flame_die'), ring: Colors.amber),
            ),
          ),
        ),
      );
      final ringed =
          tester
                  .widgetList<DecoratedBox>(find.byType(DecoratedBox))
                  .map((d) => d.decoration)
                  .whereType<BoxDecoration>()
                  .where((d) => d.border != null)
                  .single
                  .border!
              as Border;
      expect(ringed.top.color, Colors.amber);
    },
  );

  testWidgets('a die with no plate keeps the stone and its pattern', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: tile(
              const DieSkin(
                'Plain',
                Color(0xFF222222),
                Color(0xFFAAAAAA),
                DiePattern.rivets,
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('die_face_stone')), findsNothing);
    expect(find.byType(CustomPaint), findsWidgets);
  });
}
