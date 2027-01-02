// The Tower's state for its screens (v1.847): the tables the engine reads,
// the Tower's own save (tower_save.dart: its two keys, apart from the
// story's) and the one place a run or the marks change. The screens move a
// run only through lib/data/tower/ and this controller.
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../combat/fight_recap.dart' show FightRecap;
import '../../providers/combat_settings_provider.dart'
    show towerAutoFirstRollProvider, towerFoeRealDiceProvider;
import '../../data/tower/tower_clans_open.dart'
    show towerStartOathsFor, towerStartPoolFor, towerUnlockOffered;
import '../../data/tower/tower_begin.dart' show towerBeginRun;
import '../../data/tower/tower_tables.dart' show towerUnlockOf;
import '../../data/tower/tower_clan_rank.dart'
    show towerClanRankOn, towerClanRanksFor;
import '../../data/tower/tower_mastery.dart'
    show towerMasteryDieFor, towerMasteryOn;
import '../../data/tower/tower_coins.dart';
import '../../data/tower/tower_dice.dart';
import '../../data/tower/tower_events.dart';
import '../../data/tower/tower_gear_choice.dart' show towerDiscard, towerEquip;
import '../../data/tower/tower_heat_carte.dart';
import '../../data/tower/tower_hero.dart';
import '../../data/tower/tower_one_choice.dart' show towerDeclinePedlar;
import '../../data/tower/tower_doors.dart' show towerTakeDoor;
import '../../data/tower/tower_pouch.dart' show towerOpenPouch;
import '../../data/tower/tower_progress.dart';
import '../../data/tower/tower_rules4.dart' show towerBuyPotion;
import '../../data/tower/tower_change.dart';
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_save.dart';
import '../../data/tower/tower_seen_cards.dart';
import '../../data/tower/tower_rewards.dart' show TowerReward;
import '../../data/tower/tower_tables.dart' show TowerUnlock;
import '../../data/tower/tower_tables.dart' show towerRulesLive;
import '../../gamedata/db_schema.dart';
import '../../providers/game_config_provider.dart';
import '../../providers/game_db_providers.dart';
import 'tower_fight_launcher.dart';
import '../../data/tower/tower_skill_face.dart' show towerPlaceSkill;

/// The tables the Tower's engine reads (races, professions, game config,
/// dice, skills, items, enemies, spells), as the engine's rules see them
/// (English records: names are read from the localized tables).
final towerDataProvider = FutureProvider<TowerData>((ref) async {
  Future<Map<String, dynamic>> table(DbSchema schema) async {
    await ref.read(gameDbProvider(schema).notifier).whenLoaded();
    return ref.read(gameDbProvider(schema)).value ?? const {};
  }

  return TowerData.fromTables({
    'races': await table(racesSchema),
    'professions': await table(professionsSchema),
    'game_config': await ref.watch(gameConfigProvider.future),
    'dice': await table(diceSchema),
    'skills': await table(skillsSchema),
    'items': await table(itemsSchema),
    'enemies': await table(enemiesSchema),
    'spells': await table(spellsSchema),
    // The level-up's paths (v1.857): the stat picks the player takes.
    'training_paths': jsonDecode(
            await rootBundle.loadString('assets/gamedata/training_paths.json'))
        as Map<String, dynamic>,
    // The clans' offers (docs/simulation/tower-clan-offers.md): the
    // branches each clan sponsors, the steps between them, the trees.
    'factions': await table(factionsSchema),
    // Rules 10's fuse card (tower_rare_cards.dart): the skill recipes.
    'skill_merges': await table(skillMergesSchema),
    for (final name in const ['relations', 'skill_trees'])
      name:
          jsonDecode(await rootBundle.loadString('assets/gamedata/$name.json'))
              as Map<String, dynamic>,
  });
});

/// What the Tower holds now: the marks and unlocks, and the run in
/// progress (null between runs).
class TowerState {
  const TowerState(
      {this.progress = const TowerProgress(),
      this.run,
      this.fightLeft,
      this.leftMidway = false,
      this.oldRules = false,
      this.heatBefore = -1,
      this.firstWinBonus = 0,
      this.fightResumed = false});

  final TowerProgress progress;
  final TowerRun? run;

