// What the Tower's bot saw on a climb (tower-plan-rules6.md, N7 "Hooks for
// QA"): one record per fight it played and per floor event it settled,
// handed to playTowerRun's optional onFight and onEvent. They only read the
// run: nothing is saved (no TowerRun field), the seed's streams are
// untouched, and a climb plays the same with or without them.

import '../../combat/enemy_affix.dart';
import 'tower_pouch.dart' show TowerPouch;
import 'tower_run.dart' show TowerRun;
import 'tower_tables.dart' show TowerFloorKind;

/// One fight the bot played (playTowerRun), reported after towerAfterFight.
/// A die's trial fights (towerBotRollBest) are not reported.
class TowerFightRecord {
  const TowerFightRecord({
    required this.floor,
    required this.won,
    required this.rounds,
    required this.healthBefore,
    required this.healthAfter,
    this.potionsBefore = 0,
    required this.maxHealth,
    required this.potionsUsed,
    required this.ambush,
    required this.elite,
    required this.elitePack,
    required this.shortcut,
    required this.hexed,
    required this.kind,
    required this.foes,
    required this.affixes,
    this.fled = 0,
  });

  /// The floor fought (a refight after a fall: the same floor again).
  final int floor;
  final bool won;

  /// SimFightOutcome.fled: the foes that fled on morale.
  final int fled;

  /// SimFightOutcome.rounds.
  final int rounds;

  /// The hero's health entering the fight, and as the fight left it (before
  /// the floor's level and health back: TowerRun.health has those); 0 when
  /// the fight is lost (the headless fight gives back the health it took).
  final int healthBefore;
  final int healthAfter;

  /// The potions in the bag entering the fight (the death recap's hint
  /// table, tower_recap.dart; not in [toJson]).
  final int potionsBefore;

  /// The hero's max health entering the fight.
  final int maxHealth;

  /// SimFightOutcome.potionsUsed.
  final int potionsUsed;

  /// The ambush forced (rules 5's early floors, TowerFloor.ambush).
  final bool ambush;

  /// The fight's Elite: the floor's, or a lone ordinary foe's own roll.
  final bool elite;

  /// The floor's Elite pack (TowerFloor.elitePack).
  final bool elitePack;

  /// The floor's shortcut taken: its tougher fight (towerShortcutFloor).
  final bool shortcut;

  /// Rules 4's Hex on this floor (towerHexedOf).
  final bool hexed;

  /// Fight, warden or boss (TowerFloor.kind).
  final TowerFloorKind kind;

  /// The foes' enemy ids (TowerFloor.enemyIds).
  final List<String> foes;

  /// Each foe's affixes as the fight rolled them (the floor's forced ones in
  /// the first foe's place).
  final List<List<EnemyAffix>> affixes;

  Map<String, dynamic> toJson() => {
        'floor': floor,
        'won': won,
        'rounds': rounds,
        'healthBefore': healthBefore,
        'healthAfter': healthAfter,
        'maxHealth': maxHealth,
        'potionsUsed': potionsUsed,
        'ambush': ambush,
        'elite': elite,
        'elitePack': elitePack,
        'shortcut': shortcut,
        'hexed': hexed,
        'kind': kind.name,
        'foes': foes,
        'affixes': [
          for (final a in affixes) [for (final x in a) x.name],
        ],
      };
}

/// A floor event the bot met, reported once it is settled.
sealed class TowerEventRecord {
  const TowerEventRecord({required this.floor});

  /// The floor the event belongs to (a store's: the floor won below its
  /// landing).
  final int floor;

  Map<String, dynamic> toJson();
}

/// The setback's d20 check (towerAfterEvent, or towerResolveCheck with the
/// event modal on): the numbers of the roll the run made, not re-rolled.
class TowerCheckRecord extends TowerEventRecord {
  const TowerCheckRecord({
    required super.floor,
    required this.ability,
    required this.roll,
    required this.modifier,
    required this.dc,
    required this.passed,
    required this.to,
  });

  final String ability;
  final int roll;
  final int modifier;
  final int dc;
  final bool passed;

  /// The floor the run went on to: the next one when passed, the fall's
  /// floor when failed.
  final int to;

  /// The floors fallen below the check's floor ([floor] - [to]); 0 when
  /// passed.
  int get fell => passed ? 0 : floor - to;

  @override
  Map<String, dynamic> toJson() => {
        'event': 'check',
        'floor': floor,
        'ability': ability,
        'roll': roll,
        'modifier': modifier,
        'dc': dc,
        'passed': passed,
        'to': to,
        'fell': fell,
      };
}

