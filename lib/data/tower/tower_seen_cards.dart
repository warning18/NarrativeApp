// The "New" stamp's record (the user's ask of 30 December 2026, display
// only): the loot cards the player was ever shown, across every climb,
// descent and character (TowerProgress.seenCards). A card is new while its
// key isn't there; an offer's cards join it when the player leaves that
// offer (TowerNotifier.setRun), the hero's starting kit as a climb begins,
// shop and merchant goods as they are shown (TowerNotifier.cardsShown).
// Nothing here draws, weighs or changes a number: the same seed deals the
// same cards with the record or without it.
//
// Stamped: dice, skills, spells, gear, rare cards and fuse cards. Never
// stamped (the manager's call): rank-ups, purses, the gamble and stat-pick
// cards, supply bundles and the clan's oath card.

import 'tower_rewards.dart' show TowerReward;
import 'tower_run.dart';
import 'tower_tables.dart';

/// The kinds of card the "New" stamp can mark.
const Set<TowerRewardKind> towerStampedKinds = {
  TowerRewardKind.die,
  TowerRewardKind.skill,
  TowerRewardKind.spell,
  TowerRewardKind.gear,
  TowerRewardKind.rare,
  TowerRewardKind.fuse,
  TowerRewardKind.goblin,
};

/// [card]'s key in the record ("kind:id"), null for a card never stamped.
String? towerCardKey(TowerReward card) =>
    towerStampedKinds.contains(card.kind) && card.id.isNotEmpty
        ? '${card.kind.name}:${card.id}'
        : null;

/// The keys of [cards] that can be stamped.
Set<String> towerCardKeys(Iterable<TowerReward> cards) => {
      for (final c in cards)
        if (towerCardKey(c) case final key?) key,
    };

/// The key of a shop unlock (the Ash Marks shop): its start die or its
/// start item; null for a clan or a calling.
String? towerUnlockCardKey(TowerUnlock unlock) => switch (unlock.kind) {
      TowerUnlockKind.startDie => 'die:${unlock.value}',
      TowerUnlockKind.startItem => 'gear:${unlock.value}',
      _ => null,
    };

/// The keys of a hero's kit: [dice], [skills], [spells] and [gear] ids.
Set<String> towerKitCardKeys({
  Iterable<String> dice = const [],
  Iterable<String> skills = const [],
  Iterable<String> spells = const [],
  Iterable<String> gear = const [],
}) =>
    {
      for (final d in dice) 'die:$d',
      for (final s in skills) 'skill:$s',
      for (final s in spells) 'spell:$s',
      for (final g in gear) 'gear:$g',
    };

/// What [run] proves the player was shown: the cards it took and the one on
/// its table now (an old save's seed, and a run as it ends).
Set<String> towerRunCardKeys(TowerRun run) =>
    towerCardKeys([...run.taken.values, ...run.offer]);

/// What a save from before the record proves the player had: the shop's
/// dice and items bought ([unlocked]) and [lastClimb]'s cards taken. Cards
/// seen and passed over, and other climbs' cards, can't be known: they will
/// read as new once more.
Set<String> towerSeenSeed(Set<String> unlocked, TowerRun? lastClimb) => {
      for (final u in towerUnlocks)
        if (unlocked.contains(u.id))
          if (towerUnlockCardKey(u) case final key?) key,
      if (lastClimb != null) ...towerCardKeys(lastClimb.taken.values),
    };
