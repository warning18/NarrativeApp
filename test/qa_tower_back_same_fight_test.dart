// QA guard (the user's direct way from the fire to the fight, 2.10.522): Back
// is free until the first roll, so it must buy nothing. A fight left and
// opened again is the same fight: the same foes, moves told and sky, the same
// face on the first roll and the same first round; and what the climb holds
// (health, potions, coins, floor) has not moved.
//
// Real app, a saved climb, today's rules, the fight's own seed (no random
// handed in: a handed one would hide a fight drawn afresh). Each case is
// played twice: a control that never goes back, and one that goes back
// twice. Everything written on the fight's page is compared, at each step.
//
// Back is pressed on the furthest page that allows it: the fight itself, or
// the page before the fight while there is one.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_condition.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart' show FightScreen;
import 'package:narrative_data_app/screens/tower/tower_providers.dart'
    show towerProvider;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

/// The first climb standing on [floor] with a plain fight there, or with an
/// Ambush ([ambush]).
TowerRun _tower(int floor, {bool ambush = false}) {
  for (var seed = 1; seed < 400; seed++) {
    final run = climb152(seed, events: 0).copyWith(floor: floor);
    final plan = towerFloorOf(run, data152);
    final condition = towerConditionOf(run, plan);
    if (plan.kind.name == 'fight' &&
        (condition == BattlefieldCondition.ambush) == ambush) {
      return run;
    }
  }
  throw StateError('no such floor');
}

/// A descent standing on a Fight node of depth 2.
TowerRun _descent() {
  for (var seed = 1; seed < 100; seed++) {
    final run = descentStart(
      seed: seed,
      raceId: 'human',
      professionId: 'warrior',
      data: data152,
    );
    final map = descentMapOfRun(run);
    for (final id in map.entry.next) {
      if (map.nodes[id]!.kind == DescentNodeKind.fight) {
        return run.copyWith(floor: 2, path: [map.entry.id, id]);
      }
    }
  }
  throw StateError('no such depth');
}

class _Play {
  _Play(this.tester)
      : rig = Rig152(tester, '/tmp/qa_back_same', AppLanguage.en);
  final WidgetTester tester;
  final Rig152 rig;

  FightPageDriver get page => FightPageDriver.of(tester);
  bool get inFight => find.byType(FightScreen).evaluate().isNotEmpty;

  /// Everything written on the fight's page.
  List<String> words() => [
        for (final e in find
            .descendant(
              of: find.byType(FightScreen),
              matching: find.byType(Text),
            )
            .evaluate())
          if ((e.widget as Text).data ??
                  (e.widget as Text).textSpan?.toPlainText() ??
                  ''
              case final String t when t.trim().isNotEmpty)
            t,
      ]..sort();

  /// From the fire (or the floor's page) to the first page of the fight.
  Future<void> open() async {
    for (var i = 0; i < 12 && !inFight; i++) {
      final way = keyed(
        (k) =>
            k == 'tower_foe_banner' ||
            k == 'tower_fight' ||
            (k.startsWith('tower_fight_') &&
                !k.startsWith('tower_fight_faces_') &&
                !k.startsWith('tower_fight_no_ink_')),
      );
      if (way.evaluate().isNotEmpty) {
        await tester.ensureVisible(way.first);
        await tester.pump();
        await tester.tap(way.first, warnIfMissed: false);
      }
      await rig.settle(10);
    }
    expect(
      inFight,
      isTrue,
      reason: 'the fight did not open. Keys ${[
        for (final e
            in keyed((k) => k.startsWith('tower_') && !k.contains('ladder'))
                .evaluate())
          '${e.widget.key}'
      ].take(30)} On screen: ${[
        for (final e in find.byType(Text).evaluate())
          if ((e.widget as Text).data case final String t) t
      ].take(30).join(' | ')}',
    );
    // The foes' opening throw, an ambush's first blows.
    if (!rig.has('fight_enter_battle')) await ready();
  }

  /// Until the player may roll.
  Future<void> ready() async {
    expect(
      await FightPageDriver.wait(tester, (p) => p.canRoll),
      isTrue,
      reason: 'Roll never came',
    );
    await rig.settle(10);
  }

  Future<void> back() async {
    await tester.binding.handlePopRoute();
    await rig.settle(12);
    expect(
      inFight,
      isFalse,
      reason: 'Back before the first roll does not leave the fight',
    );
  }

  /// What the climb holds, as saved.
  String holds() {
    final run = rig.container.read(towerProvider).value!.run!;
    return 'floor ${run.floor}, health ${run.health}, potions ${run.potions}, '
        'coins ${run.coins}, ${run.status.name}, '
        // A fight marked begun is lost when the app closes too often.
        'begun ${run.fightBegun}, restarts ${run.fightRestarts}';
  }

  /// The first round played: what is written at each step.
  Future<List<List<String>>> round() async {
    await ready();
    final out = [words()];
    expect(await page.roll(), isTrue);
    expect(await FightPageDriver.wait(tester, (p) => p.canConfirm), isTrue);
    await rig.settle(10);
    out.add(words());
    expect(await page.confirm(), isTrue);
    await FightPageDriver.wait(tester, (p) => p.canRoll || !inFight);
    await rig.settle(10);
    out.add(words());
    return out;
  }
}

void main() {
  setUpAll(loadAppFonts);
  // What a test loaded stays in these caches as futures of its own zone.
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  for (final (name, run) in [
    ('a plain floor', () => _tower(2)),
    ('a later floor', () => _tower(12)),
    ('an ambush', () => _tower(8, ambush: true)),
    ('the Descent', _descent),
  ]) {
    testWidgets('$name: Back before the first roll changes nothing', (
      tester,
    ) async {
      final saved = run();
      final play = _Play(tester);
      Future<void> boot() async {
        await play.rig.boot(runPrefs152(saved));
        await play.rig.openTower();
      }

      await boot();
      await play.open();
      final control = await play.round();
      expect(control[1], isNot(control[0]), reason: 'the roll shows nothing');

      await boot();
      final before = play.holds();
      await play.open();
      if (name == 'an ambush' && !play.rig.has('fight_enter_battle')) {
        // Opened straight on the fight, an ambush's first blows begin it:
        // from there Back is refused.
        expect(
          play.holds(),
          contains('begun true'),
          reason: 'the ambush struck and the fight is not begun',
        );
        await tester.binding.handlePopRoute();
        await play.rig.settle(12);
        expect(play.inFight, isTrue, reason: 'Back left an ambush that struck');
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
        return;
      }
      final first = play.words();
      for (var i = 0; i < 2; i++) {
        await play.back();
        expect(play.holds(), before, reason: 'what the climb holds, back $i');
        await play.open();
        expect(play.words(), first, reason: 'the fight opened again, back $i');
      }
      final again = await play.round();
      for (final (i, step) in [
        'before the roll',
        'the roll',
        'the round',
      ].indexed) {
        expect(again[i], control[i], reason: '$name, $step');
      }
      debugPrint(
        'SAME $name (${saved.seed}, ${saved.floor}): ${first.take(8)}'
        ' | ${control[1].take(10)}',
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }, timeout: const Timeout(Duration(minutes: 3)));
  }
}
