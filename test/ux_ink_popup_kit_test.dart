// Guards the iron pop-up kit (lib/widgets/ink_popup.dart): every picture is
// drawn at a whole number of device pixels per art pixel, with no smoothing,
// and every piece lays out without an overflow on 320, 360 and 412 dp wide
// phones at ×2, ×2.625 and ×3.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/widgets/immersive_notice.dart';
import 'package:narrative_data_app/widgets/ink_popup.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart';
import 'package:narrative_data_app/theme/frame_style.dart' show FrameImages;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const widths = [320.0, 360.0, 412.0];
  const ratios = [2.0, 2.625, 3.0];

  Widget kit(VoidCallback tap) => MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.black,
          body: SingleChildScrollView(
            child: Column(
              children: [
                const InkPopupFrame(child: Text('Frame', key: Key('frame'))),
                const InkPopupSheet(child: Text('Sheet')),
                const InkPopupNotice(child: Text('Notice')),
                const InkPopupTooltip(child: Text('Tooltip')),
                Row(
                  children: [
                    Expanded(
                      child: InkPopupButton(label: 'Take', onPressed: tap),
                    ),
                    Expanded(
                      child: InkPopupButton(
                        label: 'Not now',
                        kind: InkPopupButtonKind.second,
                        onPressed: tap,
                      ),
                    ),
                    const Expanded(
                      child: InkPopupButton(label: 'Locked', onPressed: null),
                    ),
                  ],
                ),
                InkPopupClose(onPressed: tap),
                const InkPopupFrame(
                  times: 3,
                  child: Text('Big frame, three times'),
                ),
              ],
            ),
          ),
        ),
      );

  for (final ratio in ratios) {
    for (final width in widths) {
      testWidgets('kit at $width dp ×$ratio: whole pixels, no smoothing', (
        tester,
      ) async {
        tester.view.devicePixelRatio = ratio;
        tester.view.physicalSize = Size(width * ratio, 800 * ratio);
        addTearDown(tester.view.reset);
        var taps = 0;
        await tester.pumpWidget(kit(() => taps++));
        await tester.pump();
        expect(tester.takeException(), isNull);

        final images = tester.widgetList<Image>(find.byType(Image)).toList();
        expect(images.length, 10);
        for (final image in images) {
          final asset = image.image as ExactAssetImage;
          expect(asset.assetName, startsWith('assets/ui/frames/popup_iron/'));
          expect(image.filterQuality, FilterQuality.none);
          // One art pixel covers a whole number of device pixels.
          final device = ratio / asset.scale;
          expect(
            device,
            closeTo(device.roundToDouble(), 1e-9),
            reason: '${asset.assetName} at ×$ratio',
          );
          expect(device, greaterThanOrEqualTo(2));
        }

        // The disabled button does nothing; the live ones and close answer.
        await tester.tap(find.text('Locked'));
        await tester.tap(find.text('Take'));
        await tester.tap(find.byType(InkPopupClose));
        expect(taps, 2);
      });
    }
  }

  testWidgets('a held button shows its pressed picture', (tester) async {
    await tester.pumpWidget(kit(() {}));
    String take() => (tester
            .widgetList<Image>(
              find.descendant(
                of: find.byType(InkPopupButton).first,
                matching: find.byType(Image),
              ),
            )
            .single
            .image as ExactAssetImage)
        .assetName;
    expect(take(), endsWith('btn_take.png'));
    final hold = await tester.startGesture(tester.getCenter(find.text('Take')));
    await tester.pump();
    expect(take(), endsWith('btn_take_pressed.png'));
    await hold.up();
    await tester.pump();
    expect(take(), endsWith('btn_take.png'));
  });

  // Consistency PR 2: the Tower's fight and the practice fight (TowerNight
  // without frames) give their dialogs the iron frame; the framed Tower
  // screens keep their own.
  for (final frames in [false, true]) {
    testWidgets('a Tower page with frames: $frames', (tester) async {
      SharedPreferences.setMockInitialValues({});
      ShapeBorder? shape;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: TowerNight(
              floor: 1,
              frames: frames,
              child: Builder(
                builder: (ctx) {
                  shape = Theme.of(ctx).dialogTheme.shape;
                  return const SizedBox();
                },
              ),
            ),
          ),
        ),
      );
      expect(shape is InkPopupBorder, !frames);
    });
  }

  testWidgets('a framed dialog shows its words, the ring drawn round them', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: Material(
            color: inkPopupFill,
            shape: InkPopupBorder(),
            child: SizedBox(
              width: 200,
              height: 100,
              child: Center(child: Text('Words', key: Key('words'))),
            ),
          ),
        ),
      ),
    );
    const border = InkPopupBorder();
    final box = tester.getRect(find.byType(Material).last);
    final words = tester.getRect(find.byKey(const Key('words')));
    // The words stand inside the ring, where nothing of the frame is drawn.
    expect(box.deflate(border.inset).contains(words.topLeft), isTrue);
    expect(box.deflate(border.inset).contains(words.bottomRight), isTrue);
  });

  testWidgets('the frame paints its ring, never over the middle', (
    tester,
  ) async {
    InkPopupBorder.preload();
    await tester.runAsync(() async {
      for (var i = 0;
          i < 100 && FrameImages.image('popup_iron', 'frame_9slice_24') == null;
          i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(FrameImages.image('popup_iron', 'frame_9slice_24'), isNotNull);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      const rect = Rect.fromLTWH(0, 0, 120, 80);
      canvas.drawRect(rect, Paint()..color = const Color(0xFFFF0000));
      const InkPopupBorder().paint(canvas, rect);
      final image = await recorder.endRecording().toImage(120, 80);
      final data = (await image.toByteData())!;
      int red(int x, int y) => data.getUint8((y * 120 + x) * 4);
      int green(int x, int y) => data.getUint8((y * 120 + x) * 4 + 1);
      // The middle keeps what was under it: the words of the dialog.
      expect(red(60, 40), 255);
      expect(green(60, 40), 0);
      // The edge is the iron's.
      expect(red(1, 40), isNot(255));
    });
  });

  // Consistency PR 3: every Tower and Descent page gives its bottom sheets
  // the iron sheet frame, open at its foot.
  for (final frames in [false, true]) {
    testWidgets(
      'a Tower page\'s sheets wear the iron sheet (frames: $frames)',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        ShapeBorder? shape;
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: TowerNight(
                floor: 1,
                frames: frames,
                child: Builder(
                  builder: (ctx) {
                    shape = Theme.of(ctx).bottomSheetTheme.shape;
                    return const SizedBox();
                  },
                ),
              ),
            ),
          ),
        );
        expect(shape, isA<InkPopupBorder>());
        expect((shape! as InkPopupBorder).sheet, isTrue);
      },
    );
  }

  testWidgets('the sheet frame paints its top and sides, its foot open', (
    tester,
  ) async {
    InkPopupBorder.preload();
    await tester.runAsync(() async {
      for (var i = 0;
          i < 100 &&
              FrameImages.image('popup_iron', 'sheet_9slice_24x16') == null;
          i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      const rect = Rect.fromLTWH(0, 0, 120, 80);
      canvas.drawRect(rect, Paint()..color = const Color(0xFFFF0000));
      const InkPopupBorder.sheet().paint(canvas, rect);
      final image = await recorder.endRecording().toImage(120, 80);
      final data = (await image.toByteData())!;
      int red(int x, int y) => data.getUint8((y * 120 + x) * 4);
      expect(red(60, 1), isNot(255), reason: 'the top edge is iron');
      expect(red(1, 40), isNot(255), reason: 'a side is iron');
      expect(red(60, 40), 255, reason: 'the middle is the sheet\'s own');
      expect(red(60, 79), 255, reason: 'the foot is open');
    });
  });

  // Consistency PR 4: a Tower page's toasts, tooltips and notices in the
  // iron kit; elsewhere, nothing changes.
  testWidgets('a Tower page\'s toasts and tooltips wear the iron kit', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    late ThemeData theme;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: TowerNight(
            floor: 1,
            child: Builder(
              builder: (ctx) {
                theme = Theme.of(ctx);
                return const SizedBox();
              },
            ),
          ),
        ),
      ),
    );
    final toast = theme.snackBarTheme.shape;
    expect(toast, isA<InkPopupBorder>());
    expect((toast! as InkPopupBorder).piece, InkPopupPiece.notice);
    final tip = theme.tooltipTheme.decoration;
    expect(tip, isA<ShapeDecoration>());
    expect(
      ((tip! as ShapeDecoration).shape as InkPopupBorder).piece,
      InkPopupPiece.tooltip,
    );
    expect(
      theme.tooltipTheme.margin,
      const EdgeInsets.symmetric(horizontal: 12),
      reason: 'never to the screen\'s edge',
    );
    expect(theme.extension<InkPopupLook>(), isNotNull);
  });

  for (final tower in [true, false]) {
    testWidgets(
      'a notice ${tower ? 'on a Tower page: iron' : 'elsewhere: as before'}',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        Widget page(Widget child) =>
            tower ? TowerNight(floor: 1, child: child) : child;
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: page(
                Builder(
                  builder: (ctx) => Scaffold(
                    body: TextButton(
                      onPressed: () => showImmersiveNotice(
                        ctx,
                        message: 'Words',
                        duration: const Duration(seconds: 3),
                      ),
                      child: const Text('open'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Words'), findsOneWidget);
        expect(
          find.byKey(const Key('immersive_notice_iron')),
          tower ? findsOneWidget : findsNothing,
        );
        await tester.pump(const Duration(seconds: 4));
      },
    );
  }
}
