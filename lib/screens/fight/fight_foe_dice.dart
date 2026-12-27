part of '../fight_screen.dart';

/// The foes' dice (foe_die.dart, version B): with
/// [EncounterModifiers.foeDice], each party round opens with the foes'
/// phase. Every living foe throws its die, which lands on the move it
/// already rolled for its turn (_preRollMoveFor), then the player's turn
/// plays as before. Nothing is rolled here: the phase only shows the roll.
/// Roll for me waits for the phase to end
/// ([_foePhaseDone]); a tap on Roll lands the foes' dice at once.
/// The foes' throw (storyboard A): the tumble and the read, in ms at x1.
/// A "Foes' turn" banner first (the tray alone, 0.4 s), then the tumble and
/// the read.
const int foeThrowBannerMs = 400;
const int foeThrowTumbleMs = 950;
const int foeThrowReadMs = 600;

/// Each foe's turn, in ms at x1 (v2.10.184, the user's "build as drawn",
/// about 1.95 s a foe): its die lit before its blow (0.35), the blow flying
/// figure to figure (0.30) and the number popping at the figure (0.45), then
/// the health bar dropping (0.40), then a beat before the next foe (0.45).
const int foeActGlowMs = 350;
const int foeFlightMs = 300;
const int foeNumberMs = 450;
const int foeBarMs = 400;
const int foeActBlowMs = foeFlightMs + foeNumberMs + foeBarMs;
const int foeActPauseMs = 450;

/// Each of the player's actions, in ms at x1, alone (v2.10.184, about 1.9 s):
/// the caster glows (0.30), the skill flies (0.35) and the number pops at the
/// target (0.45), then that target's bar drops (0.40), then a beat (0.40).
/// Whether, in the Tower, the first foe starts while the party's words and
/// numbers finish instead of after them (v2.10.460, the user's yes: an
/// untouched turn 17.6 -> 15.1 s on a two-foe floor). The words still play in
/// full; only the wait for them goes. Between two foes nothing changes.
bool towerWordsOverlapFoe = true;

/// How long a foe's blow stays when a tap hurries the turn (v2.10.460): the
/// blow, its number and the bar, readable; the glow and the pause go.
const int foeReadMs = 600;

/// After a hurrying tap, Roll and Confirm wait this long before a press
/// counts, so a tap meant for the board never presses them as they light.
const Duration towerTapGuard = Duration(milliseconds: 450);

const int playerActGlowMs = 300;
const int playerFlightMs = 350;
const int playerNumberMs = 450;
const int playerBarMs = 400;
const int playerBeatMs = 400;
const int playerActMs = playerActGlowMs +
    playerFlightMs +
    playerNumberMs +
    playerBarMs +
    playerBeatMs;

/// One beat of the foes' turn of [ms] (at x1) as it plays: divided by the
/// Dice [speed], then lengthened by the action pace (Settings).
Duration foeBeatTime(int ms, {required DiceSpeed speed}) =>
    PaceNow.actionTime(diceTimeFor(Duration(milliseconds: ms), speed));

extension _FightFoePacing on _FightScreenState {
  /// Whether the foes' turn is played foe by foe: the Tower's foe dice, not
  /// under a quick resolve (the blows then land together).
  bool get _foePaced => widget.modifiers.foeDice && !_quick;

  /// [ms] (at x1) as this fight plays it: divided by the Dice speed.
  Duration _foeTime(int ms) =>
      foeBeatTime(ms, speed: ref.read(diceSpeedProvider));

  /// Whether a blow's health bar waits for its number (the Tower's effects
  /// playing, not under a quick resolve or Reduce Motion).
  bool get _hpLag => widget.modifiers.tower && _effectsOn && !_quick && !_still;

  /// The health a bar shows for [id] (`m:` plus a member's id or `e:` plus a foe's key): held at what
  /// it was while a blow's effect plays, so the number reads before the bar
  /// moves.
  int _shownHp(String id, int actual) =>
      // A hold lives only while a timer will let it go: with none pending the
      // real health shows (a hold that outlived its timers once kept an old
      // number on a giant's bar).
      _hpTimers.isEmpty ? actual : (_hpHold[id] ?? actual);

