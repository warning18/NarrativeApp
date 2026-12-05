import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/tower/tower_skill_face.dart' show towerSkillFaceOn;

/// An on/off setting saved in [SharedPreferences] under [prefsKey]. It
/// starts at [defaultValue] and takes the saved value a moment later;
/// anything that reads it once, at the start of something long (a ship
/// battle's clock), awaits [loaded] first so a player's choice is never
/// missed after a restart.
class PersistedFlagNotifier extends StateNotifier<bool> {
  PersistedFlagNotifier(this.prefsKey, {required bool defaultValue})
      : _defaultValue = defaultValue,
        super(defaultValue) {
    loaded = _load();
  }

  final String prefsKey;
  final bool _defaultValue;

  /// Completes once the saved value (if any) is in [state].
  late final Future<void> loaded;

  /// Set when the player changes it before the saved value arrives: the
  /// choice just made wins over the stale saved one.
  bool _changed = false;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (_changed || !mounted) return;
    state = prefs.getBool(prefsKey) ?? _defaultValue;
  }

  Future<void> setEnabled(bool enabled) async {
    _changed = true;
    state = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(prefsKey, enabled);
  }
}

StateNotifierProvider<PersistedFlagNotifier, bool> _flag(
        String prefsKey, bool defaultValue) =>
    StateNotifierProvider<PersistedFlagNotifier, bool>(
        (ref) => PersistedFlagNotifier(prefsKey, defaultValue: defaultValue));

/// Whether the screen should briefly shake when the player takes damage
/// in combat, or a mighty blow lands. Defaults to on.
final trembleEnabledProvider = _flag('combat_tremble_enabled', true);

/// Whether the hero breathes (and walks in) where they stand, from Art's
/// strips (widgets/hero_anim.dart); off, the still figure stays. On by default.
final heroIdleAnimProvider = _flag('hero_idle_anim', true);

/// Whether the post-fight spoils chest opens itself with every slot
/// already revealed, instead of waiting for the player's tap. Defaults to
/// off (the tap is the point).
final chestAutoOpenProvider = _flag('combat_chest_auto_open', false);

/// Whether a Tower fight's rounds open with the dice already rolled, so the
/// first tap is Confirm or Reroll (the F8 note's A,
/// docs/proposals/tower-fight-taps.md). Defaults to off. A climb takes it
/// as it begins (TowerRun.autoFirstRoll): changing it mid-climb waits for
/// the next one.
final towerAutoFirstRollProvider = _flag('tower_auto_first_roll', false);

/// Whether the Tower's fast rounds play an easy floor's fight by themselves
/// (the F8 note's C, tower_fast_rounds.dart): the fight's FAST pill is this
/// switch, kept from one fight to the next. Defaults to off. Only floors
/// that offer them (no warden or boss, Heat 3 or less) and a hero above half
/// health play fast.
final towerFastRoundsProvider = _flag('tower_fast_rounds', false);

/// Whether a new Tower climb plays the riskier gamble (tower_rules4.dart's
/// towerRiskyGambleLootWeights: about a third of the gambles taken go
/// bad), for the user to try before it is the default (the user's answer
/// to Core's deep review, 3 December 2026). Defaults to off; a climb takes
/// it as it begins (TowerRun.riskyGamble).
final towerRiskyGambleProvider = _flag('tower_risky_gamble', false);

/// Whether a new Tower climb plays Presence (tower_presence.dart: the
/// hero's Charisma makes an ordinary floor's foes waver sooner), for the
/// user to try before it is the default (3 December 2026). Defaults to off;
/// a climb takes it as it begins (TowerRun.presence).
final towerPresenceProvider = _flag('tower_presence', false);

/// Whether a new Tower climb plays the coin sink (tower_coin_sink.dart: a
/// stall's 2nd and 3rd boon, Smith a face from floor 21), for the user to try
/// before it is the default (3 December 2026). Defaults to off; a climb takes
/// it as it begins (TowerRun.coinSink).
final towerCoinSinkProvider = _flag('tower_coin_sink', false);

