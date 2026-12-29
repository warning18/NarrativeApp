// The Green Descent's stops (Descent PR 5, docs/proposals/descent-rules.md
// §4): the nodes that are not fights. A run standing on one waits for its
// choice ([descentStopPending], [descentStopOf]) instead of a fight, and
// [descentChooseStop] plays it:
// - rest: heal, or train (+1 to the calling's stat, as a stat card);
// - treasure: the node's spoils and card table, with no fight;
// - shop: the Tower's merchant, open on the landing below;
// - event: one of the ten events (Narrative's text,
//   docs/proposals/descent-events.md), drawn for the node; each choice
//   moves on, turns the node into its fight, switches to another branch of
//   the depth, or drops the hero one depth (a forced, seeded way down).
// What each stop gave is kept by depth in TowerRun.descentStops, so a
// resumed run rebuilds it and the screen reads its result back.

import 'dart:math';

import 'descent_map.dart';
import 'tower_descent.dart';
import 'tower_coins.dart' show towerBagCapOf;
import 'tower_events.dart'
    show
        towerCheckModifierOf,
        towerLeaveStore,
        towerOpenStore,
        towerSetbackDcOf,
        towerStoreKindOf;
import 'tower_floors.dart';
import 'tower_hero.dart';
import 'tower_rare_cards.dart' show towerOverflowCoinsOf, towerOverflowHealOf;
import 'tower_rewards.dart';
import 'tower_rules4.dart' show towerHexMark;
import 'tower_memory.dart';
import 'tower_run.dart';
import 'tower_tables.dart';

/// What a stop node is.
enum DescentStopKind { event, rest, shop, treasure }

/// The ten events (docs/proposals/descent-events.md), in its order.
enum DescentEvent {
  lostPath,
  collapse,
  inscription,
  figFruit,
  bridge,
  den,
  camp,
  pool,
  seed,
  diary,
}

/// An event's id and its strings' stem (`descent_<id>_title`, `_scene`,
/// `_choice_<n>`, `_result_<n>`, or `_pass_<n>` / `_fail_<n>` for a check).
String descentEventId(DescentEvent e) => switch (e) {
      DescentEvent.lostPath => 'lost_path',
      DescentEvent.collapse => 'collapse',
      DescentEvent.inscription => 'inscription',
      DescentEvent.figFruit => 'fig_fruit',
      DescentEvent.bridge => 'bridge',
      DescentEvent.den => 'den',
      DescentEvent.camp => 'camp',
      DescentEvent.pool => 'pool',
      DescentEvent.seed => 'seed',
      DescentEvent.diary => 'diary',
    };

/// The ability an event's choice checks (a d20 plus its modifier against
/// the depth's DC, towerSetbackDcOf), or null: no check.
String? descentCheckOf(DescentEvent e, int option) => switch ((e, option)) {
      (DescentEvent.collapse, 0) => 'dexterity',
      (DescentEvent.inscription, 0) => 'intelligence',
      (DescentEvent.bridge, 0) => 'dexterity',
      _ => null,
    };

/// How many choices an event offers.
int descentOptionCountOf(DescentEvent e) => switch (e) {
      DescentEvent.figFruit || DescentEvent.pool => 3,
      _ => 2,
    };

/// A rest's heal (of the max health), its train a stat card.
const double descentRestHeal = 0.35;

/// The coins of the den's hoard, the diary sold, a planted seed's gift.
const int descentHoardCoins = 12;
const int descentDiaryCoins = 10;
const int descentSeedCoins = 15;

/// A planted seed's gift comes this many depths below it.
const int descentSeedDepths = 3;

/// The events' figures (shares of the max health, counts), named so the
/// stop's effect and outcome lines read them (2.10.451, #1761): the lost
/// path's way back, the collapse's failed leap and its fall, the bridge's
/// failed crossing; the fig's, the pool's and the diary's heals; the camp's
/// potions.
const double descentLostPathCost = 0.05;
const double descentCollapseFailCost = 0.10;
const double descentCollapseFallCost = 0.05;
const double descentBridgeFailCost = 0.15;
const double descentFigHeal = 0.30;
const double descentPoolHeal = 0.30;
const double descentDiaryHeal = 0.10;
const int descentCampPotions = 2;