  /// Lets every hold go and cancels the timers that would have: at a round's
  /// start, so no health from an earlier round stays on a bar.
  void _clearHpHolds() {
    for (final t in _hpTimers.values) {
      t.cancel();
    }
    _hpTimers.clear();
    _hpHold.clear();
  }

  /// The health of every fighter now, by bar id.
  Map<String, int> _hpSnapshot() => {
        for (final m in _party) 'm:${m.id}': m.currentHealth,
        for (final e in _enemies) 'e:${e.key}': e.currentHealth,
      };

  /// The bars of a round of the player's actions: held at [before] (their
  /// health as the round began) and moved to each action's own [steps] (the
  /// health after it, at [atMs] x1 from now: after its number), then let go
  /// at [endMs]. Timers the screen cancels when it goes.
  void _holdHpSteps(
    Map<String, int> before,
    List<({int atMs, Map<String, int> shown})> steps,
    int endMs,
  ) {
    if (!_hpLag) return;
    final now = _hpSnapshot();
    final ids = [
      for (final e in now.entries)
        if (e.value != before[e.key]) e.key,
    ];
    if (ids.isEmpty) return;
    // The last round's steps are over: none of them may move this round's bars.
    for (final k in [..._hpTimers.keys]) {
      if (k.startsWith('step#')) _hpTimers.remove(k)?.cancel();
    }
    for (final id in ids) {
      _hpHold[id] = before[id]!;
      _hpTimers.remove(id)?.cancel();
    }
    for (final (k, step) in steps.indexed) {
      _hpTimers['step#$k'] = Timer(_foeTime(step.atMs), () {
        _hpTimers.remove('step#$k');
        for (final id in ids) {
          if (_hpHold.containsKey(id)) _hpHold[id] = step.shown[id] ?? now[id]!;
        }
        if (mounted) _update(() {});
      });
    }
    _hpTimers['step#end'] = Timer(_foeTime(endMs), () {
      _hpTimers.remove('step#end');
      for (final id in ids) {
        _hpHold.remove(id);
      }
      if (mounted) _update(() {});
    });
  }

  /// Holds [id]'s bar at [before] until [ms] (at x1) from now, and holds it
  /// that long again if another blow comes first. The release is a timer the
  /// screen cancels when it goes.
  void _holdHp(String id, int before, int ms) {
    if (!_hpLag) return;
    _hpHold.putIfAbsent(id, () => before);
    _hpTimers[id]?.cancel();
    _hpTimers[id] = Timer(_foeTime(ms), () {
      _hpHold.remove(id);
      _hpTimers.remove(id);
      if (mounted) _update(() {});
    });
  }

  /// Waits [ms] (at x1; the Dice speed divides it), or until a tap skips it.
  /// The wait is a timer the screen cancels when it goes ([_skipFoeBeat]):
  /// no timer is left pending when the fight is left mid-turn. Once a Tower
  /// tap has hurried the turn ([_hurry]), a foe's blow keeps only its
  /// readable [foeReadMs] (the blow, its number, the bar) and the glow and the
  /// pause go.
  Future<void> _foeBeat(int ms) {
    if (_hurry) {
      ms = ms == foeActBlowMs ? min(ms, foeReadMs) : 0;
      if (ms == 0) return Future<void>.value();
    }
    final skip = _foeBeatSkip = Completer<void>();
    _foeBeatMs = ms;
    _foeBeatTimer?.cancel();
    _foeReadTimer?.cancel();
    _foeBeatTimer = Timer(_foeTime(ms), () {
      if (!skip.isCompleted) skip.complete();
    });
    // A blow's readable part: once it has passed, a hurried turn moves on.
    _foeReadTimer = ms == foeActBlowMs
        ? Timer(_foeTime(foeReadMs), () {
            if (_hurry && !skip.isCompleted) skip.complete();
          })
        : null;
    return skip.future.whenComplete(() {
      if (identical(_foeBeatSkip, skip)) {
        _foeBeatSkip = null;
        _foeBeatTimer?.cancel();
        _foeReadTimer?.cancel();
      }
    });
  }

  /// A tap on the board: the step in progress ends.
  void _skipFoeBeat() {
    final skip = _foeBeatSkip;
    if (skip != null && !skip.isCompleted) skip.complete();
  }

