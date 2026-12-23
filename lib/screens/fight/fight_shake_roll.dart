part of '../fight_screen.dart';

/// Shake to throw (v2.10.450, tower_shake_throw.dart): a shake of the phone
/// throws as the "Roll Dice" button does, by the same code, only when that
/// button would.
extension _FightShakeRoll on _FightScreenState {
  /// Whether a shake may throw now: a Tower fight (not its practice), the
  /// round's first throw (never a reroll: [_awaitingDecision] and
  /// [_rollCount] say one is thrown), the button active (no foes' turn, no
  /// roll or landing under way, no fast rounds), and nothing over the
  /// fight (a sheet, a dialog, the tutorial's tour).
  bool _shakeArmed(bool anyDieAvailable) =>
      widget.modifiers.tower &&
      widget.modifiers.practiceFaces.isEmpty &&
      anyDieAvailable &&
      !_over &&
      !_quick &&
      !_rolling &&
      !_settlingRound &&
      !_landing &&
      !_foePhase &&
      !_foeTurn &&
      !_fastRunning &&
      !_awaitingDecision &&
      _rollCount == 0 &&
      (ModalRoute.of(context)?.isCurrent ?? true);

  /// The shake's listener (no room on screen): it throws with
  /// [_rollDice], the button's own call, after checking once more.
  Widget _buildShakeThrow(bool anyDieAvailable, Map<String, dynamic> dice,
          Map<String, dynamic> skills, Map<String, dynamic> items) =>
      TowerShakeThrow(
        armed: _shakeArmed(anyDieAvailable),
        onShake: () {
          if (!mounted || !_shakeArmed(anyDieAvailable)) return;
          _rollDice(dice, skills, items);
        },
      );
}
