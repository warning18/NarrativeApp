// #1829: a new Green Descent forces no ambush at its first depths, so its page
// tells none and its landing does not run past an open store to the fight. A
// descent begun before the gate (TowerRun.descentGate) keeps its ambushes,
// told as they come.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_calm_first.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });
  tearDown(() => descentGateOverride = null);

  /// A new descent of [seed] standing on [node].
  TowerRun on(int seed, DescentNode node) {
    final start = descentStart(
      seed: seed,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    final map = descentMapOfRun(start);
    final path = [node.id];
    var up = node;
    while (up.depth > 1) {
      up = map.nodes.values.firstWhere(
        (p) => p.depth == up.depth - 1 && p.next.contains(up.id),
      );
      path.insert(0, up.id);
    }
    return start.copyWith(
      floor: node.depth,
      path: path,
      status: TowerStatus.climbing,
    );
  }

  Iterable<(int, DescentNode)> early(DescentNodeKind kind) sync* {
    for (var seed = 1; seed <= 120; seed++) {
      for (final n in descentMapOf(seed).nodes.values) {
        if (n.depth > 1 && n.depth <= 3 && n.kind == kind) yield (seed, n);
      }
    }
  }

  test('an ambush is told at depths 2 and 3 only where one is fought', () {
    var seen = 0;
    for (final (seed, node) in early(DescentNodeKind.fight)) {
      final run = on(seed, node);
      expect(descentFloorOf(run, data).ambush, isFalse);
      expect(towerAmbushFloor(run), isFalse, reason: '$seed ${node.id}');
      expect(towerStraightAmbush(run), isFalse, reason: '$seed ${node.id}');
      seen++;
    }
    expect(seen, greaterThan(20));
    descentGateOverride = false;
    for (final (seed, node) in early(DescentNodeKind.fight)) {
      final run = on(seed, node);
      expect(descentFloorOf(run, data).ambush, isTrue);
      expect(towerAmbushFloor(run), isTrue);
    }
  });

  test('a store opened at depth 2 is not run past', () {
    // The camp's trade and the pool's bargain: the run then stands on depth 3.
    final seen = <DescentEvent>{};
    for (final (seed, node) in early(DescentNodeKind.event)) {
      if (node.depth != 2) continue;
      final at = on(seed, node);
      final event = descentStopOf(at)?.event;
      if (event != DescentEvent.camp && event != DescentEvent.pool) continue;
      final run = descentChooseStop(
        at,
        data,
        event == DescentEvent.camp ? 0 : 1,
      );
      expect(descentStoreWaiting(run), isTrue);
      expect(run.floor, 3);
      expect(
        towerLandingStepOf(run, data),
        event == DescentEvent.camp
            ? TowerLandingStep.store
            : TowerLandingStep.event,
        reason: '$seed ${node.id}',
      );
      seen.add(event!);
    }
    expect(seen, hasLength(2));
  });

  testWidgets('the page at depth 3 shows no ambush tag', (tester) async {
    final (seed, node) = early(DescentNodeKind.fight)
        .firstWhere((e) => e.$2.depth == 3);
    final run = on(seed, node);
    mockTts();
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'app_language': 'en',
      'tutorial_enabled': false,
      'tower_arrival_seen': '${run.seed}:${run.floor}',
    });
    usePhone(tester, const Size(384, 832));
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: TowerFloorScreen())),
    );
    await settleRounds(tester, rounds: 30, realMs: 40);
    expect(find.byKey(const Key('tower_fight')), findsOneWidget);
    expect(find.text(trFor(AppLanguage.en, 'tower_ambush_tag')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
