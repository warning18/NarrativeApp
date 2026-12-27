// Places on the overlay (issue #1909). The app is drawn between the phone's
// status and navigation bars (main.dart: a SafeArea and 12 dp under it), so the
// Navigator's overlay starts below the status bar and is shorter than the
// screen. The spells list opened 48 dp too high and hid the foe; a pop-in, a
// "+1 EDGE", a card's flight, sparks and coins landed too low. Every place goes
// through lib/widgets/overlay_place.dart.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/fight_effect_icons.dart';
import 'package:narrative_data_app/widgets/overlay_place.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/pump.dart';

/// The app as main.dart draws it: between the bars, 12 dp under.
Widget _app(Widget home) => MaterialApp(
      builder: (context, child) => SafeArea(
        child:
            Padding(padding: const EdgeInsets.only(bottom: 12), child: child),
      ),
      home: home,
    );

void main() {
  const bars = (41.0, 48.0);

  testWidgets('the helper turns a place on the screen into the overlay\'s', (
    tester,
  ) async {
    usePhone(tester, const Size(384, 832), bars: bars);
    late BuildContext ctx;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (c) {
            ctx = c;
            return const Align(
              alignment: Alignment.topLeft,
              child: SizedBox(key: Key('box'), width: 50, height: 20),
            );
          },
        ),
      ),
    );
    final screenRect = tester.getRect(find.byKey(const Key('box')));
    expect(screenRect.top, 41, reason: 'the page starts under the status bar');
    final overlay = rectToOverlay(ctx, screenRect);
    expect(overlay.top, 0, reason: 'the overlay\'s own top is the page\'s');
    expect(overlaySizeOf(ctx).height, 832 - 41 - 48 - 12);
    expect(overlayToGlobal(ctx, overlay.topLeft), screenRect.topLeft);
  });

  testWidgets('a pop-in stands clear of its icon, whatever the bars', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    for (final b in [(0.0, 0.0), bars, (24.0, 56.0)]) {
      usePhone(tester, const Size(384, 832), bars: b);
      late BuildContext ctx;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (c) {
              ctx = c;
              return const Align(
                alignment: Alignment(0, .5),
                child: SizedBox(key: Key('icon'), width: 34, height: 34),
              );
            },
          ),
        ),
      );
      final icon = tester.getRect(find.byKey(const Key('icon')));
      unawaited(
        showFightEffectPopin(
          ctx,
          anchor: icon,
          leading: const SizedBox(width: 34, height: 34),
          color: Colors.red,
          title: 'Burn',
          subtitle: 'sub',
          body: 'It loses health each turn.',
          closeHint: 'close',
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      final card = tester.getRect(
        find.byKey(const Key('fight_effect_popin')).first,
      );
      // (A shift by the bars would be 24 dp and more.)
      final over = card.intersect(icon);
      expect(
        over.width > 0 && over.height > 2,
        isFalse,
        reason: 'bars $b: the pop-in $card covers its icon $icon',
      );
      final gap = card.bottom <= icon.top
          ? icon.top - card.bottom
          : card.top - icon.bottom;
      expect(gap, lessThan(14), reason: 'bars $b: the pop-in is $gap away');
      await tester.tapAt(const Offset(3, 3));
      await tester.pump(const Duration(milliseconds: 400));
    }
  });

  for (final (size, b) in [
    (const Size(384, 832), (41.0, 48.0)),
    (const Size(360, 640), (24.0, 48.0)),
    (const Size(384, 832), (0.0, 0.0)),
  ]) {
    testWidgets(
      '${size.width.toInt()}x${size.height.toInt()} bars '
      '${b.$1.toInt()}/${b.$2.toInt()}: the spells list opens under its meter',
      (tester) async {
        await tester.runAsync(loadAppFonts);
        rootBundle.clear();
        InkSprites.reset();
        final was = simpleFightPage;
        simpleFightPage = true;
        addTearDown(() => simpleFightPage = was);
        final scene = await openStill(
          tester,
          Still(
            'spells',
            (_) async {},
            calling: 'mage',
            floor: 4,
            faces: [attack()],
            foes: [('harbor_rat', foe('harbor_rat', health: 60))],
          ),
          AppLanguage.en,
          '',
          size: size,
          bars: b,
        );
        await scene.roll();
        await tester.tap(keyed((k) => k == 'spells_button').first);
        await scene.tick(12);
        Rect r(String k) => tester.getRect(keyed((x) => x == k).first);
        final panel = r('spells_panel');
        final strip = r('simple_strip');
        // The list opens from the strip's top (the strip is short since 516: it
        // tells the mana in its first line) and ends on the strip's foot: the
        // places are the overlay's, whatever the bars.
        expect(
          panel.top - strip.top,
          inInclusiveRange(0, 12),
          reason: 'the list $panel does not open from the strip $strip',
        );
        expect(
          panel.bottom,
          lessThanOrEqualTo(strip.bottom + 1),
          reason: 'the list $panel runs past the strip $strip',
        );
      },
    );
  }
}