  /// A run that loaded with its fight begun and never finished (the app
  /// closed mid-fight, TowerRun.fightBegun): lost on that floor, its marks
  /// banked, its end screen still to show (once, [TowerController.fightLeftSeen]).
  /// Also a run whose fight's result was saved as it ended and the app
  /// closed before its end screen ([TowerController.fightOver]): ended as
  /// it was.
  final TowerRun? fightLeft;

  /// Whether [fightLeft] was left mid-way (lost by leaving), not ended by
  /// its fight: the end screen then says why.
  final bool leftMidway;

  /// Whether [run] loaded with its fight begun and never finished (the app
  /// closed mid-fight) and was set back before that fight
  /// (towerResumeFight, v2.10.436): the floor screen says so once
  /// ('tower_fight_resumed'), then [TowerController.fightResumedSeen].
  final bool fightResumed;

  /// Whether [fightLeft] is a climb begun under the Tower's first rules,
  /// closed as it loaded (towerRetireOldRules): the end screen says why.
  final bool oldRules;

  /// The record's highest Heat won before [fightLeft] ended, and the
  /// first-win bonus it banked (TowerProgress.firstWinBonusOf): what its end
  /// screen says, as when the climb ends with the app open (#1842).
  final int heatBefore;
  final int firstWinBonus;
}

/// Loads the Tower's save and changes it: a run started, a card picked,
/// an unlock bought, a run ended. Each change is saved at once.
class TowerController extends StateNotifier<AsyncValue<TowerState>> {
  TowerController(
      {bool Function()? autoFirstRoll,
      bool Function()? riskyGamble,
      bool Function()? presence,
      bool Function()? coinSink,
      bool Function()? mageMana,
      bool Function()? earlyDie,
      bool Function()? oneStatCard,
      bool Function()? shortWardens,
      bool Function()? blowCap,
      bool Function()? skillFace,
      bool Function()? calmFirst,
      bool Function()? foeRealDice,
      bool Function()? earlyEmbers,
      bool Function()? cheapMerchant,
      bool Function()? freshBargains,
      bool Function()? freshDoors,
      bool Function()? mastery,
      bool Function()? clanRank,
      bool Function()? clansOpen,
      bool Function()? callingsOpen,
      Future<void> Function()? flagsLoaded})
      : _flagsLoaded = flagsLoaded,
        _autoFirstRoll = autoFirstRoll,
        _mageMana = mageMana,
        _earlyDie = earlyDie,
        _oneStatCard = oneStatCard,
        _shortWardens = shortWardens,
        _blowCap = blowCap,
        _skillFace = skillFace,
        _calmFirst = calmFirst,
        _foeRealDice = foeRealDice,
        _clansOpen = clansOpen,
        _callingsOpen = callingsOpen,
        _earlyEmbers = earlyEmbers,
        _cheapMerchant = cheapMerchant,
        _freshBargains = freshBargains,
        _freshDoors = freshDoors,
        _mastery = mastery,
        _clanRank = clanRank,
        _coinSink = coinSink,
        _riskyGamble = riskyGamble,
        _presence = presence,
        super(const AsyncValue.loading()) {
    _load();
  }

  /// The player's automatic-first-roll setting, read as a climb begins.
  final bool Function()? _autoFirstRoll;

  /// The player's riskier-gamble setting, read as a climb begins (else the
  /// build's towerRiskyGambleOn).
  final bool Function()? _riskyGamble;

  /// The player's Presence setting, read as a climb begins (else the
  /// build's towerPresenceOn).
  final bool Function()? _presence;

  /// The player's coin-sink setting, read as a climb begins.
  final bool Function()? _coinSink;

  /// The player's builds-and-pace trials (tower_pace.dart), read as a
  /// climb begins (else the build's own).
  final bool Function()? _mageMana;
  final bool Function()? _earlyDie;
  final bool Function()? _oneStatCard;
  final bool Function()? _shortWardens;
  final bool Function()? _blowCap;
  final bool Function()? _skillFace;

  /// The calm first fight and straight ambushes (tower_calm_first.dart),
  /// read as a climb begins.
  final bool Function()? _calmFirst;

  /// The foes' own dice decide their turns (foe_real_dice.dart), read as a
  /// climb begins.
  final bool Function()? _foeRealDice;

  /// The Tower's clans from the hero (tower_clans_open.dart), read as a
  /// climb begins and as the shop sells.
  final bool Function()? _clansOpen;

  /// Every calling open (tower_clans_open.dart), read as the shop sells.
  final bool Function()? _callingsOpen;

