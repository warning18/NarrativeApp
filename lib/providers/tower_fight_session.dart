// The Tower's fight, apart from the story (v1.849): FightScreen reads the
// hero from playerSessionProvider, so a Tower floor's fight runs under a
// ProviderScope whose session is the Tower hero's (towerSessionOf), held
// by a detached notifier that never reads or writes the story save. What
// the fight leaves (won, the health left) goes back to the run through
// towerAfterFight.
//
//   final fight = TowerFightSession(run, data);
//   final floor = towerFloorOf(run, data);
//   final won = await Navigator.of(context).push<bool>(MaterialPageRoute(
//     builder: (_) => fight.wrap(FightScreen(
//       enemyId: floor.enemyIds.first,
//       enemy: enemies[floor.enemyIds.first],
//       additionalEnemyIds: floor.enemyIds.skip(1).toList(),
//       additionalEnemies: {...},
//       modifiers: floor.modifiersFor(run.professionId),
//     )),
//   ));
//   run = fight.after(run, won: won ?? false);

import '../combat/people_core.dart'
    show
        takeGoblinParts,
        takeGoblinSpent,
        takePeopleGoblinUses,
        takePeopleTrollNight,
        takePeopleVoidkinDebt;
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../combat/fight_recap.dart';
import '../data/tower/tower_hero.dart';
import '../data/tower/tower_run.dart';
import '../data/tower/tower_session.dart';
import '../gamedata/db_schema.dart' show diceSchema;
import 'fight_events_provider.dart';
import 'game_db_providers.dart' show gameDbScopedTo;
import 'player_session_provider.dart';

/// One Tower floor's fight: the hero's session for it, and what it left.
class TowerFightSession {
  TowerFightSession(this.run, this.data) : start = towerSessionOf(run, data) {
    // What an earlier fight (a practice, another climb's) left is not this
    // fight's (rules 39).
    takePeopleGoblinUses();
    takeGoblinSpent();
    takeGoblinParts();
    takePeopleTrollNight();
    takePeopleVoidkinDebt();
  }

  final TowerRun run;
  final TowerData data;

  /// The hero as the fight begins.
  final PlayerSession start;

  PlayerSession? _last;

  /// The hero as the fight left it (as it began, before it starts).
  PlayerSession get current => _last ?? start;

  /// The health the fight left the hero.
  int get healthLeft => current.currentHealth;

  /// What the fight's people rule carries to the next fight (rules 39): the
  /// goblin's count, the troll's sky, the voidkin's debt; null, not this
  /// people's. Taken from the fight screen once, as the fight ends, and
  /// kept here for every reader (the save at the end, the floor after).
  ({
    int? goblinUses,
    int? goblinParts,
    int goblinSpent,
    bool? trollNight,
    int? voidkinDebt
  })? _people;

  ({
    int? goblinUses,
    int? goblinParts,
    int goblinSpent,
    bool? trollNight,
    int? voidkinDebt
  }) get people => _people ??= (
        goblinUses: takePeopleGoblinUses(),
        goblinParts: takeGoblinParts(),
        goblinSpent: takeGoblinSpent(),
        trollNight: takePeopleTrollNight(),
        voidkinDebt: takePeopleVoidkinDebt(),
      );

  /// The potions and antidotes the fight left the hero (v1.860: the bag
  /// carries what is left of the spoils').
  int get potionsLeft => current.potionCount;
  int get antidotesLeft => current.antidoteCount;

  /// The rounds the fight has started (floor events PR 2: a rival's floor
  /// is skipped when it is won within towerRivalRounds); 0 before the first.
  int rounds = 0;

  /// What FightScreen's onRound is handed: each round started, its number.
  void onRound(int round) {
    rounds = round;
    _recorder.round(round);
  }

  /// The blows the hero took (the death recap, fight_recap.dart), recorded
  /// from the fight's own events ([wrap]): the same shape the headless
  /// fight's SimFightOutcome.recap has.
  final FightRecapRecorder _recorder = FightRecapRecorder();
  FightRecap get recap => _recorder.build();

  /// Records [events]' blows on the hero into [recap] (the fight's own
  /// events, the hub the screen's looks read; [wrap] listens while the
  /// fight is open): the same shape the headless fight's
  /// SimFightOutcome.recap has.
  List<StreamSubscription<Object>> _record(FightEvents events) => [
        events.rolled.listen(
            (e) => _recorder.foesRolled(elite: e.elite, affixes: e.affixes)),
        events.hits.listen((e) {
          if (e.kind != FightHitKind.foeMove || !e.target.isPlayer) return;
          _recorder.hit(
              foe: e.source?.index ?? -1,
              skill: e.skillId ?? '',
              damage: e.amount,
              round: e.round);
        }),
        events.ticks.listen((e) {
          if (!e.target.isPlayer) return;
          _recorder.hit(
              foe: -1, skill: e.statusId, damage: e.amount, round: e.round);
        }),
        // The hero's blows on the foes, and the foes as the fight ended
        // (the "so close" line, v2.10.437).
        events.hits.listen((e) {
          if (e.kind == FightHitKind.foeMove ||
              !e.target.isFoe ||
              e.source?.isPlayer != true) {
            return;
          }
          _recorder.heroBlow(e.amount);
        }),
        events.ended
            .listen((e) => _recorder.foesAtEnd(e.foeHealth, e.foeMaxHealth)),
      ];

  /// [child] (the FightScreen) under the Tower hero's session: every read
  /// of playerSessionProvider below it is the Tower's, every write stays
  /// in it and is never saved. Its dice table is the Tower's (TowerData.dice:
  /// the Tower's own faces of its three dice unlocks).
  Widget wrap(Widget child) => _RecapListener(
      record: _record,
      child: ProviderScope(
        overrides: [
          ...gameDbScopedTo(diceSchema, data.dice),
          playerSessionProvider.overrideWith((ref) {
            final notifier = PlayerSessionNotifier.detached(start);
            notifier.addListener((session) => _last = session);
            return notifier;
          }),
        ],
        child: child,
      ));

  /// [run] after this fight: [won] (what FightScreen pops) and the health
  /// it left, through towerAfterFight. [rounds], the rounds it took (a
  /// rival's floor, floor events PR 1); null, not counted (FightScreen does
  /// not say yet: no skip). A fight lost leaves its killer ([recap]).
  TowerRun after(TowerRun run, {required bool won, int? rounds}) =>
      towerAfterFight(run, data,
          won: won,
          healthLeft: healthLeft,
          potionsLeft: potionsLeft,
          antidotesLeft: antidotesLeft,
          rounds: rounds,
          recap: recap,
          goblinUses: people.goblinUses,
          goblinParts: people.goblinParts,
          goblinSpent: people.goblinSpent,
          trollNight: people.trollNight,
          voidkinDebt: people.voidkinDebt);
}

/// Listens to the fight's events (fightEventsProvider, the hub the fight
/// publishes to and the screen's looks read) while [child] is shown, for
/// the death recap; stops when the fight closes.
class _RecapListener extends ConsumerStatefulWidget {
  const _RecapListener({required this.record, required this.child});

  final List<StreamSubscription<Object>> Function(FightEvents) record;
  final Widget child;

  @override
  ConsumerState<_RecapListener> createState() => _RecapListenerState();
}

class _RecapListenerState extends ConsumerState<_RecapListener> {
  late final List<StreamSubscription<Object>> _subs;

  @override
  void initState() {
    super.initState();
    _subs = widget.record(ref.read(fightEventsProvider));
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
