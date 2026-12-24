part of '../fight_screen.dart';

// The framed fight (a variant to compare, the user's ask of 24 December 2026:
// "keep the frames but remove the top header, make the character smaller and
// interface smaller to make it less crowdy"). Tower only, behind
// [towerFramedFight]: the same fight, its rules, state and taps, drawn as
//
// - no header: the scene goes up to the safe area; the fight-wide marks
//   (weather, the place's rule, the round, the log) sit small in the foes'
//   frame's top-left corner;
// - two thin dark frames (the foes', the party's) that take the room the
//   header and the big plates used, the figures at two thirds of today's size
//   with more scene round them;
// - small plates: the name, a thin health line with its number, the next
//   blow as the foe's die chip and its intent, statuses as small icons with
//   their count, the guard;
// - one row for Reroll, the die and Confirm (or Roll), one for the potion,
//   the gauge and the spells.
//
// Looks only: every tap calls today's handlers.

/// The framed fight is on (the Tower's fights only).
bool towerFramedFight = false;

/// The die's size in the framed fight (today's Tower: 0.75 of the plain one).
const double _framedDieScale = 0.55;

/// The figures' height in the framed fight: about 80% of today's (84 plus a
/// tall phone's share, about 120).
const double _framedFigureH = 96;

/// The help line under the frames has been seen (it shows once).
bool _framedHelpSeen = false;

/// The height of the row of Reroll, the die and Confirm.
const double _framedDiceRowH = 104;

extension _FramedFight on _FightScreenState {
  bool get _framed => widget.modifiers.tower && towerFramedFight;

  // --- The frames ----------------------------------------------------------