  /// Whether this fight's first foe starts while the party's words finish
  /// ([towerWordsOverlapFoe]).
  bool get _wordsOverlapFoe =>
      towerWordsOverlapFoe && widget.modifiers.tower && _foePaced;

  /// A Tower tap during the foes' turn: the beat in progress ends, but a
  /// blow whose number has shown for less than [foeReadMs] keeps the rest of
  /// it (the number is never cut before it reads).
  void _hurryFoeBeat() {
    final skip = _foeBeatSkip;
    if (skip == null || skip.isCompleted) return;
    // A blow still inside its readable part ends with it (its read timer);
    // a hurried blow of [foeReadMs] runs to its end.
    if (_foeReadTimer?.isActive ?? _foeBeatMs == foeReadMs) return;
    skip.complete();
  }

  /// Waits [wait] while the party's blows play, or until a Tower tap skips
  /// them ([_skipHeroBlow]). A timer the screen cancels when it goes.
  Future<void> _settleBeat(Duration wait) {
    final skip = _settleSkip = Completer<void>();
    _settleTimer?.cancel();
    _settleTimer = Timer(wait, () {
      if (!skip.isCompleted) skip.complete();
    });
    return skip.future.whenComplete(() {
      if (identical(_settleSkip, skip)) {
        _settleSkip = null;
        _settleTimer?.cancel();
        // The tap layer goes with the wait.
        if (mounted) _update(() {});
      }
    });
  }

  /// Whether a tap on a Tower board skips something now: the hero's dice in
  /// the air (they land), or the party's blows playing (they jump to their
  /// numbers). Never while a decision waits: the landing beat before Reroll
  /// and Confirm stays, and the foes' turn has its own tap (_skipFoeBeat).
  bool get _towerTapSkips =>
      widget.modifiers.tower &&
      _foeActing == null &&
      !_foePhase &&
      (_rolling || _settleSkip != null || _settlingRound || _foeTurn);

  /// A tap on a Tower board: the dice in the air land, or the party's blows
  /// land now, each number showing at once; the bars drop just after it.
  /// The same blows, numbers and order: only the waiting is cut.
  void _towerTap() {
    if (_rolling) {
      _landDiceNow();
      return;
    }
    _hurryTower();
  }

  /// A Tower tap between Confirm and the next Roll (v2.10.460, the user's
  /// "tapping makes waiting short"): the rest of the turn hurries. Every
  /// effect lands now, the words and numbers already playing are no longer
  /// waited for, and the foes' glows and pauses go; each foe's blow keeps
  /// its readable [foeReadMs]. The same blows, numbers and order.
  void _hurryTower() {
    if (!widget.modifiers.tower || _over) return;
    _tapGuard?.cancel();
    _tapGuard = Timer(towerTapGuard, () {});
    _hurry = true;
    _beats.release();
    _hurryFoeBeat();
    final skip = _settleSkip;
    _vfx.skipToImpact();
    if (_hpHold.isNotEmpty) {
      for (final k in [..._hpTimers.keys]) {
        if (k.startsWith('step#')) _hpTimers.remove(k)?.cancel();
      }
      _hpTimers['step#end'] = Timer(_foeTime(playerNumberMs), () {
        _hpTimers.remove('step#end');
        _hpHold.clear();
        if (mounted) _update(() {});
      });
    }
    if (skip != null && !skip.isCompleted) skip.complete();
  }

  /// Whether a tap just hurried the turn: Roll and Confirm ignore a press in
  /// the [towerTapGuard] after it (a tap never carries over to them as they
  /// light up).
  bool get _justHurried => _tapGuard?.isActive ?? false;

  /// A tap on the greyed Roll / Confirm row during the turn counts as a tap
  /// on the board (they never take it once lit: a lit button wins the tap).
  void _greyRowTap() {
    if (_towerTapSkips) _towerTap();
    if (_foeActing != null) _hurryTower();
    if (_foePhase) _foeTrayTap();
  }

  /// A tap closing the foes' dice tray: in the Tower it also starts the
  /// [towerTapGuard], so the press never carries to Roll lighting up.
  void _foeTrayTap() {
    if (widget.modifiers.tower) {
      _tapGuard?.cancel();
      _tapGuard = Timer(towerTapGuard, () {});
    }
    _closeFoePhase();
  }
}

