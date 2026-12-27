// The floor-arrival pop-in's rows (tower_floor_effects.dart; UX's
// docs/proposals/tower-floor-arrival.md, the user's go of 4 December 2026):
// one ordered list of what a floor does to its fight, each row's words in
// the string table, empty on a plain floor.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  test('every row names its floor\'s traits, in order, with its words', () {
    final kinds = <TowerFloorEffectKind>{};
    var plain = 0;
    for (var seed = 1; seed <= 12; seed++) {
      for (final heat in [0, 5]) {
        final run = towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          heat: heat,
          // The Heat 5 climbs on rules 21, whose floors 2 and 3 are a
          // forced ambush (none from rules 22).
          rules: heat == 0 ? towerRulesLive : 21,
          data: data,
        );
        for (var f = 1; f <= towerTop; f++) {
          final at = run.copyWith(floor: f);
          final floor = towerFloorOf(at, data);
          final effects = towerFloorEffectsOf(at, data);
          if (effects.isEmpty) plain++;
          kinds.addAll(effects.map((e) => e.kind));
          bool has(TowerFloorEffectKind k) => effects.any((e) => e.kind == k);
          expect(
            has(TowerFloorEffectKind.boss),
            floor.kind == TowerFloorKind.boss,
          );
          expect(
            has(TowerFloorEffectKind.warden),
            floor.kind == TowerFloorKind.warden,
          );
          expect(has(TowerFloorEffectKind.ambush), floor.ambush);
          expect(
            has(TowerFloorEffectKind.elite),
            floor.elite || floor.elitePack,
          );
          expect(
            effects.where((e) => e.kind == TowerFloorEffectKind.affix),
            hasLength(floor.affixes.length),
          );
          expect(
            has(TowerFloorEffectKind.storm),
            towerFightWeatherOf(at, floor)?.stormCertain ?? false,
          );
          expect(
            effects.where((e) => e.kind == TowerFloorEffectKind.heat),
            hasLength(heat),
          );
          // In the pop-in's order: the kinds never go back.
          final order = [for (final e in effects) e.kind.index];
          expect(order, [...order]..sort(), reason: 'seed $seed floor $f');
          for (final e in effects) {
            for (final key in [e.nameKey, e.lineKey]) {
              expect(hasStringKey(key), isTrue, reason: key);
              expect(trFor(AppLanguage.fr, key), isNot(key), reason: key);
            }
          }
        }
      }
    }
    expect(plain, greaterThan(0), reason: 'a plain floor gets the banner');
    expect(
      kinds,
      containsAll([
        TowerFloorEffectKind.boss,
        TowerFloorEffectKind.warden,
        TowerFloorEffectKind.ambush,
        TowerFloorEffectKind.elite,
        TowerFloorEffectKind.weather,
        TowerFloorEffectKind.heat,
      ]),
    );
  });

  test('the boss row fills its floor', () {
    final run = towerStart(
      seed: 2,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    ).copyWith(floor: 10);
    final boss = towerFloorEffectsOf(run, data).first;
    expect(boss.kind, TowerFloorEffectKind.boss);
    expect(boss.args, {'n': '10'});
    expect(boss.lineKey, 'tower_boss_line_10');
  });
}