/// A merchant's store on a landing, when the bot leaves it: what it bought
/// (stock ids, towerStockIds and towerStallBoonId, in order), the coins it
/// held before and after, the health its salve gave back.
class TowerStoreRecord extends TowerEventRecord {
  const TowerStoreRecord({
    required super.floor,
    required this.bought,
    required this.coinsBefore,
    required this.coinsAfter,
    required this.healed,
  });

  final List<String> bought;
  final int coinsBefore;
  final int coinsAfter;
  final int healed;

  int get paid => coinsBefore - coinsAfter;

  @override
  Map<String, dynamic> toJson() => {
        'event': 'store',
        'floor': floor,
        'bought': bought,
        'coinsBefore': coinsBefore,
        'coinsAfter': coinsAfter,
        'paid': paid,
        'healed': healed,
      };
}

/// Rules 4's pedlar (towerBuyPotion): the potions the bot bought on [floor]
/// (only reported when it bought one).
class TowerPedlarRecord extends TowerEventRecord {
  const TowerPedlarRecord({
    required super.floor,
    required this.potions,
    required this.coinsBefore,
    required this.coinsAfter,
  });

  final int potions;
  final int coinsBefore;
  final int coinsAfter;

  @override
  Map<String, dynamic> toJson() => {
        'event': 'pedlar',
        'floor': floor,
        'potions': potions,
        'coinsBefore': coinsBefore,
        'coinsAfter': coinsAfter,
      };
}

/// A bargain on a landing: taken or refused, and the max health it cost.
class TowerBargainRecord extends TowerEventRecord {
  const TowerBargainRecord({
    required super.floor,
    required this.taken,
    required this.cut,
  });

  final bool taken;

  /// The max health given up (TowerRun.bargains); 0 when refused.
  final int cut;

  @override
  Map<String, dynamic> toJson() => {
        'event': 'bargain',
        'floor': floor,
        'taken': taken,
        'cut': cut,
      };
}

/// A parley: talked or fought. A talk's check numbers are null when it
/// passed on the oath (no roll) or the fight was chosen.
class TowerParleyRecord extends TowerEventRecord {
  const TowerParleyRecord({
    required super.floor,
    required this.talked,
    required this.passed,
    this.ability,
    this.roll,
    this.modifier,
    this.dc,
  });

  final bool talked;

  /// Talked past (on to the next floor); false when the talk failed or the
  /// fight was chosen.
  final bool passed;
  final String? ability;
  final int? roll;
  final int? modifier;
  final int? dc;

  @override
  Map<String, dynamic> toJson() => {
        'event': 'parley',
        'floor': floor,
        'talked': talked,
        'passed': passed,
        if (ability != null) 'ability': ability,
        if (roll != null) 'roll': roll,
        if (modifier != null) 'modifier': modifier,
        if (dc != null) 'dc': dc,
      };
}

/// A shortcut: declined (reported at the choice), or taken and its fight
/// won (reported on landing, [landedOn]) or lost (reported after the
/// fight, the climb over).
class TowerShortcutRecord extends TowerEventRecord {
  const TowerShortcutRecord({
    required super.floor,
    required this.taken,
    this.won,
    this.landedOn,
  });

  final bool taken;

  /// The shortcut's fight won; null when declined.
  final bool? won;

  /// The landing's floor; null unless taken and won.
  final int? landedOn;

  @override
  Map<String, dynamic> toJson() => {
        'event': 'shortcut',
        'floor': floor,
        'taken': taken,
        if (won != null) 'won': won,
        if (landedOn != null) 'landedOn': landedOn,
      };
}

/// A rival's floor, after its fight: outrun (won within towerRivalRounds,
/// the next floor skipped) or not (won too slowly, or lost: [won] false).
class TowerRivalRecord extends TowerEventRecord {
  const TowerRivalRecord({
    required super.floor,
    required this.outrun,
    required this.won,
    required this.rounds,
  });

  final bool outrun;
  final bool won;
  final int rounds;

  @override
  Map<String, dynamic> toJson() => {
        'event': 'rival',
        'floor': floor,
        'outrun': outrun,
        'won': won,
        'rounds': rounds,
      };
}

/// Called once per fight the bot plays, with the run after towerAfterFight.
typedef TowerFightHook = void Function(TowerRun run, TowerFightRecord fight);

/// Called once per floor event the bot settles, with the run as it stands.
typedef TowerEventHook = void Function(TowerRun run, TowerEventRecord event);

/// Asked at each pouch step of the climb (rules 7's pouches, TowerRun
/// .atPouchStep), with the run at the step, the pouches shown
/// (towerPouchesOf) and the index the bot would open (towerBotPouchIndex):
/// returns the index to open (botIndex to leave the bot's choice; out of
/// range, the bot's). QA's hook to record or force the pouch opened; the
/// cards taken after it are still the bot's.
typedef TowerPouchChoice = int Function(
  TowerRun run,
  List<TowerPouch> pouches,
  int botIndex,
);
