// At full health nothing in the Tower or the Descent promises a heal of 0, or
// a share that would give nothing (#1946): the Shrine's door, the Ember
// Sister's Bargain, the Descent's rest, pool, diary and fig.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_fresh.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/descent_stop_lines.dart';
import 'package:narrative_data_app/screens/tower/tower_door_step.dart';
import 'package:narrative_data_app/screens/tower/tower_peaceful_cards.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  const en = AppLanguage.en;

  setUp(() => SharedPreferences.setMockInitialValues({'app_language': 'en'}));

  /// A climb of the live rules at its first doors, a Shrine among them.
  TowerRun atShrine({required bool full, required bool hexed}) {
    for (var seed = 1; seed < 400; seed++) {
      final start = towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      );
      final max = towerHeroOf(start, data).maxHealth;
      final run = towerDealDoors(
        start.copyWith(
          floor: 4,
          crest: 3,
          health: full ? max : max ~/ 2,
          status: TowerStatus.climbing,
          gambles: hexed
              ? {
                  3: const [towerHexMark],
                }
              : const {},
        ),
        data: data,
      );
      if (towerDoorPending(run) && towerDoorOfferOf(run).contains('shrine')) {
        return run;
      }
    }
    fail('no Shrine at a first fork in 400 climbs');
  }

  Future<String> figures(WidgetTester tester, TowerRun run) async {
    final door = towerDoorViewOf(
      run,
      data,
    )!
        .doors
        .firstWhere((d) => d.kind == TowerDoorKind.shrine);
    late String text;
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (_, ref, __) {
            text = towerDoorFigures(ref, door);
            return const SizedBox();
          },
        ),
      ),
    );
    return text;
  }

  testWidgets('the Shrine says what it gives', (tester) async {
    expect(
      await figures(tester, atShrine(full: true, hexed: false)),
      trFor(en, 'tower_door_figure_rest_full'),
    );
    expect(
      await figures(tester, atShrine(full: true, hexed: true)),
      trFor(en, 'tower_door_figure_shrine_full_hex'),
    );
    final hurt = await figures(tester, atShrine(full: false, hexed: false));
    expect(hurt, matches(RegExp(r'^Heal [1-9]\d* health')));
  });

  testWidgets('the Ember Sister at full health heals nothing', (tester) async {
    for (final full in [true, false]) {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: TowerBargainCard(
                  maxHealthCost: 3,
                  stat: 'strength',
                  deal: TowerBargainDeal.ember,
                  dealCost: 10,
                  dealGain: 40,
                  healthFull: full,
                  onAccept: () {},
                  onRefuse: () {},
                ),
              ),
            ),
          ),
        ),
      );
      expect(
        find.textContaining(
          trFor(en, 'tower_bargain_ember_gain_full'),
          findRichText: true,
        ),
        full ? findsWidgets : findsNothing,
      );
      expect(
        find.textContaining('40%', findRichText: true),
        full ? findsNothing : findsWidgets,
      );
    }
  });

  test('an open Bargain knows the hero is full', () {
    TowerEventView at(int missing) {
      for (var seed = 1; seed < 400; seed++) {
        final start = towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          data: data,
        );
        final max = towerHeroOf(start, data).maxHealth;
        final landing = towerDealDoors(
          start.copyWith(
            floor: 4,
            crest: 3,
            health: max - missing,
            status: TowerStatus.climbing,
          ),
          data: data,
        );
        if (!towerDoorPending(landing)) continue;
        final i = towerDoorOfferOf(landing).indexOf('bargain');
        if (i < 0) continue;
        final view = towerEventOf(towerTakeDoor(landing, data, i), data);
        if (view?.kind == TowerEventKind.bargain) return view!;
      }
      fail('no Bargain at a first fork in 400 climbs');
    }

    expect(at(0).healthFull, isTrue);
    expect(at(1).healthFull, isFalse);
  });

  test('the Descent\'s heals say it too', () {
    final full = trFor(en, 'tower_door_figure_rest_full');
    for (final stem in ['rest', 'pool', 'diary']) {
      expect(descentEffectLine(en, stem, 0, healthFull: true), full);
      expect(descentOutcomeLine(en, stem, 0, healthFull: true), full);
      expect(descentEffectLine(en, stem, 0), contains('%'));
      // The other choices keep their words.
      expect(
        descentEffectLine(en, stem, 1, healthFull: true),
        descentEffectLine(en, stem, 1),
      );
    }
    expect(descentOutcomeLine(en, 'fig_fruit', 0, healthFull: true), full);
    expect(
      descentOutcomeLine(en, 'fig_fruit', 0, hexed: true, healthFull: true),
      isNull,
    );
    expect(
      descentOutcomeLine(en, 'bridge', 0, passed: false, healthFull: true),
      contains('%'),
    );
  });
}
