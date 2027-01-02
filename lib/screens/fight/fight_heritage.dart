part of '../fight_screen.dart';

/// The peoples' signs (fight_heritage_view.dart), drawn where the page
/// already shows marks: the plates' status row, the Roll button's icon and
/// the hero's health bar. A tap on a plate explains them in its panel.
extension _FightHeritage on _FightScreenState {
  /// What the page shows of the hero's people, or null (the story, or Core's
  /// switch off). Core's half fills it from the fight's state.
  HeritageView? _heritageView() {
    if (!widget.modifiers.tower) return null;
    if (heritageViewForTests case final v?) return v;
    // Core's read-only handle (rules 39, people_core.dart): set only while a
    // Tower fight with a people skill is open (towerPeopleSkillsLive).
    final api = peopleFightApi;
    if (api == null) return null;
    final p = api.state;
    switch (p.rule) {
      case PeopleRule.troll:
        return HeritageView(
            trollNight: p.night,
            trollRollsNow: api.rollsNow(),
            trollRollsNext: api.rollsNext(),
            trollNightNext: p.nightNext,
            trollSkyBonus: p.night ? p.nightStrikeNow : p.dayGuardNow,
            trollTurnsLeft: p.skyTurnsLeft ?? 0,
            trollCovered: p.covered);
      case PeopleRule.goblin:
        // The machine (rules 40) has no version to show: its bench is drawn.
        return HeritageView(
            goblinNextVersion: p.machine != null ? null : p.goblinVersion,
            goblinNextValue: p.machine != null ? 0 : api.goblinNextFigure());
      case PeopleRule.naga:
        return HeritageView(
            swell: p.swell,
            swellHit: p.swellHitNow,
            swellExtra: api.swellExtra());
      case PeopleRule.human:
        final verdict = p.lastVow;
        return HeritageView(
            wordStreak: p.wordStreak,
            promiseInForce: p.promisePending || p.promiseArmed,
            promiseArmed: p.promiseArmed,
            promiseArmedTurns: p.mage ? p.armedTurns : 0,
            promiseKept: verdict?.kept,
            promiseBonus: verdict?.bonus ?? 0,
            promiseCost: verdict?.cost ?? 0,
            // The mage's armed promise already put its bonus on the next
            // spell: that bonus, not the next one's.
            wordBonusNext: p.mage && p.promiseArmed && p.armedBonus > 0
                ? p.armedBonus
                : p.wordBonusNext,
            // The ranger's promise names an enemy; the rogue's counts the
            // health lost since it was made (while it waits).
            promiseTargetKey: p.ranger ? p.vowTarget : null,
            promiseHurt: p.rogue && p.promisePending ? p.hurtSinceVow : null,
            promiseHurtCap: peopleUntouchedLoss);
      case PeopleRule.voidkin:
        return HeritageView(
            debt: p.debt,
            debtBlow: p.debtBlowNow,
            debtBack: _heritageDebtBack,
            debtRepay: p.debtRepaidWon,
            woundLeft: p.cleric ? p.woundLeft : 0,
            woundTarget: p.cleric ? p.woundTarget : -1);
    }
  }

  static const _sun = Color(0xFFF2C94C);

  /// The Roll button's icon: the sun by day, the moon by night (a troll);
  /// null keeps the die.
  Widget? _heritageRollIcon() {
    final v = _heritageView();
    if (v?.swell case final level?) return HeritageSwellIcon(level: level);
    return switch (v?.trollNight) {
      final night? =>
        HeritageSkyIcon(night: night, dayColour: _sun, nightColour: fxSkyText),
      null => null,
    };
  }

  /// The troll's night over the scene's picture (night only; the view
  /// exists only under Core's people rules).
  Widget? _heritageSkyTint() => switch (_heritageView()?.trollNight) {
        final night? => HeritageSkyTint(night: night),
        null => null,
      };

  /// The hero's native drawing (native_figure.dart), or null: a Tower or
  /// Descent climb under the peoples' rules only.
  NativeHeroFigure? _nativeHero() {
    final ids = heroIdsOf(context);
    return nativeHeroFigureOf(ids.race, ids.calling,
        peoples: widget.modifiers.tower &&
            (ref.read(towerProvider).value?.run?.peopleSkills ?? false));
  }