/// A stop node standing in front of [run]: a descent climbing on a stop it
/// has not played (TowerRun.descentStops has no entry for the depth).
/// Whether [run] has the store of the stop it just left open and waiting
/// (a trader's "Approcher", the camp's trade, the pool's bargain; v2.10.452):
/// the stop is resolved, the run stands one depth down with its way still
/// to pick, and the store is the stop's ([TowerRun.store], drawn by
/// [descentStoreAt]). The screen shows it first, by the stop's fire; Leave
/// ([descentLeaveStore]) closes it and the way down follows. Saved with the
/// run, so a run closed here reopens on the store.
bool descentStoreWaiting(TowerRun run) =>
    run.isDescent &&
    run.store != null &&
    run.store == run.floor - 1 &&
    descentNeedsRoute(run) &&
    towerStoreKindOf(run) != null;

/// [run] leaving the stop's store ([descentStoreWaiting]): closed, as the
/// Tower's merchant's Leave (towerLeaveStore); the way down is next.
TowerRun descentLeaveStore(TowerRun run) =>
    descentStoreWaiting(run) ? towerLeaveStore(run) : run;

/// The stat points [run]'s stops trained (a rest's Train, an inscription
/// read: each one stat card in TowerRun.levelUps at its depth, #1771): read
/// from the stops' saved choices. They are no Level Up the run earned, so
/// towerLevelUpsTaken leaves them out.
int descentTrainingsOf(TowerRun run) => !run.isDescent
    ? 0
    : run.descentStops.values
        .where((c) => c == 'rest:1' || c == 'inscription:0:pass')
        .length;

bool descentStopPending(TowerRun run) {
  final node = descentNodeOf(run);
  return node != null &&
      run.status == TowerStatus.climbing &&
      descentStopKindOf(node) != null &&
      !run.descentStops.containsKey(run.floor);
}

/// [node]'s stop kind, or null for a fight, an elite, a gate, a guardian.
DescentStopKind? descentStopKindOf(DescentNode node) => switch (node.kind) {
      DescentNodeKind.event => DescentStopKind.event,
      DescentNodeKind.rest => DescentStopKind.rest,
      DescentNodeKind.shop => DescentStopKind.shop,
      DescentNodeKind.treasure => DescentStopKind.treasure,
      _ => null,
    };

Random _stopRandom(TowerRun run, DescentNode node) =>
    towerRandom(run.seed, node.depth * 8 + node.lane, TowerStream.descentStop);

/// The draw of what an event of [node] leads to, after its own draw and its
/// check's, so that the event drawn does not settle it (#1809): the same
/// first number made every fig feed. A descent begun before keeps its draw.
Random _outcomeRandom(TowerRun run, DescentNode node) {
  final random = _stopRandom(run, node);
  if (!run.decFixes) return random;
  return random
    ..nextInt(DescentEvent.values.length)
    ..nextInt(20);
}

/// The events with a choice that leads to another branch of the depth.
const Set<DescentEvent> _branchEvents = {
  DescentEvent.lostPath,
  DescentEvent.bridge,
};

/// The event drawn for [node] of [run], the same whichever way reaches it.
/// A descent under the December fixes that has no other branch to take
/// there draws one of the other events in place of a lost path or a bridge
/// (#1842): their branch led one depth down, free, and said otherwise.
DescentEvent descentEventAt(TowerRun run, DescentNode node) {
  var event = DescentEvent
      .values[_stopRandom(run, node).nextInt(DescentEvent.values.length)];
  // Rules 36 (tower_memory.dart): drawn by the run's weights on a stream of
  // its own, when it weighs any event; today's draw otherwise.
  final weighed = towerMemoryMoves(run.memory, _eventIds)
      ? Random(run.seed * 31337 + node.depth * 8 + node.lane + 36)
      : null;
  if (weighed != null) {
    event = DescentEvent.values.byName(
      towerMemoryPick(
        run.memory,
        [for (final e in DescentEvent.values) e.name],
        weighed,
        key: _eventIdOf,
      ),
    );
  }
  if (!run.decFixes ||
      !_branchEvents.contains(event) ||
      _otherBranchesOf(run, node).isNotEmpty) {
    return event;
  }
  final others = [
    for (final e in DescentEvent.values)
      if (!_branchEvents.contains(e)) e,
  ];
  // Its own number, after the check's and the outcome's.
  final random = _outcomeRandom(run, node)..nextInt(10);
  final other = others[random.nextInt(others.length)];
  if (weighed == null) return other;
  return DescentEvent.values.byName(
    towerMemoryPick(
      run.memory,
      [for (final e in others) e.name],
      weighed,
      key: _eventIdOf,
    ),
  );
}

/// The memory id of the Descent event named [name] (tower_memory.dart).
String _eventIdOf(String name) => 'dev:$name';

