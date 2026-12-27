// Rules 22 (v2.10.335, the user's calls of 12 December 2026): no ambush on
// floors 1 to 3, and a rival only from floor 4 and for a reason (a clan
// antagonised this climb or the last, or the same foe slain
// towerHunterKills times across climbs).

import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/data/tower/tower_calm_first.dart';
import 'package:narrative_data_app/data/tower/tower_clans.dart';
import 'package:narrative_data_app/data/tower/tower_grudges.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun start(int seed, {int rules = towerRulesLive}) => towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        rules: rules,
        data: data,
      ).copyWith(calmFirst: true);

  group('ambushes', () {
    test('rules 22: none forced, none rolled on floors 1 to 3', () {
      expect(towerRulesLive, 33);
      for (var f = 1; f <= 3; f++) {
        final run = start(5).copyWith(floor: f);
        expect(towerFloorOf(run, data).ambush, isFalse, reason: 'floor $f');
        expect(towerAmbushFloor(run), isFalse, reason: 'floor $f');
        expect(towerStraightAmbush(run), isFalse, reason: 'floor $f');
        expect(towerAmbushRollOf(run.rules, f), isFalse);
      }
      // From floor 4 an ambush may be rolled, at the old rate.
      expect(towerAmbushRollOf(22, 4), isTrue);
    });

    test(
        'rules 21 keeps floors 2 and 3; floor 1 (the calm fight) is never '
        'shown as one', () {
      final old = start(5, rules: 21);
      expect(towerAmbushFloor(old.copyWith(floor: 1)), isFalse);
      expect(towerAmbushFloor(old.copyWith(floor: 2)), isTrue);
      expect(towerAmbushFloor(old.copyWith(floor: 3)), isTrue);
      expect(towerAmbushRollOf(21, 2), isTrue);
    });

    test('the roll leaves Ambush out when asked, nothing else', () {
      for (var s = 0; s < 400; s++) {
        final c = rollBattlefieldCondition(
          enemyCount: 3,
          random: _Fixed(s),
          ambush: false,
        );
        expect(c, isNot(BattlefieldCondition.ambush));
      }
    });
  });

  test('the merchant by the fire more often (.15 of the draw, was .05)', () {
    expect(towerMerchantShareOf(22), .15);
    expect(towerMerchantShareOf(21), .05);
  });

  test('the reasons\' words (Narrative\'s), in English and French', () {
    for (final key in [
      'tower_rival_reason_clan',
      'tower_rival_reason_hunter',
    ]) {
      expect(hasStringKey(key), isTrue, reason: key);
      expect(trFor(AppLanguage.fr, key), isNot(key), reason: key);
    }
  });

  group('rivals with a reason', () {
    test('none without a reason, none below floor 4', () {
      final run = start(9).copyWith(floor: 6);
      expect(towerRivalReasonOf(run), isNull);
      expect(towerRivalHolds(run), isFalse);
      final hunted = run.copyWith(pastKills: {'goblin': towerHunterKills});
      expect(towerRivalHolds(hunted), isTrue);
      expect(towerRivalHolds(hunted.copyWith(floor: 3)), isFalse);
      // A climb on rules 21 keeps its rivals as drawn.
      expect(towerRivalHolds(start(9, rules: 21).copyWith(floor: 2)), isTrue);
    });

    test(
      'a hunter: the same foe slain 10 times, this climb\'s kills counted',
      () {
        final run = start(9).copyWith(floor: 8, pastKills: {'wolf': 7});
        expect(towerRivalReasonOf(run), isNull);
        final more = towerNoteSlain(run, ['wolf', 'wolf', 'wolf', 'bat']);
        expect(more.slain, {'wolf': 3, 'bat': 1});
        expect(
          towerRivalReasonOf(more),
          const TowerRivalReason(TowerRivalReasonKind.hunter, 'wolf'),
        );
      },
    );

    test(
        'a clan: 2 standing lost to its rivals\' gifts, this climb or the '
        'last', () {
      // A clan and one of its rivals (a gift to the rival costs it).
      String? clan, rival;
      for (final a in towerClans) {
        for (final MapEntry(:key, :value) in towerClanRipple(
          a,
          data.clans,
        ).entries) {
          if (value < 0 && key.isNotEmpty) {
            clan = key;
            rival = a;
            break;
          }
        }
        if (clan != null) break;
      }
      expect(clan, isNotNull);
      final gift = TowerReward(TowerRewardKind.skill, clan: rival!);
      final one = start(9).copyWith(floor: 6, taken: {2: gift});
      final two = one.copyWith(taken: {2: gift, 4: gift});
      final lost = -towerClanRipple(rival, data.clans)[clan]!;
      expect(
        towerAntagonisedOf(one, data.clans).contains(clan),
        lost >= towerAntagonisedStanding,
      );
      expect(towerAntagonisedOf(two, data.clans), contains(clan));
      final noted = towerNoteAntagonised(two, data.clans);
      expect(towerRivalReasonOf(noted)?.kind, TowerRivalReasonKind.clan);
      expect(noted.antagonised, contains(clan));
      // The last climb's grudge carries into the next.
      final ended = noted.copyWith(status: TowerStatus.dead);
      final progress = const TowerProgress().afterRun(ended);
      expect(progress.lastAntagonised, contains(clan));
      final next = towerWithPast(start(10).copyWith(floor: 5), progress);
      expect(next.pastAntagonised, contains(clan));
      expect(towerRivalReasonOf(next)?.kind, TowerRivalReasonKind.clan);
    });

    test('kills and grudges are saved with the record and the climb', () {
      final ended = start(9).copyWith(
        status: TowerStatus.dead,
        slain: {'wolf': 4},
        antagonised: {'crows'},
      );
      final progress = const TowerProgress(kills: {'wolf': 6}).afterRun(ended);
      expect(progress.kills, {'wolf': 10});
      final back = TowerProgress.fromJson(
        jsonDecode(jsonEncode(progress.toJson())) as Map<String, dynamic>,
      );
      expect(back.kills, {'wolf': 10});
      expect(back.lastAntagonised, {'crows'});
      final run = towerWithPast(start(11), back);
      final again = TowerRun.fromJson(
        jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
      );
      expect(again.pastKills, {'wolf': 10});
      expect(again.pastAntagonised, {'crows'});
    });

    test('a fight won counts its foes', () {
      final run = start(3).copyWith(floor: 4);
      final foes = towerFloorOf(run, data).enemyIds;
      final after = towerAfterFight(run, data, won: true, healthLeft: 10);
      for (final id in foes.toSet()) {
        expect(after.slain[id], foes.where((e) => e == id).length);
      }
    });
  });
}

/// A Random whose doubles walk the unit interval (every condition drawn).
class _Fixed implements Random {
  _Fixed(this.seed);
  final int seed;
  var _n = 0;
  @override
  double nextDouble() => ((seed * 7 + _n++ * 13) % 100) / 100 * 0.2;
  @override
  int nextInt(int max) => (seed + _n++) % max;
  @override
  bool nextBool() => (seed + _n++).isEven;
}
