// The shared ink dialog (showInkConfirm): the first line of its body, and its
// title, sit inside the stitched frame, never under it (a dialog with no title
// had its first line clipped by the top of the frame). English and French at
// 360 px, with and without a title. Pictures with UX_SHOTS=<folder>.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/theme/frame_style.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart';
import 'package:narrative_data_app/widgets/ink_confirm.dart';

import 'support/fonts.dart';
import 'support/pump.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  setUp(InkSprites.reset);

  testWidgets('the body and the title start inside the dialog frame', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(loadAppFonts);
    await tester.runAsync(
      () => FrameImages.preload(
        towerMaterialOf(floor: 1, climbed: false),
        EnvDecor.towerNight,
      ),
    );
    usePhone(tester, const Size(360, 640));
    final key = GlobalKey();
    final cases = <(String, String?, String, String, String)>[
      (
        'en-body',
        null,
        'Leave the Tower? The climb ends and earns its marks.',
        'Cancel',
        'Leave the Tower',
      ),
      (
        'en-title',
        'Leave the Tower?',
        'The climb ends and earns its marks.',
        'Cancel',
        'Leave',
      ),
      (
        'fr-body',
        null,
        'Quitter la Tour ? L’ascension s’arrête et rapporte ses marques.',
        'Annuler',
        'Quitter la Tour',
      ),
      (
        'fr-title',
        'Quitter la Tour ?',
        'L’ascension s’arrête et rapporte ses marques.',
        'Annuler',
        'Quitter',
      ),
    ];
    for (final (name, title, body, cancel, confirm) in cases) {
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: ProviderScope(
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              home: TowerNight(
                child: Builder(
                  builder: (context) => Scaffold(
                    body: Center(
                      child: TextButton(
                        onPressed: () => showInkConfirm(
                          context,
                          title: title,
                          body: body,
                          cancel: cancel,
                          confirm: confirm,
                          dialogKey: const Key('dlg'),
                        ),
                        child: const Text('open'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('open'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      final dialog = tester.getRect(
        find
            .descendant(
              of: find.byKey(const Key('dlg')),
              matching: find.byType(Material),
            )
            .first,
      );
      final shape = Theme.of(tester.element(find.byKey(const Key('dlg'))))
          .dialogTheme
          .shape;
      expect(shape, isA<FrameBorder>(), reason: '$name: the framed dialog');
      final inset = (shape! as FrameBorder).inset;
      final first = tester.getRect(find.text(title ?? body));
      expect(
        first.top,
        greaterThanOrEqualTo(dialog.top + inset),
        reason: '$name: the first line starts under the frame',
      );
      expect(
        first.left,
        greaterThanOrEqualTo(dialog.left + inset),
        reason: '$name: the text touches the frame on the left',
      );
      expect(
        first.right,
        lessThanOrEqualTo(dialog.right - inset),
        reason: '$name: the text touches the frame on the right',
      );
      // ignore: avoid_print
      print('DBG $name dialog=$dialog first=$first');
      for (final label in [cancel, confirm]) {
        final button = tester.getRect(
          find
              .ancestor(
                of: find.text(label),
                matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
              )
              .first,
        );
        expect(
          button.bottom,
          lessThanOrEqualTo(dialog.bottom - inset),
          reason: '$name: "$label" runs under the bottom frame',
        );
        expect(
          button.right,
          lessThanOrEqualTo(dialog.right - inset),
          reason: '$name: "$label" runs under the right frame',
        );
      }
      if (shots != null) {
        Directory(shots).createSync(recursive: true);
        await tester.runAsync(() async {
          final render =
              key.currentContext!.findRenderObject() as RenderRepaintBoundary;
          final image = await render.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/dialog-$name-360.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
      await tester.tapAt(const Offset(2, 2));
      await tester.pump(const Duration(milliseconds: 400));
    }
  });
}
