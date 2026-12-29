// The death recap's data (R4 of docs/proposals/tower-round-core.md): what
// killed a lost climb (TowerRun.killer, written by towerAfterFight from the
// fight's recap, fight_recap.dart), and the hint the bot's table gives for
// it (tower_recap_hints.dart, towerRecapHintOf). The ended climb itself is
// kept as TowerProgress.lastClimb. Data only: the screen is UX's, the
// hints' words Narrative's.

import 'dart:math';

import '../../combat/combat_engine.dart' show isBossEnemy;
import '../../combat/fight_recap.dart';
import '../character_start.dart' show startingDiceIdFor, startingSpellIdsFor;
import '../sim_combat.dart' show SimCharacter;
import 'tower_hero.dart';
import 'tower_recap_hints.dart';
import 'tower_rules4.dart' show towerHexedOf;
import 'tower_run.dart';
import 'tower_tables.dart' show TowerFloorKind;

/// Why a climb was lost, the first that holds, in this order.
enum TowerDeathCause {
  /// The killing blow was a status's tick (poison).
  status,

  /// The hero came in low: health below [towerRecapAttritionShare] of its
  /// max as the fight began.
  attrition,

  /// A boss's or a warden's floor.
  boss,

  /// One round took [towerRecapBurstShare] of the hero's max health or more.
  burst,

  /// An ambush (the enemies first) and the hero fell by round
  /// [towerRecapAmbushRounds].
  ambush,

  /// The killer was an Elite.
  elite,

  /// The killer had an affix ([TowerKiller.affix] says which).
  affix,

  /// None of these: worn down in a plain fight.
  plain,
}

/// Below this share of its max health as a fight begins, a death is
/// [TowerDeathCause.attrition].
const double towerRecapAttritionShare = 0.35;

/// At least this share of the max health lost in one round, a death is
/// [TowerDeathCause.burst].
const double towerRecapBurstShare = 0.5;

/// An ambush's death counts as [TowerDeathCause.ambush] up to this round.
const int towerRecapAmbushRounds = 2;

/// One of the hero's last hits taken: the foe's id ('' for none: a status,
/// the ground), its move's skill id ('hit' for a plain blow; for no foe,
/// 'poison' and the like), the health it took.
class TowerKillerHit {
  const TowerKillerHit({
    required this.source,
    required this.skill,
    required this.damage,
  });

  final String source;
  final String skill;
  final int damage;

  Map<String, dynamic> toJson() => {
        'source': source,
        'skill': skill,
        'damage': damage,
      };

