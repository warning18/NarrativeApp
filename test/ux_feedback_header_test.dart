// The notes button: in the Tower's headers (the floor, the fight) it lies in the
// header's slot, right of the actions and under the status bar; on every other
// screen (the main menu) it keeps the status bar's strip; never two. Pictures
// with UX_SHOTS=<folder>.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/todays_fight_page.dart';

void main() {
  pinTodaysFightPage();
  final shots = Platform.environment['UX_SHOTS'];
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  testWidgets(
    'the notes button: in the Tower\'s headers, in the status strip elsewhere',
    (tester) async {
      await tester.runAsync(loadAppFonts);
      mockTts();
      WidgetsApp.debugAllowBannerOverride = false;
      final data = towerDataFromAssets();
      final run = towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      );
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });
      final key = GlobalKey();
      usePhone(tester, const Size(360, 780));
      tester.view.padding = const FakeViewPadding(top: 24);
      tester.view.viewPadding = const FakeViewPadding(top: 24);
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: ProviderScope(
            overrides: [fightRandomProvider.overrideWithValue(() => Random(1))],
            child: const MyApp(),
          ),
        ),
      );
      Future<void> settle([int n = 8]) =>
          settleRounds(tester, rounds: n, realMs: 40);

      Future<void> grab(String name) async {
        if (shots == null) return;
        Directory(shots).createSync(recursive: true);
        await tester.runAsync(() async {
          final render =
              key.currentContext!.findRenderObject() as RenderRepaintBoundary;
          final image = await render.toImage(pixelRatio: 1);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/$name.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }

      await settle(12);
      final c = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      await tester.runAsync(
        () => c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en),
      );
      await settle(4);
      await grab('a-menu');
      Future<void> tapKey2(String k) async {
        final f = find.byKey(Key(k));
        await tester.ensureVisible(f.first);
        await tester.pump();
        await tester.tap(f.first);
        await settle(14);
      }

      Rect button() {
        expect(
          find.byKey(const Key('feedback_button')),
          findsOneWidget,
          reason: 'never two buttons',
        );
        return tester.getRect(find.byKey(const Key('feedback_button')));
      }

      // The main menu: the old spot, in the status bar's strip (24 px).
      var r = button();
      expect(r.top, lessThan(10), reason: 'the menu keeps the status strip');
      expect(r.height, lessThan(24));
      await grab('hdr-menu');

      // The Tower floor: in the header, right of the leave action.
      await tapKey2('menu_tower');
      await tapKey2('tower_continue');
      r = button();
      final bar = tester.getRect(find.byType(AppBar).first);
      expect(bar.top, greaterThanOrEqualTo(0));
      expect(r.top, greaterThanOrEqualTo(24), reason: 'under the status bar');
      expect(
        r.bottom,
        lessThanOrEqualTo(bar.bottom + 1),
        reason: 'inside the header',
      );
      final leave = tester.getRect(find.byKey(const Key('tower_leave')));
      expect(
        r.left,
        greaterThanOrEqualTo(leave.right - 1),
        reason: 'it does not cover the leave action',
      );
      await grab('hdr-floor');

      // The Tower fight: the same.
      await tapKey2('tower_fight');
      await settle(14);
      r = button();
      expect(r.top, greaterThanOrEqualTo(24));
      final trophy = find.byIcon(Icons.emoji_events_outlined);
      if (trophy.evaluate().isNotEmpty) {
        expect(
          r.left,
          greaterThanOrEqualTo(tester.getRect(trophy).right - 1),
          reason: 'it does not cover the trophy',
        );
      }
      await grab('hdr-fight');

      // Back on the menu: the strip again.
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      while (nav.canPop()) {
        nav.pop();
        await settle(10);
      }
      r = button();
      expect(r.top, lessThan(10));
      expect(tester.takeException(), isNull);
    },
  );
}
