// The pop-ins of the Tower's ambush (A: a banner, then the fight with the foes
// first) and its sudden events (B: a card that flips in, a tap opens the
// choice), the user's pick of 6 December 2026.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_popins.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

Widget _host(Widget child, {List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: buildAppTheme(stitchedInkScheme(Brightness.dark)),
        home: Scaffold(body: child),
      ),
    );

void main() {
  setUp(() {
    towerPouchOverride = false;
    towerDoorsOverride = false;
  });
  tearDown(() {
    towerPouchOverride = null;
    towerDoorsOverride = null;
  });

  testWidgets('the ambush banner stays 1.6 s, a tap closes it, once', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 860));
    var closed = 0;
    await tester.pumpWidget(_host(TowerAmbushBanner(onClose: () => closed++)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('tower_ambush_banner')), findsOneWidget);
    expect(find.text('AMBUSH!'), findsOneWidget);
    expect(find.text('The foes strike first.'), findsOneWidget);
    expect(closed, 0);
    await tester.pump(const Duration(milliseconds: 1400));
    expect(closed, 1, reason: 'the stay is over');
    await tester.tap(find.byKey(const Key('tower_ambush_banner')));
    expect(closed, 1, reason: 'closed once');

    closed = 0;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_host(TowerAmbushBanner(onClose: () => closed++)));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('tower_ambush_banner')));
    expect(closed, 1, reason: 'a tap closes it');
    await tester.pump(const Duration(seconds: 2));
    expect(closed, 1);
  });

  testWidgets('the event card says its kind and waits for a tap', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 860));
    for (final kind in [
      TowerEventKind.test,
      TowerEventKind.shortcut,
      TowerEventKind.parley,
      TowerEventKind.merchant,
      TowerEventKind.bargain,
      TowerEventKind.rival,
    ]) {
      expect(
        hasStringKey('tower_popin_tease_${towerEventKindWord(kind)}'),
        isTrue,
        reason: '$kind teaser',
      );
      expect(
        hasStringKey(towerEventTitleKey(kind)),
        isTrue,
        reason: '$kind name',
      );
    }
    var taps = 0;
    await tester.pumpWidget(
      _host(
        TowerEventIntro(kind: TowerEventKind.shortcut, onTap: () => taps++),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('tower_event_intro')), findsOneWidget);
    expect(find.text('A stair in the wall'), findsOneWidget);
    expect(find.text('SUDDEN EVENT'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(taps, 0, reason: 'it waits for the tap');
    await tester.tap(find.byKey(const Key('tower_event_intro')));
    expect(taps, 1);
  });

  // One test for the two floors (a second floor test in a file leaks the
  // first's loaded data).
  testWidgets(
    'the floor: an ambush banner then the fight; an event card then its choice',
    (tester) async {
      await tester.runAsync(loadAppFonts);
      TowerRun? run;
      for (var seed = 1; seed < 100 && run == null; seed++) {
        for (final f in [2, 3]) {
          // Rules 21: floors 2 and 3 a forced ambush (none from rules 22).
          final r = climb152(seed, events: 0, rules: 21).copyWith(floor: f);
          if (towerFloorEffectsOf(
            r,
            data152,
          ).any((e) => e.kind == TowerFloorEffectKind.ambush)) {
            run = r;
            break;
          }
        }
      }
      expect(run, isNotNull);
      SharedPreferences.setMockInitialValues({
        ...runPrefs152(run!, arrival: true),
        'tutorial_enabled': false,
      });
      usePhone(tester, const Size(412, 860));
      var fights = 0;
      await tester.pumpWidget(
        _host(
          const TowerFloorScreen(),
          overrides: [
            towerFightLauncherProvider.overrideWithValue((
              context,
              run,
              data,
            ) async {
              fights++;
              return null;
            }),
          ],
        ),
      );
      await settleRounds(tester, rounds: 12, realMs: 30);
      expect(find.byKey(const Key('tower_ambush_banner')), findsOneWidget);
      expect(
        find.byKey(const Key('tower_arrival_panel')),
        findsNothing,
        reason: 'the banner stands in for the arrival pop-in',
      );
      expect(fights, 0, reason: 'the fight waits for the banner');
      await tester.tap(find.byKey(const Key('tower_ambush_banner')));
      await settleRounds(tester, rounds: 6, realMs: 30);
      expect(find.byKey(const Key('tower_ambush_banner')), findsNothing);
      expect(fights, 1, reason: 'then the fight starts, the foes first');
      // A sudden event: its card first, the choice on a tap.
      await tester.pumpWidget(const SizedBox());

      final eventRun = findEvent152(TowerEventKind.shortcut, [4, 6, 7, 8, 9]);
      expect(eventRun, isNotNull);
      SharedPreferences.setMockInitialValues({
        ...runPrefs152(eventRun!),
        'tutorial_enabled': false,
      });
      usePhone(tester, const Size(412, 860));
      await tester.pumpWidget(_host(const TowerFloorScreen()));
      await settleRounds(tester, rounds: 60, realMs: 120);
      expect(find.byKey(const Key('tower_event_intro')), findsOneWidget);
      expect(
        find.byKey(const Key('tower_event_modal')),
        findsNothing,
        reason: 'the choice waits for the card\'s tap',
      );
      await tester.tap(find.byKey(const Key('tower_event_intro')));
      await settleRounds(tester, rounds: 6, realMs: 30);
      expect(find.byKey(const Key('tower_event_intro')), findsNothing);
      expect(
        find.byKey(const Key('tower_event_modal')),
        findsOneWidget,
        reason: 'the tap opens the choice',
      );
    },
  );
}
