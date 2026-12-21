// The fight hands its presentation line to the fight's events (v2.10.319): while
// a fight is on screen events.beatsIdle waits for every word, number and effect
// (a Burn set shows "Burning!"), and it is cleared when the fight leaves.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/fight_events_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/widgets/figure_anchors.dart';

import 'support/bundle.dart';
import 'support/tower_screens_152.dart';

void main() {
  freshBundlePerTest();
  setUp(() {
    InkSprites.reset();
    towerBonfireOn = true;
    towerAmbushSkipsFire = true;
    // The wait itself is what this test reads (off in the other tests).
    fightWaitsForBeats = true;
  });
  tearDown(() {
    towerBonfireOn = false;
    towerAmbushSkipsFire = false;
    fightWaitsForBeats = false;
  });

  testWidgets('the fight waits on its words, and lets go when it leaves',
      (tester) async {
    final rig = Rig152(tester, '/tmp/ux_beats', AppLanguage.en);
    await rig.boot(runPrefs152(climb152(1, events: 0).copyWith(floor: 4)),
        size: const Size(412, 892));
    await rig.openTower();
    for (var i = 0; i < 100; i++) {
      if (find.byType(FightScreen).evaluate().isNotEmpty) break;
      if (rig.has('tower_fight')) {
        await rig.tapKey('tower_fight');
      } else if (rig.has('tower_foe_banner')) {
        // By the bonfire the flag is the way in (v2.10.403): two taps.
        await tester.tap(find.byKey(const Key('tower_foe_banner')));
        await tester.pump(const Duration(milliseconds: 80));
        await tester.tap(find.byKey(const Key('tower_foe_banner')));
      }
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
    }
    expect(find.byType(FightScreen), findsOneWidget);
    if (find.byKey(const Key('fight_enter_battle')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('fight_enter_battle')));
    }
    for (var i = 0;
        i < 80 &&
            FigureAnchors.figures.where(FigureAnchors.hasSprite).length < 2;
        i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    final container =
        ProviderScope.containerOf(tester.element(find.byType(FightScreen)));
    final events = container.read(fightEventsProvider);
    expect(events.beatsIdle, isNotNull, reason: 'the fight set its hook');

    // Nothing queued: the fight does not wait.
    var idle = false;
    unawaited(events.idle().then((_) => idle = true));
    await tester.pump();
    expect(idle, isTrue);

    // A Burn set shows its word; the fight waits for it.
    events.status(const FightStatusEvent(
        target: FightTarget(FightSide.foe, 0, 'enemy_0'),
        kind: FightStatusKind.burned,
        power: 2,
        turns: 2,
        round: 1));
    idle = false;
    unawaited(events.idle().then((_) => idle = true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(idle, isFalse, reason: 'the word has not played yet');
    for (var i = 0; i < 60 && !idle; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(idle, isTrue, reason: 'the word played, the fight may go on');

    // Each element's trigger shows its word, in a line; a stack alone shows
    // nothing (its chip on the plate says it).
    const foe = FightTarget(FightSide.foe, 0, 'enemy_0');
    FightStatusEvent ev(FightStatusKind kind) =>
        FightStatusEvent(target: foe, kind: kind, power: 1, turns: 1, round: 1);
    events.status(ev(FightStatusKind.chilled));
    events.status(ev(FightStatusKind.charged));
    idle = false;
    unawaited(events.idle().then((_) => idle = true));
    await tester.pump();
    expect(idle, isTrue, reason: 'a stack says no word');
    for (final k in [
      FightStatusKind.frozen,
      FightStatusKind.shattered,
      FightStatusKind.shocked,
      FightStatusKind.chained,
    ]) {
      events.status(ev(k));
    }
    idle = false;
    unawaited(events.idle().then((_) => idle = true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(idle, isFalse, reason: 'four words wait in the line');
    for (var i = 0; i < 100 && !idle; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(idle, isTrue);

    // Leaving the fight clears the hook.
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(events.beatsIdle, isNull);
  });
}
