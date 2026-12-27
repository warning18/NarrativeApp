// The Tower's death recap, the data (R4 of docs/proposals/tower-round-core.md,
// tower_recap.dart): a lost climb keeps its killer, every ended climb is kept
// as TowerProgress.lastClimb, the hint comes from the bot's table, and the
// recorder changes no fight.
//
//   flutter test test/tower_recap_test.dart              the checks (CI)
//   TOWER_RECAP_OUT=lib/data/tower/tower_recap_hints.dart \
//   TOWER_RECAP_STATS=build/tower_recap.json TOWER_SEEDS=2000 \
//     flutter test test/tower_recap_test.dart --plain-name table
//
// The table's batch: TOWER_SEEDS (default 2000) seeds, with no unlocks and
// with every one, the live rules and pouches, Heat 0.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/fight_recap.dart';
import 'package:narrative_data_app/data/sim_combat.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_recap.dart';
import 'package:narrative_data_app/data/tower/tower_recap_hints.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/providers/fight_events_provider.dart';
import 'package:narrative_data_app/providers/tower_fight_session.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  // The first lost and the first won climbs of the bot's seeds.
  TowerRun? firstLost, firstWon;
  for (
    var seed = 1;
    seed <= 400 && (firstLost == null || firstWon == null);
    seed++
  ) {
    final run = playTowerRun(
      seed: seed,
      data: data,
      progress: towerAllUnlocked,
    );
    if (run.status == TowerStatus.dead) firstLost ??= run;
    if (run.status == TowerStatus.won) firstWon ??= run;
  }
  final lost = firstLost!, won = firstWon!;

  test('a lost climb keeps its killer: its floor, a foe of it, a cause', () {
    final run = lost;
    final killer = run.killer!;
    expect(killer.floor, run.floor);
    final floor = towerFloorOf(
      run.copyWith(status: TowerStatus.climbing),
      data,
    );
    expect(floor.enemyIds, contains(killer.foeId));
    expect(killer.hits, isNotEmpty);
    expect(killer.hits.length, lessThanOrEqualTo(FightRecapRecorder.kept));
    for (final h in killer.hits) {
      expect(h.damage, greaterThan(0));
      expect(h.source.isEmpty || floor.enemyIds.contains(h.source), isTrue);
    }
    expect(killer.maxHealth, greaterThan(0));
    expect(killer.round, greaterThanOrEqualTo(0));
    if (killer.cause == TowerDeathCause.affix) {
      expect(killer.affixes, contains(killer.affix));
    }
    // Its JSON round-trips, in the run's.
    final again = TowerRun.fromJson(
      jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
    );
    expect(again.killer!.toJson(), killer.toJson());
  });

  test('the killer is the last foe that struck, and the cause follows', () {
    final run = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    final ids = towerFloorOf(run, data).enemyIds;
    final recorder = FightRecapRecorder()
      ..foesRolled(
        elite: false,
        affixes: [
          ['venomous'],
        ],
      )
      ..hit(foe: 0, skill: '', damage: 3, round: 1)
      ..hit(foe: 0, skill: 'bite', damage: 4, round: 2)
      ..hit(foe: -1, skill: 'poison', damage: 2, round: 3);
    final dead = towerAfterFight(
      run,
      data,
      won: false,
      healthLeft: 0,
      recap: recorder.build(),
    );
    expect(dead.status, TowerStatus.dead);
    final killer = dead.killer!;
    expect(killer.foeId, ids.first);
    expect(killer.affixes, ['venomous']);
    expect(killer.cause, TowerDeathCause.status);
    expect(killer.round, 3);
    expect(
      [for (final h in killer.hits) h.toJson()],
      [
        {'source': ids.first, 'skill': 'hit', 'damage': 3},
        {'source': ids.first, 'skill': 'bite', 'damage': 4},
        {'source': '', 'skill': 'poison', 'damage': 2},
      ],
    );
    // The same blows, the last a foe's: the affix (floor 1 is no boss's).
    final blow = FightRecapRecorder()
      ..foesRolled(
        elite: false,
        affixes: [
          ['venomous'],
        ],
      )
      ..hit(foe: 0, skill: '', damage: 1, round: 4);
    final byBlow = towerAfterFight(
      run,
      data,
      won: false,
      healthLeft: 0,
      recap: blow.build(),
    ).killer!;
    expect(byBlow.cause, TowerDeathCause.affix);
    expect(byBlow.affix, 'venomous');
    // Low health coming in: attrition.
    final low = towerAfterFight(
      run.copyWith(health: 1),
      data,
      won: false,
      healthLeft: 0,
      recap: blow.build(),
    ).killer!;
    expect(low.cause, TowerDeathCause.attrition);
    // No recap (as a fight left mid-way): no killer kept; read from the
    // floor alone, the floor's strongest foe.
    expect(
      towerAfterFight(run, data, won: false, healthLeft: 0).killer,
      isNull,
    );
    final none = towerKillerOf(run, data, null);
    expect(ids, contains(none.foeId));
    expect(none.hits, isEmpty);
  });

  test(
    'ended climbs are kept: a lost one with its killer, a won one without',
    () async {
      SharedPreferences.setMockInitialValues({});
      final save = await TowerSave.open();
      expect(save.loadProgress().lastClimb, isNull);
      final afterLost = await save.endRun(lost);
      expect(afterLost.lastClimb!.seed, lost.seed);
      expect(afterLost.lastClimb!.killer!.floor, lost.floor);
      expect(
        save.loadProgress().lastClimb!.killer!.toJson(),
        lost.killer!.toJson(),
      );
      final afterWon = await save.endRun(won);
      expect(afterWon.lastClimb!.status, TowerStatus.won);
      expect(afterWon.lastClimb!.killer, isNull);
      expect(save.loadProgress().lastClimb!.seed, won.seed);
      expect(save.loadProgress().lastClimb!.killer, isNull);
      // An abandoned climb leaves the last one as it was.
      final left = towerStart(
        seed: 9,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      ).copyWith(status: TowerStatus.abandoned);
      expect((await save.endRun(left)).lastClimb!.seed, won.seed);
    },
  );

  test('a save from before the recap loads with no last climb', () {
    final old = TowerProgress.fromJson({
      'marks': 12,
      'bestFloor': 7,
      'runs': 3,
      'wins': 0,
    });
    expect(old.lastClimb, isNull);
    expect(old.toJson().containsKey('lastClimb'), isFalse);
    // A last climb that can't be read is dropped, the rest kept.
    final bad = TowerProgress.fromJson({
      'marks': 4,
      'lastClimb': {'floor': 'x'},
    });
    expect(bad.lastClimb, isNull);
    expect(bad.marks, 4);
    // A run saved before the recap reads with no killer.
    final run = towerStart(
      seed: 2,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    expect(run.toJson().containsKey('killer'), isFalse);
    expect(TowerRun.fromJson(run.toJson()).killer, isNull);
  });

  test('the hint table is well-formed and the hint is a known id', () {
    expect(towerRecapGearMedians, hasLength(6));
    for (final MapEntry(:value) in towerRecapHints.entries) {
      for (final MapEntry(key: band, value: row) in value.entries) {
        expect(band, inInclusiveRange(0, 5));
        expect(row.toSet(), hasLength(row.length));
      }
    }
    expect(towerRecapHintIds.toSet(), hasLength(towerRecapHintIds.length));
    expect(towerRecapHintIds, contains(towerRecapHintOf(lost.killer!, lost)));
    for (final cause in TowerDeathCause.values) {
      for (var floor = 1; floor <= towerTop; floor += 5) {
        final killer = TowerKiller(floor: floor, foeId: 'x', cause: cause);
        expect(towerRecapHintIds, contains(towerRecapHintOf(killer, lost)));
      }
    }
    // A choice the climb had is never the hint.
    const had = TowerKiller(
      floor: 12,
      foeId: 'x',
      cause: TowerDeathCause.plain,
      oath: true,
      potionsBefore: 3,
      otherDie: true,
      gearScore: 1 << 20,
      spellLearned: true,
    );
    expect(
      towerRecapHintOf(had, lost),
      towerRecapCauseHintIdOf(TowerDeathCause.plain),
    );
  });

  group('the same advice never comes twice in a row (#1842)', () {
    // Died with a potion unused, and with choices they did not have.
    final run = lost.copyWith(
      killer: const TowerKiller(
        floor: 12,
        foeId: 'x',
        cause: TowerDeathCause.plain,
        round: 3,
        healthBefore: 40,
        maxHealth: 40,
        lastRoundDamage: 5,
        potionsLeft: 2,
      ),
    );

    test('three deaths alike: the second is told something else', () {
      final fits = towerRecapHintsFor(run.killer!, run);
      expect(fits.length, greaterThan(1));
      expect(fits.first, towerRecapUnusedPotionHintId);
      final said = <String>[];
      var progress = const TowerProgress();
      for (var i = 0; i < 3; i++) {
        progress = progress.afterRun(run);
        // The end page, opened again after a restart, says the same.
        progress = TowerProgress.fromJson(
          jsonDecode(jsonEncode(progress.toJson())) as Map<String, dynamic>,
        );
        said.add(progress.recapHintOf(run));
      }
      expect(said, [fits[0], fits[1], fits[0]]);
    });

    test('a win between two deaths does not bring it back', () {
      final progress = const TowerProgress()
          .afterRun(run)
          .afterRun(won)
          .afterRun(run);
      expect(progress.recapHintOf(run), isNot(towerRecapUnusedPotionHintId));
    });

    test('when nothing else fits, it is said again', () {
      final all = lost.copyWith(
        killer: const TowerKiller(
          floor: 12,
          foeId: 'x',
          cause: TowerDeathCause.plain,
          oath: true,
          potionsBefore: 3,
          otherDie: true,
          gearScore: 1 << 20,
          spellLearned: true,
        ),
      );
      final progress = const TowerProgress().afterRun(all).afterRun(all);
      expect(
        progress.recapHintOf(all),
        towerRecapCauseHintIdOf(TowerDeathCause.plain),
      );
    });
  });

  group('a potion left undrunk is the first advice (#1744)', () {
    final run = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    final most = towerHeroOf(run, data).maxHealth;

    // The hero of [run], at [health] of its [most], killed by [hits] (round
    // and damage; a poison when [poison] ends it), [potions] left.
    TowerKiller fall(
      List<(int, int)> hits, {
      required int potions,
      int? health,
      bool poison = false,
    }) {
      final recorder = FightRecapRecorder();
      for (final (i, (round, damage)) in hits.indexed) {
        final tick = poison && i == hits.length - 1;
        recorder.hit(
          foe: tick ? -1 : 0,
          skill: tick ? 'poison' : '',
          damage: damage,
          round: round,
        );
      }
      return towerAfterFight(
        run.copyWith(health: health ?? most),
        data,
        won: false,
        healthLeft: 0,
        potionsLeft: potions,
        recap: recorder.build(),
      ).killer!;
    }

    String hintOf(TowerKiller k) => towerRecapHintOf(k, run);

    test('died with 3 potions: drink, before any other advice', () {
      final killer = fall([(1, most ~/ 2), (2, most - most ~/ 2)], potions: 3);
      expect(killer.potionsLeft, 3);
      expect(hintOf(killer), towerRecapUnusedPotionHintId);
      // Kept with the climb.
      expect(
        hintOf(TowerKiller.fromJson(killer.toJson())!),
        towerRecapUnusedPotionHintId,
      );
      // Come in wounded, even one round is time enough.
      expect(
        hintOf(fall([(1, 9)], potions: 1, health: 9)),
        towerRecapUnusedPotionHintId,
      );
      // Wounded by an ambush's opening, then a turn of their own.
      expect(
        hintOf(fall([(0, most - 4), (1, 4)], potions: 1)),
        towerRecapUnusedPotionHintId,
      );
    });

    test('died with none: the advice is as it was', () {
      final killer = fall([(1, most ~/ 2), (2, most - most ~/ 2)], potions: 0);
      expect(killer.potionUnused, isFalse);
      expect(hintOf(killer), isNot(towerRecapUnusedPotionHintId));
    });

    test('no time to drink: never blamed for the potions', () {
      for (final killer in [
        // An ambush's opening blow, even on a wounded hero.
        fall([(0, most)], potions: 3),
        fall([(0, 9)], potions: 3, health: 9),
        // One round from full health.
        fall([(1, most)], potions: 3),
        fall([(4, most + 5)], potions: 3),
        // Full on their one turn, struck, then a poison's tick.
        fall([(1, most - 2), (2, 2)], potions: 3, poison: true),
      ]) {
        expect(killer.potionUnused, isFalse, reason: '${killer.toJson()}');
        expect(hintOf(killer), isNot(towerRecapUnusedPotionHintId));
      }
    });

    test('it is said in both languages', () {
      for (final lang in AppLanguage.values) {
        expect(
          trFor(lang, towerRecapUnusedPotionHintId),
          isNot(towerRecapUnusedPotionHintId),
        );
      }
    });
  });

  test('the recorder changes no fight: the same seed plays the same', () {
    final run = towerStart(
      seed: 11,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    ).copyWith(floor: 20);
    final floor = towerFloorOf(run, data);
    SimFightOutcome play(FightRecapRecorder? recap) {
      final hero = towerHeroOf(run, data);
      final out = towerBotFight(
        run: run,
        floor: floor,
        hero: hero,
        data: data,
        random: Random(4),
        recap: recap,
      );
      expect(out.recap == null, recap == null);
      return out;
    }

    final a = play(null);
    final b = play(FightRecapRecorder());
    expect(b.won, a.won);
    expect(b.rounds, a.rounds);
    expect(b.potionsUsed, a.potionsUsed);
    expect(b.healed, a.healed);
    expect(b.recap!.lastHits, isNotEmpty);
  });

  testWidgets('the app\'s fight records the hero\'s blows from its events', (
    tester,
  ) async {
    final run = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    final fight = TowerFightSession(run, data);
    // Under the app's own ProviderScope, as FightScreen is: the fight's
    // events are the app's hub, which the recap listens to.
    await tester.pumpWidget(
      ProviderScope(
        child: fight.wrap(
          Consumer(
            builder: (context, ref, _) {
              final events = ref.read(fightEventsProvider);
              events.foesRolled(
                const FightFoesRolledEvent(
                  elite: true,
                  affixes: [
                    ['frenzied'],
                  ],
                ),
              );
              fight.onRound(1);
              events.hit(
                const FightHitEvent(
                  kind: FightHitKind.foeMove,
                  target: FightTarget(FightSide.party, 0, 'player'),
                  source: FightTarget(FightSide.foe, 0, 'enemy_0'),
                  amount: 7,
                  power: 1,
                  crit: false,
                  element: 'None',
                  skillId: '',
                  round: 1,
                ),
              );
              // A blow on a foe is not the hero's.
              events.hit(
                const FightHitEvent(
                  kind: FightHitKind.strike,
                  target: FightTarget(FightSide.foe, 0, 'enemy_0'),
                  source: FightTarget(FightSide.party, 0, 'player'),
                  amount: 9,
                  power: 1,
                  crit: false,
                  element: 'None',
                  round: 1,
                ),
              );
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    final recap = fight.recap;
    expect(recap.elite, isTrue);
    expect(recap.affixes, [
      ['frenzied'],
    ]);
    expect(recap.lastHits, [
      const FightHeroHit(foe: 0, skill: 'hit', damage: 7, round: 1),
    ]);
    expect(recap.rounds, 1);
  });

  test('table: the hint table from the bot (TOWER_RECAP_OUT)', () {
    final out = Platform.environment['TOWER_RECAP_OUT'];
    if (out == null) return;
    _writeTable(data, out, Platform.environment['TOWER_RECAP_STATS']);
  }, timeout: const Timeout(Duration(minutes: 60)));
}

/// One fight of the table's batch: its band, the choices the climb had, and
/// its cause when it was lost.
class _Fight {
  _Fight(this.band, this.had, this.gear, this.cause);
  final int band;
  final Set<TowerRecapChoice> had;
  final int gear;
  final TowerDeathCause? cause;
}

void _writeTable(TowerData data, String out, String? statsOut) {
  final count = int.tryParse(Platform.environment['TOWER_SEEDS'] ?? '') ?? 2000;
  final fights = <_Fight>[];
  final deathsByCalling = <String, Map<String, int>>{};
  for (final progress in [const TowerProgress(), towerAllUnlocked]) {
    for (var seed = 1; seed <= count; seed++) {
      playTowerRun(
        seed: seed,
        data: data,
        progress: progress,
        onFight: (run, record) {
          final hero = towerHeroOf(run, data);
          final build = towerRecapBuildOf(run, hero, data);
          final cause = record.won ? null : run.killer?.cause;
          if (cause != null) {
            final by = deathsByCalling[run.professionId] ??= {};
            by[cause.name] = (by[cause.name] ?? 0) + 1;
          }
          fights.add(
            _Fight(
              towerRecapBandOf(record.floor),
              {
                if (build.oath) TowerRecapChoice.oath,
                if (record.potionsBefore >= towerRecapPotionsHint)
                  TowerRecapChoice.potions,
                if (build.otherDie) TowerRecapChoice.die,
                if (build.spellLearned) TowerRecapChoice.spell,
              },
              build.gearScore,
              cause,
            ),
          );
        },
      );
    }
  }
  // Each band's gear median, then the gear choice.
  final medians = [
    for (var b = 0; b < 6; b++)
      () {
        final g = [
          for (final f in fights)
            if (f.band == b) f.gear,
        ]..sort();
        return g.isEmpty ? 0 : g[g.length ~/ 2];
      }(),
  ];
  for (final f in fights) {
    if (f.gear > medians[f.band]) f.had.add(TowerRecapChoice.gear);
  }
  const minFights = 40, minDeaths = 10;
  final table = <TowerDeathCause, Map<int, List<TowerRecapChoice>>>{};
  final stats = <String, dynamic>{};
  for (final cause in TowerDeathCause.values) {
    for (var b = 0; b < 6; b++) {
      final inBand = [
        for (final f in fights)
          if (f.band == b) f,
      ];
      final deaths = inBand.where((f) => f.cause == cause).length;
      if (deaths < minDeaths) continue;
      final ranked = <(TowerRecapChoice, double, double, int, int)>[];
      for (final choice in TowerRecapChoice.values) {
        final yes = inBand.where((f) => f.had.contains(choice)).toList();
        final no = inBand.where((f) => !f.had.contains(choice)).toList();
        if (yes.length < minFights || no.length < minFights) continue;
        double rate(List<_Fight> l) =>
            l.where((f) => f.cause == cause).length / l.length;
        final rYes = rate(yes), rNo = rate(no);
        // A choice counts when it lowers the rate by a tenth at least, and
        // by 0.1 point.
        if (rNo - rYes >= 0.001 && rYes <= 0.9 * rNo) {
          ranked.add((choice, rYes, rNo, yes.length, no.length));
        }
      }
      ranked.sort((x, y) => (y.$3 - y.$2).compareTo(x.$3 - x.$2));
      stats['${cause.name}/$b'] = {
        'fights': inBand.length,
        'deaths': deaths,
        'ranked': [
          for (final r in ranked)
            {
              'choice': r.$1.name,
              'with': r.$2,
              'without': r.$3,
              'nWith': r.$4,
              'nWithout': r.$5,
            },
        ],
      };
      if (ranked.isNotEmpty) {
        (table[cause] ??= {})[b] = [for (final r in ranked.take(3)) r.$1];
      }
    }
  }
  if (statsOut != null) {
    File(statsOut)
      ..createSync(recursive: true)
      ..writeAsStringSync(
        const JsonEncoder.withIndent(' ').convert({
          'seeds': count,
          'fights': fights.length,
          'medians': medians,
          'deathsByCalling': deathsByCalling,
          'cells': stats,
        }),
      );
  }
  String pct(double x) => (100 * x).toStringAsFixed(1);
  final b = StringBuffer()
    ..writeln(
      '// GENERATED by test/tower_recap_test.dart (TOWER_RECAP_OUT): '
      'do not edit by hand.',
    )
    ..writeln('//')
    ..writeln(
      '// The death recap\'s hint table (tower_recap.dart): the bot '
      'over $count seeds',
    )
    ..writeln(
      '// with no unlocks and with every one (rules $towerRulesLive, '
      'the live pouches, Heat 0),',
    )
    ..writeln(
      '// ${fights.length} fights. For each cause and floor band, the '
      'choices whose',
    )
    ..writeln(
      '// presence most lowers the death rate by that cause per fight '
      'in the band',
    )
    ..writeln(
      '// (at least $minFights fights with and without, $minDeaths '
      'deaths in the cell; lower by a',
    )
    ..writeln(
      '// tenth and by 0.1 point at least), best first: death rate '
      'with / without.',
    )
    ..writeln("import 'tower_recap.dart';")
    ..writeln()
    ..writeln('/// The gear score\'s median by floor band (towerRecapBandOf).')
    ..writeln('const List<int> towerRecapGearMedians = ${jsonEncode(medians)};')
    ..writeln()
    ..writeln('/// The choices to hint, by cause and band, best first.')
    ..writeln(
      'const Map<TowerDeathCause, Map<int, List<TowerRecapChoice>>> '
      'towerRecapHints = {',
    );
  for (final MapEntry(key: cause, value: rows) in table.entries) {
    b.writeln('  TowerDeathCause.${cause.name}: {');
    for (final MapEntry(key: band, value: row) in rows.entries) {
      final cell = stats['${cause.name}/$band'] as Map<String, dynamic>;
      final notes = [
        for (final r in (cell['ranked'] as List).take(3))
          '${r['choice']} ${pct(r['with'] as double)}/'
              '${pct(r['without'] as double)}%',
      ].join(', ');
      b
        ..writeln('    // Floors ${band * 5 + 1}-${band * 5 + 5}: $notes.')
        ..writeln(
          '    $band: [${[for (final c in row) 'TowerRecapChoice.${c.name}'].join(', ')}],',
        );
    }
    b.writeln('  },');
  }
  b.writeln('};');
  File(out).writeAsStringSync(b.toString());
}