  /// The player's Heat-and-coins-earlier trials (tower_early.dart), read as
  /// a climb begins.
  final bool Function()? _earlyEmbers;
  final bool Function()? _cheapMerchant;

  /// The player's fresher doors and Bargains trials (tower_fresh.dart), read
  /// as a climb begins.
  final bool Function()? _freshBargains;
  final bool Function()? _freshDoors;

  /// Completes once every trial switch above has its saved value (each is a
  /// PersistedFlagNotifier that loads it a moment after it is first read):
  /// awaited before a climb reads them, so a switch turned on yesterday is
  /// played today without Settings being opened first.
  final Future<void> Function()? _flagsLoaded;
  final bool Function()? _mastery;
  final bool Function()? _clanRank;

  TowerSave? _save;

  Future<void> _load() async {
    final save = _save = await TowerSave.open();
    final run = save.loadRun();
    // A climb begun under the first rules and still going: ended as a
    // retreat, its record kept, the end screen saying why.
    if (run != null) {
      if (towerRetireOldRules(run) case final retired?) {
        final progress = await save.endRun(retired);
        state = AsyncValue.data(
            TowerState(progress: progress, fightLeft: retired, oldRules: true));
        return;
      }
    }
    // A fight begun and never finished (the app closed mid-fight) starts
    // again as it began, with the same foes and dice (towerResumeFight,
    // v2.10.436); with the switch off it counts as lost, as before.
    // Two restarts at most (towerFightRestartsMax): a third close counts as
    // lost, below, as before.
    if (run != null &&
        towerFightMayRestart(run) &&
        !run.isOver &&
        towerResumeFightOn) {
      final resumed = towerResumeFight(run);
      await save.saveRun(resumed);
      state = AsyncValue.data(TowerState(
          progress: save.loadProgress(), run: resumed, fightResumed: true));
      return;
    }
    // A fight begun and never finished counts as lost: the run ends there.
    // A run saved already over (its fight's result saved as the fight
    // ended, [fightOver], and the app closed before its end screen): it
    // ends as it was, a win kept a win, a defeat its killer.
    if (run != null && (run.fightBegun || run.isOver)) {
      final ended = run.isOver ? run : towerFightLost(run);
      final before = save.loadProgress();
      final progress = await save.endRun(ended);
      state = AsyncValue.data(TowerState(
          progress: progress,
          fightLeft: ended,
          leftMidway: !run.isOver,
          heatBefore: before.heatWon,
          firstWinBonus: before.firstWinBonusOf(ended)));
      return;
    }
    // The "New" stamp: a running climb's cards taken were shown (a save
    // from before the record).
    final loaded = save.loadProgress();
    final progress = run == null
        ? loaded
        : loaded.withCardsSeen(towerCardKeys(run.taken.values));
    if (!identical(progress, loaded)) await save.saveProgress(progress);
    state = AsyncValue.data(TowerState(progress: progress, run: run));
  }

  /// The fight of the run's floor begun (its first round): saved at once,
  /// so that leaving the app mid-fight loses it (towerBeginFight).
  Future<void> beginFight() async {
    final run = _now.run;
    if (run == null) return;
    final begun = towerBeginFight(run);
    if (!identical(begun, run)) await setRun(begun);
  }

  /// The run after its fight ([next], towerAfterFight), saved the moment
  /// the fight is over, before its victory or defeat screen closes: should
  /// the app close then, the run loads as the fight left it (a win kept, a
  /// defeat with its killer), not as a fight left mid-way. Saved only: the
  /// floor screen sets the same run once the fight closes ([setRun]).
  Future<void> fightOver(TowerRun next) async {
    if (_now.run == null) return;
    final save = await _opened();
    await save.saveFightResult(next);
  }

  /// The line of [TowerState.fightResumed] shown: it is not shown again.
  void fightResumedSeen() {
    if (!_now.fightResumed) return;
    state = AsyncValue.data(TowerState(progress: _now.progress, run: _now.run));
  }

  /// The end screen of [TowerState.fightLeft] shown: it is not shown again.
  void fightLeftSeen() {
    if (_now.fightLeft == null) return;
    state = AsyncValue.data(TowerState(progress: _now.progress, run: _now.run));
  }

  Future<TowerSave> _opened() async => _save ??= await TowerSave.open();

