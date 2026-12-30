// 2.10.561, the oaths' second version on screen (the user's yes of 29
// December 2026, docs/ux-shots/oaths-v2/): an oath sworn through the app
// (the sworn-start sheet shows each oath's gain, cost and steps), then the
// climb past the guardians of floors 15 and 25: each time, once, the notice
// that the oath grew, the weather kept off it, and the floor's sworn line
// says the step. The fight's marks: the Riposte waiting, the Mire's poison
// n/cap, the Crows' Momentum.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_gear_choice.dart'
    show towerBotGear;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_oath_terms.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart'
    show TowerReward, towerClanDieOf;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart'
    show towerBotPlaceSkills;
import 'package:narrative_data_app/data/tower/tower_clans_open.dart'
    show towerStartOathsFor;
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart'
    show towerProvider;
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_oath_card.dart';
import 'package:narrative_data_app/screens/tower/tower_oath_grows.dart';
import 'package:narrative_data_app/screens/tower/tower_oath_moment.dart';
import 'package:narrative_data_app/screens/tower/tower_sky_hole.dart';
import 'package:narrative_data_app/utils/face_style.dart';
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;

import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_screens_152.dart';

/// [run] won floor after floor (the first card of each table) until it
/// stands on [floor].
TowerRun _climbTo(TowerRun run, int floor) {
  for (var g = 0; g < 400 && run.floor < floor && !run.isOver; g++) {
    if (run.pendingGear != null) {
      run = towerBotGear(run, data152);
    } else if (run.status == TowerStatus.climbing) {
      final full = run.copyWith(health: towerHeroOf(run, data152).maxHealth);
      run = towerAfterFight(full, data152, won: true, healthLeft: full.health);
    } else if (run.status == TowerStatus.choosing) {
      run = run.atPouchStep
          ? towerOpenPouch(run, data152, 0)
          : towerPick(run, data152, run.offer.isEmpty ? null : 0);
    } else {
      break;
    }
  }
  // Its skills set on faces, so the floor's own page is up.
  run = towerBotPlaceSkills(run, data152);
  return run.copyWith(health: towerHeroOf(run, data152).maxHealth);
}

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    noticesWaitForTap = false;
  });
  tearDown(() => noticesWaitForTap = true);

  testWidgets(
      'sworn through the app, the oath grows after floors 15 and 25, told '
      'once each time, the weather off its notice', (t) async {
    await t.runAsync(loadAppFonts);
    const race = 'human', calling = 'warrior';
    final progress = TowerProgress(
        runs: 3, wins: 1, favour: {for (final c in towerClans) c: 1000});
    final clans = towerStartOathsFor(progress, race, calling, data152);
    expect(clans, isNotEmpty, reason: 'a clan of rank 4 offers its oath');
    final clan = clans.first;
    final rig = Rig152(t, '', AppLanguage.en);
    final prefs = <String, Object>{
      towerMarksPrefsKey: jsonEncode(progress.toJson()),
      'tower_last_race': race,
      'tower_last_calling': calling,
      'tower_practice_played': [calling],
    };
    await rig.boot(prefs, size: const Size(384, 832));
    await rig.openTower(continueRun: false);
    await rig.settle(10);

    // A player with a win picks the Heat first.
    if (rig.has('tower_heat_climb')) await rig.tapKey('tower_heat_climb');
    await rig.settle(10);
    // The sheet before the climb: each clan's oath card.
    expect(rig.has('tower_sworn_$clan'), isTrue, reason: rig.errors.join());
    expect(rig.has('tower_oath_terms_$clan'), isTrue);
    expect(rig.has('tower_oath_gain'), isTrue);
    expect(rig.has('tower_oath_cost'), isTrue);
    expect(rig.has('tower_oath_step_3'), isTrue);
    expect(rig.has('tower_oath_grows_note'), isTrue, reason: 'when it grows');
    await rig.tapKey('tower_sworn_$clan');
    await rig.tapKey('tower_sworn_go', rounds: 20);
    await rig.settle(20);
    final sworn = rig.container.read(towerProvider).value?.run;
    expect(sworn?.mainClanId, clan, reason: 'sworn through the app');
    expect(sworn?.oathTerms, isTrue);

    // Past floor 15's guardian, then 25's: the notice once each time.
    for (final (floor, step) in [(16, 2), (26, 3)]) {
      final saved = await t.runAsync(SharedPreferences.getInstance);
      final told = saved!.getString(towerOathToldKey);
      expect(told, isNotNull, reason: 'the step was noted');
      final run =
          _climbTo(rig.container.read(towerProvider).value!.run!, floor);
      expect(run.floor, floor);
      await rig.boot({
        ...prefs,
        // The landing's pop-in not seen yet: the notice waits for it.
        ...runPrefs152(run, arrival: true),
        towerOathToldKey: told!,
      }, size: const Size(384, 832));
      await rig.openTower();
      await rig.settle(16);
      // The floor's own panel first (the landing's pop-in, if it has one);
      // the notice after it, never over it nor on the same tap.
      for (var i = 0; i < 6 && !rig.has('tower_oath_grows_notice'); i++) {
        await t.tapAt(const Offset(200, 300));
        await rig.settle(8);
      }
      expect(rig.has('tower_oath_grows_notice'), isTrue,
          reason: 'floor $floor: ${rig.errors.join()}');
      expect(rig.has('tower_arrival'), isFalse,
          reason: 'the pop-in first, then the notice');
      // The clan's die, once, with the first growth when it is in the bag.
      final die = towerClanDieOf(clan, data152.dice);
      expect(
          rig.has('tower_oath_die_line'),
          step == 2 &&
              die != null &&
              towerHeroOf(run, data152).ownedDice.containsKey(die));
      // A cost that moved with the step is told too (the Vigil's 2, 3, 4).
      final oath = towerOathOf(clan)!;
      expect(
          rig.has('tower_oath_cost_line'),
          TowerOathTerms.of(oath, step).view().costFigure !=
              TowerOathTerms.of(oath, step - 1).view().costFigure);
      final line =
          t.widget<Text>(find.byKey(const Key('tower_oath_grows_line')));
      expect(line.data, startsWith('Your oath grows: '));
      // The weather is not drawn over it.
      final notice =
          t.getRect(find.byKey(const Key('tower_oath_grows_notice')));
      expect(towerSkyHole.value, isNotNull);
      expect(towerSkyHole.value!.overlaps(notice), isTrue);
      expect(find.byKey(const Key('tower_oath_level')), findsOneWidget);
      expect(t.widget<Text>(find.byKey(const Key('tower_oath_level'))).data,
          endsWith(step == 2 ? ' II' : ' III'));
      // A tap puts it away; the page again, it is not told twice.
      await t.tapAt(const Offset(200, 300));
      await rig.settle(6);
      expect(rig.has('tower_oath_grows_notice'), isFalse);
      expect(rig.has('tower_arrival'), isFalse,
          reason: 'the pop-in is not shown again');
      final again = await t.runAsync(SharedPreferences.getInstance);
      expect(again!.getString(towerOathToldKey), endsWith(':$step'));
    }
  });

  group('the fight\'s marks', () {
    final was = simpleFightPage;
    setUp(() => simpleFightPage = true);
    tearDown(() => simpleFightPage = was);

    for (final o in [TowerOath.compact, TowerOath.mire, TowerOath.crows]) {
      testWidgets(o.name, (t) async {
        await t.runAsync(loadAppFonts);
        final scene = await openStill(
            t,
            Still(o.name, (_) async {},
                calling: o == TowerOath.crows ? 'rogue' : 'warrior',
                faces: [attack('None', 6), guard, attack('None', 6)],
                foes: [
                  (
                    'street_bandit',
                    foe('street_bandit', health: 200, also: {
                      'weakTo': <String>[],
                      'resists': <String>[],
                      'damage': 6,
                      'phases': <dynamic>[],
                    })
                  )
                ],
                oath: TowerOathTerms.of(o, 2, parts: TowerOathParts.both),
                session: const {'maxHealth': 200, 'currentHealth': 200}),
            AppLanguage.en,
            '',
            size: const Size(384, 832));
        await scene.tick(20);
        var seen = false;
        for (var r = 0; r < 4 && !seen && scene.won == null; r++) {
          await scene.rollFor(
              (d) => r == 0 ? d.contains('Guard') : !d.contains('Guard'));
          seen = switch (o) {
            TowerOath.compact =>
              find.textContaining(RegExp(r'^\+\d+$')).evaluate().isNotEmpty,
            TowerOath.mire =>
              find.textContaining(RegExp(r'^\d+/4$')).evaluate().isNotEmpty,
            _ => find
                .byKey(const Key('fight_oath_momentum'))
                .evaluate()
                .isNotEmpty,
          };
          if (seen) break;
          await scene.confirm();
          await scene.until(() => scene.page.canRoll || scene.won != null);
          await scene.tick(10);
        }
        expect(seen, isTrue, reason: '${o.name}\'s mark on its plate');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 5));
      });
    }
  });

  testWidgets('the Dominion\'s card counts its attacks and its skills apart',
      (t) async {
    await t.runAsync(loadAppFonts);
    await t.pumpWidget(const ProviderScope(
        child: MaterialApp(
            home: Scaffold(
                body: TowerOathTermsView(oath: TowerOath.dominion, step: 2)))));
    await t.pump();
    expect(find.byKey(const Key('tower_oath_rows')), findsOneWidget);
    // Each row of figures has its sign: a blow for attacks, a spark for
    // skills.
    expect(find.byIcon(FaceKind.attack.icon), findsOneWidget);
    expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
    // Attacks +1 / +2 / +3, skills +1 / +1 / +2 (Core's figures).
    expect(find.text('+3'), findsOneWidget);
    expect(find.text('+1'), findsNWidgets(3));
    expect(find.textContaining('Attacks deal +2, skills +1'), findsOneWidget);
  });

  testWidgets('the Crows\' gain ends with the momentum mark', (t) async {
    await t.runAsync(loadAppFonts);
    await t.pumpWidget(const ProviderScope(
        child: MaterialApp(
            home: Scaffold(
                body: TowerOathTermsView(oath: TowerOath.crows, step: 1)))));
    await t.pump();
    expect(find.byKey(const Key('tower_oath_momentum_mark')), findsOneWidget);
  });

  testWidgets(
      'the oath\'s page at 360x640 x1.3: one panel, the die in one row, '
      'no standing, nothing under the button', (t) async {
    await t.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({'app_language': 'fr'});
    final data = towerDataFromAssets();
    final at = towerStart(
        seed: 5, raceId: 'human', professionId: 'warrior', data: data);
    expect(at.oathTerms, isTrue);
    final run = at.copyWith(
        status: TowerStatus.choosing,
        table: TowerTableKind.oath,
        offer: [TowerReward(TowerRewardKind.clanOath, id: at.oathsLeft.first)]);
    usePhone(t, const Size(360, 640));
    await t.pumpWidget(ProviderScope(
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!),
        home: Scaffold(
            body: TowerOathMoment(run: run, data: data, onPick: (_) {})),
      ),
    ));
    await t
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('tower_oath_panel')), findsOneWidget);
    expect(find.byKey(const Key('tower_oath_die_row')), findsOneWidget);
    expect(find.byKey(const Key('tower_oath_standing')), findsNothing);
    final swear = find.byWidgetPredicate((w) =>
        w.key is ValueKey &&
        (w.key! as ValueKey).value.toString().startsWith('tower_oath_swear_'));
    expect(swear, findsOneWidget);
    final button = t.getRect(swear);
    expect(button.bottom, lessThanOrEqualTo(640));
    // The scroll ends above the button: nothing is drawn under it.
    expect(t.getRect(find.byKey(const Key('tower_oath_scroll'))).bottom,
        lessThanOrEqualTo(button.top));
  });

  // QA (30 December): the user's phone, 384x832 with its bars (41 top, 48
  // bottom). The banner takes only the room left: every oath, every calling
  // (the mage's no-Ink line too) shows whole above Swear, with no scroll.
  for (final calling in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
    testWidgets('the oath\'s page whole at 384x832 with bars: $calling',
        (t) async {
      await t.runAsync(loadAppFonts);
      SharedPreferences.setMockInitialValues({'app_language': 'en'});
      final data = towerDataFromAssets();
      for (final clan in ['dominion', 'vigil', 'compact', 'mire', 'crows']) {
        final at = towerStart(
            seed: 5, raceId: 'human', professionId: calling, data: data);
        final run = at.copyWith(
            status: TowerStatus.choosing,
            table: TowerTableKind.oath,
            offer: [TowerReward(TowerRewardKind.clanOath, id: clan)]);
        usePhone(t, const Size(384, 832), bars: (41, 48));
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(ProviderScope(
          child: MaterialApp(
            home: Scaffold(
                body: SafeArea(
                    child:
                        TowerOathMoment(run: run, data: data, onPick: (_) {}))),
          ),
        ));
        await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 60)));
        await t.pump(const Duration(milliseconds: 100));
        expect(t.takeException(), isNull, reason: '$calling $clan');
        final swear = t.getRect(find.byWidgetPredicate((w) =>
            w.key is ValueKey &&
            (w.key! as ValueKey)
                .value
                .toString()
                .startsWith('tower_oath_swear_')));
        expect(swear.bottom, lessThanOrEqualTo(832 - 48));
        final scroll = t.state<ScrollableState>(find.descendant(
            of: find.byKey(const Key('tower_oath_scroll')),
            matching: find.byType(Scrollable)));
        expect(scroll.position.maxScrollExtent, 0,
            reason: '$calling $clan: no scroll');
        for (final k in ['tower_oath_panel', 'tower_oath_no_ink']) {
          final f = find.byKey(Key(k));
          if (f.evaluate().isEmpty) continue;
          expect(t.getRect(f).bottom, lessThanOrEqualTo(swear.top),
              reason: '$calling $clan: $k above Swear');
        }
      }
    });
  }

  // The manager (30 December): on a small phone with large words (360x640,
  // text x1.3, bars 24/48, French), the banner gives way first, so the gain
  // and the cost show together above Swear, for every oath. Played in the
  // app: the floor's page around the oath is what leaves it its room.
  for (final clan in ['dominion', 'vigil', 'compact', 'mire', 'crows']) {
    testWidgets('$clan: the gain and the cost above Swear, 360x640 x1.3 FR',
        (t) async {
      await t.runAsync(loadAppFonts);
      rootBundle.clear();
      InkSprites.reset();
      final at = towerStart(
          seed: 5, raceId: 'human', professionId: 'mage', data: data152);
      final run = at.copyWith(
          status: TowerStatus.choosing,
          table: TowerTableKind.oath,
          offer: [TowerReward(TowerRewardKind.clanOath, id: clan)]);
      final rig = Rig152(t, '', AppLanguage.fr);
      await rig.boot(runPrefs152(run), size: const Size(360, 640));
      await rig.openTower();
      await rig.settle(16);
      usePhone(t, const Size(360, 640), bars: (24, 48));
      t.platformDispatcher.textScaleFactorTestValue = 1.3;
      await rig.settle(10);
      final swearF = find.byWidgetPredicate((w) =>
          w.key is ValueKey &&
          (w.key! as ValueKey)
              .value
              .toString()
              .startsWith('tower_oath_swear_'));
      expect(swearF, findsOneWidget, reason: '$clan: ${rig.errors.join()}');
      final swear = t.getRect(swearF);
      expect(t.getRect(find.byKey(const Key('tower_oath_cost'))).bottom,
          lessThanOrEqualTo(swear.top),
          reason: '$clan: the cost is above Swear');
      expect(t.getRect(find.byKey(const Key('tower_oath_gain'))).top,
          greaterThanOrEqualTo(24),
          reason: '$clan: the gain is in sight');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 5));
    });
  }
}
