// The Tower's hero choice, step 2 (v2.10.182, tower_calling_tiles.dart): the
// chosen people's five callings together, each drawn as that people; a tap
// picks one and the figure follows; a calling not open keeps its padlock and
// cannot be chosen; the hero's clans show with Core's switch on. Pictures with
// UX_SHOTS.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_clans_open.dart'
    show towerClansOpenOverride;
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show towerPeopleSkillsLive;
import 'package:narrative_data_app/screens/race_profession_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart';

import 'package:narrative_data_app/widgets/native_figure.dart'
    show NativeHeroPicture, nativeHeroFigureOf;

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final key = GlobalKey();
  const callings = ['cleric', 'mage', 'ranger', 'rogue', 'warrior'];
  const locks = {
    'cleric': 'Bought with 15 marks',
    'ranger': 'Bought with 25 marks',
  };

  Future<void> boot(WidgetTester tester, String lang, double width,
      {Map<String, String> lockMap = locks,
      bool clans = false,
      String? chosen}) async {
    rootBundle.clear();
    InkSprites.reset();
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues(
        {'app_language': lang, 'tutorial_enabled': false});
    usePhone(tester, Size(width, 860));
    // Clans from the hero: a rule since v2.10.201, kept off for the suite
    // (flutter_test_config.dart); on here for the tiles that show it.
    towerClansOpenOverride = clans;
    addTearDown(() => towerClansOpenOverride = false);
    final List<Override> overrides = [];
    await tester.pumpWidget(ProviderScope(
        overrides: overrides,
        child: RepaintBoundary(
            key: key,
            child: MaterialApp(
                debugShowCheckedModeBanner: false,
                home: TowerNight(
                    child: RaceProfessionScreen(
                        locks: lockMap, onChosen: (r, p) async {}))))));
    await settleRounds(tester, rounds: 25, realMs: 60);
    // The people first: the doll stands on the dwarf; one step to the elf.
    await tester.tap(find.byIcon(Icons.chevron_right).first);
    await settleRounds(tester, rounds: 6, realMs: 40);
    await tester.tap(find.byKey(const Key('rp_doll_choose')));
    await settleRounds(tester, rounds: 20, realMs: 60);
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (shots == null) return;
    await tester.runAsync(() async {
      final b =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('the five callings are drawn as the chosen people; a tap picks',
      (tester) async {
    await boot(tester, 'en', 412);
    // No heading over the tiles: step 1 names the people (round 2).
    expect(find.byKey(const Key('rp_callings_row')), findsNothing);
    for (final c in callings) {
      final tile = find.byKey(Key('rp_calling_tile_$c'));
      expect(tile, findsOneWidget, reason: c);
      // Drawn as the elf: its native figure where the peoples' rules have
      // one (the Naga's, 2.10.565), else the chosen people's doll file.
      if (nativeHeroFigureOf('elf', c, peoples: towerPeopleSkillsLive) !=
          null) {
        expect(
            find.descendant(of: tile, matching: find.byType(NativeHeroPicture)),
            findsOneWidget,
            reason: c);
        continue;
      }
      final image = find.descendant(
          of: tile,
          matching: find.byWidgetPredicate((w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName.contains('elf_${c}_')));
      expect(image, findsOneWidget, reason: c);
    }
    // The picture's order: Warrior, Mage, Rogue, Cleric, Ranger.
    final xs = [
      for (final c in ['warrior', 'mage', 'rogue', 'cleric', 'ranger'])
        tester.getTopLeft(find.byKey(Key('rp_calling_tile_$c'))).dx
    ];
    expect([...xs]..sort(), xs);
    await shot(tester, 'step2-elf-412-en');
    // A tap on the mage: the figure follows, Choose names it.
    await tester.tap(find.byKey(const Key('rp_calling_tile_mage')));
    await settleRounds(tester, rounds: 8, realMs: 40);
    expect(
        find.descendant(
            of: find.byKey(const Key('rp_doll_choose')),
            matching: find.text('Choose the Drawer')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a calling not open keeps its padlock and cannot be chosen',
      (tester) async {
    await boot(tester, 'en', 412);
    await tester.tap(find.byKey(const Key('rp_calling_tile_cleric')));
    await settleRounds(tester, rounds: 8, realMs: 40);
    final choose =
        tester.widget<FilledButton>(find.byKey(const Key('rp_doll_choose')));
    expect(choose.onPressed, isNull);
    expect(find.byIcon(Icons.lock), findsWidgets);
    await shot(tester, 'step2-elf-412-en-locked');
    // The open ones can be chosen.
    await tester.tap(find.byKey(const Key('rp_calling_tile_warrior')));
    await settleRounds(tester, rounds: 8, realMs: 40);
    expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('rp_doll_choose')))
            .onPressed,
        isNotNull);
  });

  testWidgets('every calling open: no padlock on any tile', (tester) async {
    await boot(tester, 'en', 412, lockMap: const {});
    expect(find.byIcon(Icons.lock), findsNothing);
  });

  testWidgets('320 wide in French: nothing overflows', (tester) async {
    await boot(tester, 'fr', 320);
    // No heading over the tiles: step 1 names the people (round 2).
    expect(find.byKey(const Key('rp_callings_row')), findsNothing);
    await shot(tester, 'step2-elf-320-fr');
    await tester.tap(find.byKey(const Key('rp_calling_tile_ranger')));
    await settleRounds(tester, rounds: 8, realMs: 40);
    expect(tester.takeException(), isNull);
  });

  testWidgets("the hero's clans show with Core's switch on", (tester) async {
    await boot(tester, 'en', 412, clans: true);
    await tester.tap(find.byKey(const Key('rp_calling_tile_warrior')));
    await settleRounds(tester, rounds: 12, realMs: 60);
    // Behind "Paths and clans" since 2.10.548 (the user's A3).
    expect(find.byKey(const Key('rp_hero_clans')), findsNothing);
    await tester.tap(find.byKey(const Key('tower_calling_paths_warrior')));
    await settleRounds(tester, rounds: 12, realMs: 60);
    expect(find.byKey(const Key('rp_hero_clans')), findsOneWidget);
    await shot(tester, 'step2-elf-412-en-clans');
    expect(tester.takeException(), isNull);
  });

  testWidgets('with the switch off no clans are shown', (tester) async {
    await boot(tester, 'en', 412);
    expect(find.byKey(const Key('rp_hero_clans')), findsNothing);
  });
}
