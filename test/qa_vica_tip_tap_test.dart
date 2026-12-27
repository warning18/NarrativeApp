// QA guard (the user's rule of 26 December 2026): a notice never covers a
// floor's main button nor swallows its tap. With any of Vica's one-time tips
// up on a floor, ONE tap on that floor's main button acts: the flag by the
// fire (a warden's floor too), and the Fight button of the floor page without
// the fire (an older climb's ambush floor met again), where the tabs' tips
// show. The offer page needs none: Take is off until a card is held, and that
// tap reads the tip away.
// (536's first build let her line take the flag's tap.)
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/screens/tower/tower_vica.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_guard_runs.dart';
import 'support/tower_screens_152.dart' show runPrefs152;

/// The hero's hint: kept apart from the discovery's lines.
const _hero = 'hero';

void main() {
  freshBundlePerTest();
  setUpAll(loadAppFonts);
  setUp(() => towerDiscoveryOn = true);
  tearDown(() {
    towerDiscoveryOn = false;
    towerBonfireOn = towerAmbushSkipsFire = false;
    towerVicaNewVisit();
  });

  Finder tipOf(String id) => find
      .byKey(Key(id == _hero ? 'tower_inventory_hint' : 'tower_reveal_$id'));

  /// [run]'s page with the tip [id] waiting (everything else known and read);
  /// the launched fights are counted. Null when the page has no such tip.
  Future<({ProviderContainer container, List<TowerRun> fights})?> open(
      WidgetTester tester, TowerRun run, String id) async {
    mockTts();
    towerVicaNewVisit();
    SharedPreferences.setMockInitialValues({
      ...runPrefs152(run),
      'tutorial_enabled': false,
      'tower_inventory_hint_seen': id != _hero,
      'tower_discovery_v1': jsonEncode({
        'unlocked': [
          ...towerDiscoveryIds,
          ...towerDiscoveryLaterIds,
        ]
      }),
    });
    usePhone(tester, const Size(384, 832));
    final fights = <TowerRun>[];
    final container = ProviderContainer(overrides: [
      towerFightLauncherProvider.overrideWithValue((_, r, __) async {
        fights.add(r);
        return null;
      }),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(
        key: UniqueKey(),
        container: container,
        child: const MediaQuery(
            data: MediaQueryData(size: Size(384, 832), disableAnimations: true),
            child: MaterialApp(home: TowerFloorScreen()))));
    await settleRounds(tester, rounds: 30, realMs: 20);
    if (id != _hero) {
      // Settings' "say the tips again", then all but [id] read.
      final d = container.read(towerDiscoveryProvider.notifier);
      await tester.runAsync(d.replayLines);
      d.reach(id);
      for (final other in [...container.read(towerDiscoveryProvider).pending]) {
        if (other != id) d.told(other);
      }
      towerVicaNewVisit();
      await settleRounds(tester, rounds: 6, realMs: 20);
    }
    if (tipOf(id).evaluate().isEmpty) {
      await close(tester, container);
      return null;
    }
    return (container: container, fights: fights);
  }

  /// The tips met on [run]'s page, each with one tap on [button] that
  /// must [act].
  Future<void> oneTapActs(WidgetTester tester, TowerRun run, String button,
      {required Set<String> tips,
      required bool Function(ProviderContainer, List<TowerRun>) acts}) async {
    final met = <String>{};
    final dead = <String>[];
    for (final id in [...towerVicaFloorIds, _hero]) {
      final page = await open(tester, run, id);
      if (page == null) continue;
      met.add(id);
      await tester.tap(find.byKey(Key(button)).first, warnIfMissed: false);
      await settleRounds(tester, rounds: 10, realMs: 20);
      if (!acts(page.container, page.fights)) dead.add(id);
      await close(tester, page.container);
    }
    expect(met, containsAll(tips), reason: 'the tips this page can show');
    expect(dead, isEmpty,
        reason: 'with these tips up, the first tap on $button did nothing');
  }

  testWidgets('by the fire, one tap on the flag fights whatever tip is up',
      (tester) async {
    towerBonfireOn = true;
    bool fought(ProviderContainer _, List<TowerRun> fights) =>
        fights.length == 1;
    await oneTapActs(tester, guardFogLanding(), 'tower_foe_banner',
        tips: {'flag', _hero}, acts: fought);
    // A floor whose win leads to a test: the setback's tip.
    final setback = [
      for (var seed = 1; seed < 300; seed++)
        for (final floor in [2, 3]) guardClimb(seed).copyWith(floor: floor),
    ].firstWhere((r) =>
        !towerDoorPending(r) &&
        towerBonfireFloor(r, guardData) &&
        towerLandingStepOf(r, guardData) == TowerLandingStep.fight &&
        towerSetbackOnBanner(r, guardData) != null);
    await oneTapActs(tester, setback, 'tower_foe_banner',
        tips: {'setback'}, acts: fought);
    // The warden's floor.
    await oneTapActs(
        tester, guardClimb(1, events: 0).copyWith(floor: 5), 'tower_foe_banner',
        tips: {'flag', _hero}, acts: fought);
  });

  testWidgets(
      'back on an ambush floor, one tap on Fight fights with any tip up',
      (tester) async {
    // A climb begun before the quiet early floors: its ambush's
    // banner came on arrival, so the floor page without the fire stays.
    towerBonfireOn = towerAmbushSkipsFire = true;
    final ambush = guardClimb(1, events: 0, rules: towerQuietEarlyRules - 1)
        .copyWith(floor: 2);
    expect(towerAmbushFloor(ambush), isTrue);
    await oneTapActs(tester, ambush, 'tower_fight',
        tips: {'stats', 'gear', 'dice', 'spells'},
        acts: (_, fights) => fights.length == 1);
  });
}

Future<void> close(WidgetTester tester, ProviderContainer container) async {
  await tester.pumpWidget(const SizedBox());
  container.dispose();
}