/// The memory ids of the ten events.
final List<String> _eventIds = [
  for (final e in DescentEvent.values) _eventIdOf(e.name),
];

/// What the screen shows of a stop waiting for its choice.
class DescentStopView {
  const DescentStopView(this.kind, {this.event, required this.options});

  final DescentStopKind kind;

  /// The event (an event node), else null.
  final DescentEvent? event;

  /// The choices, as many as buttons: a rest two (heal, train), a shop and
  /// a treasure one (go in, open it).
  final int options;
}

/// [run]'s stop waiting for its choice, or null.
DescentStopView? descentStopOf(TowerRun run) {
  if (!descentStopPending(run)) return null;
  final node = descentNodeOf(run)!;
  final kind = descentStopKindOf(node)!;
  return switch (kind) {
    DescentStopKind.event => () {
        final e = descentEventAt(run, node);
        return DescentStopView(kind,
            event: e, options: descentOptionCountOf(e));
      }(),
    DescentStopKind.rest => const DescentStopView(
        DescentStopKind.rest,
        options: 2,
      ),
    _ => DescentStopView(kind, options: 1),
  };
}

/// What [run]'s stop on [depth] gave, as the screen reads it: its kind, its
/// event, the choice taken and, for a check, whether it passed.
({String stop, int option, bool? passed})? descentStopResultOf(
  TowerRun run,
  int depth,
) {
  final code = run.descentStops[depth];
  if (code == null) return null;
  final parts = code.split(':');
  return (
    stop: parts[0],
    option: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
    passed: parts.length > 2 ? parts[2] == 'pass' : null,
  );
}

/// [run] with its stop's [option] chosen and played; [run] as it is when no
/// stop waits or [option] is not one of its choices.
TowerRun descentChooseStop(TowerRun run, TowerData data, int option) {
  final view = descentStopOf(run);
  if (view == null || option < 0 || option >= view.options) return run;
  // Rules 36: the event shown, noted as seen (TowerRun.seen).
  final shown = view.event;
  if (run.memoryRule && shown != null) {
    run = run.copyWith(seen: {...run.seen, _eventIdOf(shown.name)});
  }
  final node = descentNodeOf(run)!;
  final hero = towerHeroOf(run, data);
  final max = hero.maxHealth;
  int heal(double share) => (run.health + (max * share).round()).clamp(1, max);
  int hurt(double share) => (run.health - (max * share).round()).clamp(1, max);
  int bag(int potions) => min(towerBagCapOf(run), potions);
  TowerRun record(TowerRun r, String code) =>
      r.copyWith(descentStops: {...r.descentStops, r.floor: code});
  TowerRun train(TowerRun r) => r.copyWith(
        levelUps: {
          ...r.levelUps,
          r.floor: [
            ...?r.levelUps[r.floor],
            TowerReward(TowerRewardKind.statPick, id: hero.preferredStat),
          ],
        },
      );

  switch (view.kind) {
    case DescentStopKind.rest:
      final rested = record(run, 'rest:$option');
      return _moveOn(
        option == 0
            ? rested.copyWith(health: heal(descentRestHeal))
            : train(rested),
        data,
      );
    case DescentStopKind.shop:
      return _moveOn(record(run, 'shop:0'), data);
    case DescentStopKind.treasure:
      // The node's spoils and card table, as a fight won with no blow.
      return towerAfterFight(
        record(run, 'treasure:0'),
        data,
        won: true,
        healthLeft: run.health,
      );
    case DescentStopKind.event:
      break;
  }

  final e = view.event!;
  final id = descentEventId(e);
  final check = descentCheckOf(e, option);
  bool? passed;
  if (check != null) {
    final random = _stopRandom(run, node)..nextInt(DescentEvent.values.length);
    final roll = random.nextInt(20) + 1;
    passed = roll + towerCheckModifierOf(hero, check) >=
        towerSetbackDcOf(node.depth);
  }
  final code = '$id:$option${passed == null ? '' : passed ? ':pass' : ':fail'}';
  final r = record(run, code);
  final hex = r.copyWith(
    gambles: {
      ...r.gambles,
      r.floor: [...?r.gambles[r.floor], towerHexMark],
    },
  );
  switch ((e, option)) {
    case (DescentEvent.lostPath, 0):
    case (DescentEvent.bridge, 1):
      // Another branch of the same depth: that node is played instead.
      // Once a depth: a second switch there (the branch reached holds one
      // too) moves on, so two such nodes never send the hero back and forth.
      return _switchBranch(run, node, data, r);
    case (DescentEvent.lostPath, _):
      return _moveOn(r.copyWith(health: hurt(descentLostPathCost)), data);
    case (DescentEvent.collapse, 0):
      return passed!
          ? _moveOn(r, data)
          : _drop(r.copyWith(health: hurt(descentCollapseFailCost)), data);
    case (DescentEvent.collapse, _):
      return _drop(r.copyWith(health: hurt(descentCollapseFallCost)), data);
    case (DescentEvent.inscription, 0):
      return _moveOn(passed! ? train(r) : hex, data);
    case (DescentEvent.figFruit, 0):
      // Fed, or hexed: the fig keeps its counsel (seven in ten feed).
      final fed = _outcomeRandom(run, node).nextInt(10) < 7;
      return _moveOn(
        fed ? r.copyWith(health: heal(descentFigHeal)) : hex,
        data,
      );
    case (DescentEvent.figFruit, 1):
      return _moveOn(r.copyWith(potions: bag(r.potions + 1)), data);
    case (DescentEvent.bridge, 0):
      return _moveOn(
        passed! ? r : r.copyWith(health: hurt(descentBridgeFailCost)),
        data,
      );
    case (DescentEvent.den, 0):
      // Spared: a potion left for the hero on the next depth.
      return _moveOn(r, data);
    case (DescentEvent.den, _):
      // The hoard, then the mother: the node's fight.
      return r.copyWith(
        coins: r.coins + descentHoardCoins,
        coinsEarned: r.coinsEarned + descentHoardCoins,
      );
    case (DescentEvent.camp, 0):
      // A small shop: the merchant on the landing below.
      return _moveOn(r, data);
    case (DescentEvent.camp, _):
      // Their goods, then their owners: the node's fight.
      return r.copyWith(potions: bag(r.potions + descentCampPotions));
    case (DescentEvent.pool, 0):
      return _moveOn(r.copyWith(health: heal(descentPoolHeal)), data);
    case (DescentEvent.pool, 1):
      // A Bargain on the landing below.
      return _moveOn(r, data);
    case (DescentEvent.seed, 0):
      // Planted: coins on the depth [descentSeedDepths] below (descentStep).
      return _moveOn(r, data);
    case (DescentEvent.seed, _):
      return _moveOn(r.copyWith(antidotes: r.antidotes + 1), data);
    case (DescentEvent.diary, 0):
      // The whole map is in sight already (the user's call): the last page
      // gives a moment's rest instead.
      return _moveOn(r.copyWith(health: heal(descentDiaryHeal)), data);
    case (DescentEvent.diary, _):
      return _moveOn(
        r.copyWith(
          coins: r.coins + descentDiaryCoins,
          coinsEarned: r.coinsEarned + descentDiaryCoins,
        ),
        data,
      );
    default:
      // Leave it, pass, walk away: nothing.
      return _moveOn(r, data);
  }
}