  TowerState get _now => state.value ?? const TowerState();

  /// A new run begun (see [_start]). A second call while the first is
  /// still saving (a double tap on "Climb again") gets the same run: one
  /// climb begins.
  Future<TowerRun> start({
    required TowerData data,
    required String raceId,
    required String professionId,
    int? seed,
    int heat = 0,
    Set<TowerHeatRule>? carte,
    String? friend,
    String? sworn,
    bool descent = false,
  }) =>
      _starting ??= _start(
        data: data,
        raceId: raceId,
        professionId: professionId,
        seed: seed,
        heat: heat,
        carte: carte,
        friend: friend,
        sworn: sworn,
        descent: descent,
      ).whenComplete(() => _starting = null);

  Future<TowerRun>? _starting;

  /// Whether a new run is being begun and saved ([start]).
  bool get starting => _starting != null;

  /// A new run begun with this people, calling and clan, at Heat [heat]
  /// (TowerRun.heat; 0, the plain climb, by default until the door's picker
  /// passes one): a Heat not open (TowerProgress.isHeatOpen) starts at the
  /// highest open one. It wears the perks chosen at the door
  /// (TowerProgress.wornPerks, [wear]); [friend] is Old friend's clan (one
  /// of the pool; null, the one the seed points to). [carte] picks Heat
  /// à la carte's rules instead (tower_heat_carte.dart; fixed for the whole
  /// climb), when open and valid; else [heat] is played. [sworn] starts it
  /// sworn to that clan when clan rank 4 opens it (tower_clan_rank.dart,
  /// towerClanStartOathsOf); ignored otherwise.
  Future<TowerRun> _start({
    required TowerData data,
    required String raceId,
    required String professionId,
    int? seed,
    int heat = 0,
    Set<TowerHeatRule>? carte,
    String? friend,
    String? sworn,
    bool descent = false,
  }) async {
    final save = await _opened();
    await _flagsLoaded?.call();
    final progress = _now.progress;
    // Clan rank (tower_clan_rank.dart): the ranks the climb keeps, and the
    // oath it may start with.
    final clanRank = _clanRank?.call() ?? towerClanRankOn;
    final clanRanks = towerClanRanksFor(progress.favour, on: clanRank);
    // The clans that may offer their oath on the way up (v1.855): the
    // record's, or with the clans open the hero's (tower_clans_open.dart).
    final pool = towerStartPoolFor(progress, raceId, professionId, data,
        on: _clansOpen?.call());
    final oath = sworn != null &&
            towerStartOathsFor(progress, raceId, professionId, data,
                    clansOpen: _clansOpen?.call(), ranked: clanRank)
                .contains(sworn)
        ? sworn
        : '';
    final runSeed = seed ?? Random().nextInt(1 << 31);
    // The one start of a new climb or descent (tower_begin.dart), the
    // simulator's too: a descent with every Descent rule of today's
    // (descentStart; until v2.10.54x the app built it here without them).
    var started = towerBeginRun(
      seed: runSeed,
      raceId: raceId,
      professionId: professionId,
      progress: progress,
      data: data,
      descent: descent,
      clanId: oath,
      clanPool: pool,
      // A descent clamps the rules to its own (towerDescentRules) and keeps
      // the flags of every rule asked.
      rules: towerRulesLive,
      heat: switch (carte == null ? null : towerCarteHeatOf(carte)) {
        final picked? when progress.isHeatOpen(picked) => picked,
        // The Heat step's pick, à la carte's included (v2.10.45x, the
        // December review: an à la carte Heat was dropped here and the climb
        // began at the highest ladder Heat); isHeatOpen checks it is valid
        // and open.
        _ => progress.isHeatOpen(heat) ? heat : progress.heatOpen,
      },
      friend: friend ?? '',
    );
    started = started.copyWith(
        autoFirstRoll: _autoFirstRoll?.call() ?? false,
        riskyGamble: _riskyGamble?.call(),
        presence: _presence?.call(),
        coinSink: _coinSink?.call(),
        mageMana: _mageMana?.call(),
        earlyDie: _earlyDie?.call(),
        oneStatCard: _oneStatCard?.call(),
        shortWardens: _shortWardens?.call(),
        blowCap: _blowCap?.call(),
        skillFace: _skillFace?.call(),
        calmFirst: _calmFirst?.call(),
        foeRealDice: _foeRealDice?.call(),
        earlyEmbers: _earlyEmbers?.call(),
        cheapMerchant: _cheapMerchant?.call(),
        freshBargains: _freshBargains?.call(),
        freshDoors: _freshDoors?.call());
    // Calling mastery (tower_mastery.dart): its rank 2 die from the
    // calling's points, when the trial is on.
    final mastery = _mastery?.call() ?? towerMasteryOn;
    final run = started.copyWith(
        clanRank: clanRank,
        clanRanks: clanRanks,
        mastery: mastery,
        masteryDie: towerMasteryDieFor(
            professionId, progress.masteryOf(professionId),
            on: mastery));
    await save.saveRun(run);
    // The "New" stamp: the hero's starting kit is shown.
    final hero = towerHeroOf(run, data);
    final shown = progress.withCardsSeen(towerKitCardKeys(
        dice: hero.ownedDice.keys,
        skills: hero.unlockedSkillIds,
        spells: [for (final s in hero.knownSpells) s.id],
        gear: hero.equippedItemIds));
    if (!identical(shown, progress)) await save.saveProgress(shown);
    state = AsyncValue.data(TowerState(progress: shown, run: run));
    return run;
  }

