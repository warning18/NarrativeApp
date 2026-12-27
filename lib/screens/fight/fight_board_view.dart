part of '../fight_screen.dart';

/// A slot's height, and the gap between two of them: every fighter, ally or
/// foe, has a box of this size (three a side, always), so nothing resizes
/// when the party or the pack is smaller.
const double _slotH = 72;

/// Below this screen height the fight drops its empty seats and its log line.
const double _shortPhoneH = 620;
const double _slotGap = 6;

/// The seats of up to four dice on the board, as shares of its width and
/// height (the centre of each die tile).
const List<Offset> _seats = [
  Offset(0.2, 0.3),
  Offset(0.62, 0.24),
  Offset(0.4, 0.6),
  Offset(0.8, 0.58),
];

const double _dieCube = 80;

/// The smallest square when three dice share the board (the old size).
const double _dieCrowded = 60;

/// The Tower's dice, against [_dieCube] and the sizes by shape.
const double _towerDieScale = 0.75;
const double _tileW = 84;
const double _tileH = 138;

/// The square a die of [faces] faces is given on the board: the cube and the
/// coin keep [_dieCube]; the solids (die_poly3d.dart) are drawn bigger than
/// their square, and their square grows too, so a d20 stands about 160 px
/// across and its facets can carry their glyphs (v1.903).
///
/// In the Tower ([tower]) the dice are three quarters of that (the user's
/// 19 December feedback: the bigger die of v2.10.381 was too big there).
double _dieSquareFor(
  int faces, {
  int count = 1,
  double boardWidth = 0,
  bool tower = false,
}) {
  final scale = tower ? _towerDieScale : 1.0;
  final double base = scale *
      switch (dieShapeOf(faces)) {
        DieShape.d4 => _dieCube,
        DieShape.d8 => 90,
        DieShape.d10 => 94,
        DieShape.d12 => 100,
        DieShape.d20 => 107,
        _ => _dieCube,
      };
  // Three on a board (a party with companions): each solid may take only so
  // much of the width, so they stand apart at 320 px too.
  if (count < 3 || boardWidth <= 0) return base;
  final fit = boardWidth * 0.38 / dieSolidScale(dieShapeOf(faces));
  return min(base, max(_dieCrowded * scale, fit));
}

/// The fight's cards as fixed slots, the dice board and the row of kept dice
/// (combat redesign A'/A''): a head and some icons for each fighter, the dice
/// thrown onto a board that looks like the place, a tap on a die to see its
/// target and a second tap to keep it.
/// The effects of the fighter whose icons are being built (a build runs
/// start to end, one fighter at a time): each `_effectIcon` adds its own, and
/// a tap on any of them opens them all.
List<FightEffectEntry> _fxGroup = [];

extension _FightBoardView on _FightScreenState {
  // --- Slots ---------------------------------------------------------------

  /// How many slots a side shows: three, or more when a side has more
  /// fighters (a fourth seat in the party).
  /// On a short phone (320 x 568) the empty seats go, so the dice board keeps
  /// room to be played on.
  bool get _shortPhone => MediaQuery.sizeOf(context).height < _shortPhoneH;

  int get _slotCount =>
      max(_shortPhone ? 1 : 3, max(_party.length, _enemies.length));

  double get _slotsHeight => _slotCount * _slotH + (_slotCount - 1) * _slotGap;