/// Builds and pace (tower_pace.dart, the user's go of 4 December 2026): four
/// trials, each off by default; a climb takes them as it begins (TowerRun
/// .mageMana, earlyDie, oneStatCard, shortWardens).
final towerMageManaProvider = _flag('tower_mage_mana', true);
final towerEarlyDieProvider = _flag('tower_early_die', true);
final towerOneStatCardProvider = _flag('tower_one_stat_card', true);
final towerShortWardensProvider = _flag('tower_short_wardens', true);

/// Heat and coins earlier (tower_early.dart, the user's decision of 4
/// December 2026): two trials, each off; a climb takes them as it begins
/// (TowerRun.earlyEmbers, cheapMerchant).
final towerEarlyEmbersProvider = _flag('tower_early_embers', true);
final towerCheapMerchantProvider = _flag('tower_cheap_merchant', true);

/// Fresher doors and Bargains (tower_fresh.dart, the user's go of 4 December
/// 2026): two trials, on since v2.10.151 (the user's decision); a climb takes
/// them as it begins (TowerRun.freshBargains, freshDoors).
final towerFreshBargainsProvider = _flag('tower_fresh_bargains', true);
final towerFreshDoorsProvider = _flag('tower_fresh_doors', true);

/// Calling mastery (tower_mastery.dart, the user's go of 4 December 2026): a
/// trial, off; a climb takes it as it begins (TowerRun.mastery). The points
/// are counted either way.
final towerMasteryProvider = _flag('tower_mastery', true);

/// The blow cap (tower_gentle_start.dart, the user's decision of 4 December
/// 2026): a trial, on; a climb takes it as it begins (TowerRun.blowCap).
final towerBlowCapProvider = _flag('tower_blow_cap', true);

/// A new skill on a face the player chooses (tower_skill_face.dart, the
/// user's answers of 5 December 2026): on by default since v2.10.200 (the
/// user's call), the Settings row turns it off; a climb takes it as it
/// begins (TowerRun.skillFace).
final towerSkillFaceProvider = _flag('tower_skill_face', towerSkillFaceOn);

/// The climb's first fight a plain one and its ambushes straight into
/// their fight (tower_calm_first.dart): a trial, off; a climb takes it as it
/// begins (TowerRun.calmFirst).
final towerCalmFirstProvider = _flag('tower_calm_first', false);

/// The foes' own dice decide their turns (foe_real_dice.dart, the user's
/// Option B): a trial, off; a climb takes it as it begins
/// (TowerRun.foeRealDice).
final towerFoeRealDiceProvider = _flag('tower_foe_real_dice', false);

/// The Tower's clans from the hero (tower_clans_open.dart, the user's
/// request of 5 December 2026): a trial, off; a climb takes its pool as it
/// begins (TowerRun.clanPool).
final towerClansOpenProvider = _flag('tower_clans_open', false);

/// Every calling open in the Tower from the first climb
/// (tower_clans_open.dart): a trial, off.
final towerCallingsOpenProvider = _flag('tower_callings_open', false);

/// Clan rank (tower_clan_rank.dart, the user's go of 4 December 2026): a
/// trial, off; a climb takes it as it begins (TowerRun.clanRank). The
/// favour is counted either way.
final towerClanRankProvider = _flag('tower_clan_rank', false);

/// Whether alignment has consequences on the road: angels hunting an
/// Evil character, demons hunting a Good one, and temptations courting a
/// Neutral one (see alignment_events.dart). Defaults to on.
final alignmentHuntersEnabledProvider =
    _flag('alignment_hunters_enabled', true);

/// Whether companions aim their own strikes in a pack fight (focus fire on
/// the player's target, else the weakest enemy) or the player picks every
/// party member's target by hand. Defaults to on.
final companionAutoTargetProvider = _flag('combat_companion_auto_target', true);