  static TowerKillerHit? fromJson(Object? json) {
    if (json is! Map) return null;
    return TowerKillerHit(
      source: json['source']?.toString() ?? '',
      skill: json['skill']?.toString() ?? fightRecapPlainHit,
      damage: (json['damage'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TowerKillerHit &&
      other.source == source &&
      other.skill == skill &&
      other.damage == damage;

  @override
  int get hashCode => Object.hash(source, skill, damage);
}

/// What killed a lost climb (TowerRun.killer).
class TowerKiller {
  const TowerKiller({
    required this.floor,
    required this.foeId,
    this.affixes = const [],
    this.elite = false,
    this.boss = false,
    this.warden = false,
    this.round = 0,
    this.hits = const [],
    this.potionsLeft = 0,
    required this.cause,
    this.affix,
    this.healthBefore = 0,
    this.maxHealth = 0,
    this.lastRoundDamage = 0,
    this.oath = false,
    this.potionsBefore = 0,
    this.otherDie = false,
    this.gearScore = 0,
    this.spellLearned = false,
    this.foeKind = '',
    this.element = '',
    this.tick = '',
    this.hexed = false,
    this.foeHealthLeft = const [],
    this.foeMaxHealth = const [],
    this.biggestBlow = 0,
  });

  /// The "so close" line's facts (v2.10.437, FightRecap's): each foe's
  /// health left and max health as the fight ended, in the floor's order,
  /// and the hero's biggest single blow in it. Empty / 0 when not seen.
  final List<int> foeHealthLeft;
  final List<int> foeMaxHealth;
  final int biggestBlow;

  /// The foes still standing as the fight ended.
  int get foesStanding => foeHealthLeft.where((h) => h > 0).length;

  /// The death line's facts (tower_death_line.dart): the killing blow's
  /// foe kind (enemies.json `kind`; '' when no foe struck it), its element
  /// (skills.json `element` of the move; '' for a plain blow), the status
  /// that ticked it ('poison', or ''), and the floor hexed.
  final String foeKind;
  final String element;
  final String tick;
  final bool hexed;

  /// The floor lost.
  final int floor;

  /// The foe that dealt the killing blow, or, when none did (a status, the
  /// fight left with no blow recorded), the strongest foe of the floor.
  final String foeId;

  /// Its affixes (EnemyAffix names) and whether it was an Elite; whether
  /// the floor was a boss's or a warden's.
  final List<String> affixes;
  final bool elite;
  final bool boss;

  /// The floor was a warden's, not a boss's (one of [boss]): what the end
  /// page names it (a Descent's warden reads "Gardien", 2.10.541).
  final bool warden;

  /// The round the hero fell in (0: not known, or an ambush's opening).
  final int round;

  /// The hero's last hits taken, oldest first (at most three): the last is
  /// the killing blow.
  final List<TowerKillerHit> hits;

  /// The potions the fight left, as its potion button counted them (the
  /// flask's and the bag's).
  final int potionsLeft;

  final TowerDeathCause cause;

  /// The affix of [TowerDeathCause.affix] (the killer's first); null
  /// otherwise.
  final String? affix;

  /// The hero's health and max health as the fight began, and the health
  /// it lost in the last round.
  final int healthBefore;
  final int maxHealth;
  final int lastRoundDamage;

  /// The build as the fight began, which the hint reads
  /// ([towerRecapHintOf]): an oath sworn, the potions in the bag, a die
  /// chosen other than the calling's, the gear's score (towerGearScore of
  /// each piece worn), a spell learned on the climb (one past the
  /// calling's).
  final bool oath;
  final int potionsBefore;
  final bool otherDie;
  final int gearScore;
  final bool spellLearned;

  /// Whether the hero fell with a potion they had the time to drink: some
  /// left, and wounded on a turn of their own before the end. Not when the
  /// foes' first blows did it (an ambush's opening is round 0), nor from
  /// full health in one round, where a potion would have been refused.
  bool get potionUnused {
    if (potionsLeft <= 0 || round <= 0) return false;
    if (healthBefore < maxHealth) return true;
    // A status ticks before the hero's turn: the last turn they had is the
    // round before's, and the first one began at full health.
    if (tick.isNotEmpty) return round > 2;
    // Less lost in the last round than the full bar holds: it was not full.
    return lastRoundDamage < maxHealth;
  }

  /// The floor band (0: floors 1–5, ..., 5: floors 26–30).
  int get band => towerRecapBandOf(floor);

  Map<String, dynamic> toJson() => {
        'floor': floor,
        'foe': foeId,
        if (affixes.isNotEmpty) 'affixes': affixes,
        if (elite) 'elite': true,
        if (boss) 'boss': true,
        if (warden) 'warden': true,
        'round': round,
        if (hits.isNotEmpty) 'hits': [for (final h in hits) h.toJson()],
        'potions': potionsLeft,
        'cause': cause.name,
        if (affix != null) 'affix': affix,
        'health': healthBefore,
        'maxHealth': maxHealth,
        'lastRound': lastRoundDamage,
        if (oath) 'oath': true,
        'potionsBefore': potionsBefore,
        if (otherDie) 'otherDie': true,
        'gear': gearScore,
        if (spellLearned) 'spell': true,
        if (foeKind.isNotEmpty) 'foeKind': foeKind,
        if (element.isNotEmpty) 'element': element,
        if (tick.isNotEmpty) 'tick': tick,
        if (hexed) 'hexed': true,
        if (foeHealthLeft.isNotEmpty) 'foeHealth': foeHealthLeft,
        if (foeMaxHealth.isNotEmpty) 'foeMax': foeMaxHealth,
        if (biggestBlow > 0) 'biggestBlow': biggestBlow,
      };

  /// A saved killer; null when [json] holds none (or not one).
  static TowerKiller? fromJson(Object? json) {
    if (json is! Map) return null;
    final floor = json['floor'];
    if (floor is! num) return null;
    int n(String key) => (json[key] as num?)?.toInt() ?? 0;
    return TowerKiller(
      floor: floor.toInt(),
      foeId: json['foe']?.toString() ?? '',
      affixes: [
        for (final a in (json['affixes'] as List?) ?? const []) a.toString(),
      ],
      elite: json['elite'] == true,
      boss: json['boss'] == true,
      warden: json['warden'] == true,
      round: n('round'),
      hits: [
        for (final h in (json['hits'] as List?) ?? const [])
          if (TowerKillerHit.fromJson(h) case final hit?) hit,
      ],
      potionsLeft: n('potions'),
      cause: TowerDeathCause.values.asNameMap()[json['cause']] ??
          TowerDeathCause.plain,
      affix: json['affix']?.toString(),
      healthBefore: n('health'),
      maxHealth: n('maxHealth'),
      lastRoundDamage: n('lastRound'),
      oath: json['oath'] == true,
      potionsBefore: n('potionsBefore'),
      otherDie: json['otherDie'] == true,
      gearScore: n('gear'),
      spellLearned: json['spell'] == true,
      foeKind: json['foeKind']?.toString() ?? '',
      element: json['element']?.toString() ?? '',
      tick: json['tick']?.toString() ?? '',
      hexed: json['hexed'] == true,
      foeHealthLeft: [
        for (final h in (json['foeHealth'] as List?) ?? const [])
          if (h is num) h.toInt(),
      ],
      foeMaxHealth: [
        for (final h in (json['foeMax'] as List?) ?? const [])
          if (h is num) h.toInt(),
      ],
      biggestBlow: n('biggestBlow'),
    );
  }
}

/// The floor band of [floor]: 0 for 1–5, 1 for 6–10, ..., 5 for 26–30.
int towerRecapBandOf(int floor) => ((max(1, floor) - 1) ~/ 5).clamp(0, 5);

/// What [hero] wears, scored (towerGearScore of each piece).
int towerRecapGearScoreOf(SimCharacter hero, TowerData data) =>
    hero.equippedItemIds.fold<int>(0, (n, id) => n + towerGearScore(id, data));

/// The build [run]'s [hero] fights with, as the hint reads it.
({bool oath, bool otherDie, int gearScore, bool spellLearned})
    towerRecapBuildOf(TowerRun run, SimCharacter hero, TowerData data) {
  final calling =
      (data.professions[run.professionId] as Map?)?.cast<String, dynamic>() ??
          const <String, dynamic>{};
  return (
    oath: run.clanIds.isNotEmpty,
    otherDie:
        hero.diceId.isNotEmpty && hero.diceId != startingDiceIdFor(calling),
    gearScore: towerRecapGearScoreOf(hero, data),
    spellLearned: hero.knownSpells.length > startingSpellIdsFor(calling).length,
  );
}

/// What killed [run] (still climbing: the fight of its floor, lost) by
/// [recap] (null: none recorded, a fight left mid-way). [potionsLeft], the
/// bag the fight left (null: as the run had it); [maxHealth], the hero's
/// as the fight began (null: towerHeroOf's).
TowerKiller towerKillerOf(
  TowerRun run,
  TowerData data,
  FightRecap? recap, {
  int? potionsLeft,
  int? maxHealth,
}) {
  final floor = towerFloorOf(run, data);
  final hero = towerHeroOf(run, data);
  final most = max(1, maxHealth ?? hero.maxHealth);
  final ids = floor.enemyIds;
  final hits = recap?.lastHits ?? const <FightHeroHit>[];
  final boss =
      floor.kind == TowerFloorKind.boss || floor.kind == TowerFloorKind.warden;
  // The killer: the last foe that struck, else the strongest of the floor
  // (a boss first, then the most health).
  var index = -1;
  for (final h in hits.reversed) {
    if (h.foe >= 0 && h.foe < ids.length) {
      index = h.foe;
      break;
    }
  }
  if (index < 0 && ids.isNotEmpty) {
    int healthOf(String id) =>
        ((data.enemies[id] as Map?)?['maxHealth'] as num?)?.toInt() ?? 0;
    bool bossOf(String id) => isBossEnemy(
          id,
          (data.enemies[id] as Map?)?.cast<String, dynamic>() ??
              const <String, dynamic>{},
        );
    index = 0;
    for (var i = 1; i < ids.length; i++) {
      final better = bossOf(ids[i]) != bossOf(ids[index])
          ? bossOf(ids[i])
          : healthOf(ids[i]) > healthOf(ids[index]);
      if (better) index = i;
    }
  }
  final foeId = index < 0 ? '' : ids[index];
  final rolled = recap?.affixes ?? const <List<String>>[];
  final affixes = index >= 0 && index < rolled.length
      ? rolled[index]
      : index == 0
          ? [for (final a in floor.affixes) a.name]
          : const <String>[];
  final elite =
      index == 0 && ids.length == 1 && (floor.elite || (recap?.elite ?? false));
  final round = recap == null ? 0 : (recap.lastHit?.round ?? recap.rounds);
  final lastRound = recap?.lastRoundDamage ?? 0;
  final killing = recap?.lastHit;
  final cause = killing != null && killing.isStatus
      ? TowerDeathCause.status
      : run.health < towerRecapAttritionShare * most
          ? TowerDeathCause.attrition
          : boss
              ? TowerDeathCause.boss
              : lastRound >= towerRecapBurstShare * most
                  ? TowerDeathCause.burst
                  : floor.ambush && round <= towerRecapAmbushRounds
                      ? TowerDeathCause.ambush
                      : elite
                          ? TowerDeathCause.elite
                          : affixes.isNotEmpty
                              ? TowerDeathCause.affix
                              : TowerDeathCause.plain;
  // The death line's facts: the killing blow's foe kind and element, or
  // the status that ticked it; the floor hexed.
  final blowFoe =
      killing != null && killing.foe >= 0 && killing.foe < ids.length
          ? ids[killing.foe]
          : '';
  final blowElement = blowFoe.isEmpty || killing!.skill == fightRecapPlainHit
      ? ''
      : ((data.skills[killing.skill] as Map?)?['element']?.toString() ?? '');
  final build = towerRecapBuildOf(run, hero, data);
  return TowerKiller(
    floor: run.floor,
    foeId: foeId,
    affixes: List.unmodifiable(affixes),
    elite: elite,
    boss: boss,
    warden: floor.kind == TowerFloorKind.warden,
    round: round,
    hits: [
      for (final h in hits)
        TowerKillerHit(
          source: h.foe >= 0 && h.foe < ids.length ? ids[h.foe] : '',
          skill: h.skill,
          damage: h.damage,
        ),
    ],
    potionsLeft: max(0, potionsLeft ?? run.potions),
    cause: cause,
    affix: cause == TowerDeathCause.affix ? affixes.first : null,
    healthBefore: run.health,
    maxHealth: most,
    lastRoundDamage: lastRound,
    oath: build.oath,
    potionsBefore: run.potions,
    otherDie: build.otherDie,
    foeKind: blowFoe.isEmpty
        ? ''
        : ((data.enemies[blowFoe] as Map?)?['kind']?.toString() ?? ''),
    element: blowElement == 'None' ? '' : blowElement,
    tick: killing != null && killing.isStatus ? killing.skill : '',
    hexed: towerHexedOf(run),
    gearScore: build.gearScore,
    spellLearned: build.spellLearned,
    foeHealthLeft: recap?.foeHealthLeft ?? const [],
    foeMaxHealth: recap?.foeMaxHealth ?? const [],
    biggestBlow: recap?.biggestBlow ?? 0,
  );
}

/// The choices the hint table weighs (tower_recap_hints.dart), each a hint
/// id Narrative words: an oath sworn by then, [towerRecapPotionsHint]
/// potions or more in the bag, a die other than the calling's, gear scoring
/// above the band's median, a spell learned on the climb.
enum TowerRecapChoice { oath, potions, die, gear, spell }

/// The potions in the bag the potions choice asks for.
const int towerRecapPotionsHint = 2;

/// The hint id of [choice]: 'tower_recap_hint_oath' and so on.
String towerRecapHintIdOf(TowerRecapChoice choice) =>
    'tower_recap_hint_${choice.name}';

/// The hint id of a potion left undrunk ([TowerKiller.potionUnused]), said
/// before any other (#1744).
const String towerRecapUnusedPotionHintId = 'tower_recap_hint_potion_unused';

/// The hint id when no choice of the table fits: one per cause,
/// 'tower_recap_hint_cause_boss' and so on.
String towerRecapCauseHintIdOf(TowerDeathCause cause) =>
    'tower_recap_hint_cause_${cause.name}';

/// Every hint id [towerRecapHintOf] may return (Narrative writes each).
List<String> get towerRecapHintIds => [
      towerRecapUnusedPotionHintId,
      for (final c in TowerRecapChoice.values) towerRecapHintIdOf(c),
      for (final c in TowerDeathCause.values) towerRecapCauseHintIdOf(c),
    ];

/// Whether [killer]'s build had [choice] already (its band's gear median
/// from the table).
bool towerRecapHad(TowerKiller killer, TowerRecapChoice choice) =>
    switch (choice) {
      TowerRecapChoice.oath => killer.oath,
      TowerRecapChoice.potions => killer.potionsBefore >= towerRecapPotionsHint,
      TowerRecapChoice.die => killer.otherDie,
      TowerRecapChoice.gear =>
        killer.gearScore > towerRecapGearMedians[killer.band],
      TowerRecapChoice.spell => killer.spellLearned,
    };

/// Every hint that fits [killer] (of [run], the climb it ended), best first:
/// the potion left undrunk; the choices of its cause's and band's row of the
/// table (towerRecapHints) the climb did not have; its cause's own hint.
List<String> towerRecapHintsFor(TowerKiller killer, TowerRun run) => [
      if (killer.potionUnused) towerRecapUnusedPotionHintId,
      for (final choice in towerRecapHints[killer.cause]?[killer.band] ??
          const <TowerRecapChoice>[])
        if (!towerRecapHad(killer, choice)) towerRecapHintIdOf(choice),
      towerRecapCauseHintIdOf(killer.cause),
    ];

/// The hint for [killer] (of [run]): the first that fits, but not [last],
/// the one the death before was given, while another fits (#1842: the same
/// advice three deaths running).
String towerRecapHintOf(TowerKiller killer, TowerRun run, {String last = ''}) {
  final fits = towerRecapHintsFor(killer, run);
  return fits.firstWhere((id) => id != last, orElse: () => fits.first);
}
