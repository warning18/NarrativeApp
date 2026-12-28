// QA: a loot pack holds what it says (#1978). On floor 28 a Carver's Gear
// pack opened empty, and late in a climb others held fewer cards than their
// line. Beside Core's tower_gear_pack_full_test.dart (the counts on the bot's
// own path), this one holds the fix to three more things: the line read by
// the player is the number dealt, a pack that was already full is dealt
// exactly as before, and a gold seal still means Gold inside.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart'
    show towerLootCardsOf;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show TowerRewardKind;
import 'package:narrative_data_app/screens/tower/tower_packet.dart'
    show towerPacketIsBetter;

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  tearDown(() => towerGearPouchFallback = TowerGearFallback.up);

  List<String> gearIn(TowerRun run, int index, TowerGearFallback from) {
    towerGearPouchFallback = from;
    final offer = towerOpenPouch(run, data, index).offer;
    towerGearPouchFallback = TowerGearFallback.up;
    return [
      for (final c in offer)
        if (c.kind == TowerRewardKind.gear) c.id,
    ];
  }

  for (final descent in [false, true]) {
    test('the packs of the ${descent ? 'Descent' : 'Tower'}', () {
      final wrong = <String>[];
      var filled = 0, same = 0, sealed = 0;
      for (var seed = 1001; seed <= 1100; seed++) {
        playTowerRun(
            seed: seed,
            data: data,
            descent: descent,
            progress: towerAllUnlocked,
            pouchChoice: (run, packs, bot) {
              for (var i = 0; i < packs.length; i++) {
                final p = packs[i];
                final want = switch (p.kind) {
                  // As the line under the pack counts them.
                  TowerPouchKind.gear => towerLootCardsOf(run) -
                      towerGearPouchFewerOf(run.professionId),
                  TowerPouchKind.supplies => 1,
                  TowerPouchKind.purse => 2,
                  _ => -1,
                };
                if (want < 0) continue;
                final at = 'seed $seed ${run.professionId} floor ${run.floor} '
                    '${p.kind.name}';
                final now = gearIn(run, i, TowerGearFallback.up);
                final before = gearIn(run, i, TowerGearFallback.none);
                if (now.length != want) {
                  wrong.add('$at: ${now.length} of $want');
                }
                if (before.length == want) {
                  same++;
                  if (now.join(' ') != before.join(' ')) {
                    wrong.add('$at: a full pack dealt otherwise');
                  }
                } else {
                  filled++;
                }
                // The Supplies' seal speaks for the potions: a Carver's piece in
                // them is dealt a tier under.
                if (towerPacketIsBetter(run, p) &&
                    p.kind != TowerPouchKind.supplies) {
                  sealed++;
                  final best = [
                    for (final c in now)
                      (data.items[c] as Map)['rarity']?.toString() ?? ''
                  ];
                  if (best.every((r) => r == 'Common' || r.isEmpty)) {
                    wrong.add('$at: sealed, only common gear');
                  }
                }
              }
              return bot;
            });
      }
      expect(wrong, isEmpty,
          reason: '${wrong.length}: ${wrong.take(8).join('; ')}');
      expect(filled, greaterThan(0), reason: 'the late packs are reached');
      expect(same, greaterThan(300));
      if (descent) expect(sealed, greaterThan(100));
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}