  /// The two columns of slots: the party on the left, the foes on the right,
  /// the same size.
  Widget _buildSlots(
    Map<String, dynamic> items,
    Map<String, _FacePreview> previews,
  ) {
    Widget column(int filled, Widget Function(int i) build, String tourId) {
      return TutorialTarget(
        id: tourId,
        child: Column(
          children: [
            for (var i = 0; i < _slotCount; i++) ...[
              SizedBox(
                height: _slotH,
                child: i < filled ? build(i) : _emptySlot(),
              ),
              if (i < _slotCount - 1) const SizedBox(height: _slotGap),
            ],
          ],
        ),
      );
    }

    return SizedBox(
      height: _slotsHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: column(
              _party.length,
              (i) => KeyedSubtree(
                key: _memberCardKey(_party[i].id),
                child: VfxRecoil(
                  controller: _vfx,
                  anchor: _memberCardKey(_party[i].id),
                  child: _buildPartySlot(_party[i], items),
                ),
              ),
              'fight.party',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: column(
              _enemies.length,
              (i) => KeyedSubtree(
                key: _enemyCardKey(_enemies[i].key),
                child: VfxRecoil(
                  controller: _vfx,
                  anchor: _enemyCardKey(_enemies[i].key),
                  flash: false,
                  child: _buildEnemySlot(_enemies[i], previews),
                ),
              ),
              'fight.enemies',
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptySlot() {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('fight_empty_slot'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
    );
  }

  /// A fighter's head (head_avatar.dart): a crop of its sprite, or its
  /// initial in [accent] when it has none.
  Widget _headTile(
    String id,
    String name,
    Color accent, {
    double size = 36,
    bool dim = false,
  }) {
    return HeadAvatar(id: id, name: name, accent: accent, size: size, dim: dim);
  }

  /// The id whose head a party member wears.
  String _headIdFor(_PartyMember member) =>
      member.isPlayer ? 'hero' : member.id;

  // --- Effect icons --------------------------------------------------------

  /// One effect icon. A fighter with one effect gets that effect's pop-in; a
  /// fighter with several gets one pop-in listing all of them, whichever icon
  /// was tapped.
  Widget _effectIcon(
    FightEffect effect,
    String title, {
    String? badge,
    required String body,
    required String who,
    int? turns,
  }) {
    final group = _fxGroup;
    group.add(
      FightEffectEntry(effect: effect, title: title, body: body, badge: badge),
    );
    return Builder(
      builder: (iconContext) => FightEffectChip(
        key: Key('fight_effect_${effect.name}_$who'),
        effect: effect,
        label: title,
        badge: badge,
        onTap: () {
          final box = iconContext.findRenderObject();
          if (box is! RenderBox || !box.hasSize) return;
          final rect = box.localToGlobal(Offset.zero) & box.size;
          if (group.length > 1) {
            showFightEffectsPopin(
              context,
              anchor: rect,
              title: tr(
                ref,
                'effects_popin_title',
              ).replaceAll('{name}', who).replaceAll('{n}', '${group.length}'),
              entries: List.of(group),
              closeHint: tr(ref, 'effect_popin_close'),
            );
            return;
          }
          showFightEffectPopin(
            context,
            anchor: rect,
            effect: effect,
            title: title,
            subtitle: turns == null
                ? who
                : tr(
                    ref,
                    'effect_popin_sub',
                  ).replaceAll('{name}', who).replaceAll('{turns}', '$turns'),
            body: body,
            closeHint: tr(ref, 'effect_popin_close'),
          );
        },
      ),
    );
  }

  /// The icons of the status effects (poison, stun, weaken) on [effects]: each
  /// opens the pop-in with what it does to this fighter now ([damage]: its own
  /// blow, so a weaken says how much it cuts) and the general rule under it
  /// (fight_effect_info.dart). [atBlow]: a foe's effects as its next blow
  /// will find them, its Chill then one lower.
  List<Widget> _statusIcons(
    List<StatusEffect> effects,
    String who, {
    int damage = 0,
    List<StatusEffect>? atBlow,
  }) {
    final lang = ref.read(appLanguageProvider);
    String body(FightEffect fx, StatusEffect e) => fightEffectBody(
          lang,
          fx,
          n: e.magnitude,
          turns: e.remainingTurns,
          damage: damage,
        );
    return [
      for (final effect in effects)
        switch (effect.type) {
          StatusEffectType.poison => _effectIcon(
              FightEffect.poison,
              tr(ref, 'status_poison_label'),
              badge: '${effect.remainingTurns}',
              who: who,
              turns: effect.remainingTurns,
              body: body(FightEffect.poison, effect),
            ),
          // A stun that Shock set wears its own electric chip (v2.10.334).
          StatusEffectType.stun => _effectIcon(
              stunChipOf(effect),
              tr(
                ref,
                stunChipOf(effect) == FightEffect.shocked
                    ? 'status_shocked_label'
                    : 'status_stun_label',
              ),
              badge: '${effect.remainingTurns}',
              who: who,
              turns: effect.remainingTurns,
              body: body(stunChipOf(effect), effect),
            ),
          StatusEffectType.weaken => _effectIcon(
              FightEffect.weaken,
              tr(ref, 'status_weaken_label'),
              badge: '${effect.remainingTurns}',
              who: who,
              turns: effect.remainingTurns,
              body: body(FightEffect.weaken, effect),
            ),
          // Its turns too as the sky leaves them (a rain storm: one).
          StatusEffectType.burn => _effectIcon(
              FightEffect.burn,
              tr(ref, 'status_burn_label'),
              badge:
                  '${nextTickFor(effects, StatusEffectType.burn, sky: _sky).turnsLeft}',
              who: who,
              turns: nextTickFor(
                effects,
                StatusEffectType.burn,
                sky: _sky,
              ).turnsLeft,
              // The next tick as the sky will make it (rain: −2 → −1).
              body: fightEffectBody(
                lang,
                FightEffect.burn,
                tick: nextTickFor(effects, StatusEffectType.burn, sky: _sky),
              ),
            ),
          StatusEffectType.chill => _stackIcon(
              effects,
              effect.type,
              FightEffect.chill,
              'status_chill_label',
              who: who,
              tip: 'chill_tip',
              atBlow: atBlow,
            ),
          StatusEffectType.shock => _stackIcon(
              effects,
              effect.type,
              FightEffect.shock,
              'status_shock_label',
              who: who,
              tip: 'shock_tip',
            ),
          StatusEffectType.frozen => _effectIcon(
              FightEffect.frozen,
              tr(ref, 'status_frozen_label'),
              badge: '${effect.remainingTurns}',
              who: who,
              turns: effect.remainingTurns,
              body:
                  '${fightEffectBody(lang, FightEffect.frozen, turns: effect.remainingTurns)}'
                  '\n\n${tr(ref, 'frozen_tip')}',
            ),
        },
    ];
  }

  /// The icon of a Chill or Charge: its stacks out of the stacks that trigger
  /// it ("2/3": 2 under snow for Chill, under rain for Charge), and a pop-in
  /// that says so with the rule under it. No count of turns: stacks are kept
  /// "with no end", and the badge already says how many there are.
  Widget _stackIcon(
    List<StatusEffect> effects,
    StatusEffectType type,
    FightEffect icon,
    String labelKey, {
    required String who,
    required String tip,
    List<StatusEffect>? atBlow,
  }) {
    final lang = ref.read(appLanguageProvider);
    final stacks = stacksOf(effects, type);
    final max = stacksToTrigger(type, sky: _sky);
    final impact = fightEffectImpact(
      lang,
      icon,
      n: stacks,
      max: max,
      cutting: atBlow == null ? null : stacksOf(atBlow, type),
    );
    return _effectIcon(
      icon,
      tr(ref, labelKey),
      badge: '$stacks/$max',
      who: who,
      body: '$impact\n\n${tr(ref, tip).replaceAll('{n}', '$stacks')}',
    );
  }

  /// What acts on a party member, as icons: Fury or Watchfire (the hero's
  /// profession core), block, a blow aimed at them, then poison, stun and
  /// weaken.
  List<Widget> _partyEffectIcons(_PartyMember member) {
    final who = member.displayName;
    _fxGroup = [];
    return [
      if (member.isPlayer && _core.core == ProfessionCore.fury)
        _effectIcon(
          FightEffect.fury,
          tr(ref, 'fury_label'),
          badge: '${_core.fury}',
          who: who,
          body: tr(ref, 'fury_tip'),
        ),
      if (member.isPlayer && _core.core == ProfessionCore.watchfire)
        _effectIcon(
          FightEffect.watchfire,
          tr(ref, 'watchfire_label'),
          badge: '${_core.fire}',
          who: who,
          body: tr(ref, 'watchfire_tip'),
        ),
      if (member.block > 0)
        _effectIcon(
          FightEffect.block,
          tr(ref, 'effect_block_label'),
          badge: '${member.block}',
          who: who,
          body: fightEffectBody(
            ref.read(appLanguageProvider),
            FightEffect.block,
            n: member.block,
          ),
        ),
      if (!member.isKnockedOut && _isTelegraphedTarget(member))
        _effectIcon(
          FightEffect.target,
          tr(ref, 'effect_target_label'),
          who: who,
          body: tr(ref, 'effect_target_tip'),
        ),
      ..._statusIcons(member.statusEffects, who),
    ];
  }

  // --- A party slot --------------------------------------------------------

  Widget _buildPartySlot(
    _PartyMember member,
    Map<String, dynamic> items, [
    Map<String, _FacePreview> previews = const {},
  ]) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = _accentFor(member);
    final canSelect = _enemies.length > 1 &&
        _strikerIds().contains(member.id) &&
        _awaitingDecision &&
        !_rolling &&
        (member.isPlayer || !_companionsAutoAim);
    final picked = _dieLocks.selected == member.id && !_isDieLocked(member.id);
    final healAim = _dieLocks.selected;
    final healer = healAim == null ? null : _memberById(healAim);
    final healed = healer != null &&
        healAim != member.id &&
        _healAimable(healAim) &&
        _healTargetFor(healer).id == member.id;
    final scalingBonus = equipmentScalingBonusFor(
      member.equippedItemIds,
      items,
      strength: member.strength,
      dexterity: member.dexterity,
      constitution: member.constitution,
      intelligence: member.intelligence,
    );
    final armor = member.armor +
        equipmentBonusFor(member.equippedItemIds, items, 'armor') +
        scalingBonus.armorBonus;
    final damage = member.baseDamage +
        equipmentBonusFor(member.equippedItemIds, items, 'attackDamage') +
        scalingBonus.damageBonus;
    final icons = _partyEffectIcons(member);
    final card = GestureDetector(
      key: Key('party_slot_${member.id}'),
      onTap: () {
        // The Tower's lighter nameplates: a tap on the hero opens its sheet
        // (the numbers, the marks), unless a heal die is waiting to be aimed.
        final healAim = _dieLocks.selected;
        final aimingHeal = healAim != null && _healAimable(healAim);
        if (TowerPanelStyle.of(context) && !aimingHeal) {
          _showTowerHeroSheet(member, armor, damage, icons);
        }
        _update(() {
          // With a heal die picked, a tap on a member aims the heal at them.
          final aimed = _dieLocks.selected;
          if (aimed != null && _healAimable(aimed)) {
            _setHealTarget(aimed, member.id);
            return;
          }
          if (_awaitingDecision &&
              !_rolling &&
              _currentFaces[member.id] != null) {
            _dieLocks.selected = member.id;
          }
          if (canSelect) _selectedActorId = member.id;
        });
      },
      // The Tower's lighter nameplates: the numbers and marks are one tap
      // away, in the hero's sheet (a long press everywhere, a tap too when
      // no die is waiting to be aimed).
      onLongPress: TowerPanelStyle.of(context)
          ? () => _showTowerHeroSheet(member, armor, damage, icons)
          : null,
      child: FightBlock(
        name: member.displayName,
        order: _orderOf(member),
        plateColor: accent,
        fill: member.isKnockedOut
            ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.4)
            : colorScheme.surface,
        borderColor: picked
            ? Palette.goldDark
            : healed
                ? const Color(0xFFD9457A)
                : null,
        borderWidth: picked || healed ? 3 : null,
        head: _headTile(
          _headIdFor(member),
          member.displayName,
          accent,
          size: 32,
          dim: member.isKnockedOut,
        ),
        armor: armor,
        damage: damage,
        bar: _buildPartyHp(member, items),
        // The party's die chip under the bar is gone (v2.10.309, the user:
        // "for the player only, I don't need the die info below armour"):
        // the die's sheet opens from the die itself (a long press).
        dieIcon: null,
        chips: [
          ...icons,
          if (_canParry(member)) _buildParryChip(member),
          if (member.isKnockedOut)
            Text(
              tr(ref, 'knocked_out_label'),
              style: TextStyle(
                fontSize: 10,
                color: colorScheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
    return _withDamagePopup(
      card,
      show: _lastDamagedMemberId == member.id && _lastDamageTaken > 0,
      amount: _lastDamageTaken,
      fade: true,
    );
  }

  // --- An enemy slot -------------------------------------------------------

  /// The marks an enemy has that have no icon of their own (elements,
  /// goals, reactions, squad, affixes, phase): they live in its sheet; the
  /// slot shows how many there are.
  int _enemyExtraCount(_EnemyMember enemy) =>
      _goalMarks(enemy).length +
      _reactionChips(enemy).length +
      enemy.affixes.length +
      (enemy.currentPhase == null ? 0 : 1);

  /// The Tower's foe bar says the blow your die will land in a number at its
  /// end (the bar's pale part is the same blow).
  Widget _foeBarWithBlow(Widget bar, int blow, {int guard = 0}) {
    if (!TowerPanelStyle.of(context)) return bar;
    final row = blow <= 0
        ? bar
        : Row(
            key: const Key('foe_blow_preview'),
            children: [
              Expanded(child: bar),
              const SizedBox(width: 4),
              Text(
                '-$blow',
                style: const TextStyle(
                  fontFamily: InkFonts.display,
                  fontSize: 12,
                  color: inkPaper,
                  shadows: [Shadow(color: inkBlack, blurRadius: 2)],
                ),
              ),
            ],
          );
    // The guard it has up, under the bar (nothing at 0).
    if (guard <= 0) return row;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: InkArmourChip(
              key: const Key('foe_guard_chip'),
              value: guard,
              tip: tr(ref, 'armour_guard_tip'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEnemySlot(
    _EnemyMember enemy,
    Map<String, _FacePreview> previews,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    var pending = 0;
    for (final preview in previews.values) {
      pending += preview.shownOn(enemy);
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
    final aimedByPicked =
        canRetarget && _selectedTargets[pickedActor.id] == enemy.key;
    final group = groupLookOf(enemy.data);
    final who = enemy.displayName;
    final extras = _enemyExtraCount(enemy);
    _fxGroup = [];
    final dieView = widget.modifiers.foeDice && enemy.isAlive
        ? _foeDiceViews
            .where((v) => v.enemyKey == enemy.key)
            .cast<FoeDieView?>()
            .firstOrNull
        : null;
    // Three foes in the Tower: plates a third of the panel wide. The plate
    // shows the plain name (the title with its affixes is in the "i" sheet)
    // and the role as an icon, so name, bar and chips each fit one row.
    final threeFoes = TowerPanelStyle.of(context) && _enemies.length >= 3;
    // A big hit on its way, shown in the Tower whatever the party reads
    // (2.10.441): it winds up this round, or holds the blow for this turn.
    // The foe's die shows nothing the party reads (a face-down "?").
    final unreadDie = dieView != null &&
        foeLandedFaceOf(dieView) == null &&
        !(_foesWindingUp[enemy.key] ?? false);
    final windUp = !(_foesWindingUp[enemy.key] ?? false)
        ? FoeWindUp.none
        : enemy.chargedBlow != null || (enemy.pendingMove?.release ?? false)
            ? FoeWindUp.now
            : FoeWindUp.next;
    final icons = <Widget>[
      // Its role in a squad (healer, guard, striker) and what it is set on
      // stay readable: they decide who to hit first.
      if (threeFoes && enemy.isAlive && enemy.role != null)
        Tooltip(
          message: '${tr(ref, squadRoleLabelKey(enemy.role!))}: '
              '${tr(ref, squadRoleDescriptionKey(enemy.role!))}',
          child: Icon(
            switch (enemy.role!) {
              SquadRole.healer => Icons.healing,
              SquadRole.guard => Icons.shield,
              SquadRole.striker => Icons.flash_on,
            },
            size: IconSize.inline,
            color: Palette.lagoon,
          ),
        ),
      for (final mark in _squadMarks(
        enemy,
      ).skip(threeFoes && enemy.role != null ? 1 : 0))
        Padding(
          padding: const EdgeInsets.only(right: 4, bottom: 3),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 80),
            child: FittedBox(fit: BoxFit.scaleDown, child: mark),
          ),
        ),
      ..._statusIcons(
        enemy.statusEffects,
        who,
        damage: enemy.damage,
        atBlow: _effectsAtBlow(enemy),
      ),
      if (enemy.isAlive && enemy.guard > 0)
        _effectIcon(
          FightEffect.guard,
          tr(ref, 'effect_guard_label'),
          badge: '${enemy.guard}',
          who: who,
          body: tr(ref, 'enemy_guard_tooltip'),
        ),
      if (enemy.isAlive && enemy.chargedBlow != null)
        _effectIcon(
          FightEffect.windUp,
          tr(ref, 'effect_windup_label'),
          who: who,
          body: tr(ref, 'winding_up_tooltip'),
        ),
      if (enemy.isAlive && enemy.staggered)
        _effectIcon(
          FightEffect.staggered,
          tr(ref, 'staggered_label'),
          who: who,
          body: tr(ref, 'intent_staggered_label'),
        ),
      if (enemy.isAlive &&
          !enemy.yielded &&
          !_enemies.any((e) => isBossEnemy(e.enemyId, e.data)) &&
          wavers(
            health: enemy.currentHealth,
            maxHealth: enemy.maxHealth,
            presence: widget.modifiers.towerPresence,
          ))
        _effectIcon(
          FightEffect.flee,
          tr(ref, 'effect_flee_label'),
          who: who,
          body: tr(ref, 'wavering_tip'),
        ),
      if (enemy.isAlive && enemy.rallyStacks > 0)
        _effectIcon(
          FightEffect.rally,
          tr(ref, 'rallied_label'),
          badge: '${enemy.rallyStacks}',
          who: who,
          body: tr(ref, 'rallied_label'),
        ),
      if (extras > 0)
        Builder(
          builder: (_) => FightEffectChip(
            key: Key('fight_effect_more_${enemy.key}'),
            effect: FightEffect.info,
            label: tr(ref, 'effect_more_label'),
            badge: '$extras',
            onTap: () => _showEnemySheet(enemy),
          ),
        ),
    ];
    final card = GestureDetector(
      key: Key('enemy_slot_${enemy.key}'),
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
      child: AnimatedOpacity(
        duration: Duration.zero,
        opacity: enemy.isAlive ? 1 : 0.45,
        child: FightBlock(
          plainName: enemy.plateName,
          name: threeFoes && enemy.plateName.isNotEmpty
              ? enemy.plateName
              : enemy.displayName,
          plateColor: group.color,
          group: group,
          groupName: _groupNameFor(group),
          rank: boss
              ? FightRank.boss
              : (_isElite && enemy.isAlive)
                  ? FightRank.elite
                  : FightRank.normal,
          fill: colorScheme.errorContainer.withValues(alpha: 0.18),
          borderColor: aimedByPicked ? Palette.goldDark : null,
          borderWidth: aimedByPicked ? 3 : null,
          marks: enemy.isAlive ? _elementMarks(enemy) : const [],
          head: _headTile(
            enemy.enemyId,
            enemy.displayName,
            Palette.hot,
            size: 32,
            dim: !enemy.isAlive,
          ),
          armor: enemy.isAlive && enemy.guard > 0 ? enemy.guard : null,
          bar: Tooltip(
            message: boss ? '' : tr(ref, 'execute_tick_tip'),
            child: _foeBarWithBlow(
              _buildHpBar(
                enemy.currentHealth,
                enemy.maxHealth,
                holdId: 'e:${enemy.key}',
                pending: enemy.isAlive ? pending : 0,
                statuses: enemy.statusEffects,
                executeLine: enemy.isAlive && !boss,
                foe: true,
              ),
              enemy.isAlive ? pending : 0,
              guard: enemy.isAlive ? enemy.guard : 0,
            ),
          ),
          chips: [
            // A Rime Drawer's fight: the foe's Frost leads its chip row.
            if (_rime && enemy.isAlive)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FrostPips(
                  stacks: stacksOf(enemy.statusEffects, StatusEffectType.chill),
                  cap: rimeFreezeStacks,
                  label: tr(ref, 'frost_label'),
                  meltedLabel: tr(ref, 'frost_melted'),
                  frozen: enemy.statusEffects.any(
                    (e) => e.type == StatusEffectType.frozen,
                  ),
                  frozenLabel: tr(ref, 'frost_frozen'),
                ),
              ),
            ...icons,
          ],
          // The foe's die, a small icon under the bar for the round (version
          // B): a tap opens what the party reads of its move.
          dieIcon: dieView == null
              ? null
              : Opacity(
                  opacity: _foePhase || _foeFlying ? 0 : 1,
                  child: KeyedSubtree(
                    key: _foeChipKeys.putIfAbsent(enemy.key, GlobalKey.new),
                    // A first climb's floors 1 and 2 (2.10.445): an unread
                    // die ("?") is not shown yet; a big hit always is. From
                    // floor 3, Vica says what the first "?" is.
                    child: unreadDie && _towerNewcomer
                        ? const SizedBox.shrink()
                        : TowerVicaTarget(
                            id: unreadDie ? 'foedie' : 'foedie_read',
                            child: FoeDieChip(
                              view: dieView,
                              acting: _foeActing == enemy.key,
                              done: _foeActed.contains(enemy.key),
                              windUp: windUp,
                              compact: threeFoes,
                              onTap: () => showFoeDieDetail(
                                context,
                                ref,
                                view: dieView,
                                foeName: enemy.displayName,
                                windUp: windUp,
                                targetName: (id) =>
                                    _memberById(id)?.displayName,
                              ),
                            ),
                          ),
                  ),
                ),
          intent: enemy.isAlive ? _buildIntentBox(enemy, compact: true) : null,
        ),
      ),
    );
    final popup = _withDamagePopup(
      // In the Tower a foe that flees says so: a word, a short run-off and
      // a tag, so it never reads as one struck down (#1849).
      FoeFlight(
        fled: widget.modifiers.tower && enemy.fled,
        word: tr(ref, 'foe_flees_word'),
        tag: tr(ref, 'foe_fled_tag'),
        child: card,
      ),
      show: _lastDamagedEnemyKey == enemy.key &&
          _lastEnemyDamageTaken > 0 &&
          _payoffWord == null,
      amount: _lastEnemyDamageTaken,
    );
    // A beaten boss leaves one small ribbon at its plate (the Tower).
    if (!_felledBosses.contains(enemy.key) ||
        !TowerPanelStyle.of(context) ||
        _bossSceneOn) {
      return popup;
    }
    return Stack(
      alignment: Alignment.center,
      children: [
        popup,
        Positioned.fill(
          child: IgnorePointer(
            child: Center(
              child: BossRibbon(
                word: tr(ref, 'boss_beaten'),
                delay: Motion.slow * 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- The dice board ------------------------------------------------------

  /// Where die number [index] of [count] comes to rest this roll: its seat,
  /// shifted a little by the roll, so no two rolls land alike.
  Offset _seatFor(int index, int count, Size board) {
    final seats = count <= 1
        ? const [Offset(0.5, 0.42)]
        : count == 2
            ? const [Offset(0.28, 0.4), Offset(0.72, 0.48)]
            : _seats;
    final rng = Random(_rollCount * 131 + _roundsStarted * 17 + index * 7);
    final base = seats[index % seats.length];
    // The die stands at the top of its tile, so a seat higher than half a
    // tile puts it above the board: on a short board (105 dp at 320 x 568,
    // French, 1.3x text) it was cut by 12 dp (#1141).
    final y = (base.dy + (rng.nextDouble() - 0.5) * 0.1) * board.height;
    return Offset(
      (base.dx + (rng.nextDouble() - 0.5) * 0.08) * board.width,
      max(y, min(_dieCube - 4, board.height * 0.6)),
    );
  }

  /// How tall the hint under the dice is, laid out as it is drawn (at most
  /// two lines, the board's width less its margins, the text setting's size).
  double _hintHeight(String text, double width) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: Theme.of(context).textTheme.labelSmall),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 2,
    )..layout(maxWidth: width);
    final h = painter.height;
    painter.dispose();
    return h;
  }

  /// The plan of the throw under way, made once per roll from the seats the
  /// board gives the dice and kept until the next.
  DiceThrowPlan _throwPlanFor(
    List<_PartyMember> acting,
    List<_PartyMember> onBoard,
    Size size,
  ) {
    final reduced = MediaQuery.of(context).disableAnimations;
    final key = '$reduced|$_rollCount|$_roundsStarted|${size.width.round()}x'
        '${size.height.round()}|${[for (final a in onBoard) a.id].join(',')}';
    if (_throwPlan != null && _throwKey == key) return _throwPlan!;
    final seats = [
      for (final a in onBoard)
        DiceThrowSeat(
          _seatFor(acting.indexOf(a), acting.length, size),
          _dieSquareFor(
                a.dieFaces.length,
                count: onBoard.length,
                boardWidth: size.width,
                tower: widget.modifiers.tower,
              ) *
              0.5 *
              dieSolidScale(dieShapeOf(a.dieFaces.length)) *
              0.95,
        ),
    ];
    _throwKey = key;
    return _throwPlan = DiceThrowPlan.build(
      seats: seats,
      board: size,
      seed: _rollCount * 131 + _roundsStarted,
      reduced: reduced,
    );
  }

  Widget _buildDiceBoard(
    List<_PartyMember> acting,
    Map<String, dynamic> dice,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    _RoundPlan plan,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final canLock = _awaitingDecision && !_rolling && _rollCount < _rollCap;
    final disable = MediaQuery.of(context).disableAnimations;
    final onBoard = [
      for (final a in acting)
        if (!_lockedActorIds.contains(a.id)) a,
    ];
    final hintKey = acting.isEmpty
        ? 'nobody_can_act_label'
        : _currentFaces.isEmpty
            // The Tower's automatic first roll: the dice roll themselves.
            ? (widget.modifiers.autoFirstRoll
                ? 'fight_auto_roll_hint'
                : 'roll_hint')
            : _dieLocks.selected != null && canLock
                ? (_weakFoeForPickedDie() != null
                    ? 'dice_weak_hint'
                    : 'dice_picked_hint')
                : canLock
                    ? 'dice_pick_hint'
                    : 'confirm_hint';
    // The Tower says how to aim and keep a die on the first round of a fight
    // only; the kept strip and the long press say the rest.
    final hushed = TowerPanelStyle.of(context) &&
        _roundsStarted > 1 &&
        (hintKey == 'dice_pick_hint' || hintKey == 'dice_picked_hint');
    final hintText = hushed ? '' : tr(ref, hintKey);
    return Column(
      children: [
        Expanded(
          child: FightBoardSurface(
            stage: _boardStage(),
            plate: _plateHere(),
            event: _buildBoardEvent(),
            child: LayoutBuilder(
              builder: (context, box) {
                final size = Size(box.maxWidth, box.maxHeight);
                return AnimatedBuilder(
                  animation: _rollController,
                  builder: (context, _) {
                    final t = _rolling && !disable
                        ? Curves.easeOutCubic.transform(_rollController.value)
                        : 1.0;
                    final arc = sin(pi * t) * 46;
                    final launch = Offset(size.width / 2, size.height + 40);
                    // The throw (v2.2): bounces, a slide, a turn, the dice
                    // pushing each other aside; on the cheap profile and
                    // with reduced motion, the plain flight above.
                    final throwPlan =
                        _rolling && !dieCheapSolids && onBoard.isNotEmpty
                            ? _throwPlanFor(acting, onBoard, size)
                            : null;
                    final u = _rollController.value;
                    // At rest, the next throw is planned after the frame, so
                    // the roll's first frame does not pay for it.
                    if (!_rolling && !dieCheapSolids && onBoard.isNotEmpty) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted && !_rolling) {
                          _throwPlanFor(acting, onBoard, size);
                        }
                      });
                    }
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // A tap on the bare board puts the pick down.
                        Positioned.fill(
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            // While the dice tumble a tap lands them at once.
                            onTap: _rolling
                                ? _landDiceNow
                                : _dieLocks.selected == null
                                    ? null
                                    : () => _update(
                                        () => _dieLocks.selected = null),
                          ),
                        ),
                        // The fighters stand along the top edge of the
                        // stage, under the dice (v1.911).
                        // (Under the Tower's ink they stand in the panels above.)
                        if (!TowerPanelStyle.of(context))
                          Positioned(
                            left: 6,
                            right: 6,
                            top: 4,
                            child: IgnorePointer(
                              child: FightFigures(
                                allies: [for (final m in _party) _headIdFor(m)],
                                foes: [for (final e in _enemies) e.enemyId],
                                height: fightFigureHeight(size.width),
                                // The effects land on the figures (the Story
                                // board's too), the cards their fallback.
                                allyKeys: [
                                  for (final m in _party) _figureKey(m.id),
                                ],
                                foeKeys: [
                                  for (final e in _enemies) _figureKey(e.key),
                                ],
                              ),
                            ),
                          ),
                        // The floor under the throw: each die's shadow and the
                        // dust of its contacts.
                        if (throwPlan != null)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(
                                painter: DiceGroundPainter(throwPlan, u),
                              ),
                            ),
                          ),
                        for (final actor in onBoard)
                          () {
                            final i = acting.indexOf(actor);
                            final k = onBoard.indexOf(actor);
                            final seat = _seatFor(i, acting.length, size);
                            final lift = throwPlan?.lift(k, u) ?? 0.0;
                            final pos = throwPlan != null
                                ? throwPlan.position(k, u) - Offset(0, lift)
                                : Offset.lerp(launch, seat, t)! -
                                    Offset(0, arc);
                            final square = _dieSquareFor(
                              actor.dieFaces.length,
                              count: onBoard.length,
                              boardWidth: size.width,
                              tower: widget.modifiers.tower,
                            );
                            final tileW = max(_tileW, square + 24);
                            final tileH = _tileH +
                                (square - _dieCube) +
                                (widget.modifiers.tower && square < 70
                                    ? 13
                                    : 0);
                            return Positioned(
                              left: pos.dx - tileW / 2,
                              top: pos.dy - tileH / 2,
                              width: tileW,
                              height: tileH,
                              child: _buildDieTile(
                                actor,
                                dice,
                                skills,
                                items,
                                canLock,
                                plan.previews[actor.id],
                                cube: square,
                                hideName: TowerPanelStyle.of(context) &&
                                    size.height <
                                        tileH +
                                            _hintHeight(
                                              hintText,
                                              size.width - 16,
                                            ) +
                                            16,
                                // A thrown die turns by the plan's own
                                // angles (the throw's time is the roll);
                                // a reduced one keeps its short settle.
                                roll: throwPlan == null
                                    ? null
                                    : throwPlan.reduced
                                        ? _rollController.drive(
                                            CurveTween(
                                              curve: throwPlan.turnCurve(k),
                                            ),
                                          )
                                        : _rollController,
                                tumbleAt: throwPlan == null || throwPlan.reduced
                                    ? null
                                    : (u) => throwPlan.angles(k, u),
                                squashAt: throwPlan == null || throwPlan.reduced
                                    ? null
                                    : (u) => throwPlan.squash(k, u),
                              ),
                            );
                          }(),
                        Positioned(
                          left: 8,
                          right: 8,
                          bottom: 6,
                          child: IgnorePointer(
                            child: (TowerPanelStyle.of(context) &&
                                        !_towerTipInStrip
                                    ? _faceTipBox()
                                    : null) ??
                                Text(
                                  _towerHintInStrip(acting) ? '' : hintText,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                    color: Colors.white.withValues(
                                      alpha: 0.9,
                                    ),
                                    shadows: const [
                                      Shadow(
                                        blurRadius: 4,
                                        color: Colors.black,
                                      ),
                                    ],
                                  ),
                                ),
                          ),
                        ),
                        // The Tower: one line when a pack breaks (#1849), at the
                        // board's foot, over the hint, clear of the dice.
                        if (widget.modifiers.tower)
                          Positioned(
                            bottom: 4,
                            left: 10,
                            right: 10,
                            child: PackBreakLine(
                              broken: _length.packBroken &&
                                  _enemies.any((e) => e.fled),
                              text: tr(ref, 'pack_breaks_log'),
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
        if (TowerPanelStyle.of(context) && acting.isNotEmpty)
          KeyedSubtree(
            key: _faceStripKey,
            // A short board: the hint is said in the strip, under the die.
            child: _buildTowerKeptStrip(
              acting,
              hint: _towerHintInStrip(acting) ? hintText : null,
            ),
          ),
        if (_momentum >= _momentumNeeded && !_rolling)
          _buildSurgePicker(acting),
        if (plan.combos.isNotEmpty || plan.duos.isNotEmpty)
          _buildComboChips(plan),
        const SizedBox(height: 6),
        // The Tower's ink has its own kept strip (above), in place of the
        // old row of faces.
        if (!TowerPanelStyle.of(context))
          _buildKeptRow(acting, canLock, colorScheme),
      ],
    );
  }

  // --- The kept row --------------------------------------------------------

  Widget _buildKeptRow(
    List<_PartyMember> acting,
    bool canLock,
    ColorScheme colorScheme,
  ) {
    final kept = [
      for (final a in acting)
        if (_lockedActorIds.contains(a.id)) a,
    ];
    return Container(
      key: const Key('fight_kept_row'),
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: kept.isEmpty
            ? null
            : const Color(0xFF6FBF73).withValues(alpha: 0.1),
        border: Border.all(
          color: kept.isEmpty
              ? colorScheme.outlineVariant
              : const Color(0xFF6FBF73).withValues(alpha: 0.8),
        ),
      ),
      child: Row(
        children: [
          Text(
            '${tr(ref, 'dice_kept_label')}\n${kept.length}/${acting.length}',
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: colorScheme.onSurfaceVariant, height: 1.2),
          ),
          const SizedBox(width: 10),
          if (kept.isEmpty)
            Expanded(
              child: Text(
                tr(ref, 'dice_kept_none'),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
              ),
            )
          else
            for (final actor in kept) _keptDie(actor),
          if (kept.isNotEmpty) const Spacer(),
          if (kept.any((a) => _canReleaseDie(a.id)))
            Flexible(
              child: Text(
                tr(ref, 'dice_kept_return_hint'),
                textAlign: TextAlign.end,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 9,
                    ),
              ),
            ),
        ],
      ),
    );
  }

  /// One kept die, small: the face it holds; a double tap puts it back while
  /// it can still be (see [_canRelease]); a padlock once the keep is final.
  Widget _keptDie(_PartyMember actor) {
    final face = _currentFaces[actor.id];
    final accent = _accentFor(actor);
    final final_ = !_canReleaseDie(actor.id);
    final kind = face == null ? null : _faceKindOf(face);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        key: ValueKey('kept_die_${actor.id}'),
        behavior: HitTestBehavior.opaque,
        onDoubleTap: _canReleaseDie(actor.id)
            ? () => _update(() => _releaseDie(actor.id))
            : null,
        onTap: final_
            ? () => showImmersiveNotice(
                  context,
                  icon: Icons.lock_outline,
                  message: tr(ref, 'dice_sealed_tip'),
                )
            : null,
        onLongPress: face == null
            ? null
            : () => _showFaceSheet(
                  actor,
                  face,
                  ref.read(localizedDbProvider(diceSchema)).value ?? const {},
                  ref.read(localizedDbProvider(skillsSchema)).value ?? const {},
                  ref.read(localizedDbProvider(itemsSchema)).value ?? const {},
                ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                color: (kind?.color ?? accent).withValues(alpha: 0.18),
                border: Border.all(color: accent, width: 1.6),
              ),
              child: Center(
                child: face == null
                    ? const SizedBox.shrink()
                    : _buildFaceGlyph(face, size: 22),
              ),
            ),
            if (final_)
              const Positioned(
                right: -4,
                top: -6,
                child: PixelGlyph(
                  PixelGlyphs.lock,
                  size: IconSize.s16,
                  color: Palette.orange61,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // --- Picking a die, and the line to its target ---------------------------

  /// The first tap on a landed die picks it (its line to the target shows);
  /// the second keeps it (the lock rules are Core's, die_locks.dart).
  void _onDieTap(
    _PartyMember actor,
    DiceFaceResult face,
    bool canLock,
    Map<String, dynamic> dice,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
  ) {
    if (!canLock || _steadyActorIds.contains(actor.id)) {
      _showFaceSheet(actor, face, dice, skills, items);
      return;
    }
    // The first tap that picks a die, once ever: one line about its face. The
    // new pages say it in the word under the die, so their first tap must not
    // use the tip up for today's page.
    if (!_simple &&
        _colossus == null &&
        _dieLocks.selected != actor.id &&
        !ref.read(faceTipSeenProvider)) {
      _showFaceTip(actor, face);
    }
    _update(() => _tapDie(actor.id));
  }

  /// One short line about [face] (what it does, as the sheet says it), shown
  /// while its die stays picked, the first time only.
  void _showFaceTip(_PartyMember actor, DiceFaceResult face) {
    final lang = ref.read(appLanguageProvider);
    final skills =
        ref.read(localizedDbProvider(skillsSchema)).value ?? const {};
    final items = ref.read(localizedDbProvider(itemsSchema)).value ?? const {};
    final preview = _previewShown(skills, items, lang)[actor.id];
    String fill(String key, Map<String, String> args) {
      var text = trFor(lang, key);
      for (final e in args.entries) {
        text = text.replaceAll('{${e.key}}', e.value);
      }
      return text;
    }

    // What it does, from its numbers: damage, healing, a block, a status.
    final skill = face.type == 'Skill'
        ? skills[_effectiveSkillId(face)] as Map<String, dynamic>?
        : null;
    final status = skill?['inflictsStatus']?.toString().toLowerCase() ?? '';
    final turns = (skill?['statusDuration'] as num?)?.toInt() ?? 0;
    final parts = <String>[
      if ((preview?.damage ?? 0) > 0)
        fill('face_tip_deals', {'n': '${preview!.damage}'}),
      if ((preview?.healing ?? 0) > 0)
        fill('face_tip_heals', {'n': '${preview!.healing}'}),
      if ((preview?.block ?? 0) > 0)
        fill('face_tip_blocks', {'n': '${preview!.block}'}),
      if (const {'weaken', 'stun', 'poison'}.contains(status) && turns > 0)
        fill('face_tip_status', {
          'status': trFor(lang, 'face_kind_$status'),
          'n': '$turns',
        }),
    ];
    var line = parts.isEmpty
        ? preview?.result.message ?? ''
        : '${skill?['name'] ?? face.faceName}: ${parts.join(', ')}.';
    if (line.isEmpty) return;
    // The first sentence, kept short.
    final end = line.indexOf(RegExp(r'[.!]\s'));
    if (end > 0) line = line.substring(0, end + 1);
    if (line.length > 90) line = '${line.substring(0, 87)}…';
    ref.read(faceTipSeenProvider.notifier).setEnabled(true);
    _faceTip = line;
    _faceTipDie = actor.id;
  }

  /// The face tip over the board, while its die is picked.
  Widget _buildFaceTip() {
    // The Tower shows it in the board's hint line (2.10.417: it sat on the
    // Kept strip at 360), the story over its board.
    if (TowerPanelStyle.of(context)) return const SizedBox.shrink();
    final box = _faceTipBox();
    if (box == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: Align(alignment: const Alignment(0, 0.4), child: box),
    );
  }

  /// On a phone under 700 px tall the board is short: the face tip's words
  /// go in the Kept strip (in place of "No die kept"), never over the die.
  bool get _towerTipInStrip =>
      MediaQuery.sizeOf(context).height < towerTagsUnderH;

  /// The face tip's box while its die stays picked; null otherwise.
  Widget? _faceTipBox() {
    final tip = _faceTip;
    if (tip == null ||
        _dieLocks.selected != _faceTipDie ||
        _rolling ||
        !_awaitingDecision) {
      return null;
    }
    return TowerVicaTarget(
      id: 'facetip',
      child: Container(
        key: const Key('fight_face_tip'),
        margin: const EdgeInsets.symmetric(horizontal: 36),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Palette.black.withValues(alpha: 0.92),
          border: Border.all(color: inkGold, width: 1.5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          tip,
          textAlign: TextAlign.center,
          style:
              Theme.of(context).textTheme.bodySmall?.copyWith(color: inkPaper),
        ),
      ),
    );
  }

  /// The aim line of the picked die: to the enemy it strikes, or (a heal, a
  /// defence) to its own card. Nothing while the dice fly or no die is picked.
  Widget _buildAimLine(_RoundPlan plan) {
    final id = _dieLocks.selected;
    if (id == null || _rolling || !_awaitingDecision || _over) {
      return const SizedBox.shrink();
    }
    final actor = _memberById(id);
    final face = _currentFaces[id];
    if (actor == null || face == null || _lockedActorIds.contains(id)) {
      return const SizedBox.shrink();
    }
    final preview = plan.previews[id];
    final isStrike = _strikerIds().contains(id);
    final target = isStrike ? _strikeTargetFor(actor) : null;
    final GlobalKey to;
    final Color color;
    String label;
    if (target != null) {
      to = _enemyCardKey(target.key);
      color = Palette.orange52;
      label = '−${preview?.shown ?? 0}';
    } else {
      final healing = preview?.healing ?? 0;
      // A heal goes to the member it is aimed at (Core's heal targets).
      to = _memberCardKey(healing > 0 ? _healTargetFor(actor).id : id);
      final block = preview?.block ?? 0;
      color = healing > 0 ? const Color(0xFFD9457A) : Palette.blue54;
      label = healing > 0
          ? '+$healing'
          : block > 0
              ? '⛨$block'
              : '';
    }
    // The Tower's ink aims at the figure (its brackets), not the nameplate.
    final figure = TowerPanelStyle.of(context) && !_shortPhone
        ? _towerAimedFigure()
        : null;
    return FightAimLine(
      from: _dieKey(id),
      to: figure == null
          ? to
          : _figureKey(
              figure.foe ? _enemies[figure.index].key : _party[figure.index].id,
            ),
      space: _battleSpaceKey,
      // The Tower's ink: red for a blow, paper for the rest.
      color: TowerPanelStyle.of(context)
          ? (target != null ? inkRed : inkPaper)
          : color,
      // The Tower's ink says the blow's size on the foe's bar (its ghost).
      label: TowerPanelStyle.of(context) && target != null ? '' : label,
    );
  }

  /// Whether the picked die of [id] is a heal that can be aimed by hand.
  bool _healAimable(String? id) {
    if (id == null || _isDieLocked(id) || _rolling || !_awaitingDecision) {
      return false;
    }
    final actor = _memberById(id);
    final face = _currentFaces[id];
    return actor != null &&
        face != null &&
        face.type == 'Heal' &&
        (actor.isPlayer || !_companionsAutoAim);
  }

  GlobalKey _dieKey(String id) =>
      _cardKeys.putIfAbsent('die:$id', GlobalKey.new);
}
