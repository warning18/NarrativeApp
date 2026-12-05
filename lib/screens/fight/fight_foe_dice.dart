part of '../fight_screen.dart';

/// The foes' dice (foe_die.dart, version B): with
/// [EncounterModifiers.foeDice], each party round opens with the foes'
/// phase. Every living foe throws its die, which lands on the move it
/// already rolled for its turn (_preRollMoveFor), then the player's turn
/// plays as before. Nothing is rolled here: the phase only shows the roll.
/// Roll for me and the fast rounds wait for the phase to end
/// ([_foePhaseDone]); a tap on Roll lands the foes' dice at once.
/// The foes' throw (storyboard A): the tumble and the read, in ms at x1.
const int foeThrowTumbleMs = 900;
const int foeThrowReadMs = 350;

/// Each foe's turn, in ms at x1: its die lit before its blow, the blow
/// landing, the pause before the next foe.
const int foeActGlowMs = 250;
const int foeActBlowMs = 450;
const int foeActPauseMs = 600;

extension _FightFoePacing on _FightScreenState {
  /// Whether the foes' turn is played foe by foe: the Tower's foe dice, not
  /// under a quick resolve or fast rounds (the blows then land together).
  bool get _foePaced => widget.modifiers.foeDice && !_quick && !_fastOn;

  /// Waits [ms] (at x1; the Dice speed divides it), or until a tap skips it.
  /// The wait is a timer the screen cancels when it goes ([_skipFoeBeat]):
  /// no timer is left pending when the fight is left mid-turn.
  Future<void> _foeBeat(int ms) {
    final skip = _foeBeatSkip = Completer<void>();
    _foeBeatTimer?.cancel();
    _foeBeatTimer = Timer(
        diceTimeFor(Duration(milliseconds: ms), ref.read(diceSpeedProvider)),
        () {
      if (!skip.isCompleted) skip.complete();
    });
    return skip.future.whenComplete(() {
      if (identical(_foeBeatSkip, skip)) {
        _foeBeatSkip = null;
        _foeBeatTimer?.cancel();
      }
    });
  }

  /// A tap on the board: the step in progress ends.
  void _skipFoeBeat() {
    final skip = _foeBeatSkip;
    if (skip != null && !skip.isCompleted) skip.complete();
  }
}

extension _FightFoeDice on _FightScreenState {
  /// Opens the round's foes' phase: each living foe's die built from its
  /// moves (enemyDieFacesOf) and set on the move it rolled. A wind-up's
  /// release is set without a throw; a foe rolled at its own turn (a
  /// reactive foe) keeps its die face down. The phase lasts one throw, none
  /// under a quick resolve, reduced motion or fast rounds.
  void _openFoePhase() {
    if (!widget.modifiers.foeDice || _over) return;
    final skills = ref.read(localizedDbProvider(skillsSchema)).value;
    final faces = <String, List<FoeDieFace>>{};
    final landed = <String, int?>{};
    final locked = <String>{};
    for (final enemy in _enemies) {
      if (!enemy.isAlive) continue;
      final pending = enemy.pendingMove;
      if (pending == null) {
        // Rolled at its own turn: face down until then.
        faces[enemy.key] = const [];
        landed[enemy.key] = null;
        continue;
      }
      final rolled = foeDieFaceOfMove(pending.move);
      if (pending.release || skills == null) {
        if (pending.release) locked.add(enemy.key);
        faces[enemy.key] = [rolled];
        landed[enemy.key] = 0;
        continue;
      }
      var die = enemyDieFacesOf({...enemy.data, 'damage': enemy.damage}, skills,
          healthPercent: enemy.maxHealth <= 0
              ? 100
              : enemy.currentHealth / enemy.maxHealth * 100,
          elementsHit: enemy.elementsHitThisRound);
      final seed = Object.hash(_roundsStarted, enemy.key);
      var at = foeDieLandedFaceOf(die, pending.move.skillId, seed);
      if (at == null || die[at] != rolled) {
        // A move the odds didn't put on the die (a reaction), or one its
        // numbers moved since: the face shows what was rolled.
        at ??= die.isEmpty ? 0 : seed.abs() % die.length;
        die = [...die];
        if (die.isEmpty) {
          die.add(rolled);
        } else {
          die[at] = rolled;
        }
      }
      faces[enemy.key] = die;
      landed[enemy.key] = at;
    }
    _foeDieFaces = faces;
    _foeDieLanded = landed;
    _foeDieLocked = locked;
    final done = _foePhaseDone = Completer<void>();
    final instant = _quick || _still || _fastOn || faces.isEmpty;
    if (instant) {
      _closeFoePhase();
      return;
    }
    _update(() => _foePhase = true);
    // The throw: the dice tumble together for 900 ms and are read for 350
    // ms (storyboard A of the user's "slow the foes down, as a dice
    // throw"); the flight to the icons (130 ms) follows in _closeFoePhase.
    // The Dice speed divides it; a tap on the tray lands them at once.
    _foePhaseTimer?.cancel();
    _foePhaseTimer = Timer(
        diceTimeFor(
            const Duration(milliseconds: foeThrowTumbleMs + foeThrowReadMs),
            ref.read(diceSpeedProvider)), () {
      if (identical(_foePhaseDone, done)) _closeFoePhase();
    });
  }

