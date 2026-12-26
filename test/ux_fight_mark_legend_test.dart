// The Tower fight's info sheets explain every mark on their panel (v2.10.311,
// fight_mark_legend.dart): the hero's gold corners, armour chip, Momentum and
// round; the foe's rank star, die tile and red number. Pictures with UX_SHOTS.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/todays_fight_page.dart';

void main() {
  pinTodaysFightPage();
  final shots = Platform.environment['UX_SHOTS'];
  Future<void> shot(WidgetTester tester, String name) async {
    if (shots == null) return;
    await tester.runAsync(() async {
      final b = tester.binding.renderViews.first;
      final layer = b.debugLayer! as OffsetLayer;
      final image = await layer.toImage(b.paintBounds, pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  testWidgets('the hero and foe sheets explain every mark of their panel',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final run = towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        data: towerDataFromAssets());
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(412, 860));
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    Future<void> settle([int n = 8]) =>
        settleRounds(tester, rounds: n, realMs: 40);
    Future<void> tapKey(String k) async {
      final f = find.byKey(Key(k));
      await tester.ensureVisible(f.first);
      await tester.pump();
      await tester.tap(f.first);
      await settle(10);
    }

    await settle(10);
    await tapKey('menu_tower');
    await tapKey('tower_continue');
    await tapKey('tower_fight');
    final enter = find.text('Enter Battle');
    // The page before the fight, while there is one (gone in v2.10.522).
    if (enter.evaluate().isNotEmpty) {
      await tester.ensureVisible(enter);
      await tester.pump();
      await tester.tap(enter);
    }
    await settle(14);
    Finder slot(String prefix) => find.byWidgetPredicate((w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith(prefix));

    // The hero's sheet: the gold corners, the armour, Momentum, the round.
    await tester.tap(slot('party_slot_'));
    await settle(6);
    expect(find.byKey(const Key('fight_mark_legend')), findsOneWidget);
    expect(find.text('What the marks mean'), findsOneWidget);
    expect(find.textContaining('Gold corners'), findsOneWidget);
    expect(find.textContaining('momentum'), findsWidgets);
    await shot(tester, 'hero-sheet-marks');
    await tester.tapAt(const Offset(200, 60));
    await settle(8);

    // The foe's sheet: its rank star, its die tile, the red number.
    await tester.tap(slot('enemy_slot_'));
    await settle(6);
    expect(find.byKey(const Key('fight_mark_legend')), findsOneWidget);
    expect(find.textContaining('A star marks an Elite'), findsOneWidget);
    expect(find.textContaining('violet tile'), findsOneWidget);
    await shot(tester, 'foe-sheet-marks');
    expect(tester.takeException(), isNull);
  });
}