  /// The run as it is after a move (saved at once).
  Future<void> setRun(TowerRun run) async {
    final save = await _opened();
    await save.saveRun(run);
    final before = _now.run;
    final last = run.lastEvent;
    if (last != null && last != before?.lastEvent) _newEvent = last;
    state = AsyncValue.data(TowerState(progress: _now.progress, run: run));
    // What the move changed, for the screens to show it as it happens
    // (tower_change.dart; towerChangesProvider). The fight's health, noted
    // by the floor screen's fight just before, goes with its move.
    final fight = _fightHealth;
    _fightHealth = null;
    final change = towerChangeOf(before, run, fight: fight);
    if (change != null && !_changes.isClosed) _changes.add(change);
    // The "New" stamp: an offer left (a card taken, refused, rerolled, the
    // table closed) was shown; one still on the table stays new.
    if (before != null &&
        before.offer.isNotEmpty &&
        !_sameCards(before.offer, run.offer)) {
      await _setProgress(
          _now.progress.withCardsSeen(towerCardKeys(before.offer)));
    }
  }

  static bool _sameCards(List<TowerReward> a, List<TowerReward> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// The "New" stamp: [cards] shown at a stall or a merchant (the screen
  /// calls it as it shows them), saved; a card there is not new in the next
  /// loot.
  Future<void> cardsShown(Iterable<TowerReward> cards) =>
      _setProgress(_now.progress.withCardsSeen(towerCardKeys(cards)));

  /// The "New" stamp: the Ash Marks shop's [unlocks] shown (their dice and
  /// items), saved.
  Future<void> unlocksShown(Iterable<TowerUnlock> unlocks) =>
      _setProgress(_now.progress.withCardsSeen({
        for (final u in unlocks)
          if (towerUnlockCardKey(u) case final key?) key,
      }));

  /// The fight just played: the hero's health as it began ([before]), as
  /// the fight left it ([left]), and after the floor's recovery ([after]):
  /// carried by the next move's change ([setRun]).
  void noteFight({required int before, required int left, required int after}) {
    _fightHealth = TowerFightHealth(
        damage: (before - left).clamp(0, before), recovery: after - left);
  }

  TowerFightHealth? _fightHealth;

  final StreamController<TowerChange> _changes =
      StreamController<TowerChange>.broadcast();

  /// Each move's change of the run ([TowerChange]), as it is saved. A
  /// screen listens (towerChangesProvider) to show it as it happens.
  Stream<TowerChange> get changes => _changes.stream;

  @override
  void dispose() {
    _changes.close();
    super.dispose();
  }

  /// The run's hero rolling its die [dieId] from the next fight on
  /// (towerChooseDie), saved at once; nothing when it does not own it.
  Future<void> chooseDie(String dieId, {required TowerData data}) async {
    final run = _now.run;
    if (run == null) return;
    final chosen = towerChooseDie(run, data, dieId);
    if (!identical(chosen, run)) await setRun(chosen);
  }

  /// The last event's result made by a move of this session (setRun), its
  /// d20 not yet shown: the only one that tumbles. A result read from the
  /// save (Continue climb) was rolled and shown already: it is set down.
  TowerEventResult? _newEvent;

  /// [result] was rolled by a move just made, its d20 still to tumble.
  bool eventIsNew(TowerEventResult result) => _newEvent == result;

  /// The new result's d20 shown: it is not rolled again (nothing saved: the
  /// roll itself was saved when it was made).
  void markEventShown() => _newEvent = null;

  /// [run] ended: its marks banked, the run cleared. Returns the record
  /// with them.
  Future<TowerProgress> end(TowerRun run) async {
    final save = await _opened();
    final progress = await save.endRun(run);
    state = AsyncValue.data(TowerState(progress: progress));
    return progress;
  }

  /// The unlock [id] bought, if its marks and its need are there.
  Future<void> buy(String id) {
    // With the clans open no clan is bought, with the callings open no
    // calling (tower_clans_open.dart).
    final unlock = towerUnlockOf(id);
    if (unlock != null &&
        !towerUnlockOffered(unlock,
            on: _clansOpen?.call(), callings: _callingsOpen?.call())) {
      return Future.value();
    }
    return _setProgress(_now.progress.buy(id));
  }

  /// The record changed to [progress] (saved), nothing when it is the same.
  Future<void> _setProgress(TowerProgress progress) async {
    if (identical(progress, _now.progress)) return;
    final save = await _opened();
    await save.saveProgress(progress);
    state = AsyncValue.data(TowerState(progress: progress, run: _now.run));
  }

  // The marks shop after the tree and the coins (v2.10.0,
  // docs/simulation/tower-coins.md).

  /// Perk [id] bought (TowerProgress.buyPerk: the tree full, its marks in
  /// hand), worn at once when a slot is free.
  Future<void> buyPerk(String id) => _setProgress(_now.progress.buyPerk(id));

  /// The perks [ids] worn on the next climbs (owned ones, the first
  /// towerPerkSlots: one).
  Future<void> wearPerks(Iterable<String> ids) =>
      _setProgress(_now.progress.wear(ids));

  /// Perk [id] put on or taken off (TowerProgress.toggleWorn).
  Future<void> toggleWorn(String id) =>
      _setProgress(_now.progress.toggleWorn(id));

  /// Trim [id] bought (TowerProgress.buyTrim) and shown.
  Future<void> buyTrim(String id) => _setProgress(_now.progress.buyTrim(id));

  /// Trim [id] shown on the banner (an owned one), or none (null).
  Future<void> showTrim(String? id) => _setProgress(_now.progress.showTrim(id));

  /// The run changed by [move] (saved), nothing when it is the same.
  Future<void> _moveRun(TowerRun Function(TowerRun run) move) async {
    // One move at a time: a second tap while the first is saved (a pouch
    // opened twice) would move the run as it was before the first.
    if (_moving) return;
    final run = _now.run;
    if (run == null) return;
    final moved = move(run);
    if (identical(moved, run)) return;
    _moving = true;
    try {
      await setRun(moved);
    } finally {
      _moving = false;
    }
  }

  bool _moving = false;

  /// Pouch [index] of the table opened (rules 7's pouches, towerOpenPouch):
  /// its cards on the table, saved.
  Future<void> openPouch(int index, {required TowerData data}) =>
      _moveRun((run) => towerOpenPouch(run, data, index));

  /// Door [index] of the fork's door step taken (rules 12, towerTakeDoor).
  Future<void> takeDoor(int index, {required TowerData data}) =>
      _moveRun((run) => towerTakeDoor(run, data, index));

  /// The table rerolled for its price in coins (towerReroll).
  Future<void> reroll({required TowerData data}) =>
      _moveRun((run) => towerReroll(run, data));

  /// Card [index] of the table banished for its price (towerBanish).
  Future<void> banish(int index) => _moveRun((run) => towerBanish(run, index));

  /// Card [index] of the stall's boon taken (towerTakeStallBoon).
  Future<void> takeStallBoon(int index) =>
      _moveRun((run) => towerTakeStallBoon(run, index));

  /// The setback's check waiting on the floor (TowerRun.checkPending, the
  /// event modal) rolled and the run moved on (towerResolveCheck), saved;
  /// its result is new this session (eventIsNew), so its d20 tumbles once.
  Future<void> resolveCheck({required TowerData data}) =>
      _moveRun((run) => towerResolveCheck(run, data));

  /// Rules 4, Purse's pedlar: a potion bought for its coins on the landing
  /// (towerBuyPotion; the button shows while towerCanBuyPotion).
  Future<void> buyPotion() => _moveRun(towerBuyPotion);

  /// The pedlar's "Go on": declined on this landing (towerDeclinePedlar),
  /// saved, so a resume doesn't ask again.
  Future<void> declinePedlar() => _moveRun(towerDeclinePedlar);

  /// A new skill on a face (tower_skill_face.dart, TowerLandingStep
  /// .placeSkill): the waiting skill set on face [faceIndex] of the die in
  /// play (one of towerSkillFacesOf, not a locked one), the skill there
  /// lost. Saved.
  Future<void> placeSkill(int faceIndex, {required TowerData data}) =>
      _moveRun((run) => towerPlaceSkill(run, data, faceIndex));

  /// The landing's last step (TowerLandingStep.fight): the fight with die
  /// [dieId], picked with the Fight button. The die is chosen and saved
  /// (chooseDie) when it isn't the one in play; returns the run to fight
  /// (the floor screen then launches it). Nothing when there is no run.
  Future<TowerRun?> fight(String dieId, {required TowerData data}) async {
    await chooseDie(dieId, data: data);
    return _now.run;
  }

  /// The loot's piece of gear waiting (TowerRun.pendingGear) worn, even when
  /// worse (towerEquip); the climb goes on.
  Future<void> equipGear({required TowerData data}) =>
      _moveRun((run) => towerEquip(run, data));

  /// The loot's piece of gear waiting dropped (towerDiscard); the climb goes
  /// on.
  Future<void> discardGear({required TowerData data}) =>
      _moveRun((run) => towerDiscard(run, data));
}

final towerProvider =
    StateNotifierProvider<TowerController, AsyncValue<TowerState>>(
        (ref) => TowerController(
            autoFirstRoll: () => ref.read(towerAutoFirstRollProvider),
            foeRealDice: () => ref.read(towerFoeRealDiceProvider),
            flagsLoaded: () => Future.wait([
                  for (final flag in [
                    towerAutoFirstRollProvider,
                    towerFoeRealDiceProvider,
                  ])
                    ref.read(flag.notifier).loaded,
                ])));

/// Each move's change of the climb (tower_change.dart's [TowerChange]):
/// the floor, the health, the coins, the XP, the cards gained, the event's
/// result, the door taken and a fight's damage and recovery, as each move
/// is saved. Read-only: listen with
/// `ref.listen(towerChangesProvider, (_, next) => next.whenData(...))`.
final towerChangesProvider = StreamProvider<TowerChange>(
    (ref) => ref.watch(towerProvider.notifier).changes);

/// How a floor's fight ended.
class TowerFightResult {
  const TowerFightResult(
      {required this.won,
      required this.healthLeft,
      this.potionsLeft,
      this.antidotesLeft,
      this.rounds,
      this.recap,
      this.goblinUses,
      this.goblinParts,
      this.goblinSpent = 0,
      this.trollNight,
      this.voidkinDebt});

