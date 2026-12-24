// Guards the iron pop-up kit (lib/widgets/ink_popup.dart): every picture is
// drawn at a whole number of device pixels per art pixel, with no smoothing,
// and every piece lays out without an overflow on 320, 360 and 412 dp wide
// phones at ×2, ×2.625 and ×3.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/widgets/ink_popup.dart';

void main() {
  const widths = [320.0, 360.0, 412.0];
  const ratios = [2.0, 2.625, 3.0];

  Widget kit(VoidCallback tap) => MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.black,
          body: SingleChildScrollView(
            child: Column(children: [
              const InkPopupFrame(child: Text('Frame', key: Key('frame'))),
              const InkPopupSheet(child: Text('Sheet')),
              const InkPopupNotice(child: Text('Notice')),
              const InkPopupTooltip(child: Text('Tooltip')),
              Row(children: [
                Expanded(child: InkPopupButton(label: 'Take', onPressed: tap)),
                Expanded(
                    child: InkPopupButton(
                        label: 'Not now',
                        kind: InkPopupButtonKind.second,
                        onPressed: tap)),
                const Expanded(
                    child: InkPopupButton(label: 'Locked', onPressed: null)),
              ]),
              InkPopupClose(onPressed: tap),
              const InkPopupFrame(
                  times: 3, child: Text('Big frame, three times')),
            ]),
          ),
        ),
      );

  for (final ratio in ratios) {
    for (final width in widths) {
      testWidgets('kit at $width dp ×$ratio: whole pixels, no smoothing',
          (tester) async {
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
          expect(device, closeTo(device.roundToDouble(), 1e-9),
              reason: '${asset.assetName} at ×$ratio');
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
            .widgetList<Image>(find.descendant(
                of: find.byType(InkPopupButton).first,
                matching: find.byType(Image)))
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
}
