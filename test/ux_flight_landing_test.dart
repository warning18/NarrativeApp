// Where the page's flights land (#1909): the sparks, the coins and the card
// taken are drawn on the Navigator's overlay, which lies under the status
// bar and over the gesture bar and the app's 12 dp. Each is measured against
// its target on a 384x832 phone with bars 41/48, as main.dart draws it.
import 'dart:convert';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/theme/palette.dart';
import 'package:narrative_data_app/widgets/moments.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

const _bars = (41.0, 48.0);

/// The bounding box of the pixels [hit] picks in the app's picture.
Future<Rect?> _paintedBox(
  WidgetTester tester,
  GlobalKey key,
  bool Function(int r, int g, int b, int a) hit,
) async {
  return tester.runAsync<Rect?>(() async {
    final render =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 1);
    final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    var minX = image.width, minY = image.height, maxX = -1, maxY = -1;
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final i = (y * image.width + x) * 4;
        if (hit(
          data.getUint8(i),
          data.getUint8(i + 1),
          data.getUint8(i + 2),
          data.getUint8(i + 3),
        )) {
          minX = min(minX, x);
          maxX = max(maxX, x);
          minY = min(minY, y);
          maxY = max(maxY, y);
        }
      }
    }
    if (maxX < 0) return null;
    return Rect.fromLTRB(
      minX.toDouble(),
      minY.toDouble(),
      maxX + 1.0,
      maxY + 1.0,
    );
  });
}

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  testWidgets('the sparks burst on their target and the coins land on theirs', (
    tester,
  ) async {
    usePhone(tester, const Size(384, 832), bars: _bars);
    final key = GlobalKey();
    late BuildContext ctx;
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          builder: (context, child) => ColoredBox(
            color: Colors.white,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: child,
              ),
            ),
          ),
          home: Builder(
            builder: (c) {
              ctx = c;
              return const Stack(
                children: [
                  Positioned(
                    left: 40,
                    top: 90,
                    child: SizedBox(key: Key('from'), width: 20, height: 20),
                  ),
                  Positioned(
                    right: 30,
                    bottom: 40,
                    child: SizedBox(key: Key('to'), width: 20, height: 20),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    final from = tester.getCenter(find.byKey(const Key('from')));
    final to = tester.getCenter(find.byKey(const Key('to')));

    // The ring of the burst is centred on its target (no sparks: count 0).
    const ring = Color(0xFFFF00FF);
    showBurst(ctx, at: to, colour: ring, count: 0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final burst = await _paintedBox(
      tester,
      key,
      (r, g, b, a) => r > 230 && b > 230 && g < 200,
    );
    expect(burst, isNotNull, reason: 'the ring is drawn');
    expect(
      (burst!.center - to).distance,
      lessThan(2),
      reason: 'the sparks burst on the target, not 41 dp or more off',
    );
    await tester.pump(const Duration(seconds: 1));

    // A coin leaves its source and lands on its target.
    const gold = Palette.goldDark;
    bool isGold(int r, int g, int b, int a) =>
        (r - (gold.r * 255).round()).abs() < 6 &&
        (g - (gold.g * 255).round()).abs() < 6 &&
        (b - (gold.b * 255).round()).abs() < 6;
    showCoinFlight(ctx, from: from, to: to, count: 1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 54));
    final leaves = await _paintedBox(tester, key, isGold);
    expect(leaves, isNotNull);
    expect(
      (leaves!.center - from).distance,
      lessThan(5),
      reason: 'the coin leaves from its source',
    );
    await tester.pump(const Duration(milliseconds: 600));
    final lands = await _paintedBox(tester, key, isGold);
    expect(lands, isNotNull);
    expect(
      (lands!.center - to).distance,
      lessThan(5),
      reason: 'the coin lands on its target',
    );
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('the card taken lands on its tab', (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final data = towerDataFromAssets();
    final start = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      rules: 13,
      data: data,
    );
    final hero = towerHeroOf(start, data);
    final run = towerAfterFight(
      start.copyWith(floor: 10),
      data,
      won: true,
      healthLeft: hero.maxHealth,
      potionsLeft: start.potions,
      maxHealthBefore: hero.maxHealth,
    );
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(384, 832), bars: _bars);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [fightRandomProvider.overrideWithValue(() => Random(1))],
        child: const MyApp(),
      ),
    );
    Future<void> settle([int n = 8]) =>
        settleRounds(tester, rounds: n, realMs: 40);
    await settle(12);
    await tester.tap(find.byKey(const Key('menu_tower')));
    await settle(10);
    await tester.tap(find.byKey(const Key('tower_continue')));
    await settle(20);
    await tester.tap(find.byKey(const Key('tower_pouch_1')).first);
    await tester.pump(const Duration(milliseconds: 500));
    await settle(8);
    await tester.tap(find.byKey(const Key('tower_card_0')).first);
    await settle(8);
    await tester.tap(find.byKey(const Key('tower_take')).first);
    await settle(8);
    await tester.tap(find.byKey(const Key('tower_confirm')).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    // A frame before it lands (the flight is 380 ms): the card is on its tab.
    await tester.pump(const Duration(milliseconds: 315));
    final card = find.byKey(const Key('tower_flying_card'));
    expect(card, findsWidgets);
    final tab = tester.getCenter(find.byKey(const Key('tower_bookmark_gear')));
    expect(
      (tester.getCenter(card.first) - tab).distance,
      lessThan(6),
      reason: 'the card lands on the tab it changed',
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
  });
}
