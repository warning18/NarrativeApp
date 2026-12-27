// The celebrations' small parts: the bar's big hit lands where it is instead
// of rising, a beaten boss's figure comes apart and is gone, and its ribbon
// unrolls once (or is simply there with reduced motion).
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/skill_vfx.dart';
import 'package:narrative_data_app/widgets/boss_ribbon.dart';
import 'package:narrative_data_app/widgets/combat_vfx.dart';
import 'package:narrative_data_app/widgets/foe_crumble.dart';

void main() {
  test('a landed number stays where it falls, a plain one rises', () {
    VfxBurst burst({required bool landed}) => VfxBurst(
          style: VfxStyle.values.first,
          palette: paletteFor(VfxStyle.values.first, 'None'),
          target: GlobalKey(),
          text: 'LOURD 20',
          landed: landed,
          textColor: Colors.orange,
          seed: 1,
        );
    const target = Rect.fromLTWH(100, 200, 140, 120);
    const text = Size(60, 18);
    final plain = burst(landed: false)..textSlot = 0;
    final landed = burst(landed: true)..textSlot = 0;
    expect(
      vfxTextOffset(landed, target, text, 0.8).dy,
      vfxTextOffset(landed, target, text, 0).dy,
    );
    expect(
      vfxTextOffset(plain, target, text, 0.8).dy,
      lessThan(vfxTextOffset(plain, target, text, 0).dy),
    );
  });

  testWidgets(
    'the figure crumbles, then nothing is left; still: gone at once',
    (tester) async {
      late ui.Image image;
      await tester.runAsync(() async {
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawRect(
          const Rect.fromLTWH(0, 0, 48, 48),
          Paint()..color = Colors.grey,
        );
        image = await recorder.endRecording().toImage(48, 48);
      });
      Widget host({required bool still}) => Directionality(
            textDirection: TextDirection.ltr,
            child: FoeCrumble(
              image: image,
              src: const Rect.fromLTWH(0, 0, 48, 48),
              size: const Size(48, 48),
              still: still,
            ),
          );
      await tester.pumpWidget(host(still: false));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('foe_crumble')), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.byKey(const Key('foe_crumble')), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(host(still: true));
      expect(find.byKey(const Key('foe_crumble')), findsNothing);
    },
  );

  testWidgets('the ribbon waits for the crumble, then stays', (tester) async {
    Widget host({bool still = false}) => MaterialApp(
          home: Scaffold(
            body: Center(
              child: BossRibbon(
                word: 'BOSS VAINCU',
                still: still,
                delay: const Duration(milliseconds: 600),
              ),
            ),
          ),
        );
    await tester.pumpWidget(host());
    double shown() => tester
        .widget<Opacity>(
          find.ancestor(
            of: find.byKey(const Key('boss_ribbon')),
            matching: find.byType(Opacity),
          ),
        )
        .opacity;
    await tester.pump(const Duration(milliseconds: 300));
    expect(shown(), 0, reason: 'not yet unrolled');
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('BOSS VAINCU'), findsOneWidget);
    expect(shown(), 1);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host(still: true));
    expect(find.byType(Opacity), findsNothing, reason: 'still: already there');
    expect(find.text('BOSS VAINCU'), findsOneWidget);
  });
}
