import 'package:flutter_riverpod/flutter_riverpod.dart'
    show Provider, WidgetRef;
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/fight_pace.dart';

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
  String prefsKey,
  bool defaultValue,
) =>
    StateNotifierProvider<PersistedFlagNotifier, bool>(
      (ref) => PersistedFlagNotifier(prefsKey, defaultValue: defaultValue),
    );

/// Whether the screen should briefly shake when the player takes damage
/// in combat, or a mighty blow lands. Defaults to on.
final trembleEnabledProvider = _flag('combat_tremble_enabled', true);

/// Whether the one-line description of a die's face has been shown (the first
/// tap on a die of a fight, once: v2.10.269). Off until then.
final faceTipSeenProvider = _flag('fight_face_tip_seen', false);

/// Whether the new fight page's "Tap a foe to aim" hint has been shown (a
/// first fight against two foes or more, once). Off until then.
final aimHintSeenProvider = _flag('fight_aim_hint_seen', false);

/// Whether the new fight page's "Tap to hurry" hint has been shown (the
/// foes' turn of a first fight, once). Off until then.
final hurryHintSeenProvider = _flag('fight_hurry_hint_seen', false);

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

/// The foes' own dice decide their turns (foe_real_dice.dart, the user's
/// Option B): on by default since v2.10.393 (the user's "enemy die like the
/// player's"); a climb takes it as it begins (TowerRun.foeRealDice).
final towerFoeRealDiceProvider = _flag('tower_foe_real_dice', true);

/// Whether alignment has consequences on the road: angels hunting an
/// Evil character, demons hunting a Good one, and temptations courting a
/// Neutral one (see alignment_events.dart). Defaults to on.
final alignmentHuntersEnabledProvider = _flag(
  'alignment_hunters_enabled',
  true,
);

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
    state = AimedShots.values.firstWhere(
      (v) => v.name == saved,
      orElse: () => AimedShots.normal,
    );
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
  (ref) => _AimedShotsNotifier(),
);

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
    state = DiceSpeed.values.firstWhere(
      (v) => v.name == saved,
      orElse: () => DiceSpeed.normal,
    );
    PaceNow.fastForward = state != DiceSpeed.normal;
  }

  Future<void> set(DiceSpeed value) async {
    _changed = true;
    state = value;
    PaceNow.fastForward = value != DiceSpeed.normal;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, value.name);
  }
}

/// How fast a fight's dice are thrown (see [DiceSpeed]).
final diceSpeedProvider = StateNotifierProvider<_DiceSpeedNotifier, DiceSpeed>(
  (ref) => _DiceSpeedNotifier(),
);

class _PaceNotifier extends StateNotifier<FightPace> {
  _PaceNotifier(this.prefsKey, {required this.isAction})
      : super(FightPace.normal) {
    _load();
  }

  final String prefsKey;
  final bool isAction;
  bool _changed = false;

  void _publish(FightPace v) {
    if (isAction) {
      PaceNow.chosenAction = v.factor;
    } else {
      PaceNow.chosenAnim = v.factor;
    }
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (_changed || !mounted) return;
    final saved = prefs.getString(prefsKey);
    state = FightPace.values.firstWhere(
      (v) => v.name == saved,
      orElse: () => FightPace.normal,
    );
    _publish(state);
  }

  Future<void> set(FightPace value) async {
    _changed = true;
    state = value;
    _publish(value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, value.name);
  }
}

/// The pace of a fight's turns (see [FightPace]).
final actionPaceProvider = StateNotifierProvider<_PaceNotifier, FightPace>(
  (ref) => _PaceNotifier('fight_action_pace', isAction: true),
);

/// The speed of a fight's animations (see [FightPace]).
final animPaceProvider = StateNotifierProvider<_PaceNotifier, FightPace>(
  (ref) => _PaceNotifier('fight_anim_pace', isAction: false),
);

/// The one fight speed the settings show (the UX review of 26 December): the
/// three older settings (the dice speed, the action pace, the animation speed)
/// measured one thing three ways. [slow], [normal] and [fast] are the paces,
/// [faster] and [fastest] the dice at 2x and 4x (which override the paces).
enum FightSpeed {
  slow(DiceSpeed.normal, FightPace.slow),
  normal(DiceSpeed.normal, FightPace.normal),
  fast(DiceSpeed.normal, FightPace.fast),
  faster(DiceSpeed.double, FightPace.fast),
  fastest(DiceSpeed.quad, FightPace.fast);

  const FightSpeed(this.dice, this.pace);

  /// What it sets: the dice speed and both paces.
  final DiceSpeed dice;
  final FightPace pace;

  /// The speed the three older settings come to, the nearest: a dice speed
  /// above 1x wins; else the action pace (the animation speed follows it).
  static FightSpeed of(DiceSpeed dice, FightPace action) => switch (dice) {
        DiceSpeed.double => faster,
        DiceSpeed.quad => fastest,
        DiceSpeed.normal => switch (action) {
            FightPace.slow => slow,
            FightPace.normal => normal,
            FightPace.fast => fast,
          },
      };
}

/// The fight speed now, from the three settings (an old choice is carried to
/// the nearest speed).
final fightSpeedProvider = Provider<FightSpeed>(
  (ref) => FightSpeed.of(
    ref.watch(diceSpeedProvider),
    ref.watch(actionPaceProvider),
  ),
);

/// Sets the three settings to [speed].
Future<void> setFightSpeed(WidgetRef ref, FightSpeed speed) async {
  await ref.read(diceSpeedProvider.notifier).set(speed.dice);
  await ref.read(actionPaceProvider.notifier).set(speed.pace);
  await ref.read(animPaceProvider.notifier).set(speed.pace);
}

/// Whether a story choice that moves the clans says so, in a muted line
/// under it: "Vigil +5 · Dominion −5" (v1.195, see politicsHint). A
/// choice whose consequences are hidden never does. Defaults to on.
final politicsHintsEnabledProvider = _flag('politics_hints_enabled', true);