  /// The foes' dice landed: the player's turn (Roll, Roll for me, the fast
  /// rounds) goes on.
  void _closeFoePhase() {
    _foePhaseTimer?.cancel();
    final done = _foePhaseDone;
    // The dice fly from the tray to their icons before the tray goes.
    if (_foePhase && mounted) _flyFoeDice();
    if (_foePhase && mounted) _update(() => _foePhase = false);
    _foePhase = false;
    if (done != null && !done.isCompleted) {
      widget.onFoeDice?.call(_foeDiceViews);
      done.complete();
    }
  }

  /// Runs [then] once the foes' phase is over (at once when none is open).
  void _afterFoePhase(void Function() then) {
    final done = _foePhaseDone;
    if (!_foePhase || done == null || done.isCompleted) {
      then();
      return;
    }
    done.future.then((_) {
      if (mounted) then();
    });
  }

  /// The round's foes' dice as the screen may show them, in the foes' turn
  /// order: each read at the party's tier now (foeDieViewOf strips what the
  /// eye doesn't read), with what the round changed since the throw (a
  /// wind-up broken, a stun, a foe fallen).
  List<FoeDieView> get _foeDiceViews => [
        for (final enemy in _enemies)
          if (_foeDieFaces[enemy.key] case final faces?)
            foeDieViewOf(
              enemyKey: enemy.key,
              enemyId: enemy.enemyId,
              // The Tower's early read (tower_gentle_start.dart): the dice
              // only, not the telegraph badges.
              tier:
                  _effectiveTierFor(enemy, read: widget.modifiers.foeDiceRead),
              faces: faces,
              landed: _foeDieLanded[enemy.key],
              targetId: enemy.pendingMove?.targetId,
              locked: _foeDieLocked.contains(enemy.key),
              live: faces.isEmpty,
              next: enemy.nextMove == null
                  ? null
                  : foeDieFaceOfMove(enemy.nextMove!.move),
              broken: _foeDieLocked.contains(enemy.key) &&
                  enemy.isAlive &&
                  enemy.chargedBlow == null,
              stunned: enemy.statusEffects
                  .any((e) => e.type == StatusEffectType.stun),
              gone: !enemy.isAlive,
            ),
      ];
}

extension _FightFoeFlight on _FightScreenState {
  /// The foes' dice fly from the tray up to their icons under the bars and
  /// shrink into them (about 130 ms, the icons hidden until they land). Not
  /// under reduced motion, a quick resolve or fast rounds: the icons are
  /// simply there.
  void _flyFoeDice() {
    if (_still || _quick || _fastOn) return;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    final flights = <({Rect from, Rect to, FoeDieFaceView? face})>[];
    for (final view in _foeDiceViews) {
      if (view.locked || view.gone) continue;
      final from = _globalRectOf(_foeTrayKeys[view.enemyKey]);
      final to = _globalRectOf(_foeChipKeys[view.enemyKey]);
      if (from == null || to == null) continue;
      flights.add((from: from, to: to, face: foeLandedFaceOf(view)));
    }
    if (flights.isEmpty) return;
    _foeFlying = true;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 130),
          curve: Curves.easeIn,
          onEnd: () {
            entry.remove();
            if (mounted) _update(() => _foeFlying = false);
          },
          builder: (_, t, __) => Stack(children: [
            for (final f in flights)
              Positioned.fromRect(
                rect: Rect.lerp(f.from, f.to, t)!,
                child: Material(
                  type: MaterialType.transparency,
                  child: FittedBox(child: FoeDieGlyph(face: f.face, size: 56)),
                ),
              ),
          ]),
        ),
      ),
    );
    overlay.insert(entry);
  }

  Rect? _globalRectOf(GlobalKey? key) {
    final box = key?.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}