extension _FightFoeDice on _FightScreenState {
  /// Opens the round's foes' phase: each living foe's die built from its
  /// moves (enemyDieFacesOf) and set on the move it rolled. A wind-up's
  /// release is set without a throw; a foe rolled at its own turn (a
  /// reactive foe) keeps its die face down. The phase lasts one throw, none
  /// under a quick resolve or reduced motion.
  void _openFoePhase() {
    if (!widget.modifiers.foeDice || _over) return;
    final skills = ref.read(localizedDbProvider(skillsSchema)).value;
    _foeDieFaces = {};
    _foeDieLanded = {};
    _foeDieLocked = {};
    for (final enemy in _enemies) {
      if (enemy.isAlive) _setFoeDie(enemy, skills);
    }
    final done = _foePhaseDone = Completer<void>();
    final instant = _quick || _still || _foeDieFaces.isEmpty;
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
    // The foes' own dice are thrown one after another (foe_real_die_throw).
    final thrown = widget.modifiers.foeRealDice
        ? _enemies
            .where((e) => e.isAlive && !_foeDieLocked.contains(e.key))
            .length
        : 0;
    // The new page turns every next-blow tile over once, all foes together
    // (a flicker on each plate), then reads the result: under a second.
    if (_simple) {
      _foePhaseTimer = Timer(_foeTime(800), () {
        if (identical(_foePhaseDone, done)) _closeFoePhase();
      });
      return;
    }
    _foePhaseTimer = Timer(
      _foeTime(
        foeThrowBannerMs +
            foeThrowTumbleMs +
            foeThrowReadMs +
            (thrown > 1 ? (thrown - 1) * foeRealStaggerMs : 0),
      ),
      () {
        if (identical(_foePhaseDone, done)) _closeFoePhase();
      },
    );
  }

  /// What [enemy]'s wind-up lands for when it isn't broken, as its die's
  /// face says (enemyDieFacesOf); null without one, and in the story. Only
  /// once the foe's die is fully read, or for the blow it winds up now, which
  /// its plate tells whatever the read ([_foeWindingUp]).
  String? _bigHitOf(_EnemyMember enemy) {
    final skills = ref.read(localizedDbProvider(skillsSchema)).value;
    if (!widget.modifiers.tower || skills == null) return null;
    if (_shownTierFor(enemy, read: widget.modifiers.foeDiceRead) !=
        TelegraphTier.full) {
      // The blow it winds up, as its plate tells it; nothing of the rest.
      final pending = enemy.pendingMove;
      if (!_foeWindingUp(enemy)) return null;
      return pending != null && pending.move.intent == EnemyIntent.charge
          ? '${_toldFace(enemy, foeDieFaceOfMove(pending.move), round: _roundsStarted + (pending.release ? 0 : 1)).damage}'
          : '?';
    }
    final faces = enemyDieFacesOf(
      {...enemy.data, 'damage': enemy.damage},
      skills,
      healthPercent: enemy.maxHealth <= 0
          ? 100
          : enemy.currentHealth / enemy.maxHealth * 100,
      elementsHit: enemy.elementsHitThisRound,
    );
    // The round it can land in at the soonest: now when it is held, the next
    // while it winds up, else the one after.
    final pending = enemy.pendingMove;
    final ahead = pending?.release ?? false
        ? 0
        : pending?.move.intent == EnemyIntent.charge
            ? 1
            : 2;
    final hits = [
      for (final f in faces)
        if (f.category == MoveCategory.charge)
          _toldFace(enemy, f, round: _roundsStarted + ahead).damage,
    ];
    return hits.isEmpty ? null : '${hits.reduce(max)}';
  }

  /// [face] of [enemy]'s die with the damage its blow really has, before the
  /// hero's armour: the weather, the Tide of the round it lands in and all the
  /// rest ([_incomingDamage], #1827).
  FoeDieFace _toldFace(_EnemyMember enemy, FoeDieFace face, {int? round}) =>
      face.damage <= 0
          ? face
          : FoeDieFace(
              skillId: face.skillId,
              intent: face.intent,
              category: face.category,
              element: face.element,
              damage: _incomingDamage(
                enemy,
                EnemyMoveResult(
                  damage: face.damage,
                  message: '',
                  element: face.element,
                ),
                leaderStanding: _leaderStanding,
                announced: true,
                plan: _plannedFaces(
                  ref.read(localizedDbProvider(skillsSchema)).value ?? const {},
                  ref.read(localizedDbProvider(itemsSchema)).value ?? const {},
                ),
                round: round ??
                    _roundsStarted +
                        (face.intent == EnemyIntent.charge ? 1 : 0),
              ),
            );

