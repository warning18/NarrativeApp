// Figures drawn from their native sprite (native_figure.dart, the user's yes
// of 31 December 2026): the Carver goblin's full drawing at the height of 38
// beside the human's 43, on the Tower's fight page, the giant's page and the
// hero choice, under the peoples' rules only; every other figure as before.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/race_profession_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart';
import 'package:narrative_data_app/widgets/native_figure.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

void main() {
  test('only the Carver goblin, and only under the peoples\' rules', () {
    expect(nativeHeroFigureOf('dwarf', 'warrior', peoples: true),
        goblinCarverFigure);
    expect(nativeHeroFigureOf('dwarf', 'warrior', peoples: false), isNull);
    for (final (race, calling) in [
      ('dwarf', 'mage'),
      ('human', 'warrior'),
      ('orc', 'warrior'),
      ('elf', 'warrior'),
      ('voidkin', 'rogue'),
    ]) {
      expect(nativeHeroFigureOf(race, calling, peoples: true), isNull,
          reason: '$race $calling');
    }
    // 47 native pixels at the height of 38.
    expect(goblinCarverFigure.scale * 47, closeTo(38, 1e-9));
  });

  Future<void> fight(WidgetTester t, {String? giant}) async {
    await t.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    final scene = await openStill(
        t,
        Still('native', (_) async {},
            floor: giant != null ? 15 : 6,
            faces: [attack()],
            foes: [(giant ?? 'street_bandit', foe(giant ?? 'street_bandit'))],
            session: const {'raceId': 'dwarf'}),
        AppLanguage.en,
        Directory.systemTemp.path);
    await scene.tick(10);
  }

  Finder snapped() => find.byType(PixelSnap);

  testWidgets('the fight page: the goblin snapped on the floor', (t) async {
    nativeHeroFiguresForTests = true;
    addTearDown(() => nativeHeroFiguresForTests = false);
    await fight(t);
    expect(
        find.descendant(
            of: find.byKey(const Key('simple_hero')), matching: snapped()),
        findsOneWidget);
  });

  testWidgets('without the peoples\' rules, the doll as before', (t) async {
    await fight(t);
    expect(snapped(), findsNothing);
  });

  testWidgets('the giant\'s page: the goblin too', (t) async {
    nativeHeroFiguresForTests = true;
    addTearDown(() => nativeHeroFiguresForTests = false);
    await fight(t, giant: 'tower_lantern_giant');
    expect(snapped(), findsOneWidget);
  });

  testWidgets('the hero choice: the goblin on the doll and the Carver tile',
      (t) async {
    nativeHeroFiguresForTests = true;
    addTearDown(() => nativeHeroFiguresForTests = false);
    rootBundle.clear();
    InkSprites.reset();
    await t.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues(
        {'app_language': 'en', 'tutorial_enabled': false});
    usePhone(t, const Size(412, 860));
    await t.pumpWidget(ProviderScope(
        child: MaterialApp(
            home: TowerNight(
                child: RaceProfessionScreen(
                    locks: const {}, onChosen: (r, p) async {})))));
    await settleRounds(t, rounds: 25, realMs: 60);
    // The doll stands on the dwarf (the goblin), the Carver its stand-in.
    expect(find.byKey(const Key('native_hero_south')), findsOneWidget);
    await t.tap(find.byKey(const Key('rp_doll_choose')));
    await settleRounds(t, rounds: 20, realMs: 60);
    expect(
        find.descendant(
            of: find.byKey(const Key('rp_calling_tile_warrior')),
            matching: find.byKey(const Key('native_hero_south'))),
        findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const Key('rp_calling_tile_mage')),
            matching: find.byKey(const Key('native_hero_south'))),
        findsNothing);
    expect(t.takeException(), isNull);
  });
}
