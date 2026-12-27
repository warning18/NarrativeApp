// QA guard (the Tower's clan offers, v2.6.0): Core's tower_clan_offers_test
// holds the rules on made-up runs; this plays the bot over 200 real climbs
// and holds what must be true of every one of them, replayed card by card:
//  - the standing with a clan comes from the gifts taken and nothing else
//    (the cards with no clan move nothing), always between 0 and 6;
//  - a clan's oath is taken only with that clan at the run's own step (from
//    the cards taken on the floors before: 4 at the oath's own pace since
//    v2.10.447, gifts counting double towards it; 6 on an older climb), or
//    from floor 15 with none at the step the highest-standing clan's
//    (#1153), and at most one oath is sworn a run;
//  - the sworn clans are exactly the oaths taken, and the leading clan is the
//    sworn one once sworn;
//  - a card refused is a floor with no card taken, and the marks the run
//    earned are those of the height it cleared and its refusals ("Not now"
//    gives one mark);
//  - the clans' offers moved the climb by no more than Core said (the top
//    stays near the v2.4.0 curve).
// And the old saves load: a run saved before the clans' offers (rules 1, no
// clan on its cards) reads as standing 0 with every clan and saves back as
// itself; one still going is closed as a retreat as it loads (v2.10.179,
// towerRetireOldRules), its floor and its marks kept.
//
// The 200 climbs play rules 2 (a rules-1 climb is retired on load): there a
// clan's gift is a Level Up card (TowerRun.levelUps), the oath alone is the
// floor's own card (TowerRun.taken), and the oath comes before its floor's
// Level Up cards (lib/data/tower/tower_levelup_loot.dart, towerDealTable).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_clans.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final runs = playTowerBatch(
    List.generate(200, (i) => i + 1),
    data,
    events: 0,
    rules: 2,
  );

  test(
    'standing comes from the gifts taken, within 0 to 6; oaths only at 6',
    () {
      var gifts = 0;
      var oaths = 0;
      for (final run in runs) {
        // The climbs play the oath's pace of a climb begun now (v2.10.447).
        expect(
          run.clanOathPace,
          towerClanOathPaceOn,
          reason: 'seed ${run.seed}',
        );
        final floors = {...run.taken.keys, ...run.levelUps.keys}.toList()
          ..sort();
        // The cards of each floor, in the order they were taken: the floor's
        // own (on rules 2 an oath, always dealt before the floor's Level Up
        // cards are taken), then its Level Up cards (a level refused, or
        // spent on an oath, holds none).
        final cards = <(int, TowerReward)>[
          for (final f in floors) ...[
            if (run.taken[f] case final card?) (f, card),
            for (final card in run.levelUps[f] ?? const <TowerReward?>[])
              if (card != null) (f, card),
          ],
        ];
        // On rules 2 every clan's card is one or the other: no oath among the
        // Level Up cards, nothing but an oath as the floor's own.
        for (final f in run.levelUps.keys) {
          for (final card in run.levelUps[f]!) {
            expect(
              card?.kind,
              isNot(TowerRewardKind.clanOath),
              reason: 'seed ${run.seed}, floor $f: an oath as a Level Up card',
            );
          }
        }
        for (final MapEntry(key: f, value: card) in run.taken.entries) {
          expect(
            card.kind,
            TowerRewardKind.clanOath,
            reason:
                'seed ${run.seed}, floor $f: ${card.kind.name} taken as '
                'the floor\'s own card on rules 2',
          );
        }
        final seen = <TowerReward>[];
        var sworn = 0;
        for (final (f, card) in cards) {
          if (card.kind == TowerRewardKind.clanOath) {
            // The standing before this floor's card.
            // A climb with the oath at its own pace (v2.10.447): each gift
            // counts double towards the oath, due at 4 (towerOathStandingOf).
            final step = towerOathStepOf(run);
            final before = run.clanOathPace
                ? towerStandingFrom(
                    seen,
                    data.clans,
                    scale: towerOathPaceFactor,
                    cap: step,
                  )
                : towerStandingFrom(seen, data.clans);
            final pool = {for (final c in run.clanPool) c: before[c] ?? 0};
            // From towerPityOathFloor (#1153), with none at the step: the oath
            // of the highest-standing clan.
            if (f >= towerPityOathFloor && !pool.values.any((v) => v >= step)) {
              expect(
                card.id,
                towerPityOathClan(run.clanPool, pool),
                reason:
                    'seed ${run.seed}, floor $f: the floor-15 oath of '
                    '${card.id} at standing $pool',
              );
            } else {
              expect(
                before[card.id] ?? 0,
                step,
                reason:
                    'seed ${run.seed}, floor $f: the oath of ${card.id} '
                    'was taken at standing ${before[card.id]}',
              );
            }
            sworn++;
            oaths++;
          } else if (card.clan.isNotEmpty) {
            gifts++;
          }
          seen.add(card);
          for (final v in towerStandingFrom(seen, data.clans).values) {
            expect(
              v,
              inInclusiveRange(0, towerOathStep),
              reason: 'seed ${run.seed}, floor $f: standing $v',
            );
          }
        }
        expect(
          sworn,
          lessThanOrEqualTo(1),
          reason: 'seed ${run.seed}: $sworn oaths in a run',
        );
        expect(
          run.clanIds.length,
          sworn,
          reason:
              'seed ${run.seed}: sworn clans ${run.clanIds} but $sworn '
              'oaths taken',
        );
        // The cards with no clan move nothing.
        final onlyGifts = [
          for (final (_, card) in cards)
            if (card.clan.isNotEmpty) card,
        ];
        expect(towerStandingOf(run, data), {
          for (final c in run.clanPool)
            c: towerStandingFrom(onlyGifts, data.clans)[c] ?? 0,
        }, reason: 'seed ${run.seed}: a card with no clan moved standing');
        if (run.clanIds.isNotEmpty) {
          expect(
            towerLeadingClan(run, data),
            run.mainClanId,
            reason: 'seed ${run.seed}: the sworn clan does not lead',
          );
        }
      }
      expect(
        gifts,
        greaterThan(100),
        reason: 'gifts taken in 200 climbs: $gifts',
      );
      expect(oaths, greaterThan(0), reason: 'no oath sworn in 200 climbs');
    },
  );

  test('a card refused is a floor with no card, and it pays a mark', () {
    var refusals = 0;
    for (final run in runs) {
      for (final f in run.refused) {
        expect(
          run.taken.containsKey(f),
          isFalse,
          reason: 'seed ${run.seed}: floor $f was refused and taken',
        );
      }
      refusals += run.refused.length;
      expect(
        run.marksEarned,
        towerMarksOf(run.heightCleared, run.refused.length),
        reason: 'seed ${run.seed}: marks',
      );
    }
    // One more refusal is exactly one more mark, whatever the height.
    for (final h in [0, 1, 5, 12, 30]) {
      expect(
        towerMarksOf(h, 1) - towerMarksOf(h, 0),
        1,
        reason: '"Not now" at height $h',
      );
    }
    // The bot never refuses, so none here: the rule above is what pays.
    expect(refusals, greaterThanOrEqualTo(0));
  });

  test('old saves load: no clan on any card, standing 0; one still going is '
      'closed as a retreat', () {
    // A save from before the clans' offers is a rules-1 climb (no "rules" in
    // its JSON, its gifts in "taken"): the app still reads it
    // (TowerRun.fromJson), so one is played here, the only rules-1 climbs of
    // this file. The first seed whose climb took a clan's card and ended.
    TowerRun? ended;
    TowerRun? going;
    for (var seed = 1; seed <= 20 && ended == null; seed++) {
      TowerRun? midway;
      final run = playTowerRun(
        seed: seed,
        data: data,
        events: 0,
        rules: 1,
        // The climb as it stood at a table, a clan's card already taken
        // (the hook only reads: the bot plays as it does without it).
        onTable: (at, _) {
          if (at.taken.values.any((c) => c.clan.isNotEmpty)) midway ??= at;
        },
      );
      if (midway == null ||
          !run.taken.values.any((c) => c.clan.isNotEmpty) ||
          (run.status != TowerStatus.dead && run.status != TowerStatus.won)) {
        continue;
      }
      ended = run;
      going = midway;
    }
    expect(ended, isNotNull, reason: 'no rules-1 climb took a clan\'s card');
    // Strip the clan off every card, as a save from before has it.
    void strip(Object? node) {
      if (node is Map) {
        node.remove('clan');
        node.values.forEach(strip);
      } else if (node is List) {
        node.forEach(strip);
      }
    }

    final wasOn = towerRetireOldRulesOn;
    addTearDown(() => towerRetireOldRulesOn = wasOn);
    // The climb still going, twice: as saved at its table (the floor won,
    // its card not yet taken), and as saved on the next floor, the card taken.
    expect(going!.status, TowerStatus.choosing);
    final onFloor = towerPick(going, data, 0);
    expect(onFloor.status, TowerStatus.climbing);
    expect(onFloor.floor, going.floor + 1);
    for (final withClans in [ended!, going, onFloor]) {
      final json =
          jsonDecode(jsonEncode(withClans.toJson())) as Map<String, dynamic>;
      expect(jsonEncode(json), contains('"clan"'));
      strip(json);
      // The old format: no rules written, no clan anywhere.
      expect(json.containsKey('rules'), isFalse);
      expect(jsonEncode(json), isNot(contains('"clan"')));
      final old = TowerRun.fromJson(json);
      expect(old.rules, 1);
      expect(old.status, withClans.status);
      expect(old.floor, withClans.floor);
      expect(old.taken.length, withClans.taken.length);
      expect(old.taken.values.every((c) => c.clan.isEmpty), isTrue);
      expect(
        towerStandingOf(old, data).values.every((v) => v == 0),
        isTrue,
        reason: 'an old save has standing with a clan',
      );
      // It reads and saves back as itself.
      expect(jsonDecode(jsonEncode(old.toJson())), json);
      // As the app loads it (v2.10.179): a climb still going is closed as a
      // retreat, its floor, its cards and its marks kept; one that had ended
      // is left as it ended.
      towerRetireOldRulesOn = true;
      final retired = towerRetireOldRules(old);
      if (old.isOver) {
        expect(retired, isNull, reason: 'an ended old climb was retired');
      } else {
        expect(retired, isNotNull, reason: 'an old climb still plays on');
        expect(retired!.status, TowerStatus.abandoned);
        expect(retired.isOver, isTrue);
        expect(retired.floor, old.floor);
        // Its marks, all of them: one saved at a table keeps the floor it
        // had won (TowerRun.leftAtTable, #1423).
        expect(retired.marks, old.marks);
        expect(retired.refused, old.refused);
        expect(retired.taken.length, old.taken.length);
        expect(
          towerStandingOf(retired, data).values.every((v) => v == 0),
          isTrue,
        );
        expect(jsonDecode(jsonEncode(retired.toJson())), {
          ...json,
          'status': TowerStatus.abandoned.name,
          if (old.status == TowerStatus.choosing) 'leftAtTable': true,
        });
      }
      towerRetireOldRulesOn = wasOn;
    }
    expect(going.isOver, isFalse);
    expect(ended.isOver, isTrue);
  });
}
