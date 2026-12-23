part of '../fight_screen.dart';

/// The Tower's fast rounds (the F8 note's C, docs/proposals/tower-fight-taps.md;
/// UX's picture, docs/proposals/tower-fight-taps/option-c-fast-rounds.png;
/// the rules, tower_fast_rounds.dart). On a floor that offers them
/// ([EncounterModifiers.towerFastRounds]), with the FAST pill on
/// (towerFastRoundsProvider, kept from fight to fight) and the hero above
/// half health, the rounds play themselves: roll, a weak face rerolled as
/// the bot does, Confirm. A one-line banner names each round; at half health
/// they stop with a red banner and the board is the player's again. The pill
/// turns them off at any time.
extension _FightFastRounds on _FightScreenState {
  /// Whether fast rounds are on for this fight: offered, switched on, not
  /// stopped.
  bool get _fastOn =>
      widget.modifiers.towerFastRounds &&
      _fastStop == null &&
      ref.read(towerFastRoundsProvider);

  /// The hero's stop check ([towerFastRoundsStopOf]): their health, and
  /// the blows telegraphed at them as they would land ([_expectedHit], with
  /// the dice on the table) when [skills] and [items] are given.
  TowerFastStop? _fastStopNow(
      [Map<String, dynamic>? skills, Map<String, dynamic>? items]) {
    final hero = _party.isEmpty ? null : _party.first;
    if (hero == null) return TowerFastStop.hurt;
    var incoming = 0;
    if (skills != null && items != null) {
      for (final enemy in _enemies) {
        if (!enemy.isAlive || enemy.pendingMove?.targetId != hero.id) continue;
        incoming += _expectedHit(enemy, skills, items)?.net ?? 0;
      }
    }
    return towerFastRoundsStopOf(hero.currentHealth, hero.maxHealth,
        incoming: incoming);
  }

  /// Starts the fast rounds when they are on and not playing yet: at the
  /// fight's start, each round's, and when the pill turns them on.
  void _maybeRunFast() {
    if (!widget.modifiers.towerFastRounds) return;
    // The switch's saved value, read once it has loaded (the first fight
    // after the app opens reads it before it has).
    if (!_fastLoaded) {
      ref.read(towerFastRoundsProvider.notifier).loaded.then((_) {
        if (!mounted) return;
        _fastLoaded = true;
        _maybeRunFast();
      });
      return;
    }
    if (!_fastOn || _fastRunning || _over || !_started || _quick) return;
    // After the foes' dice have landed (fight_foe_dice.dart).
    if (_foePhase) {
      _afterFoePhase(_maybeRunFast);
      return;
    }
    // A hero already at half health or under: no fast rounds this fight
    // (the pill is not shown), and no banner, as none ran.
    if (_fastStopNow() != null) return;
    unawaited(_runFast());
  }

