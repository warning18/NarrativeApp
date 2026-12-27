// The Descent's weather (rules 32, the user's "almost empty"): its sky is
// foretold from the descent's own table to the 24th depth; on the page it is
// one small sign among the title's chips, growing only when the sky changes
// soon or a storm is announced; a tap opens the forecast.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart'
    show towerBotOpenPouch;
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/descent_map.dart'
    show DescentNodeKind;
import 'package:narrative_data_app/data/tower/tower_sky_news.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart'
    show towerBotGear;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart'
    show towerSkillFaceOverride;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun take(TowerRun run) => run.atPouchStep
      ? towerBotOpenPouch(run, data)
      : towerBotGear(
          towerPick(
            run,
            data,
            run.offer.isEmpty ? null : 0,
            hero: towerHeroOf(run, data),
          ),
          data,
        );

  TowerRun? walk(int seed, bool Function(TowerRun) ok) {
    var run = descentStart(
      seed: seed,
      raceId: 'human',
      professionId: 'warrior',
      rules: 32,
      heat: 0,
      data: data,
    );
    for (var guard = 0; guard < 500; guard++) {
      if (run.status == TowerStatus.climbing &&
          !descentNeedsRoute(run) &&
          run.floor > 1 &&
          ok(run)) {
        return run;
      }
      if (descentNeedsRoute(run)) {
        final ways = descentWaysOf(run)
            .where((n) => descentStopKindOf(n) == null)
            .toList();
        run = descentStep(
          run,
          (ways.isEmpty ? descentWaysOf(run) : ways).first.id,
        );
      } else if (run.status == TowerStatus.climbing) {
        run = towerAfterFight(run, data, won: true, healthLeft: run.health);
      } else if (run.status == TowerStatus.choosing) {
        run = take(run);
      } else {
        return null;
      }
    }
    return null;
  }

  setUp(() {
    towerSkillFaceOverride = false;
    rootBundle.clear();
    InkSprites.reset();
  });
  tearDown(() => descentUpdateOverride = null);

  test(
      'a descent on rules 32 foretells its own sky to the 24th depth; an old one none',
      () {
    descentUpdateOverride = true;
    for (var seed = 1; seed < 12; seed++) {
      final run = descentStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        rules: 32,
        heat: 0,
        data: data,
      );
      final spans = towerSkiesAhead(run);
      expect(spans, isNotEmpty, reason: 'seed $seed');
      expect(spans.first.from, run.floor);
      expect(spans.last.until, 24, reason: 'a descent has 24 depths');
      // One sky holds each stretch of six: a change only at 7, 13 or 19.
      for (final s in spans.skip(1)) {
        expect([7, 13, 19], contains(s.from), reason: 'seed $seed');
      }
      for (final s in spans) {
        if (s.storm != null) expect(s.storm!.floor % 6, 0);
      }
    }
    descentUpdateOverride = false;
    final old = descentStart(
      seed: 3,
      raceId: 'human',
      professionId: 'warrior',
      rules: 32,
      heat: 0,
      data: data,
    );
    expect(towerSkiesAhead(old), isEmpty);
  });

  testWidgets(
    'the weather is one small sign among the chips; a tap opens the forecast',
    (tester) async {
      await tester.runAsync(loadAppFonts);
      mockTts();
      descentUpdateOverride = true;
      TowerRun? run;
      for (var seed = 1; seed < 80 && run == null; seed++) {
        run = walk(seed, (r) {
          final sp = towerSkiesAhead(r);
          return sp.isNotEmpty &&
              descentNodeOf(r)?.kind == DescentNodeKind.fight &&
              sp.length > 1 &&
              sp[1].from - r.floor <= 2;
        });
      }
      expect(run, isNotNull);
      SharedPreferences.setMockInitialValues({
        'app_language': 'en',
        'tutorial_enabled': false,
        'tower_run_v1': jsonEncode(run!.toJson()),
      });
      usePhone(tester, const Size(384, 832));
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            theme: buildAppTheme(
              c.read(appPaletteProvider).schemeFor(Brightness.light),
            ),
            home: const TowerFloorScreen(),
          ),
        ),
      );
      await settleRounds(tester, rounds: 25, realMs: 20);
      final chip = find.byKey(const Key('tower_sky_chip'));
      expect(chip, findsOneWidget);
      // The permanent three-line box is gone from the page.
      expect(find.byKey(const Key('tower_sky_box')), findsNothing);
      // Big enough to touch, and it grows to say the sky changes soon.
      final r = tester.getRect(chip);
      expect(r.height, greaterThanOrEqualTo(48));
      expect(
        find.descendant(of: chip, matching: find.byIcon(Icons.arrow_forward)),
        findsOneWidget,
      );
      await tester.tap(chip);
      await settleRounds(tester, rounds: 12, realMs: 20);
      expect(find.byKey(const Key('descent_forecast')), findsOneWidget);
      expect(find.byKey(const Key('tower_sky_head')), findsOneWidget);
      expect(find.textContaining('until depth'), findsOneWidget);
      expect(find.byKey(const Key('descent_stretch_rail')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
