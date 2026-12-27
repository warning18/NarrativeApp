// The oath is its own Yes/No moment: Swear picks it, Not now declines it,
// and with two clans due the second one comes after the first.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_oath_moment.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  Future<List<int?>> play(
    WidgetTester tester,
    int clans,
    List<String> taps,
  ) async {
    await tester.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({'app_language': 'en'});
    final data = towerDataFromAssets();
    final at = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    final run = at.copyWith(
      status: TowerStatus.choosing,
      table: TowerTableKind.oath,
      offer: [
        for (final c in at.oathsLeft.take(clans))
          TowerReward(TowerRewardKind.clanOath, id: c),
      ],
    );
    final picks = <int?>[];
    usePhone(tester, const Size(360, 780));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildAppTheme(stitchedInkScheme(Brightness.dark)),
          home: Scaffold(
            body: TowerOathMoment(run: run, data: data, onPick: picks.add),
          ),
        ),
      ),
    );
    for (final k in taps) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      final f = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey &&
            (w.key! as ValueKey).value.toString().startsWith(k),
      );
      expect(f, findsOneWidget, reason: k);
      await tester.tap(f);
      await tester.pump();
    }
    return picks;
  }

  testWidgets('the oath heading is the full name with its motto', (
    tester,
  ) async {
    await play(tester, 1, const []);
    final title = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey &&
          (w.key! as ValueKey).value.toString().startsWith('tower_oath_title_'),
    );
    expect(title, findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey &&
            (w.key! as ValueKey).value.toString().startsWith(
                  'tower_oath_motto_',
                ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Swear picks the oath', (tester) async {
    final picks = await play(tester, 1, ['tower_oath_swear_']);
    expect(picks, [0]);
  });

  testWidgets('two clans: Not now shows the second, then declines', (
    tester,
  ) async {
    final picks = await play(tester, 2, [
      'tower_oath_not_now',
      'tower_oath_not_now',
    ]);
    expect(picks, [null]);
  });

  testWidgets('two clans: Swear on the second picks index 1', (tester) async {
    final picks = await play(tester, 2, [
      'tower_oath_not_now',
      'tower_oath_swear_',
    ]);
    expect(picks, [1]);
  });

  testWidgets('Not now declines it', (tester) async {
    final picks = await play(tester, 1, ['tower_oath_not_now']);
    expect(picks, [null]);
  });

  // #1725: on a short phone the page scrolls above the two answers, and both
  // stay in reach (the banner shrinks so nothing is hidden at normal text).
  testWidgets('a 360x640 phone: the scroll holds the text, both answers tap', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({'app_language': 'en'});
    final data = towerDataFromAssets();
    final at = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    final run = at.copyWith(
      status: TowerStatus.choosing,
      table: TowerTableKind.oath,
      offer: [TowerReward(TowerRewardKind.clanOath, id: at.oathsLeft.first)],
    );
    final picks = <int?>[];
    usePhone(tester, const Size(360, 640));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildAppTheme(stitchedInkScheme(Brightness.dark)),
          home: Scaffold(
            body: TowerOathMoment(run: run, data: data, onPick: picks.add),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('tower_oath_scroll')), findsOneWidget);
    final no = find.byKey(const Key('tower_oath_not_now'));
    expect(no.hitTestable(), findsOneWidget, reason: 'Not now is in reach');
    final swear = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey &&
          (w.key! as ValueKey).value.toString().startsWith('tower_oath_swear_'),
    );
    expect(swear.hitTestable(), findsOneWidget, reason: 'Swear is in reach');
    await tester.tap(no);
    expect(picks, [null]);
  });

  // A caster's oath whose die has no Mana face: the extra line under the two
  // boxes leaves both answers in reach, above the phone's navigation bar.
  testWidgets('360x640 with the bars: the no-Mana line keeps both answers', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({'app_language': 'fr'});
    final data = towerDataFromAssets();
    final at = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'mage',
      data: data,
    );
    usePhone(tester, const Size(360, 640), bars: (24, 48));
    var seen = 0;
    for (final clan in at.oathsLeft) {
      final run = at.copyWith(
        status: TowerStatus.choosing,
        table: TowerTableKind.oath,
        offer: [TowerReward(TowerRewardKind.clanOath, id: clan)],
      );
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(clan),
          child: MaterialApp(
            theme: buildAppTheme(stitchedInkScheme(Brightness.dark)),
            home: Scaffold(
              body: SafeArea(
                child: TowerOathMoment(run: run, data: data, onPick: (_) {}),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      if (find.byKey(const Key('tower_oath_no_ink')).evaluate().isEmpty) {
        continue;
      }
      seen++;
      final no = find.byKey(const Key('tower_oath_not_now'));
      final swear = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey &&
            (w.key! as ValueKey).value.toString().startsWith(
                  'tower_oath_swear_',
                ),
      );
      for (final (name, f) in [('Not now', no), ('Swear', swear)]) {
        expect(f.hitTestable(), findsOneWidget, reason: '$clan: $name');
        expect(
          tester.getRect(f).bottom,
          lessThanOrEqualTo(640 - 48),
          reason: '$clan: $name under the navigation bar',
        );
      }
    }
    expect(seen, greaterThan(0), reason: 'no clan die without Mana');
  });
}
