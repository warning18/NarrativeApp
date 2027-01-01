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
import 'package:narrative_data_app/widgets/hero_anim.dart' show heroAnimOn;
import 'package:narrative_data_app/widgets/native_figure.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

void main() {
  test('the Carvers of the three peoples, under the peoples\' rules only', () {
    expect(nativeHeroFigureOf('dwarf', 'warrior', peoples: true),
        goblinCarverFigure);
    expect(
        nativeHeroFigureOf('elf', 'warrior', peoples: true), nagaCarverFigure);
    expect(
        nativeHeroFigureOf('orc', 'warrior', peoples: true), trollCarverFigure);
    expect(nativeHeroFigureOf('dwarf', 'warrior', peoples: false), isNull);
    // Every calling of the three peoples (Art's goblin-, naga- and
    // troll-outfits): the people's size and feet row, six clips; the humans
    // and the voidkin none.
    for (final (race, calling, figure, carver) in [
      ('dwarf', 'mage', goblinMageFigure, goblinCarverFigure),
      ('dwarf', 'rogue', goblinRogueFigure, goblinCarverFigure),
      ('dwarf', 'cleric', goblinClericFigure, goblinCarverFigure),
      ('dwarf', 'ranger', goblinRangerFigure, goblinCarverFigure),
      ('elf', 'mage', nagaMageFigure, nagaCarverFigure),
      ('elf', 'rogue', nagaRogueFigure, nagaCarverFigure),
      ('elf', 'cleric', nagaClericFigure, nagaCarverFigure),
      ('elf', 'ranger', nagaRangerFigure, nagaCarverFigure),
      ('orc', 'mage', trollMageFigure, trollCarverFigure),
      ('orc', 'rogue', trollRogueFigure, trollCarverFigure),
      ('orc', 'cleric', trollClericFigure, trollCarverFigure),
      ('orc', 'ranger', trollRangerFigure, trollCarverFigure),
    ]) {
      expect(nativeHeroFigureOf(race, calling, peoples: true), figure,
          reason: '$race $calling');
      expect(nativeHeroFigureOf(race, calling, peoples: false), isNull);
      expect(figure.scale, carver.scale);
      expect(figure.feetRow, carver.feetRow);
      expect(figure.walkEast?.stride, 3);
      expect(figure.walkEast?.glide, race == 'elf');
      expect(figure.strips.keys, containsAll(['north', 'east', 'south']));
      expect(figure.sitDownEast, isNotNull);
      expect(figure.seatedEast, isNotNull);
    }
    for (final (race, calling) in [
      ('human', 'warrior'),
      ('human', 'mage'),
      ('voidkin', 'rogue'),
    ]) {
      expect(nativeHeroFigureOf(race, calling, peoples: true), isNull,
          reason: '$race $calling');
    }
    // The heights beside the human's 43 (SIZES.md).
    expect(goblinCarverFigure.scale * 47, closeTo(38, 1e-9));
    // The troll the tallest: the Naga at 0.9.
    expect(nagaCarverFigure.scale, 0.9);
    expect(trollCarverFigure.scale, 1);
    // A people with front and back only turns between the two.
    const two = NativeHeroFigure(
        prefix: 'x',
        directions: ['south', 'north'],
        scale: 1,
        width: 64,
        height: 64,
        feetRow: 62,
        headRow: 6,
        halfWidth: 16);
    expect([for (var i = 0; i < 4; i++) two.turn(i)],
        ['south', 'north', 'south', 'north']);
    expect(trollCarverFigure.directions, hasLength(8));
  });

  test('a strip of frames: each frame for its own time, then round again', () {
    const strip = NativeStrip('x', frames: 3, times: [100, 50, 50]);
    expect([
      for (final ms in [0, 99, 100, 149, 150, 199, 200]) strip.frameAt(ms)
    ], [
      0,
      0,
      1,
      1,
      2,
      2,
      0
    ]);
    const even = NativeStrip('x', frames: 4, times: [120]);
    expect(even.frameAt(250), 2);
  });

  Future<void> pumpPicture(WidgetTester t, NativeHeroFigure figure) async {
    await t.pumpWidget(MaterialApp(
        home: Center(
            child: NativeHeroPicture(
                figure: figure, direction: 'south', side: 96))));
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump(const Duration(milliseconds: 50));
  }

  test('the three Carvers have their six clips; the Naga glides', () {
    for (final f in [goblinCarverFigure, trollCarverFigure, nagaCarverFigure]) {
      expect(f.strips.keys, containsAll(['north', 'east', 'south']));
      expect(f.walkEast?.stride, greaterThan(0));
      expect(f.sitDownEast, isNotNull);
      expect(f.seatedEast, isNotNull);
    }
    final glide = nagaCarverFigure.walkEast!,
        walk = trollCarverFigure.walkEast!;
    expect(glide.glide, isTrue);
    expect(walk.glide, isFalse);
    // A walk goes straight; a glide starts slow, ends slow, same ends.
    expect(walk.along(.1), closeTo(.1, 1e-9));
    expect(glide.along(.1), lessThan(.1));
    expect(glide.along(.9), greaterThan(.9));
    expect(glide.along(1), 1);
    // Leaving: a glide eases in, then keeps the walk's pace.
    expect(glide.leftAfter(100, 50), lessThan(walk.leftAfter(100, 50)));
    expect(glide.leftAfter(2000, 50) - glide.leftAfter(1000, 50),
        closeTo(50, 1e-9));
  });

  testWidgets('frames where Art made some, the still where there are none',
      (t) async {
    final was = heroAnimOn;
    heroAnimOn = true;
    addTearDown(() => heroAnimOn = was);
    // A strip of one frame (the still's own file) stands for Art's strips.
    const withFrames = NativeHeroFigure(
      prefix: 'assets/visuals/heroes/native/troll_warrior',
      directions: ['south', 'north'],
      scale: 1,
      width: 64,
      height: 64,
      feetRow: 62,
      headRow: 6,
      halfWidth: 16,
      strips: {
        'south': NativeStrip(
            'assets/visuals/heroes/native/troll_warrior_south.png',
            frames: 1,
            times: [200]),
      },
    );
    await pumpPicture(t, withFrames);
    expect(find.byKey(const Key('native_frames_south')), findsOneWidget);
    expect(find.byKey(const Key('native_hero_south')), findsNothing);
    await t.pumpWidget(const SizedBox());
    // No strip, or one that will not load: the still.
    const none = NativeHeroFigure(
      prefix: 'assets/visuals/heroes/native/troll_warrior',
      directions: ['south'],
      scale: 1,
      width: 64,
      height: 64,
      feetRow: 62,
      headRow: 6,
      halfWidth: 16,
    );
    await pumpPicture(t, none);
    expect(find.byKey(const Key('native_hero_south')), findsOneWidget);
    const broken = NativeHeroFigure(
      prefix: 'assets/visuals/heroes/native/troll_warrior',
      directions: ['south'],
      scale: 1,
      width: 64,
      height: 64,
      feetRow: 62,
      headRow: 6,
      halfWidth: 16,
      strips: {
        'south': NativeStrip('assets/none.png', frames: 6, times: [100])
      },
    );
    await t.pumpWidget(const SizedBox());
    await pumpPicture(t, broken);
    expect(find.byKey(const Key('native_hero_south')), findsOneWidget);
    await t.pumpWidget(const SizedBox());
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
    // The Tower's words for the people (Narrative's layer) and its emblem.
    expect(find.textContaining('Tinkerer'), findsWidgets);
    expect(find.textContaining('Tough little tinkerer'), findsWidgets);
    expect(find.textContaining('Sturdy'), findsNothing);
    // The next people, the elf (the Naga): a drag turns it.
    await t.tap(find.byIcon(Icons.chevron_right).first);
    await settleRounds(t, rounds: 6, realMs: 40);
    expect(find.byKey(const Key('native_hero_south')), findsOneWidget);
    final doll = find.byKey(const Key('native_hero_south'));
    await t.drag(doll, const Offset(-40, 0));
    await settleRounds(t, rounds: 4, realMs: 40);
    expect(find.byKey(const Key('native_hero_south_east')), findsOneWidget);
    await t.tap(find.byIcon(Icons.chevron_left).first);
    await settleRounds(t, rounds: 6, realMs: 40);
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
        // The goblin's mage has his own drawing too (goblin-outfits).
        findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
