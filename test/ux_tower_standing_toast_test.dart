// The standing toast (a clan's gift taken) never covers a floor's main
// button nor swallows a tap: it stands under the header, below the four tabs,
// and a tap on what lies under it (a face of the placing step) goes through.
// At 360 x 640 in French with the two-line message, and at 412 x 860, with
// the phone's status and navigation bars.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_offer_view.dart'
    show TowerToastHold, showTowerStandingToast;
import 'package:narrative_data_app/screens/tower/tower_pinned_actions.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';
import 'package:narrative_data_app/widgets/ink_popup.dart';

import 'support/fonts.dart';

/// Where the four tabs end on the floor page, from the screen's top (they
/// hang from under the header; measured at 360 x 640 in French: 122).
const double _tabsFoot = 130;

/// A status bar and a navigation bar, as on the user's phone.
const _bars = FakeViewPadding(top: 24, bottom: 48);

void main() {
  setUpAll(loadAppFonts);
  for (final size in const [Size(360, 640), Size(412, 860)]) {
    testWidgets('${size.width.toInt()} x ${size.height.toInt()}', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      // The phone's bars: the app is drawn between them.
      tester.view.padding = _bars;
      tester.view.viewPadding = _bars;
      addTearDown(tester.view.reset);
      var fights = 0, faces = 0;
      late BuildContext ctx;
      await tester.pumpWidget(
        MaterialApp(
          theme: inkPopupNotices(
            buildAppTheme(AppPalette.stitchedInk.schemeFor(Brightness.dark)),
            pixel: 2,
          ),
          home: Scaffold(
            appBar: AppBar(title: const Text('La Tour de Cendre')),
            // As on the floor page, the body stands inside the bars.
            body: SafeArea(
              child: Builder(
                builder: (c) {
                  ctx = c;
                  return TowerPinnedActions(
                    padding: const EdgeInsets.fromLTRB(8, 0, 16, 8),
                    // A face of the placing step, anywhere on the page: one over
                    // the whole body so it lies under the toast.
                    body: GestureDetector(
                      key: const Key('face'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => faces++,
                      child: const SizedBox.expand(),
                    ),
                    actions: Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton(
                        key: const Key('fight'),
                        onPressed: () => fights++,
                        child: const Text('Combattre'),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      showTowerStandingToast(
        ctx,
        'Les Pénitents vous estiment davantage. Estime : 0 à 2\n'
        'Le Domaine de la Lanterne vous tient à l’œil. Estime : 3 à 2',
      );
      await tester.pump(const Duration(milliseconds: 400));
      final toast = tester.getRect(
        find.byKey(const Key('tower_standing_toast')),
      );
      final fight = tester.getRect(find.byKey(const Key('fight')));
      expect(
        toast.overlaps(fight),
        isFalse,
        reason: 'toast $toast over the button $fight',
      );
      expect(
        toast.top,
        greaterThanOrEqualTo(_bars.top + _tabsFoot),
        reason: 'toast $toast over the tabs',
      );
      expect(
        fight.bottom,
        lessThanOrEqualTo(size.height - _bars.bottom),
        reason: 'button $fight under the navigation bar',
      );
      await tester.tap(find.byKey(const Key('fight')));
      expect(fights, 1, reason: 'the tap reaches the button');
      await tester.tapAt(toast.center);
      expect(faces, 1, reason: 'a tap on the toast goes through to the page');
      // Gone after its four seconds.
      await tester.pump(const Duration(seconds: 5));
      expect(find.byKey(const Key('tower_standing_toast')), findsNothing);
    });
  }

  Future<BuildContext> page(WidgetTester tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        theme: inkPopupNotices(
          buildAppTheme(AppPalette.stitchedInk.schemeFor(Brightness.dark)),
          pixel: 2,
        ),
        home: Scaffold(
          body: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    return ctx;
  }

  testWidgets('a second toast replaces the first, never stacked', (
    tester,
  ) async {
    final ctx = await page(tester);
    showTowerStandingToast(ctx, 'Estime : 0 à 2');
    await tester.pump(const Duration(milliseconds: 300));
    showTowerStandingToast(ctx, 'Estime : 2 à 3');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('tower_standing_toast')), findsOneWidget);
    expect(find.text('Estime : 2 à 3'), findsOneWidget);
    expect(find.text('Estime : 0 à 2'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('leaving the page takes the toast away', (tester) async {
    final ctx = await page(tester);
    showTowerStandingToast(ctx, 'Estime : 0 à 2');
    await tester.pump(const Duration(milliseconds: 300));
    Navigator.of(ctx).push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Ailleurs')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tower_standing_toast')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a screen reader hears it (a live region)', (tester) async {
    final semantics = tester.ensureSemantics();
    final ctx = await page(tester);
    showTowerStandingToast(ctx, 'Estime : 0 à 2');
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.getSemantics(find.text('Estime : 0 à 2')),
      isSemantics(isLiveRegion: true),
    );
    await tester.pump(const Duration(seconds: 5));
    semantics.dispose();
  });

  // A full-screen step up (the place step, an event's card...): the toast
  // waits, its four seconds not running, and shows once the step closes.
  testWidgets('held by a full-screen step, shown once it closes', (
    tester,
  ) async {
    final hold = ValueNotifier<bool>(true);
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        theme: inkPopupNotices(
          buildAppTheme(AppPalette.stitchedInk.schemeFor(Brightness.dark)),
          pixel: 2,
        ),
        home: Scaffold(
          body: Builder(
            builder: (c) {
              ctx = c;
              return ValueListenableBuilder<bool>(
                valueListenable: hold,
                builder: (_, held, __) => held
                    ? const TowerToastHold(child: Text('step'))
                    : const SizedBox.expand(),
              );
            },
          ),
        ),
      ),
    );
    showTowerStandingToast(ctx, 'Estime : 0 à 2');
    await tester.pump(const Duration(seconds: 6));
    expect(
      find.byKey(const Key('tower_standing_toast')),
      findsNothing,
      reason: 'held while the step is up',
    );
    hold.value = false;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.byKey(const Key('tower_standing_toast')),
      findsOneWidget,
      reason: 'shown once the step closes, not lost',
    );
    await tester.pump(const Duration(seconds: 5));
    expect(
      find.byKey(const Key('tower_standing_toast')),
      findsNothing,
      reason: 'gone after its own four seconds',
    );
  });
}