  /// The marks on the hero's plate: the goblin's next version, the human's
  /// vow.
  List<FightPlateStatus> _heritageHeroMarks() {
    final v = _heritageView();
    if (v == null) return const [];
    return [
      if (v.goblinNextVersion case final n?)
        n >= 3
            ? FightPlateStatus(
                icon: Icons.local_fire_department,
                count: n,
                color: Palette.warnRed,
                tip: tr(ref, 'heritage_goblin_version').replaceAll('{n}', '$n'))
            : FightPlateStatus(
                icon: Icons.build,
                count: n,
                color: inkGold,
                tip:
                    tr(ref, 'heritage_goblin_version').replaceAll('{n}', '$n')),
      if (v.wordStreak case final n?)
        FightPlateStatus(
          icon: Icons.flag,
          count: 0,
          color: inkGold,
          tip: tr(ref, 'heritage_promise_broken'),
          custom: _promiseMark(v, n),
        ),
    ];
  }

  /// The human's promise on his plate: the sword (struck through the turn
  /// it breaks, dim with no promise in force) and three pips, the promises
  /// kept in a row.
  Widget _promiseMark(HeritageView v, int kept) {
    final broken = v.promiseKept == false;
    final lit = broken ? 0 : kept.clamp(0, 3);
    return Row(
        key: Key(broken ? 'heritage_promise_broken' : 'heritage_promise_$lit'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
              opacity: broken || v.promiseInForce || (v.promiseKept ?? false)
                  ? 1
                  : .5,
              child:
                  HeritagePromiseIcon(calling: _vowCalling(), struck: broken)),
          const SizedBox(width: 3),
          for (var i = 0; i < 3; i++)
            Padding(
                padding: const EdgeInsets.only(right: 2),
                child: SizedBox.square(
                    dimension: 7,
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                            color: i < lit ? inkGold : Colors.transparent,
                            border: Border.all(
                                color: inkGold.withValues(alpha: .75),
                                width: 1.2))))),
        ]);
  }

  /// The ranger's promise on the enemy it named: a small target on its
  /// plate. The cleric voidkin's shared wound on the enemy it marked: the
  /// debt's own violet hatching (one sign, one meaning) and what it may
  /// still lose.
  List<FightPlateStatus> _heritageFoeMarks(_EnemyMember e) {
    final v = _heritageView();
    if (v == null || !e.isAlive) return const [];
    return [
      if (v.promiseTargetKey == e.key)
        FightPlateStatus(
          icon: Icons.gps_fixed,
          count: 0,
          color: inkGold,
          tip: tr(ref, 'heritage_vow_name_ranger'),
          custom: const HeritagePromiseIcon(
              key: Key('heritage_promise_target'), calling: 'ranger', size: 14),
        ),
      if (v.woundLeft > 0 &&
          v.woundTarget >= 0 &&
          v.woundTarget < _enemies.length &&
          _enemies[v.woundTarget].key == e.key)
        FightPlateStatus(
          icon: Icons.link,
          count: v.woundLeft,
          color: heritageDebtColour,
          tip: tr(ref, 'heritage_wound'),
          body: tr(ref, 'heritage_wound_line')
              .replaceAll('{n}', '${v.woundLeft}'),
          custom: Row(
              key: const Key('heritage_wound_mark'),
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(width: 12, height: 9, child: FightDebtPiece()),
                const SizedBox(width: 2),
                Text('${v.woundLeft}',
                    style: fightPlateText(11, color: heritageDebtColour)),
              ]),
        ),
    ];
  }

  /// What the promise asks now: none made yet; to keep this turn (made last
  /// turn; the mage's over two turns); to keep next turn (made now); kept.
  String _promiseLine(HeritageView v) {
    final c = _vowCalling() ?? 'warrior';
    final String key;
    if (v.promiseKept ?? false) {
      return tr(ref, 'heritage_promise_kept_line')
          .replaceAll('{b}', '${v.promiseBonus}');
    } else if (!v.promiseInForce) {
      key = 'heritage_promise_none';
    } else if (v.promiseArmed && c != 'rogue') {
      key = c == 'mage' && v.promiseArmedTurns < peopleMageWordTurns
          ? 'heritage_promise_now_mage_two'
          : 'heritage_promise_now_$c';
    } else {
      key =
          c == 'warrior' ? 'heritage_promise_line' : 'heritage_promise_act_$c';
    }
    return tr(ref, key).replaceAll('{b}', '${v.wordBonusNext}');
  }

  /// The hero's calling, when its vow has words of its own.
  String? _vowCalling() {
    final c = heroIdsOf(context).calling;
    return const {'warrior', 'mage', 'rogue', 'cleric', 'ranger'}.contains(c)
        ? c
        : null;
  }

  /// The voidkin's debt, drawn in the empty part of his bar (never over
  /// the maximum: the bar clips it).
  int _heritageDebt() => _heritageView()?.debt ?? 0;

  /// The debt as the bar shows it while the health shown still holds the
  /// health before the borrowing ([shown] above [actual]): the borrowed
  /// part appears as the health goes down to it, never hatched beside the
  /// health it came from.
  int _heritageDebtShown(int shown, int actual) =>
      max(0, _heritageDebt() - max(0, shown - actual));

  /// The people's own part of a blow flies as its own number, in the
  /// people's colour, 250 ms after the hit it follows (2.10.566): the plain
  /// hit first, then the power, so the power is seen, never waited for.
  void _peoplePowerFx(_EnemyMember target, int landed, Color colour,
      {required VfxStyle style, String element = 'None', int delayMs = 0}) {
    if (landed <= 0) return;
    _fx(style, _enemyAimKey(target.key),
        element: element,
        delayMs: max(0, delayMs + _peoplePowerLagMs),
        text: '-$landed',
        textKind: VfxTextKind.damage,
        textColor: colour);
  }

  static const _peoplePowerLagMs = 250;

  /// The hero's first blow's effect delay this round (the hero acts
  /// first): the swell's and the debt's numbers follow it.
  int get _peopleHeroFxDelay =>
      _hpLag ? _foeTime(playerActGlowMs).inMilliseconds : 0;

  /// A kept promise's bonus in [dealt] by the hero ([bonus]), flown as its
  /// own gold number on [target]; returns the part taken out of the hit's
  /// number.
  int _peoplePromisePart(_PartyMember actor, _EnemyMember? target, int dealt,
      int bonus, int delayMs) {
    if (!actor.isPlayer || bonus <= 0 || dealt <= 0 || target == null) {
      return 0;
    }
    final part = min(bonus, dealt);
    if (part >= dealt) return 0;
    _peoplePowerFx(target, part, inkGold,
        style: VfxStyle.impact, delayMs: delayMs);
    return part;
  }

  /// The rogue Naga's swell lowers every enemy's next attack (a weaken):
  /// whether [e]'s coming blow is lowered by it, told in teal.
  bool _heritageEased(_EnemyMember e) {
    final p = _people;
    return p != null &&
        p.rogue &&
        p.rule == PeopleRule.naga &&
        e.isAlive &&
        e.statusEffects.any((s) => s.type == StatusEffectType.weaken);
  }

  /// Whether a blow coming at the hero is lowered by the rogue's swell.
  bool get _heritageHeroEased => _enemies.any(_heritageEased);

  /// The weakened mark's colour: the swell's teal when the rogue's swell
  /// set it.
  Color _weakenColour() {
    final p = _people;
    return p != null && p.rogue && p.rule == PeopleRule.naga
        ? heritageSwellTeal
        : Colors.purpleAccent;
  }

  /// The hero's panel rows for the people.
  List<FightEffectRow> _heritageHeroRows() {
    final v = _heritageView();
    if (v == null) return const [];
    String rolls(int n) => tr(ref, 'heritage_rolls').replaceAll('{n}', '$n');
    return [
      if (v.trollNight case final night?)
        FightEffectRow(
          icon: night ? Icons.dark_mode : Icons.wb_sunny,
          color: night ? fxSkyText : _sun,
          name: tr(ref, night ? 'heritage_night' : 'heritage_day'),
          // The turn's rolls are fixed when it opens: a sky that turned in
          // the middle of it changes them from the next turn only.
          figure: v.trollSkyBonus > 0 && v.trollRollsNext != v.trollRollsNow
              ? null
              : rolls(v.trollRollsNow),
          line: [
            if (v.trollSkyBonus > 0) ...[
              tr(ref, night ? 'heritage_night_now' : 'heritage_day_now')
                  .replaceAll('{b}', '${v.trollSkyBonus}'),
              if (v.trollRollsNext != v.trollRollsNow)
                tr(ref, 'heritage_rolls_from_next')
                    .replaceAll('{n}', '${v.trollRollsNext}'),
            ] else
              tr(
                      ref,
                      (v.trollNightNext ?? !night)
                          ? 'heritage_day_line'
                          : 'heritage_night_line')
                  .replaceAll('{n}', '${v.trollRollsNext}'),
            if (v.trollCovered)
              tr(ref, 'heritage_sky_covered')
            else if (v.trollTurnsLeft > 0)
              tr(
                      ref,
                      v.trollTurnsLeft == 1
                          ? 'heritage_sky_left_one'
                          : 'heritage_sky_left')
                  .replaceAll('{t}', '${v.trollTurnsLeft}'),
          ].join(' '),
        ),
      if (v.goblinNextVersion case final n?)
        FightEffectRow(
          icon: n >= 3 ? Icons.local_fire_department : Icons.build,
          color: n >= 3 ? Palette.warnRed : inkGold,
          name: tr(ref, 'heritage_goblin_version').replaceAll('{n}', '$n'),
          figure: v.goblinNextValue > 0 ? '${v.goblinNextValue}' : null,
          // The cleric's third version heals everyone, the mage's costs ink.
          line: tr(
                  ref,
                  n < 3
                      ? 'heritage_goblin_line'
                      : switch (_vowCalling()) {
                          'cleric' => 'heritage_goblin_line3_cleric',
                          'mage' => 'heritage_goblin_line3_mage',
                          _ => 'heritage_goblin_line3',
                        })
              .replaceAll('{n}',
                  '${_vowCalling() == 'cleric' ? peopleClericBurst : peopleGoblinExplosion}')
              .replaceAll('{i}', '$peopleMageBurstInk')
              .replaceAll('{c}', '${(1 / peopleGoblinExplodeChance).round()}'),
        ),
      if (v.swell case final level?)
        FightEffectRow(
          icon: Icons.tsunami,
          color: heritageSwellTeal,
          badge: HeritageSwellIcon(level: level, compact: true),
          name: tr(ref, 'heritage_swell'),
          figure: '$level/$peopleSwellTop',
          line: switch (_vowCalling()) {
            'cleric' => tr(ref, 'heritage_swell_line_cleric').replaceAll(
                '{n}', '${peopleClericSwellHeals[(level - 1).clamp(0, 3)]}'),
            'mage' when peopleMageSwellInk[(level - 1).clamp(0, 3)] == 0 =>
              tr(ref, 'heritage_swell_line_mage_none'),
            'mage' => tr(ref, 'heritage_swell_line_mage').replaceAll(
                '{n}', '${peopleMageSwellInk[(level - 1).clamp(0, 3)]}'),
            _ => tr(ref, 'heritage_swell_line'),
          },
        ),
      if (v.wordStreak case final n?)
        if (v.promiseKept == false)
          FightEffectRow(
            icon: Icons.flag,
            color: Palette.warnRed,
            badge: HeritagePromiseIcon(calling: _vowCalling(), struck: true),
            name: tr(ref, 'heritage_promise_broken'),
            line: tr(ref, 'heritage_promise_broken_line')
                .replaceAll('{p}', '${v.promiseCost}'),
          )
        else
          FightEffectRow(
            icon: Icons.flag,
            color: inkGold,
            badge: HeritagePromiseIcon(calling: _vowCalling()),
            name: _vowCalling() != null
                ? tr(ref, 'heritage_vow_name_${_vowCalling()}')
                : tr(ref, 'heritage_promise'),
            // The rogue's promise counts the health lost against its
            // most; the others, the promises kept in a row.
            figure: v.promiseHurt != null
                ? '${v.promiseHurt}/${v.promiseHurtCap}'
                : '${n.clamp(0, 3)}/3',
            line: [
              _promiseLine(v),
              if (n > 0)
                tr(ref, 'heritage_promise_kept_n').replaceAll('{n}', '$n'),
            ].join(' '),
          ),
      if (v.debt > 0 || v.debtBack > 0)
        FightEffectRow(
          icon: Icons.favorite_border,
          color: heritageDebtColour,
          name: tr(ref, 'heritage_debt'),
          figure: '${v.debt}',
          // What the debt buys: the blow, the cleric's shared wound, the
          // mage's cheaper spell.
          line: tr(
                  ref,
                  switch (_vowCalling()) {
                    'cleric' => 'heritage_debt_line_cleric',
                    'mage' => 'heritage_debt_line_mage',
                    _ => 'heritage_debt_line',
                  })
              .replaceAll('{d}', '${v.debt}')
              .replaceAll('{r}', '${min(v.debt, v.debtRepay)}'),
        ),
      if (v.woundLeft > 0)
        FightEffectRow(
          icon: Icons.link,
          color: heritageDebtColour,
          badge: const SizedBox(width: 14, height: 10, child: FightDebtPiece()),
          name: tr(ref, 'heritage_wound'),
          figure: '${v.woundLeft}',
          line: tr(ref, 'heritage_wound_line')
              .replaceAll('{n}', '${v.woundLeft}'),
        ),
    ];
  }
}