/// The store a descent's [depth] opens on the landing below (the shop
/// node, the camp's trade, the pool's word): its kind, or null.
TowerStoreDraw? descentStoreAt(TowerRun run, int depth) {
  final code = run.descentStops[depth];
  if (code == null) return null;
  final merchant = code == 'shop:0' || code == 'camp:0';
  final bargain = code == 'pool:1';
  if (!merchant && !bargain) return null;
  final random = towerRandom(run.seed, depth * 8 + 7, TowerStream.descentStop);
  return (
    bargain: bargain,
    clanId: towerClans[random.nextInt(towerClans.length)],
  );
}

/// A descent store's draw: a Bargain, else a merchant of [clanId].
typedef TowerStoreDraw = ({bool bargain, String clanId});

/// What the stops of [run] above [depth] leave for it as it is reached: a
/// planted seed's coins, a spared den's potion. Applied by descentStep.
///
/// A seed planted too deep to ripen ([descentSeedDepths] past the last
/// depth: depths 22 and 23) pays on the last depth (#1770). The den's
/// potion with the bag full is drunk at once, as the Tower's loot past the
/// cap (towerOverflowHealOf: a potion's heal, double and a coin with
/// Overflow), up to the hero's max health; without [data] (no hero to read)
/// it is lost, as before.
TowerRun descentGiftsOn(TowerRun run, int depth, {TowerData? data}) {
  var next = run;
  void pay() => next = next.copyWith(
        coins: next.coins + descentSeedCoins,
        coinsEarned: next.coinsEarned + descentSeedCoins,
      );
  if (next.descentStops[depth - descentSeedDepths] == 'seed:0') pay();
  if (depth == descentDepths) {
    for (var d = descentDepths - descentSeedDepths + 1;
        d < descentDepths;
        d++) {
      if (next.descentStops[d] == 'seed:0') pay();
    }
  }
  if (next.descentStops[depth - 1] == 'den:0') {
    if (next.potions < towerBagCapOf(next)) {
      next = next.copyWith(potions: next.potions + 1);
    } else if (data != null) {
      final max = towerHeroOf(next, data).maxHealth;
      final paid = towerOverflowCoinsOf(next, 1);
      next = next.copyWith(
        health: min(max, next.health + towerOverflowHealOf(next, 1)),
        coins: next.coins + paid,
        coinsEarned: next.coinsEarned + paid,
      );
    }
  }
  return next;
}