  final bool won;

  /// The hero's health when the fight ended.
  final int healthLeft;

  /// The potions and antidotes it left (v1.860, the bag's); null, as it
  /// was.
  final int? potionsLeft;
  final int? antidotesLeft;

  /// The rounds the fight took (floor events PR 2, a rival's floor); null,
  /// not counted.
  final int? rounds;

  /// The blows the hero took (the death recap, fight_recap.dart): a fight
  /// lost leaves its killer through towerAfterFight; null, none recorded.
  final FightRecap? recap;

  /// What the fight's people rule carries to the next fight (rules 39,
  /// TowerFightSession.people): the goblin's count, the troll's sky, the
  /// voidkin's debt; null, not this people's (the run keeps its own).
  final int? goblinUses;
  final int? goblinParts;
  final int goblinSpent;
  final bool? trollNight;
  final int? voidkinDebt;
}

/// Plays the fight of [run]'s floor and says how it ended; null when it was
/// fought (Back before the first roll).
typedef TowerFightLauncher = Future<TowerFightResult?> Function(
    BuildContext context, TowerRun run, TowerData data);

/// The fight of a floor: [towerFightFor] plays it for real. Tests give a
/// fake (or null: not fought).
final towerFightLauncherProvider = Provider<TowerFightLauncher>(
    (ref) => (context, run, data) => towerFightFor(ref, context, run, data));