  /// [enemy]'s die built from its moves and set on the one it rolled; face
  /// down when it rolls at its own turn (a reactive foe).
  void _setFoeDie(_EnemyMember enemy, Map<String, dynamic>? skills) {
    final pending = enemy.pendingMove;
    _foeDieLocked.remove(enemy.key);
    if (pending == null) {
      // Rolled at its own turn: face down until then.
      _foeDieFaces[enemy.key] = const [];
      _foeDieLanded[enemy.key] = null;
      return;
    }
    final rolled = foeDieFaceOfMove(pending.move);
    if (pending.release || skills == null) {
      if (pending.release) _foeDieLocked.add(enemy.key);
      _foeDieFaces[enemy.key] = [rolled];
      _foeDieLanded[enemy.key] = 0;
      return;
    }
    var die = enemyDieFacesOf(
      {...enemy.data, 'damage': enemy.damage},
      skills,
      healthPercent: enemy.maxHealth <= 0
          ? 100
          : enemy.currentHealth / enemy.maxHealth * 100,
      elementsHit: enemy.elementsHitThisRound,
    );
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
    _foeDieFaces[enemy.key] = die;
    _foeDieLanded[enemy.key] = at;
  }

  /// [enemy]'s move rolled again mid-round (a boss that changes phase): its
  /// die, if it threw one this round, shows the new move (#1825).
  void _turnFoeDie(_EnemyMember enemy, Map<String, dynamic> skills) {
    if (!_foeDieFaces.containsKey(enemy.key)) return;
    _setFoeDie(enemy, skills);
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
              tier: _shownTierFor(enemy, read: widget.modifiers.foeDiceRead),
              faces: [for (final f in faces) _toldFace(enemy, f)],
              landed: _foeDieLanded[enemy.key],
              targetId: enemy.pendingMove?.targetId,
              locked: _foeDieLocked.contains(enemy.key),
              live: faces.isEmpty,
              next: enemy.nextMove == null
                  ? null
                  : _toldFace(
                      enemy,
                      foeDieFaceOfMove(enemy.nextMove!.move),
                      round: _roundsStarted +
                          (enemy.nextMove!.move.intent == EnemyIntent.charge
                              ? 2
                              : 1),
                    ),
              broken: _foeDieLocked.contains(enemy.key) &&
                  enemy.isAlive &&
                  enemy.chargedBlow == null,
              stunned: enemy.statusEffects.any(
                (e) => e.type == StatusEffectType.stun,
              ),
              gone: !enemy.isAlive,
              frozen: isFrozen(enemy.statusEffects),
            ),
      ];
}

extension _FightFoeFlight on _FightScreenState {
  /// The foes' dice fly from the tray up to their icons under the bars and
  /// shrink into them (about 130 ms, the icons hidden until they land). Not
  /// under reduced motion or a quick resolve: the icons are
  /// simply there.
  void _flyFoeDice() {
    if (_still || _quick) return;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    final flights = <({Rect from, Rect to, FoeDieFaceView? face})>[];
    for (final view in _foeDiceViews) {
      if (view.locked || view.gone) continue;
      final from = _globalRectOf(_foeTrayKeys[view.enemyKey]);
      final to = _globalRectOf(_foeChipKeys[view.enemyKey]);
      if (from == null || to == null) continue;
      flights.add((
        from: rectToOverlay(context, from),
        to: rectToOverlay(context, to),
        face: foeLandedFaceOf(view),
      ));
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
          builder: (_, t, __) => Stack(
            children: [
              for (final f in flights)
                Positioned.fromRect(
                  rect: Rect.lerp(f.from, f.to, t)!,
                  child: Material(
                    type: MaterialType.transparency,
                    child: FittedBox(
                      child: FoeDieGlyph(face: f.face, size: 56),
                    ),
                  ),
                ),
            ],
          ),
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
