part of '../fight_screen.dart';

/// The Tower's automatic first roll (the F8 note's A,
/// docs/proposals/tower-fight-taps.md; UX's picture,
/// docs/proposals/tower-fight-taps/option-a-first-roll-automatic.png): with
/// [EncounterModifiers.autoFirstRoll], each party round opens with the dice
/// rolled, so the first tap is Confirm or Reroll. The round's state before
/// the roll, the dice, the face row and the buttons are unchanged; the
/// stamp "Round N · rolled" says the round rolled by itself. Never under a
/// sheet or a dialog, never in a quick resolve, once a round.
extension _FightAutoRoll on _FightScreenState {
  /// Arms the first roll of the round just begun: as soon as the round has
  /// opened (the moment its Roll button would take a tap), if it is still
  /// waiting on its first roll. No beat of its own, so a round rolled for
  /// the player is never slower than one rolled by hand (QA's measure,
  /// v2.10.124: it waited 300 ms + 220 ms a foe more).
  void _armAutoFirstRoll() {
    // Fast rounds roll for themselves only while they run: switched on but
    // not running (the hero at half health or under, so none started), the
    // round is this roll's, or it would wait on "Rolling…" with the die
    // unrolled (the Player's playtest, December 2026). A fast run starting
    // first is caught again below (_fastRunning).
    if (!widget.modifiers.autoFirstRoll || _over || _quick || _fastRunning) {
      return;
    }
    final round = _roundsStarted;
    if (round <= _autoRolledRound) return;
    // Rolled for the player is never slower than by hand, and a tap on Roll
    // lands the foes' dice at once (fight_foe_dice.dart): so does this, and
    // the icons are there under the bars.
    if (_foePhase && !_foeTurn) _closeFoePhase();
    // After the call that opened the round has set it up.
    Future<void>.delayed(Duration.zero, () => _autoFirstRollFor(round));
  }

  Future<void> _autoFirstRollFor(int round, [int tries = 0]) async {
    if (!mounted ||
        _over ||
        _quick ||
        _fastRunning ||
        _roundsStarted != round ||
        round <= _autoRolledRound ||
        _rolling ||
        _foePhase ||
        _foeTurn ||
        _settlingRound ||
        _awaitingDecision ||
        _rollCount != 0) {
      return;
    }
    // A sheet or a dialog over the fight: the roll waits for it to close.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) {
      if (tries < 480) {
        Future<void>.delayed(const Duration(milliseconds: 250),
            () => _autoFirstRollFor(round, tries + 1));
      }
      return;
    }
    final dice = ref.read(localizedDbProvider(diceSchema)).value;
    final skills = ref.read(localizedDbProvider(skillsSchema)).value;
    final items = ref.read(localizedDbProvider(itemsSchema)).value;
    if (dice == null || skills == null || items == null) return;
    _autoRolledRound = round;
    _update(() => _autoStampRound = round);
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (mounted && _autoStampRound == round) {
        _update(() => _autoStampRound = null);
      }
    });
    await _rollDice(dice, skills, items);
  }

  /// The stamp over the dice board while a round rolls by itself: "Round
  /// N · rolled". It takes no touch (a tap on the board lands the dice).
  Widget _buildAutoRollStamp() {
    final round = _autoStampRound;
    final text = trFor(ref.watch(appLanguageProvider), 'fight_auto_rolled')
        .replaceAll('{n}', '${round ?? _roundsStarted}')
        .toUpperCase();
    return IgnorePointer(
      child: Align(
        alignment: Alignment.topCenter,
        child: AnimatedOpacity(
          key: const Key('fight_auto_roll_stamp'),
          opacity: round == null ? 0 : 1,
          duration: _still ? Duration.zero : const Duration(milliseconds: 150),
          child: Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: inkBlack.withValues(alpha: 0.82),
              border: Border.all(color: inkGold, width: 1.5),
            ),
            child: Text(
              text,
              style: const TextStyle(
                color: inkPaper,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