/// Whether fights draw their effects on screen: each skill's and spell's
/// own effect, shields, heals, statuses, and the floating numbers.
/// Defaults to on.
final combatEffectsEnabledProvider = _flag('combat_effects_enabled', true);

/// Whether a ship battle's turns are timed (see shipTurnSeconds): on by
/// default; off, a turn waits for End turn. A battle reads it once, after
/// [PersistedFlagNotifier.loaded].
final shipTurnTimerProvider = _flag('ship_turn_timer_enabled', true);

/// How a ship battle's aimed shot plays (a long press on an enemy room):
/// the marker at its usual speed, slower, or no aimed shots at all (a
/// long press then does nothing, and every shot is a plain one).
enum AimedShots { normal, slow, off }

/// One sweep of the aim bar's marker, for [AimedShots.normal] or slow.
Duration aimSweepFor(AimedShots setting) => setting == AimedShots.slow
    ? const Duration(milliseconds: 1600)
    : const Duration(milliseconds: 900);

class _AimedShotsNotifier extends StateNotifier<AimedShots> {
  _AimedShotsNotifier() : super(AimedShots.normal) {
    _load();
  }

  static const String prefsKey = 'ship_aimed_shots';
  bool _changed = false;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (_changed || !mounted) return;
    final saved = prefs.getString(prefsKey);
    state = AimedShots.values
        .firstWhere((v) => v.name == saved, orElse: () => AimedShots.normal);
  }

  Future<void> set(AimedShots value) async {
    _changed = true;
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, value.name);
  }
}

/// How aimed shots play in ship battles (see [AimedShots]).
final aimedShotsProvider =
    StateNotifierProvider<_AimedShotsNotifier, AimedShots>(
        (ref) => _AimedShotsNotifier());

/// How fast the dice of a fight are thrown (v1.679): the default is slow
/// enough to watch them tumble and land; 2x and 4x divide every wait of
/// the throw by two or four.
enum DiceSpeed {
  normal(1),
  double(2),
  quad(4);

  const DiceSpeed(this.factor);
  final int factor;
}

/// The throw of the dice, before the faces read: they are flung, bounce, roll
/// over their edges at least a full turn and settle, at a pace the eye can
/// follow (v2.10.19; 880 ms for the drop of v2.10.16, 650 ms before v1.679 and
/// 1.4 s until v2.10.15).
const Duration diceThrowBase = Duration(milliseconds: 1700);

/// How long the dice rest on the board with their faces up before they can
/// be tapped.
const Duration diceLandBase = Duration(milliseconds: 450);

/// [base] at [speed]: the default divided by 2 or 4.
Duration diceTimeFor(Duration base, DiceSpeed speed) =>
    Duration(microseconds: base.inMicroseconds ~/ speed.factor);

class _DiceSpeedNotifier extends StateNotifier<DiceSpeed> {
  _DiceSpeedNotifier() : super(DiceSpeed.normal) {
    _load();
  }

  static const String prefsKey = 'combat_dice_speed';
  bool _changed = false;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (_changed || !mounted) return;
    final saved = prefs.getString(prefsKey);
    state = DiceSpeed.values
        .firstWhere((v) => v.name == saved, orElse: () => DiceSpeed.normal);
  }

  Future<void> set(DiceSpeed value) async {
    _changed = true;
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, value.name);
  }
}

/// How fast a fight's dice are thrown (see [DiceSpeed]).
final diceSpeedProvider = StateNotifierProvider<_DiceSpeedNotifier, DiceSpeed>(
    (ref) => _DiceSpeedNotifier());

/// Whether a story choice that moves the clans says so, in a muted line
/// under it: "Vigil +5 · Dominion −5" (v1.195, see politicsHint). A
/// choice whose consequences are hidden never does. Defaults to on.
final politicsHintsEnabledProvider = _flag('politics_hints_enabled', true);
