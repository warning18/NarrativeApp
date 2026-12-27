// The honest "so close" line after a fall (2.10.437): one line, only when the
// fall was truly close, with real numbers; nothing otherwise.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_recap.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_close_line.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';

import 'support/mocks.dart';
import 'support/pump.dart';

TowerRun _dead({TowerKiller? killer, bool descent = false}) => TowerRun(
      mode: descent ? TowerMode.descent : TowerMode.tower,
      seed: 1,
      raceId: 'human',
      professionId: 'warrior',
      floor: 12,
      health: 0,
      status: TowerStatus.dead,
      killer: killer,
    );

TowerKiller _k(
  List<int> left,
  List<int> max, {
  bool boss = false,
  int blow = 0,
}) =>
    TowerKiller(
      floor: 12,
      foeId: 'slum_thug',
      boss: boss,
      cause: TowerDeathCause.burst,
      foeHealthLeft: left,
      foeMaxHealth: max,
      biggestBlow: blow,
    );

void main() {
  test('one more hit: only within the hero\'s real biggest blow', () {
    expect(
      towerCloseOf(_dead(killer: _k([5], [40], blow: 6)))?.kind,
      TowerCloseKind.oneMoreHit,
    );
    // No real blow: no "one more hit", the share rule instead.
    expect(
      towerCloseOf(_dead(killer: _k([5], [40])))?.kind,
      TowerCloseKind.had,
    );
  });

  test('close is at most 15% of a foe, 10% of a boss', () {
    expect(towerCloseOf(_dead(killer: _k([6], [40])))?.left, 6);
    expect(towerCloseOf(_dead(killer: _k([7], [40]))), isNull);
    expect(
      towerCloseOf(_dead(killer: _k([20], [200], boss: true)))?.kind,
      TowerCloseKind.boss,
    );
    expect(towerCloseOf(_dead(killer: _k([50], [200], boss: true))), isNull);
  });

  test('only with one foe standing, and numbers seen', () {
    expect(towerCloseOf(_dead(killer: _k([3, 9], [40, 40]))), isNull);
    expect(towerCloseOf(_dead(killer: _k([0, 3], [40, 40])))?.left, 3);
    expect(towerCloseOf(_dead(killer: _k(const [], const []))), isNull);
  });

  test('no killer, no line (a check never ends a climb)', () {
    expect(towerCloseOf(_dead()), isNull);
  });

  testWidgets('the end band says it, under the floor', (tester) async {
    mockTts();
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(360, 780));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: TowerEndScreen(
            run: _dead(killer: _k([6], [44])),
            progress: const TowerProgress(bestFloor: 14),
          ),
        ),
      ),
    );
    await settleRounds(tester, rounds: 10, realMs: 30);
    expect(find.byKey(const Key('tower_end_close')), findsOneWidget);
    expect(find.textContaining('had 6 health left'), findsOneWidget);
  });

  testWidgets('a Green Descent\'s end says it too', (tester) async {
    mockTts();
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(360, 780));
    final run = _dead(killer: _k([6], [44]), descent: true);
    expect(run.isDescent, isTrue);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: TowerEndScreen(
            run: run,
            progress: const TowerProgress(bestFloor: 14),
          ),
        ),
      ),
    );
    await settleRounds(tester, rounds: 10, realMs: 30);
    expect(find.byKey(const Key('tower_end_close')), findsOneWidget);
    expect(find.textContaining('had 6 health left'), findsOneWidget);
  });

  testWidgets('a Descent boss: the green keeps its own, not the Tower', (
    tester,
  ) async {
    mockTts();
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(360, 780));
    final run = _dead(killer: _k([20], [200], boss: true), descent: true);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: TowerEndScreen(
            run: run,
            progress: const TowerProgress(bestFloor: 14),
          ),
        ),
      ),
    );
    await settleRounds(tester, rounds: 10, realMs: 30);
    expect(find.textContaining('The green keeps its own'), findsOneWidget);
    expect(find.textContaining('Tower keeps'), findsNothing);
  });
}
