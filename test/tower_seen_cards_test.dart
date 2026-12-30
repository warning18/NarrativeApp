// The "New" stamp's record (tower_seen_cards.dart; the user's ask of 30
// December 2026, display only): which cards can be new, the record across
// climbs, a save from before seeded once, an offer marked as it is left,
// and the draws untouched by it.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_seen_cards.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  const gear = TowerReward(TowerRewardKind.gear, id: 'cloak_frostward');
  const skill = TowerReward(TowerRewardKind.skill, id: 'second_wind');

  test('which cards can be new: dice, skills, spells, gear, rare, fuse', () {
    expect(towerCardKey(gear), 'gear:cloak_frostward');
    expect(
        towerCardKey(const TowerReward(TowerRewardKind.die, id: 'x')), 'die:x');
    for (final kind in [
      TowerRewardKind.rankUp,
      TowerRewardKind.purse,
      TowerRewardKind.gamble,
      TowerRewardKind.statPick,
      TowerRewardKind.bundle,
      TowerRewardKind.clanOath,
    ]) {
      final card = TowerReward(kind, id: 'anything', amount: 3);
      expect(towerCardKey(card), isNull, reason: kind.name);
      expect(const TowerProgress().cardIsNew(card), isFalse, reason: kind.name);
    }
  });

  test('a card is new until shown; the record keeps it', () {
    const fresh = TowerProgress();
    expect(fresh.cardIsNew(gear), isTrue);
    final seen = fresh.withCardsSeen(towerCardKeys([gear]));
    expect(seen.cardIsNew(gear), isFalse);
    expect(seen.cardIsNew(skill), isTrue);
    expect(
        identical(seen.withCardsSeen(['gear:cloak_frostward']), seen), isTrue);
    final again = TowerProgress.fromJson(
        jsonDecode(jsonEncode(seen.toJson())) as Map<String, dynamic>);
    expect(again.seenCards, {'gear:cloak_frostward'});
  });

  test('a save from before is seeded once, from what it proves', () {
    final climb = towerStart(
        seed: 3, raceId: 'human', professionId: 'warrior', data: data);
    final ended = climb.copyWith(taken: {1: skill, 2: gear});
    final old = {
      'marks': 4,
      'unlocked': ['flame_die', 'shield_t5', 'crows'],
      'lastClimb': ended.toJson(),
    };
    final read = TowerProgress.fromJson(old);
    expect(read.seenCards, {
      'die:flame_die',
      'gear:shield_t5',
      'skill:second_wind',
      'gear:cloak_frostward',
    });
    // Written back, read again: not seeded a second time (nothing added,
    // nothing lost), and a record emptied stays empty.
    final back = TowerProgress.fromJson(
        jsonDecode(jsonEncode(read.toJson())) as Map<String, dynamic>);
    expect(back.seenCards, read.seenCards);
    final empty = TowerProgress.fromJson({...old, 'seenCards': <String>[]});
    expect(empty.seenCards, isEmpty);
  });

  test('a run ending records its cards taken and its last table', () {
    final climb =
        towerStart(seed: 5, raceId: 'human', professionId: 'mage', data: data);
    final over = climb
        .copyWith(status: TowerStatus.dead, taken: {1: skill}, offer: [gear]);
    final after = const TowerProgress().afterRun(over);
    expect(after.seenCards,
        containsAll(['skill:second_wind', 'gear:cloak_frostward']));
  });

  test('the record changes no draw: the same seed deals the same climb', () {
    final everything = TowerProgress(seenCards: {
      for (final d in data.dice.keys) 'die:$d',
      for (final s in data.skills.keys) 'skill:$s',
      for (final i in data.items.keys) 'gear:$i',
    });
    for (final seed in [1, 2, 3]) {
      String climb(TowerProgress p) => jsonEncode(playTowerRun(
              seed: seed,
              data: data,
              progress: p,
              events: towerEventsLive,
              rules: towerRulesLive)
          .toJson());
      expect(climb(everything), climb(const TowerProgress()),
          reason: 'seed $seed');
    }
  });

  test('the app: an offer stays new on the table, is shown once left',
      () async {
    final climb = towerStart(
        seed: 9, raceId: 'human', professionId: 'warrior', data: data);
    final choosing =
        climb.copyWith(status: TowerStatus.choosing, offer: [gear, skill]);
    SharedPreferences.setMockInitialValues(
        {towerRunPrefsKey: jsonEncode(choosing.toJson())});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final tower = container.read(towerProvider.notifier);
    while (container.read(towerProvider).value?.run == null) {
      await Future<void>.delayed(Duration.zero);
    }
    TowerProgress progress() => container.read(towerProvider).value!.progress;
    expect(progress().cardIsNew(gear), isTrue);
    // A move that leaves the table as it is: still new.
    await tower.setRun(choosing.copyWith(health: choosing.health - 1));
    expect(progress().cardIsNew(gear), isTrue);
    // The table left: both shown, and saved.
    await tower.setRun(choosing.copyWith(
        status: TowerStatus.climbing, offer: const [], taken: {1: skill}));
    expect(progress().cardIsNew(gear), isFalse);
    expect(progress().cardIsNew(skill), isFalse);
    final saved = TowerProgress.fromJson(jsonDecode(
        (await SharedPreferences.getInstance())
            .getString(towerMarksPrefsKey)!) as Map<String, dynamic>);
    expect(saved.seenCards,
        containsAll(['gear:cloak_frostward', 'skill:second_wind']));
    // A stall's goods shown: not new in the next loot.
    const die = TowerReward(TowerRewardKind.die, id: 'flame_die');
    expect(progress().cardIsNew(die), isTrue);
    await tower.cardsShown([die]);
    expect(progress().cardIsNew(die), isFalse);
  });
}
