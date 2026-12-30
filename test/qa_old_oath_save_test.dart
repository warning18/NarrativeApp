// QA guard (2.10.561, rules 38, the oaths' second version): a sworn climb or
// descent saved before the update keeps the oath it swore -- the die at once,
// its clan's stall at half price, nothing added to its fights -- to its end,
// the Penitents' included; one begun after the update plays the new oath.
// The saves and what they were worth are 2.10.559's own
// (test/fixtures/tower_sworn_2_10_559.json).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_begin.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_oaths.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fonts.dart';
import 'support/sworn_facts.dart';
import 'support/tower_screens_152.dart';

void main() {
  final saves = ((jsonDecode(File('test/fixtures/tower_sworn_2_10_559.json')
          .readAsStringSync()) as Map)['saves'] as List)
      .cast<Map>();
  Map<String, dynamic> copy(Map m) =>
      jsonDecode(jsonEncode(m)) as Map<String, dynamic>;

  test('a sworn save of 2.10.559 is worth what it was, and stays so', () {
    expect(saves, hasLength(24));
    for (final save in saves) {
      final run = TowerRun.fromJson(copy(save['run'] as Map));
      final what = '${save['mode']} ${save['clan']} floor ${run.floor}';
      // Read, and as the new version saves it again.
      for (final r in [run, TowerRun.fromJson(copy(run.toJson()))]) {
        expect(towerOathTermsOf(r), isNull, reason: '$what: no new oath');
        expect(swornFactsOf(r, data152), save['then'], reason: what);
      }
      // Further up, past the floors where the new oaths grow: the old one.
      for (final floor in [15, 16, 25, 26]) {
        expect(towerOathTermsOf(run, floor: floor), isNull, reason: what);
      }
    }
  });

  test('a climb and a descent begun now swear the new oath', () {
    for (final clan in ['dominion', 'vigil', 'compact', 'mire', 'crows']) {
      for (final descent in [false, true]) {
        final what = '${descent ? 'descent' : 'climb'} $clan';
        final run = towerBeginRun(
            seed: 7,
            raceId: 'human',
            professionId: 'warrior',
            progress: towerAllUnlocked,
            data: data152,
            descent: descent,
            clanId: clan,
            clanPool: const ['dominion', 'vigil', 'compact', 'mire', 'crows']);
        expect(run.mainClanId, clan, reason: what);
        final read = TowerRun.fromJson(copy(run.toJson()));
        for (final r in [run, read]) {
          expect(towerOathTermsOf(r)?.level, 1, reason: what);
          expect(towerHeroOf(r, data152).ownedDice.keys,
              isNot(contains(towerClanDieOf(clan, data152.dice))),
              reason: '$what: the die comes when the oath grows');
          expect(towerStockPriceOf(r, TowerStockKind.boon, clan),
              towerStockPriceOf(r, TowerStockKind.boon, 'penitents'),
              reason: '$what: the stall is no longer half price');
        }
      }
    }
  });

  testWidgets('in the app: the old save fights with no new oath, a new does',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final old = {
      for (final s in saves)
        if (s['mode'] == 'tower')
          '${s['clan']} ${(s['run'] as Map)['floor']}':
              TowerRun.fromJson(copy(s['run'] as Map)),
    };
    final begun = towerBeginRun(
        seed: 7,
        raceId: 'human',
        professionId: 'warrior',
        progress: towerAllUnlocked,
        data: data152,
        clanId: 'vigil',
        clanPool: const ['vigil']);
    for (final (what, run, sworn) in [
      ('dominion 16', old['dominion 16']!, false),
      ('penitents 6', old['penitents 6']!, false),
      ('begun now', begun, true),
    ]) {
      final rig = Rig152(tester, '', AppLanguage.en);
      // Before the floor's fight, its table behind.
      await rig.boot(
          runPrefs152(
              run.copyWith(status: TowerStatus.climbing, offer: const [])),
          size: const Size(384, 832));
      await rig.openTower();
      await rig.settle(8);
      final fight = find.byType(FightScreen);
      if (fight.evaluate().isEmpty) {
        final go = keyed((k) =>
            k == 'tower_foe_banner' ||
            (k.startsWith('tower_fight') &&
                !k.startsWith('tower_fight_faces')));
        await tester.ensureVisible(go.first);
        await rig.settle(2);
        await tester.tap(go.first);
        await rig.settle(14);
      }
      expect(fight, findsOneWidget, reason: '$what: the fight is open');
      expect(tester.widget<FightScreen>(fight).modifiers.towerOath,
          sworn ? isNotNull : isNull,
          reason: what);
    }
  });
}