/// [run] moved on from its stop with no table: one depth down, its way to
/// choose; the store of the stop opened on the landing (towerOpenStore).
TowerRun _moveOn(TowerRun run, TowerData data) {
  if (run.floor >= towerTopOf(run)) {
    return run.copyWith(status: TowerStatus.won);
  }
  final chose = run.copyWith(status: TowerStatus.choosing, offer: const []);
  return towerOpenStore(
    chose,
    run.copyWith(
      status: TowerStatus.climbing,
      floor: run.floor + 1,
      offer: const [],
      clearShortcut: true,
      clearParley: true,
    ),
    data: data,
  );
}

/// [run] dropped a depth (the collapse): moved on, and its way down taken
/// for it, seeded among the ways (the choice skipped is the loss).
TowerRun _drop(TowerRun run, TowerData data) {
  final moved = _moveOn(run, data);
  final ways = descentWaysOf(moved);
  if (ways.isEmpty) return moved;
  final node = descentNodeOf(run) ?? descentMapOfRun(run).entry;
  final pick = _outcomeRandom(run, node).nextInt(ways.length);
  return descentStep(moved, ways[pick].id, data: data);
}

/// The other nodes of [node]'s depth that [run], standing on it, can switch
/// to: none once the depth has switched.
List<DescentNode> _otherBranchesOf(TowerRun run, DescentNode node) =>
    run.path.length < 2 || descentSwitchedAt(run, run.floor)
        ? const []
        : [
            for (final n in descentMapOfRun(
              run,
            ).nextOf(run.path[run.path.length - 2]))
              if (n.id != node.id) n,
          ];

/// [run] on another branch of [node]'s depth (the lost path's going on,
/// the bridge refused): a sibling reached from the same node above, seeded,
/// marked under the depth's negative key ([descentSwitchedAt]) so the depth
/// switches once. [recorded] (the stop's choice kept) moved on, with no
/// cost, when the depth has switched already or has no other branch.
TowerRun _switchBranch(
  TowerRun run,
  DescentNode node,
  TowerData data,
  TowerRun recorded,
) {
  final others = _otherBranchesOf(run, node);
  if (others.isEmpty) return _moveOn(recorded, data);
  final pick = _outcomeRandom(run, node).nextInt(others.length);
  return run.copyWith(
    path: [...run.path]..last = others[pick].id,
    descentStops: {...run.descentStops, -run.floor: 'switched'},
  );
}

/// Whether [run] has switched branch on [depth] already (one switch a
/// depth, kept under the depth's negative key in TowerRun.descentStops).
bool descentSwitchedAt(TowerRun run, int depth) =>
    run.descentStops.containsKey(-depth);

/// The bot's choice at [run]'s stop: a rest heals when hurt, else trains;
/// an event's choice by a fixed liking, careful when hurt.
int descentBotStopChoice(TowerRun run, TowerData data) {
  final view = descentStopOf(run);
  if (view == null) return 0;
  final hero = towerHeroOf(run, data);
  final share = run.health / max(1, hero.maxHealth);
  return switch (view.kind) {
    DescentStopKind.rest => share < 0.6 ? 0 : 1,
    DescentStopKind.event => switch (view.event!) {
        DescentEvent.lostPath => 1,
        DescentEvent.collapse => 0,
        DescentEvent.inscription => 0,
        DescentEvent.figFruit => share < 0.5 ? 0 : 1,
        DescentEvent.bridge => share > 0.5 ? 0 : 1,
        DescentEvent.den => share > 0.6 ? 1 : 0,
        DescentEvent.camp => 0,
        DescentEvent.pool => share < 0.8 ? 0 : 2,
        DescentEvent.seed => 0,
        DescentEvent.diary => 1,
      },
    _ => 0,
  };
}
