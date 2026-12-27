// The Green Descent's stops (descent_stops.dart, Descent PR 5): rest,
// treasure, shop and the ten events play without a fight, each choice as
// the rules say; the run saves what each stop gave.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  /// A descent of [seed] standing on [node], reached along the map's edges.
  TowerRun on(int seed, DescentNode node, {int? health}) {
    final map = descentMapOf(seed);
    final path = <String>[node.id];
    var up = node;
    while (up.depth > 1) {
      up = map.nodes.values.firstWhere(
        (p) => p.depth == up.depth - 1 && p.next.contains(up.id),
      );
      path.insert(0, up.id);
    }
    final start = descentStart(
      seed: seed,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    return start.copyWith(
      floor: node.depth,
      path: path,
      status: TowerStatus.climbing,
      health: health ?? start.health,
    );
  }

  /// Every stop node of the maps of seeds 1 to [seeds], with its seed.
  List<(int, DescentNode)> stops(int seeds, [DescentNodeKind? kind]) => [
        for (var seed = 1; seed <= seeds; seed++)
          for (final n in descentMapOf(seed).nodes.values)
            if (descentStopKindOf(n) != null &&
                (kind == null || n.kind == kind))
              (seed, n),
      ];

  test('every stop waits for its choice, then plays without a fight', () {
    var played = 0;
    final seenEvents = <DescentEvent>{};
    for (final (seed, node) in stops(6)) {
      final run = on(seed, node);
      final view = descentStopOf(run);
      expect(view, isNotNull, reason: node.id);
      expect(descentStopPending(run), isTrue);
      if (view!.event case final e?) seenEvents.add(e);
      for (var option = 0; option < view.options; option++) {
        final after = descentChooseStop(run, data, option);
        expect(identical(after, run), isFalse, reason: '${node.id} $option');
        // Moved on, on its table, fighting the node, or on another branch.
        final movedOn = after.floor == run.floor + 1;
        final table = after.status == TowerStatus.choosing;
        final fights = after.floor == run.floor &&
            after.path.last == node.id &&
            !descentStopPending(after);
        final otherBranch =
            after.floor == run.floor && after.path.last != node.id;
        expect(
          movedOn || table || fights || otherBranch,
          isTrue,
          reason: '${node.id} $option: ${after.status} ${after.floor}',
        );
        expect(after.health, inInclusiveRange(1, run.health + 999));
        played++;
      }
      // A choice that is not one is refused.
      expect(
        identical(descentChooseStop(run, data, view.options), run),
        isTrue,
      );
    }
    expect(played, greaterThan(100));
    expect(seenEvents.length, greaterThanOrEqualTo(8));
  });

  test('the same node holds the same event and the same roll', () {
    for (final (seed, node) in stops(3, DescentNodeKind.event)) {
      final a = on(seed, node);
      final b = on(seed, node);
      expect(descentStopOf(a)!.event, descentStopOf(b)!.event);
      expect(
        descentChooseStop(a, data, 0).descentStops,
        descentChooseStop(b, data, 0).descentStops,
      );
    }
  });

  test('a rest heals or trains; a treasure deals its table', () {
    final (seed, rest) = stops(12, DescentNodeKind.rest).first;
    final hurt = on(seed, rest, health: 5);
    final healed = descentChooseStop(hurt, data, 0);
    expect(healed.health, greaterThan(5));
    expect(healed.floor, hurt.floor + 1);
    expect(descentStopResultOf(healed, rest.depth)!.stop, 'rest');
    final trained = descentChooseStop(hurt, data, 1);
    expect(trained.health, 5);
    expect(trained.levelUps[rest.depth], isNotEmpty);
    final hero = towerHeroOf(trained, data);
    final before = towerHeroOf(hurt, data);
    expect(
      hero.abilityScore(hero.preferredStat),
      before.abilityScore(before.preferredStat) + 1,
    );

    final (s2, treasure) = stops(12, DescentNodeKind.treasure).first;
    final opened = descentChooseStop(on(s2, treasure), data, 0);
    expect(opened.status, TowerStatus.choosing);
    // Its table: the pouches first (rules 7), else the cards.
    expect(opened.atPouchStep || opened.offer.isNotEmpty, isTrue);
  });

  test('a shop opens the merchant on the landing below', () {
    final (seed, shop) = stops(12, DescentNodeKind.shop).first;
    final left = descentChooseStop(on(seed, shop), data, 0);
    expect(left.floor, shop.depth + 1);
    expect(towerStoreKindOf(left), TowerEventKind.merchant);
    // The screen's view of it (events 0 on a descent, its store shown).
    expect(towerEventOf(left, data)?.kind, TowerEventKind.merchant);
  });

  test('the stops saved with the run read back', () {
    final (seed, node) = stops(3, DescentNodeKind.event).first;
    final played = descentChooseStop(on(seed, node), data, 1);
    final back = TowerRun.fromJson(
      jsonDecode(jsonEncode(played.toJson())) as Map<String, dynamic>,
    );
    expect(back.descentStops, played.descentStops);
    expect(on(seed, node).toJson().containsKey('descentStops'), isFalse);
  });

  test('the bot plays the stops it meets on its way down', () {
    var met = 0;
    for (var seed = 1; seed <= 10; seed++) {
      final run = playTowerRun(seed: seed, data: data, descent: true);
      expect(run.isOver, isTrue);
      expect(run.path.length, run.floor, reason: 'seed $seed');
      met += run.descentStops.length;
    }
    expect(met, greaterThan(0));
  });

  test('every stop has its words, English and French', () {
    void has(String key) {
      for (final language in [AppLanguage.en, AppLanguage.fr]) {
        expect(trFor(language, key), isNot(key), reason: '$key $language');
      }
    }

    for (final e in DescentEvent.values) {
      final id = descentEventId(e);
      has('descent_${id}_title');
      has('descent_${id}_scene');
      for (var n = 0; n < descentOptionCountOf(e); n++) {
        has('descent_${id}_choice_$n');
        if (descentCheckOf(e, n) != null) {
          has('descent_${id}_pass_$n');
          has('descent_${id}_fail_$n');
        } else {
          has('descent_${id}_result_$n');
        }
      }
    }
    for (final stop in ['rest', 'shop', 'treasure']) {
      has('descent_${stop}_title');
      has('descent_${stop}_scene');
      has('descent_${stop}_choice_0');
    }
    has('descent_rest_choice_1');
  });

  test('a depth switches branch once: no back and forth', () {
    int? switchOf(DescentEvent? e) => switch (e) {
          DescentEvent.lostPath => 0,
          DescentEvent.bridge => 1,
          _ => null,
        };
    var switched = 0, twice = 0;
    for (final (seed, node) in stops(20, DescentNodeKind.event)) {
      // A descent begun before the December fixes: a new one draws no such
      // event where the depth has no other branch (dec_review_core_lines).
      final run = on(seed, node, health: 5).copyWith(decFixes: false);
      final first = switchOf(descentStopOf(run)!.event);
      if (first == null) continue;
      final after = descentChooseStop(run, data, first);
      if (after.floor != run.floor) continue;
      switched++;
      expect(descentSwitchedAt(after, run.floor), isTrue);
      expect(after.path.last, isNot(node.id));
      // A depth that has switched already: the switch moves on instead.
      final marked = run.copyWith(
        descentStops: {...run.descentStops, -node.depth: 'x'},
      );
      final moved = descentChooseStop(marked, data, first);
      expect(moved.floor, run.floor + 1, reason: '$seed ${node.id}');
      twice++;
    }
    expect(switched, greaterThan(0));
    expect(twice, greaterThan(0));
  });
}