  Future<void> _runFast() async {
    _update(() => _fastRunning = true);
    var safety = 0;
    while (mounted && !_over && safety++ < 600) {
      if (!ref.read(towerFastRoundsProvider)) {
        _fastStop = TowerFastStop.player;
        break;
      }
      final dice = ref.read(localizedDbProvider(diceSchema)).value;
      final skills = ref.read(localizedDbProvider(skillsSchema)).value;
      final items = ref.read(localizedDbProvider(itemsSchema)).value;
      if (dice == null || skills == null || items == null) break;
      // Checked between steps, never mid-throw: with the dice on the table
      // their block counts against the blows to come.
      final stop =
          _rolling || _settlingRound ? null : _fastStopNow(skills, items);
      if (stop != null) {
        _update(() {
          _fastStop = stop;
          _fastStopShown = true;
        });
        Future<void>.delayed(const Duration(milliseconds: 2600), () {
          if (mounted) _update(() => _fastStopShown = false);
        });
        break;
      }
      if (!mounted) break;
      // A sheet or a dialog over the fight: the rounds wait for it.
      final covered = !(ModalRoute.of(context)?.isCurrent ?? true);
      if (covered || _rolling || _settlingRound || _foeTurn || _foePhase) {
        await Future<void>.delayed(const Duration(milliseconds: 60));
      } else if (_awaitingDecision) {
        await (_fastRerolls(skills)
            ? _rollDice(dice, skills, items)
            : _confirmRoll(skills, items));
      } else if (_rollCount == 0) {
        await _rollDice(dice, skills, items);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 60));
      }
    }
    if (mounted) _update(() => _fastRunning = false);
  }

  /// Whether the face just rolled is rerolled ([towerFastRerolls]: weaker
  /// than the die's mean, while a roll is left).
  bool _fastRerolls(Map<String, dynamic> skills) {
    final hero = _party.isEmpty ? null : _party.first;
    final face = hero == null ? null : _currentFaces[hero.id];
    if (hero == null || face == null) return false;
    if (_lockedActorIds.contains(hero.id)) return false;
    return towerFastRerolls(
        hero.dieFaces, face.faceIndex, hero.diceSkillAssignments, skills,
        rollsLeft: _rollCap - _rollCount,
        damage: hero.baseDamage,
        caster: ref.read(playerSessionProvider).knownSpellIds.isNotEmpty,
        maxHealth: hero.maxHealth);
  }

  /// The pill's tap: the switch flipped (for this fight and the next ones).
  Future<void> _toggleFast() async {
    final on = !ref.read(towerFastRoundsProvider);
    await ref.read(towerFastRoundsProvider.notifier).setEnabled(on);
    if (!mounted) return;
    if (on) {
      // Turned back on after the player stopped them: they play again.
      if (_fastStop == TowerFastStop.player) _fastStop = null;
      _maybeRunFast();
    }
    _update(() {});
  }

  /// The FAST pill, top right of the board, and the round's one-line
  /// banner, top centre: only on a floor that offers fast rounds, while the
  /// hero is above half health (hidden, not greyed, otherwise). The stop's
  /// red banner shows a moment after a stop at half health.
  List<Widget> _buildFastOverlay() {
    final lang = ref.watch(appLanguageProvider);
    final on = ref.watch(towerFastRoundsProvider);
    // Hidden (not greyed) while the hero is at half health or under.
    final pill = _started &&
        towerShows(ref, 'fast') &&
        !_over &&
        // Out of the way of the foes' "Foe's turn" banner (QA #1731: French
        // at 360 ran under it); back when their dice are read. Kept while
        // fast rounds play: it is how they are stopped.
        (!_foePhase || _fastRunning) &&
        _fastStop != TowerFastStop.danger &&
        _fastStopNow() == null;
    final banner = _fastStopShown
        ? trFor(
            lang,
            _fastStop == TowerFastStop.danger
                ? 'fight_fast_stopped_danger'
                : 'fight_fast_stopped_hurt')
        : _fastRunning
            ? trFor(lang, 'fight_fast_round')
                .replaceAll('{n}', '$_roundsStarted')
            : null;
    return [
      if (pill)
        Positioned(
          top: 6,
          right: 0,
          child: Semantics(
            button: true,
            toggled: on,
            child: TowerVicaTarget(
                id: 'fast',
                child: GestureDetector(
                  key: const Key('fight_fast_pill'),
                  behavior: HitTestBehavior.opaque,
                  onTap: _toggleFast,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 32),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: on ? inkGold : inkBlack.withValues(alpha: 0.82),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: inkGold, width: 1.5),
                    ),
                    child: Text(
                      trFor(lang, on ? 'fight_fast_on' : 'fight_fast_off')
                          .toUpperCase(),
                      style: TextStyle(
                        color: on ? inkBlack : inkPaper,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                )),
          ),
        ),
      if (banner != null)
        Positioned(
          top: pill ? 44 : 6,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Center(
              child: Container(
                key: const Key('fight_fast_banner'),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: (_fastStopShown ? inkRed : inkBlack)
                      .withValues(alpha: 0.88),
                  border: Border.all(
                      color: _fastStopShown ? inkPaper : inkGold, width: 1.5),
                ),
                child: Text(
                  banner,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: inkPaper,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
          ),
        ),
    ];
  }
}