  Widget _buildFramedPanels(
      Map<String, dynamic> items, Map<String, _FacePreview> previews) {
    final plate =
        towerFightScene(FightPlateOverride.maybeOf(context)?.floor ?? 1);
    final aimedFigure = _towerAimedFigure();
    final hitAllies = _towerHitAllies(items);
    for (final e in _enemies) {
      FigureAnchors.setCard(_figureKey(e.key), _enemyCardKey(e.key));
    }
    for (final m in _party) {
      FigureAnchors.setCard(_figureKey(m.id), _memberCardKey(m.id));
    }
    _bossSceneOn = false;

    // One fighter's figure, alone, so its plate can stand right above it.
    Widget foeFigure(int i) {
      final e = _enemies[i];
      return FightFigures(
        allies: const [],
        foes: [e.enemyId],
        height: _framedFigureH,
        foeKeys: [_figureKey(e.key)],
        aimedFoe:
            aimedFigure != null && aimedFigure.foe && aimedFigure.index == i
                ? 0
                : null,
        onTap: aimedFigure == null ? null : (foe, _) => _towerTapFigure(foe, i),
        dragging: _draggingDie != null,
        felled: _felledBosses.contains(e.key) ? const {0} : const {},
        canDrop: (foe, _) => _towerCanDrop(foe, i),
        onDrop: (foe, _, id) => _towerDrop(foe, i, id),
      );
    }

    Widget heroFigure(int i) {
      final m = _party[i];
      return FightFigures(
        allies: [_headIdFor(m)],
        foes: const [],
        height: _framedFigureH,
        allyKeys: [_figureKey(m.id)],
        aimedAlly:
            aimedFigure != null && !aimedFigure.foe && aimedFigure.index == i
                ? 0
                : null,
        hitAllies: hitAllies.contains(i) ? const {0} : const {},
        onTap: aimedFigure == null ? null : (foe, _) => _towerTapFigure(foe, i),
        dragging: _draggingDie != null,
        canDrop: (foe, _) => _towerCanDrop(foe, i),
        onDrop: (foe, _, id) => _towerDrop(foe, i, id),
      );
    }

    Widget frame(bool foes, List<Widget> layers) {
      final snow = inkSnowFieldOf(context);
      final scene = Image.asset(plate,
          fit: BoxFit.cover,
          alignment: foes ? const Alignment(0, 0.25) : Alignment.bottomCenter,
          filterQuality: FilterQuality.none,
          errorBuilder: (c, e, s) => const ColoredBox(color: inkDeep));
      return SnowFlakesHandOff(
        child: PanelFxShake(
          foe: foes,
          child: Container(
            key: foes
                ? PanelFxKeys.of(context).foe
                : PanelFxKeys.of(context).party,
            // Thin and dark: a black line, a hair of iron inside it.
            decoration: BoxDecoration(
                border: Border.all(color: inkBlack, width: 2),
                boxShadow: const [
                  BoxShadow(color: Color(0x66000000), blurRadius: 6)
                ]),
            child: DecoratedBox(
              decoration:
                  BoxDecoration(border: Border.all(color: inkIron, width: 1)),
              child: ClipRect(
                child: Stack(fit: StackFit.expand, children: [
                  // The hero's frame shows the floor only: the same scene,
                  // drawn twice as large from its foot.
                  if (foes)
                    scene
                  else
                    Transform.scale(
                        scale: 2,
                        alignment: Alignment.bottomCenter,
                        child: scene),
                  if (snow != null)
                    Positioned.fill(
                        child:
                            SnowFlakesLayer(field: snow, salt: foes ? 1 : 2)),
                  ...layers,
                ]),
              ),
            ),
          ),
        ),
      );
    }

    Widget foeColumn(int i) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KeyedSubtree(
              key: _enemyCardKey(_enemies[i].key),
              child: TutorialTarget(
                id: i == 0 ? 'fight.foe' : 'fight.foe.more',
                child: VfxRecoil(
                  controller: _vfx,
                  anchor: _enemyCardKey(_enemies[i].key),
                  flash: false,
                  child: _framedFoePlate(_enemies[i], previews),
                ),
              ),
            ),
            const SizedBox(height: 4),
            // FightFigures splits its width between the allies' side (empty
            // here) and the foes': it is drawn twice as wide and moved left
            // by half, so the foe stands centred under its plate.
            SizedBox(
              width: _framedFigureH,
              height: _framedFigureH,
              child: OverflowBox(
                maxWidth: _framedFigureH * 2 + 8,
                child: Transform.translate(
                  offset: const Offset(-(_framedFigureH + 8) / 2, 0),
                  child: SizedBox(
                    width: _framedFigureH * 2 + 8,
                    child: IgnorePointer(
                        ignoring: aimedFigure == null, child: foeFigure(i)),
                  ),
                ),
              ),
            ),
          ],
        );

    final n = _enemies.length;
    final foeFrame = frame(true, [
      // Each foe on the floor, its plate right above it.
      Positioned(
        left: 6,
        right: 6,
        bottom: 10,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          if (n == 1) const Spacer(flex: 2),
          for (var i = 0; i < n; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(flex: 3, child: foeColumn(i)),
          ],
        ]),
      ),
      // The fight-wide marks, small in the corner.
      Positioned(
          left: 4,
          top: 4,
          right: 40,
          height: 30,
          child: LayoutBuilder(
              builder: (context, box) => OverflowBox(
                    alignment: Alignment.topLeft,
                    maxWidth: box.maxWidth / 0.6,
                    maxHeight: 60,
                    child: Transform.scale(
                        scale: 0.6,
                        alignment: Alignment.topLeft,
                        child: SizedBox(
                            width: box.maxWidth / 0.6, child: _framedMarks())),
                  ))),
      const Positioned(top: 0, right: 0, child: FeedbackSlot()),
    ]);

    final partyFrame = frame(false, [
      Positioned(
        left: 6,
        right: 6,
        bottom: 6,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (var i = 0; i < _party.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            SizedBox(
              width: _party.length == 1 ? 200 : 160,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                KeyedSubtree(
                  key: _memberCardKey(_party[i].id),
                  child: VfxRecoil(
                    controller: _vfx,
                    anchor: _memberCardKey(_party[i].id),
                    child: _framedHeroPlate(_party[i], items),
                  ),
                ),
                const SizedBox(height: 4),
                IgnorePointer(
                    ignoring: aimedFigure == null, child: heroFigure(i)),
              ]),
            ),
          ],
        ]),
      ),
    ]);

    return Column(children: [
      Expanded(flex: 60, child: foeFrame),
      const SizedBox(height: 4),
      Expanded(flex: 25, child: partyFrame),
    ]);
  }

  /// The marks of the fight (the place, the weather, the tide, the round,
  /// the log), today's tiles drawn small.
  Widget _framedMarks() => _buildTopStrip();

  /// A thin health line, the number beside it.
  Widget _framedHp(int current, int max,
      {String? holdId,
      int pending = 0,
      int absorbed = 0,
      List<StatusEffect> statuses = const [],
      bool executeLine = false}) {
    if (holdId != null) current = _shownHp(holdId, current);
    final after = current - pending < 0 ? 0 : current - pending;
    return Row(children: [
      Expanded(
        child: InkHpBar(
          current: current,
          max: max,
          pending: pending,
          absorbed: absorbed,
          poisonTick: statuses
              .where((e) => e.type == StatusEffectType.poison)
              .fold<int>(0, (sum, e) => sum + e.magnitude),
          poisoned: statuses.any((e) => e.type == StatusEffectType.poison),
          stunned: statuses.any((e) => e.type == StatusEffectType.stun),
          weakened: statuses.any((e) => e.type == StatusEffectType.weaken),
          height: 6,
          showText: false,
          executeShare: executeLine ? executeShare : null,
        ),
      ),
      const SizedBox(width: 4),
      Text(pending > 0 ? '$after/$max' : '$current/$max',
          style: TextStyle(
              fontFamily: InkFonts.display,
              fontSize: 11,
              height: 1,
              color: pending > 0 ? inkGrey : inkPaper,
              shadows: const [Shadow(color: inkBlack, blurRadius: 2)])),
    ]);
  }

  TextStyle get _framedName => const TextStyle(
      fontFamily: InkFonts.display,
      fontSize: 12,
      height: 1.1,
      color: inkPaper,
      shadows: [Shadow(color: inkBlack, blurRadius: 3)]);

  /// Small icons in a row of at most [h] high, scaled down to fit.
  Widget _framedIcons(List<Widget> icons, {double h = 22}) => icons.isEmpty
      ? const SizedBox.shrink()
      : SizedBox(
          height: h,
          child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                for (final w in icons)
                  Padding(padding: const EdgeInsets.only(right: 3), child: w),
              ])));

  /// A foe's small plate: its name, its health, its next blow and its marks.
  Widget _framedFoePlate(
      _EnemyMember enemy, Map<String, _FacePreview> previews) {
    var pending = 0;
    for (final preview in previews.values) {
      if (preview.target?.key == enemy.key) pending += preview.shown;
    }
    final boss = isBossEnemy(enemy.enemyId, enemy.data);
    final pickedId = _dieLocks.selected;
    final pickedActor = pickedId == null || _isDieLocked(pickedId)
        ? null
        : _memberById(pickedId);
    final canRetarget = pickedActor != null &&
        _enemies.length > 1 &&
        _awaitingDecision &&
        !_rolling &&
        enemy.isAlive &&
        _strikerIds().contains(pickedActor.id) &&
        (pickedActor.isPlayer || !_companionsAutoAim) &&
        _selectedTargets.containsKey(pickedActor.id);
    final aimed = canRetarget && _selectedTargets[pickedActor.id] == enemy.key;
    final who = enemy.displayName;
    final dieView = widget.modifiers.foeDice && enemy.isAlive
        ? _foeDiceViews
            .where((v) => v.enemyKey == enemy.key)
            .cast<FoeDieView?>()
            .firstOrNull
        : null;
    final unreadDie = dieView != null &&
        foeLandedFaceOf(dieView) == null &&
        !(_foesWindingUp[enemy.key] ?? false);
    final windUp = !(_foesWindingUp[enemy.key] ?? false)
        ? FoeWindUp.none
        : enemy.chargedBlow != null || (enemy.pendingMove?.release ?? false)
            ? FoeWindUp.now
            : FoeWindUp.next;
    final marks = <Widget>[
      ..._statusIcons(enemy.statusEffects, who, damage: enemy.damage),
      if (enemy.isAlive && enemy.guard > 0)
        _effectIcon(FightEffect.guard, tr(ref, 'effect_guard_label'),
            badge: '${enemy.guard}',
            who: who,
            body: tr(ref, 'enemy_guard_tooltip')),
      if (enemy.isAlive && enemy.chargedBlow != null)
        _effectIcon(FightEffect.windUp, tr(ref, 'effect_windup_label'),
            who: who, body: tr(ref, 'winding_up_tooltip')),
      if (enemy.isAlive && enemy.staggered)
        _effectIcon(FightEffect.staggered, tr(ref, 'staggered_label'),
            who: who, body: tr(ref, 'intent_staggered_label')),
      if (enemy.isAlive && enemy.rallyStacks > 0)
        _effectIcon(FightEffect.rally, tr(ref, 'rallied_label'),
            badge: '${enemy.rallyStacks}',
            who: who,
            body: tr(ref, 'rallied_label')),
    ];
    final next = <Widget>[
      if (dieView != null && !(unreadDie && _towerNewcomer))
        Opacity(
          opacity: _foePhase || _foeFlying ? 0 : 1,
          child: KeyedSubtree(
            key: _foeChipKeys.putIfAbsent(enemy.key, GlobalKey.new),
            child: FoeDieChip(
              view: dieView,
              acting: _foeActing == enemy.key,
              done: _foeActed.contains(enemy.key),
              windUp: windUp,
              compact: true,
              onTap: () => showFoeDieDetail(context, ref,
                  view: dieView,
                  foeName: enemy.displayName,
                  windUp: windUp,
                  targetName: (id) => _memberById(id)?.displayName),
            ),
          ),
        ),
    ];
    // A move not read (the die's "?") says nothing more: no "Unknown".
    final intent = enemy.isAlive &&
            enemy.pendingMove != null &&
            _effectiveTierFor(enemy) != TelegraphTier.none &&
            !unreadDie
        ? _buildIntentBox(enemy, compact: true)
        : null;
    final plate = GestureDetector(
      key: Key('enemy_slot_${enemy.key}'),
      behavior: HitTestBehavior.opaque,
      onTap: !enemy.isAlive
          ? null
          : canRetarget
              ? () => _update(() {
                    _selectedTargets[pickedActor.id] = enemy.key;
                    _selectedActorId = pickedActor.id;
                    _autoAssignTargets();
                  })
              : () => _showEnemySheet(enemy),
      onLongPress: () => _showEnemySheet(enemy),
      child: Opacity(
        opacity: enemy.isAlive ? 1 : 0.45,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.fromLTRB(6, 4, 6, 5),
          decoration: BoxDecoration(
              color: inkBlack.withValues(alpha: 0.55),
              border: Border.all(
                  color: aimed ? Palette.goldDark : Colors.transparent,
                  width: 2)),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                    _enemies.length >= 2 && enemy.plateName.isNotEmpty
                        ? enemy.plateName
                        : enemy.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _framedName),
                const SizedBox(height: 3),
                _framedHp(enemy.currentHealth, enemy.maxHealth,
                    holdId: 'e:${enemy.key}',
                    pending: enemy.isAlive ? pending : 0,
                    statuses: enemy.statusEffects,
                    executeLine: enemy.isAlive && !boss),
                // Three foes: the die chip, then the intent on a line of
                // its own, so neither is cut.
                if (_enemies.length >= 3) ...[
                  if (next.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Row(children: next),
                  ],
                  if (intent != null) ...[
                    const SizedBox(height: 3),
                    intent,
                  ],
                ] else if (next.isNotEmpty || intent != null) ...[
                  const SizedBox(height: 3),
                  Row(children: [
                    ...next,
                    if (next.isNotEmpty && intent != null)
                      const SizedBox(width: 4),
                    if (intent != null) Expanded(child: intent),
                  ]),
                ],
                if (marks.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  _framedIcons(marks, h: 20),
                ],
              ]),
        ),
      ),
    );
    return _withDamagePopup(
      plate,
      show: _lastDamagedEnemyKey == enemy.key &&
          _lastEnemyDamageTaken > 0 &&
          _payoffWord == null,
      amount: _lastEnemyDamageTaken,
    );
  }

  /// The hero's small plate: the name, the health with the blow on its way,
  /// the guard and the marks.
  Widget _framedHeroPlate(_PartyMember member, Map<String, dynamic> items) {
    final picked = _dieLocks.selected == member.id && !_isDieLocked(member.id);
    final healAim = _dieLocks.selected;
    final healer = healAim == null ? null : _memberById(healAim);
    final healed = healer != null &&
        healAim != member.id &&
        _healAimable(healAim) &&
        _healTargetFor(healer).id == member.id;
    final scaling = equipmentScalingBonusFor(
      member.equippedItemIds,
      items,
      strength: member.strength,
      dexterity: member.dexterity,
      constitution: member.constitution,
      intelligence: member.intelligence,
    );
    final armor = member.armor +
        equipmentBonusFor(member.equippedItemIds, items, 'armor') +
        scaling.armorBonus;
    final damage = member.baseDamage +
        equipmentBonusFor(member.equippedItemIds, items, 'attackDamage') +
        scaling.damageBonus;
    final icons = _partyEffectIcons(member);
    final breakdown = _incomingBreakdown(member, items);
    final marks = <Widget>[
      if (armor > 0 || _armourMeterOn)
        InkArmourChip(
            key: const Key('framed_armour'),
            value: armor,
            tip: tr(ref, 'armour_guard_tip')),
      ...icons,
    ];
    return GestureDetector(
      key: Key('party_slot_${member.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: () {
        final aim = _dieLocks.selected;
        if (aim != null && _healAimable(aim)) {
          _update(() => _setHealTarget(aim, member.id));
          return;
        }
        _showTowerHeroSheet(member, armor, damage, icons);
      },
      onLongPress: () => _showTowerHeroSheet(member, armor, damage, icons),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.fromLTRB(6, 4, 6, 5),
        decoration: BoxDecoration(
            color: inkBlack.withValues(alpha: 0.55),
            border: Border.all(
                color: picked
                    ? Palette.goldDark
                    : healed
                        ? const Color(0xFFD9457A)
                        : Colors.transparent,
                width: 2)),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(member.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _framedName),
              const SizedBox(height: 3),
              _framedHp(member.currentHealth, member.maxHealth,
                  holdId: 'p:${member.id}',
                  pending: breakdown.net,
                  statuses: member.statusEffects),
              if (marks.isNotEmpty || _canParry(member)) ...[
                const SizedBox(height: 3),
                Row(children: [
                  Flexible(child: _framedIcons(marks, h: 22)),
                  if (_canParry(member))
                    SizedBox(
                        height: 30,
                        child: FittedBox(child: _buildParryChip(member))),
                ]),
              ],
            ]),
      ),
    );
  }

  // --- The dice row and the bottom row ------------------------------------

  /// Reroll, the dice board (the die thrown small) and Confirm, or Roll.
  Widget _framedDiceRow(
      Widget board,
      List<_PartyMember> acting,
      bool anyDieAvailable,
      Map<String, dynamic> dice,
      Map<String, dynamic> skills,
      Map<String, dynamic> items) {
    final rollsLeft = _rollCap - _rollCount;
    final allLocked = acting.isNotEmpty &&
        acting.every((a) => _lockedActorIds.contains(a.id));
    ButtonStyle tight(ButtonStyle? s) => (s ?? const ButtonStyle()).copyWith(
        minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
        padding:
            const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 6)));
    Widget side(Widget child) => SizedBox(
        width: 88, child: Center(child: SizedBox(height: 44, child: child)));
    final Widget left = _awaitingDecision
        ? side(OutlinedButton.icon(
            style: tight(OutlinedButtonTheme.of(context).style),
            icon: const Icon(Icons.refresh, size: IconSize.s16),
            onPressed: (_rolling ||
                    _foePhase ||
                    _foeTurn ||
                    rollsLeft <= 0 ||
                    allLocked)
                ? null
                : () {
                    if (_justHurried) return;
                    _rollDice(dice, skills, items);
                  },
            label: _oneLine('${tr(ref, 'reroll_button')} ($rollsLeft)')))
        : const SizedBox(width: 88);
    final Widget right = _awaitingDecision
        ? side(ElevatedButton.icon(
            style: tight(ElevatedButtonTheme.of(context).style),
            icon: const Icon(Icons.check, size: IconSize.s16),
            onPressed: (_rolling || _foesBusy || !_allTargetsPicked)
                ? null
                : () {
                    if (_justHurried) return;
                    _confirmRoll(skills, items);
                  },
            label: _oneLine(tr(ref, 'confirm_roll_button'))))
        : side(ElevatedButton.icon(
            style: tight(ElevatedButtonTheme.of(context).style),
            icon: const Icon(Icons.casino, size: IconSize.s16),
            onPressed: (!anyDieAvailable ||
                    _rolling ||
                    _settlingRound ||
                    _landing ||
                    _foePhase ||
                    _foeTurn)
                ? null
                : () {
                    if (_justHurried) return;
                    _rollDice(dice, skills, items);
                  },
            label: _oneLine(tr(ref, 'roll_dice_button'))));
    return Container(
      height: _framedDiceRowH,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        GestureDetector(
            key: const Key('fight_grey_row'),
            behavior: HitTestBehavior.translucent,
            onTap: _greyRowTap,
            child: left),
        Expanded(child: board),
        GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _greyRowTap,
            child: right),
      ]),
    );
  }

  /// What the die will do, or the hint, on one line above the dice row.
  Widget _framedHintLine(String hint) {
    final tip = _faceTipBox();
    if (tip != null) return tip;
    // The help line only the first time (the first round seen).
    if (_roundsStarted > 1) _framedHelpSeen = true;
    if (hint.isEmpty || _framedHelpSeen) return const SizedBox(height: 4);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Text(hint,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
              fontSize: 11,
              color: inkPaper,
              shadows: [Shadow(blurRadius: 4, color: Colors.black)])),
    );
  }

  /// The potion, the gauge and the spells on one row.
  Widget _framedBottomRow(PlayerSession session, Map<String, dynamic> skills,
      Map<String, dynamic> items) {
    if (_over) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        child: _buildReturnButton(),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 2, 8, 6),
      child: Row(children: [
        SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: _buildConsumableButton(
              icon: Icons.local_drink,
              count: session.potionCount,
              tooltip: tr(ref, 'potion_button_prefix'),
              enabled: session.potionCount > 0 && !_rolling && !_foesBusy,
              onTap: _usePotion,
            ),
          ),
        ),
        if (_party.first.statusEffects.isNotEmpty)
          SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: _buildConsumableButton(
                icon: Icons.healing,
                count: session.antidoteCount,
                tooltip: tr(ref, 'antidote_button_prefix'),
                enabled: session.antidoteCount > 0 && !_rolling && !_foesBusy,
                onTap: _useAntidote,
              ),
            ),
          ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ..._buildCoreBar(),
              _buildManaRow(session, skills, items),
            ],
          ),
        ),
      ]),
    );
  }
}
