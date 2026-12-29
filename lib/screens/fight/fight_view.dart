part of '../fight_screen.dart';

/// The strip's spacing above and below its tiles (they used to be the
/// strip's padding), handed to the tiles as tap room.
const double _stripReachTop = 8;
const double _stripReachBottom = 6;

/// The setup screen, the battle layout and the dice tray.
extension _FightView on _FightScreenState {
  Widget _buildSetup(
    Map<String, dynamic> dice,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    PlayerSession session,
  ) {
    final player = _party.first;
    final condition = _condition;
    // Charms carried right now, one chip per distinct charm (a second copy
    // of the same charm can't be armed twice in one fight).
    final charmCounts = <String, int>{};
    for (final id in session.inventoryItemIds) {
      if ((items[id] as Map<String, dynamic>?)?['itemType']?.toString() ==
          'Charm') {
        charmCounts[id] = (charmCounts[id] ?? 0) + 1;
      }
    }
    final playerScalingBonus = equipmentScalingBonusFor(
      player.equippedItemIds,
      items,
      strength: player.strength,
      dexterity: player.dexterity,
      constitution: player.constitution,
      intelligence: player.intelligence,
    );
    final damageBonus =
        equipmentBonusFor(player.equippedItemIds, items, 'attackDamage') +
            playerScalingBonus.damageBonus;
    final armorBonus =
        equipmentBonusFor(player.equippedItemIds, items, 'armor') +
            playerScalingBonus.armorBonus;
    final equippedDie = _selectedDiceId != null
        ? dice[_selectedDiceId] as Map<String, dynamic>?
        : null;
    final faceCount = (equippedDie?['faces'] as List?)?.length ?? 0;
    final activeAllies = _party.skip(1).toList();
    final lang = ref.watch(appLanguageProvider);
    final knownSpellNames = <String>[
      for (final id in session.knownSpellIds)
        if (_spells[id] != null) _spells[id]!.nameFor(lang),
    ];

    // The ground behind the setup, as it is behind the battle.
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(child: _buildBackdrop(veil: 0.55)),
        ),
        Positioned.fill(child: _buildWeatherOverlay()),
        _SetupBody(
          // The Tower's "Enter Battle", an ink-and-paper button (v2.10.391),
          // pinned at the foot: on a small phone the page scrolls above it.
          foot: widget.modifiers.tower
              ? InkButton(
                  buttonKey: const Key('fight_enter_battle'),
                  label: tr(ref, 'enter_battle_button'),
                  // The slanted red plate that moves on (the consistency
                  // rules).
                  primary: true,
                  height: 52,
                  minWidth: double.infinity,
                  onPressed: equippedDie == null
                      ? null
                      : () => _startFight(skills, items),
                )
              : null,
          figures: FightFigures(
            allies: [for (final m in _party) _headIdFor(m)],
            foes: [for (final e in _enemies) e.enemyId],
            height: 96,
          ),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // What this fight's goal, doctrine and situation mean, the
              // first time this save meets each (fight_tips.dart).
              // (Not in the Tower: its fights are many, its tips the story's.)
              if (!widget.modifiers.tower)
                FightTipsCard(
                  shown: fightTipIdsFor(
                    goal: _goal.kind,
                    doctrineFactionId: _doctrine?.factionId,
                    condition: condition,
                  ),
                  holdRounds: _goal.rounds,
                ),
              // The chapter's goals this fight can still settle (v2.5.0).
              if (!widget.modifiers.tower && !widget.modifiers.isTest)
                ChapterGoalSetupLine(
                  chapter: _chapter,
                  enemyIds: [for (final e in _enemies) e.enemyId],
                ),
              if (!_goal.isSlay) ...[
                _buildGoalBanner(),
                const SizedBox(height: 12),
              ],
              // The Tower: the doctrine and the ground as one-line chips (a tap
              // reads the rule), not two blocks of text.
              if (widget.modifiers.tower &&
                  (_doctrine != null || condition != null)) ...[
                _SetupRuleChips(
                  key: const Key('fight_setup_rules'),
                  rules: [
                    if (_doctrine != null)
                      _SetupRule(
                        key: 'doctrine',
                        icon: Icons.gavel,
                        bitmap: pixelDrop,
                        sheetIcon: pixelIconDoctrine,
                        plaque: const Color(0xFFC43C3C),
                        title: tr(ref, _doctrine!.nameKey),
                        body: tr(ref, _doctrine!.descriptionKey),
                        fill: Theme.of(context)
                            .colorScheme
                            .errorContainer
                            .withValues(alpha: 0.45),
                        line: Theme.of(context)
                            .colorScheme
                            .error
                            .withValues(alpha: 0.6),
                        ink: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                    if (condition != null)
                      _SetupRule(
                        key: 'ground',
                        icon: Icons.terrain,
                        // Ember red, never violet (the user, note 27).
                        bitmap:
                            condition.name == 'ambush' ? pixelSkull : pixelHill,
                        sheetIcon: condition.name == 'ambush'
                            ? pixelIconAmbush
                            : pixelIconTerrain,
                        plaque: Palette.pixelEmber,
                        title: tr(ref, conditionLabelKey(condition)),
                        body: tr(ref, conditionDescriptionKey(condition)),
                        fill: Theme.of(context)
                            .colorScheme
                            .tertiaryContainer
                            .withValues(alpha: 0.6),
                        line: Theme.of(context).colorScheme.tertiary,
                        ink: Theme.of(context).colorScheme.onTertiaryContainer,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ] else ...[
                if (_doctrine != null) ...[
                  _buildDoctrineBanner(_doctrine!),
                  const SizedBox(height: 12),
                ],
                if (condition != null) ...[
                  _buildConditionBanner(condition),
                  const SizedBox(height: 12),
                ],
              ],
              if (_newGamePlusCycle > 0) ...[
                Text(
                  '${tr(ref, 'new_game_plus_label')} · '
                  '${tr(ref, 'new_game_plus_cycle_label')} $_newGamePlusCycle · '
                  '+${(newGamePlusStep * _newGamePlusCycle * 100).round()}% '
                  '${tr(ref, 'new_game_plus_enemies_suffix')}',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
              ],
              if (_partyBonus.resolveStacks > 0) ...[
                Text(
                  '${tr(ref, 'resolve_label')} ×${_partyBonus.resolveStacks} · '
                  '+${_partyBonus.resolvePercent}% '
                  '${tr(ref, 'resolve_bonus_suffix')}',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
              ],
              if (_partyBonus.hasHouseBonus) ...[
                Text(
                  '${tr(ref, 'camp_works_label')} · '
                  '+${_partyBonus.houseHealthPercent}% '
                  '${tr(ref, 'party_health_bonus_label')} · '
                  '+${_partyBonus.houseDamagePercent}% '
                  '${tr(ref, 'party_damage_bonus_label')}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
              ],
              // One of the last battles (v1.196): the Host stands with the
              // party.
              if (widget.modifiers.hostFight && !_host.isEmpty) ...[
                Row(
                  key: const Key('fight_host_note'),
                  children: [
                    const Icon(Icons.groups_2_outlined, size: IconSize.s16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        tr(ref, 'host_fight_note'),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              if (widget.modifiers.isHunt ||
                  widget.modifiers.isHunterAmbush ||
                  widget.modifiers.isZoneBoss) ...[
                Text(
                  tr(ref, _encounterNoteKey(widget.modifiers)),
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 8),
              ],
              for (final enemy in _enemies) ...[
                _buildEnemySetupCard(enemy),
                const SizedBox(height: 8),
              ],
              if (charmCounts.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  tr(ref, 'charms_label'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  tr(ref, 'charms_hint'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final entry in charmCounts.entries)
                      FilterChip(
                        avatar: ItemPixelIcon(
                          entry.key,
                          'Charm',
                          size: IconSize.s16,
                        ),
                        label: Text(
                          '${(items[entry.key] as Map<String, dynamic>?)?['itemName'] ?? entry.key}'
                          '${entry.value > 1 ? ' x${entry.value}' : ''}',
                        ),
                        tooltip: tr(ref, '${entry.key}_desc'),
                        selected: _armedCharmIds.contains(entry.key),
                        onSelected: (selected) => _update(() {
                          if (selected) {
                            _armedCharmIds.add(entry.key);
                          } else {
                            _armedCharmIds.remove(entry.key);
                          }
                        }),
                      ),
                  ],
                ),
              ],
              if (damageBonus > 0 || armorBonus > 0) ...[
                const SizedBox(height: 4),
                Text(
                  '${tr(ref, 'your_equipment_prefix')}: +$damageBonus ${tr(ref, 'damage_word')}, '
                  '+$armorBonus ${tr(ref, 'armor_label')}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              _buildPickCard(),
              if (activeAllies.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  '${tr(ref, 'fighting_alongside_prefix')}: '
                  '${activeAllies.map((a) => a.displayName).join(", ")}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 4),
              if (widget.modifiers.tower)
                // The Tower: the line, and the note behind an info icon.
                _SetupManaLine(
                  key: const Key('fight_setup_mana'),
                  line: '${tr(ref, 'mana_label')} $_mana/$_maxMana · '
                      '${tr(ref, 'spells_label')}: '
                      '${knownSpellNames.isEmpty ? '—' : knownSpellNames.join(", ")}',
                  note: tr(ref, 'mana_faces_note'),
                )
              else ...[
                Row(
                  children: [
                    const Icon(manaIcon, size: IconSize.s16, color: manaColor),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${tr(ref, 'mana_label')} $_mana/$_maxMana · '
                        '${tr(ref, 'spells_label')}: '
                        '${knownSpellNames.isEmpty ? '—' : knownSpellNames.join(", ")}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                Text(
                  tr(ref, 'mana_faces_note'),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
              const SizedBox(height: 24),
              Text(
                tr(ref, 'equipped_die_label'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (equippedDie == null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.error_outline),
                    title: Text(tr(ref, 'no_die_equipped')),
                    subtitle: Text(tr(ref, 'equip_die_hint')),
                  ),
                )
              else if (widget.modifiers.tower)
                _buildTowerDieCard(
                  dieDisplayName(
                    _selectedDiceId!,
                    language: ref.watch(appLanguageProvider),
                  ),
                  faceCount,
                )
              else
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.casino),
                    title: Text(
                      dieDisplayName(
                        _selectedDiceId!,
                        language: ref.watch(appLanguageProvider),
                      ),
                    ),
                    subtitle: Text('$faceCount ${tr(ref, 'faces_label')}'),
                  ),
                ),
              // The story's loadout chips: the Tower's dice are its own (a
              // swap here would fight with no skills placed).
              if (session.ownedDiceIds.length > 1 &&
                  !widget.modifiers.tower) ...[
                const SizedBox(height: 8),
                _buildLoadoutPicker(dice, skills, session),
              ],
              // The Tower's button is pinned at the page's foot (below).
              if (!widget.modifiers.tower) const SizedBox(height: 16),
              if (!widget.modifiers.tower)
                ElevatedButton.icon(
                  onPressed: equippedDie == null
                      ? null
                      : () => _startFight(skills, items),
                  icon: const Icon(Icons.sports_martial_arts),
                  label: Text(tr(ref, 'enter_battle_button')),
                ),
              if (equippedDie != null && _quickOffered(session)) ...[
                const SizedBox(height: 8),
                Tooltip(
                  message: tr(ref, 'quick_resolve_hint'),
                  child: OutlinedButton.icon(
                    key: const Key('quick_resolve_button'),
                    onPressed: () => _quickResolve(dice, skills, items),
                    icon: const Icon(Icons.fast_forward),
                    label: Text(tr(ref, 'quick_resolve_button')),
                  ),
                ),
                Text(
                  tr(ref, 'quick_resolve_hint'),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// One enemy's card on the pre-fight setup screen — a solo fight renders
  /// exactly what this screen always showed for its one enemy; a pack
  /// renders one of these per member.
  Widget _buildEnemySetupCard(_EnemyMember enemy) {
    if (widget.modifiers.tower) return _buildTowerFoeCard(enemy);
    return Row(
      children: [
        HeadAvatar(
          id: enemy.enemyId,
          name: enemy.displayName,
          accent: _isElite ? Palette.goldDeep : Palette.hot,
          size: 56,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                enemy.displayName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: _isElite ? Palette.amberDeep : null,
                      fontWeight: _isElite ? FontWeight.bold : null,
                    ),
              ),
              // Who this is, before anything is rolled: the fight is
              // against someone, not a stat block.
              if (enemyDescriptionFor(
                enemy.data,
                ref.watch(appLanguageProvider) == AppLanguage.fr,
              )
                  case final description?) ...[
                const SizedBox(height: 2),
                Text(
                  description,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                '${tr(ref, 'hp_label')} ${enemy.maxHealth} · ${tr(ref, 'damage_label')} ${enemy.damage} '
                '(${tr(ref, 'scaled_to_level')} $_playerLevel)',
              ),
              if (enemy.affixes.isNotEmpty) ...[
                const SizedBox(height: 4),
                _buildAffixChips(enemy, withDescriptions: true),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// The Tower's equipped die: its real art in a stone slot, its name and its
  /// faces.
  Widget _buildTowerDieCard(String name, int faces) {
    final theme = Theme.of(context);
    final art = 'assets/visuals/dice/die_d${faces}_bone_44.png';
    return Container(
      key: const Key('fight_setup_die'),
      decoration: BoxDecoration(
        color: Palette.fightInk,
        border: Border.all(color: Palette.pixelSlate),
      ),
      padding: const EdgeInsets.all(6),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            height: 52,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  'assets/visuals/tower_ink/ink_slot.png',
                  width: 52,
                  height: 52,
                  filterQuality: FilterQuality.none,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
                Image.asset(
                  art,
                  width: 40,
                  height: 40,
                  filterQuality: FilterQuality.none,
                  errorBuilder: (_, __, ___) => const Icon(Icons.casino),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleMedium),
                Text(
                  '$faces ${tr(ref, 'faces_label')}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The Tower's foe card, in pixel art (the user's pick of 10 December,
  /// option A): the foe in a stone niche, its name on a plaque, its words, and
  /// its health and damage as badges.
  Widget _buildTowerFoeCard(_EnemyMember enemy) {
    final theme = Theme.of(context);
    const paper = Palette.pixelCream;
    final gold = _isElite ? const Color(0xFFEB8C28) : const Color(0xFFD4A84B);
    Widget badge(List<String> icon, Color color, String value, String label) =>
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PixelBitmap(icon, color: color),
            const SizedBox(width: 6),
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'PixelifySans',
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: paper,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'PixelifySans',
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        );
    final words = enemyDescriptionFor(
      enemy.data,
      ref.watch(appLanguageProvider) == AppLanguage.fr,
    );
    return Row(
      key: Key('fight_setup_foe_${_enemies.indexOf(enemy)}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          height: 128,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(
                'assets/visuals/tower_ink/ink_alcove.png',
                filterQuality: FilterQuality.none,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
              // The foe's own fight sprite, the figure that stands on the floor
              // below, smaller (the user, note 27); its icon when it has none.
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: foeHasFightFigure(enemy.enemyId)
                    ? SizedBox(
                        key: const Key('fight_setup_foe_figure'),
                        width: 90,
                        height: 90,
                        child: ClipRect(
                          child: OverflowBox(
                            alignment: Alignment.bottomCenter,
                            maxWidth: 220,
                            maxHeight: 220,
                            child: FoeFigureThumb(
                              id: enemy.enemyId,
                              height: 84,
                            ),
                          ),
                        ),
                      )
                    : Image.asset(
                        'assets/icons/enemies/${enemy.enemyId}.png',
                        width: 56,
                        height: 56,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.none,
                        errorBuilder: (_, __, ___) => HeadAvatar(
                          id: enemy.enemyId,
                          name: enemy.displayName,
                          accent: gold,
                          size: 56,
                        ),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PixelPlaque(
                key: Key('fight_setup_foe_name_${_enemies.indexOf(enemy)}'),
                color: gold,
                child: Text(
                  enemy.displayName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (words != null) ...[
                const SizedBox(height: 6),
                Text(
                  words,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  badge(
                    pixelHeart,
                    const Color(0xFFD24646),
                    '${enemy.maxHealth}',
                    tr(ref, 'hp_label'),
                  ),
                  badge(
                    pixelBlade,
                    const Color(0xFFD4A84B),
                    '${enemy.damage}',
                    tr(ref, 'damage_label'),
                  ),
                ],
              ),
              if (enemy.affixes.isNotEmpty) ...[
                const SizedBox(height: 4),
                _buildAffixChips(enemy, withDescriptions: true),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// One chip per affix on [enemy] -- the one-word name, plus its rules
  /// text on the setup screen ([withDescriptions]) so the player can plan
  /// around it before the first roll.
  Widget _buildAffixChips(_EnemyMember enemy, {bool withDescriptions = false}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final affix in enemy.affixes)
          Tooltip(
            message: tr(ref, affixDescriptionKey(affix)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                withDescriptions
                    ? '${tr(ref, affixLabelKey(affix))}: ${tr(ref, affixDescriptionKey(affix))}'
                    : tr(ref, affixLabelKey(affix)),
                style: TextStyle(
                  fontSize: 11,
                  color: colorScheme.onErrorContainer,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// The battlefield condition's banner on the setup screen: its name and
  /// its rules text, so the fight is read before it's rolled.
  Widget _buildConditionBanner(BattlefieldCondition condition) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.tertiary),
      ),
      child: Row(
        children: [
          Icon(Icons.terrain, color: colorScheme.onTertiaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(ref, conditionLabelKey(condition)),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: colorScheme.onTertiaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  tr(ref, conditionDescriptionKey(condition)),
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: colorScheme.onTertiaryContainer),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The small status chips shown above the log during battle: the
  /// battlefield condition (if any) and the momentum meter.
  /// What the sky does to the fight (the same sentence the Journey gives
  /// its weather), when it does anything.
  String? _skyTip() {
    final tip = _skyWords();
    // The Tower's sentence is written to follow a colon; alone, it starts
    // with a capital.
    return tip == null || tip.isEmpty
        ? tip
        : tip[0].toUpperCase() + tip.substring(1);
  }

  String? _skyWords() => switch (_sky.kind.name) {
        'rain' ||
        'snow' ||
        'fog' ||
        'dust' ||
        'ash' =>
          // The Tower and the Descent say what the percentages count on for
          // a strike (#1842).
          '${_sky.fill(tr(ref, _sky.effectKey ?? 'weather_effect_${_sky.kind.name}'))}'
              '${widget.modifiers.tower && _sky.pair == null ? '\n${tr(ref, 'ground_strike_note')}' : ''}',
        _ => null,
      };

  /// A first climb's first floors in the Tower (2.10.445): the top row
  /// waits. The weather comes with its discovery (floor 2), the momentum
  /// and the rounds with the odds (floor 3); a player who has climbed past
  /// floor 2 has them all.
  bool get _towerNewcomer =>
      TowerPanelStyle.of(context) && !towerShows(ref, 'odds');

  Row _buildBattleChips() {
    final condition = _condition;
    final ready = _momentum >= _momentumNeeded;
    final newcomer = _towerNewcomer;
    return Row(
      children: [
        ..._goalChips(),
        if (condition != null)
          _telegraphChip(
            Icons.terrain,
            tr(ref, conditionLabelKey(condition)),
            tip: tr(ref, conditionDescriptionKey(condition)),
          ),
        if (_sky.effectKey != null && (!newcomer || towerShows(ref, 'weather')))
          _telegraphChip(
            Icons.cloud_outlined,
            tr(ref, 'weather_${_sky.kind.name}'),
            color: Colors.lightBlue.shade200,
            tip: _skyTip(),
          ),
        if (_anomalyChip() case final chip?) chip,
        if (!newcomer)
          _telegraphChip(
            ready ? Icons.local_fire_department : Icons.trending_up,
            ready ? tr(ref, 'momentum_ready_label') : tr(ref, 'momentum_label'),
            badge: ready ? null : '$_momentum/$_momentumNeeded',
            color: ready ? Palette.flame : null,
            tip: tr(ref, 'momentum_tip'),
          ),
        // Luck nudges left (long-press a die to spend one).
        if (_nudgesLeft > 0)
          _telegraphChip(
            Icons.swap_vert,
            tr(ref, 'nudges_label'),
            badge: '$_nudgesLeft',
            tip: tr(ref, 'nudge_hint'),
          ),
        if (_hexPending)
          _telegraphChip(
            Icons.auto_fix_off,
            tr(ref, 'tamper_hex'),
            color: Colors.deepPurple.shade200,
            tip: tr(ref, 'tamper_hex_desc'),
          ),
        if (_silenced || _silencePending)
          _telegraphChip(
            Icons.volume_off,
            tr(ref, 'tamper_silence'),
            color: Colors.red.shade200,
            tip: tr(ref, 'tamper_silence_desc'),
          ),
        _buildTideMark(),
        _buildRuleMark(),
      ],
    );
  }

  Widget _buildBattle(
    Map<String, dynamic> dice,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    PlayerSession session,
  ) {
    final acting = _actingParty;
    final anyDieAvailable = acting.any(
      (m) =>
          m.equippedDiceId != null &&
          (((dice[m.equippedDiceId] as Map<String, dynamic>?)?['faces']
                      as List?)
                  ?.isNotEmpty ??
              false),
    );
    final plan = _shownPlan(skills, items, ref.watch(appLanguageProvider));
    final previews = plan.previews;

    final battle = AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final t = _shakeController.value;
        final decay = 1 - t;
        final dx = sin(t * pi * 8) * decay * 8;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The strip's 8 px above and 6 px below are the tiles' own reach (see
          // FightStatusTile.reachTop), so a tap a little above or below one
          // still lands on it and nothing is moved.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TutorialTarget(id: 'fight.top', child: _buildTopStrip()),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            // The Tower's ink: the slanted picture panels (fight_tower_panels).
            child: TowerPanelStyle.of(context)
                ? _buildTowerPanels(items, previews)
                : _buildSlots(items, previews),
          ),
          const SizedBox(height: 8),
          // The dice board takes what is left; the aim line is drawn over the
          // cards and the board together.
          Expanded(
            child: Stack(
              key: _battleSpaceKey,
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: TutorialTarget(
                      id: 'fight.dice',
                      child: _buildDiceBoard(acting, dice, skills, items, plan),
                    ),
                  ),
                ),
                // The foes' phase: their dice thrown together in the tray.
                if (_foePhase)
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: GestureDetector(
                        key: const Key('foe_dice_tray'),
                        behavior: HitTestBehavior.opaque,
                        onTap: _foeTrayTap,
                        // The foes' dice are thrown across the board (the
                        // player's own throw, v2.10.184); Reduce Motion keeps
                        // the quiet tray.
                        child: _still
                            ? FoeDieTray(
                                views: _foeDiceViews,
                                ambush: _isAmbushRound,
                                tumble: Duration.zero,
                                trayKeys: {
                                  for (final v in _foeDiceViews)
                                    v.enemyKey: _foeTrayKeys.putIfAbsent(
                                      v.enemyKey,
                                      GlobalKey.new,
                                    ),
                                },
                              )
                            : widget.modifiers.foeRealDice
                                ? FoeRealDieThrow(
                                    views: _foeDiceViews,
                                    throws: {
                                      for (final t in _foeThrows())
                                        t.enemyKey: t,
                                    },
                                    fullFaces: {
                                      for (final e in _enemies)
                                        if (e.isAlive && e.pendingMove != null)
                                          e.key: FoeDieFaceView.of(
                                            _toldFace(
                                              e,
                                              foeDieFaceOfMove(
                                                  e.pendingMove!.move),
                                            ),
                                            TelegraphTier.full,
                                          ),
                                    },
                                    ambush: _isAmbushRound,
                                    seed: _roundsStarted,
                                    lead: _foeTime(foeThrowBannerMs),
                                    tumble: _foeTime(foeThrowTumbleMs),
                                    stagger: _foeTime(foeRealStaggerMs),
                                    trayKeys: {
                                      for (final v in _foeDiceViews)
                                        v.enemyKey: _foeTrayKeys.putIfAbsent(
                                          v.enemyKey,
                                          GlobalKey.new,
                                        ),
                                    },
                                  )
                                : FoeDieThrow(
                                    views: _foeDiceViews,
                                    ambush: _isAmbushRound,
                                    seed: _roundsStarted,
                                    lead: _foeTime(foeThrowBannerMs),
                                    tumble: _foeTime(foeThrowTumbleMs),
                                    trayKeys: {
                                      for (final v in _foeDiceViews)
                                        v.enemyKey: _foeTrayKeys.putIfAbsent(
                                          v.enemyKey,
                                          GlobalKey.new,
                                        ),
                                    },
                                  ),
                      ),
                    ),
                  ),
                // A tap on the board while the foes take their turns ends the
                // beat in progress (the Tower's tap-skip rule).
                if (_foeActing != null)
                  Positioned.fill(
                    child: GestureDetector(
                      key: const Key('foe_turn_skip'),
                      behavior: HitTestBehavior.opaque,
                      // The Tower's tap hurries the rest of the turn
                      // (v2.10.460); elsewhere it ends the beat.
                      onTap:
                          widget.modifiers.tower ? _hurryTower : _skipFoeBeat,
                    ),
                  ),
                // The Tower's tap also lands the hero's dice and plays the
                // party's blows to their numbers (fight_foe_dice.dart).
                if (_towerTapSkips)
                  Positioned.fill(
                    child: GestureDetector(
                      key: const Key('tower_tap_skip'),
                      behavior: HitTestBehavior.opaque,
                      onTap: _towerTap,
                    ),
                  ),
                // No arrows in the Tower: the bars say what will happen (the
                // blow your die lands on the foe's bar, the blow read on yours).
                if (!TowerPanelStyle.of(context))
                  Positioned.fill(child: _buildAimLine(plan)),
                Positioned.fill(child: _buildFaceTip()),
                if (widget.modifiers.autoFirstRoll)
                  Positioned.fill(child: _buildAutoRollStamp()),
              ],
            ),
          ),
          const SizedBox(height: 6),
          if (_spoils != null)
            FightSpoilsStrip(
              spoils: _spoils!,
              goldLabel: tr(ref, 'gold_label'),
            ),
          if (ref.watch(appModeProvider) != AppMode.inGame &&
              !_shortPhone &&
              !TowerPanelStyle.of(context))
            _buildLogTicker(),
          const SizedBox(height: 4),
          KeyedSubtree(
            key: _actionsKey,
            child: TutorialTarget(
              id: 'fight.actions',
              child: _buildBottomBar(
                acting,
                anyDieAvailable,
                dice,
                skills,
                items,
                session,
              ),
            ),
          ),
        ],
      ),
    );
    // Effects draw over the whole battle and never take a touch. The
    // fight's tour plays the first time a battle is on screen.
    return PanelFxKeysScope(
      keys: _panelFxKeys,
      child: TutorialTrigger(
        topic: TutorialTopic.fight,
        // The first fight's tour waits for the lucky die to strike.
        ready: !widget.modifiers.luckyDieReveal || _luckyDieTourReady,
        child: Stack(
          children: [
            Positioned.fill(child: IgnorePointer(child: _buildBackdrop())),
            Positioned.fill(child: PanelFxScreenShake(child: battle)),
            // The anomaly's atmosphere: over the panels and the board, under the
            // face row and the action bar.
            Positioned.fill(child: _buildAnomalyAtmosphere()),
            Positioned.fill(child: _buildWeatherOverlay()),
            if (TowerPanelStyle.of(context))
              Positioned.fill(child: PanelFxLayer(targets: _panelFxTargets)),
            Positioned.fill(
              child: IgnorePointer(
                child: CombatVfxLayer(
                  controller: _vfx,
                  reducedMotion: MediaQuery.of(context).disableAnimations,
                ),
              ),
            ),
            Positioned.fill(child: EffectWords(controller: _words)),
            _buildAnomalyToast(),
            if (_over && !_won && _settled) ..._buildTowerDeathMoment(),
          ],
        ),
      ),
    );
  }

  /// The Tower's death moment over the lost fight (tower_death_moment.dart):
  /// the blood, "You died", one line about this death, Continue.
  List<Widget> _buildTowerDeathMoment() {
    final key = widget.towerDeathLine?.call();
    if (key == null) return const [];
    return [
      Positioned.fill(
        child: TowerDeathMoment(
          title: tr(ref, towerDeathTitleKey),
          line: tr(ref, key),
          continueLabel: tr(ref, 'defeat_continue_button'),
          onContinue: _leaveFight,
        ),
      ),
    ];
  }

  // --- Top strip -----------------------------------------------------------

  /// The battlefield condition, the momentum meter and the round counter --
  /// the fight-wide state, above the fighters.
  Widget _buildTopStrip() {
    final play = ref.watch(appModeProvider) == AppMode.inGame;
    final chips = _buildBattleChips();
    // A first climb's first floors: nothing in the row, no row at all.
    if (_towerNewcomer && !play && chips.children.isEmpty) {
      return const SizedBox.shrink();
    }
    return Row(
      children: [
        // One row of icon tiles; a long one scrolls rather than wraps.
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: chips,
          ),
        ),
        if (!_towerNewcomer)
          _telegraphChip(
            Icons.flag_outlined,
            tr(ref, 'round_label'),
            badge: '$_roundsStarted',
            tip: tr(ref, 'round_tip').replaceAll('{n}', '$tideStartRound'),
          ),
        if (play) _buildLogButton(),
      ],
    );
  }

  /// The place's rule (context_rules.dart) as a chip: its omen the round
  /// before it starts, then how far it has risen each round; in a town, the
  /// watch's whistle. Nothing for the Tide alone.
  Widget _buildRuleMark() {
    final status = placeRuleStatus(_length.rule, _roundsStarted);
    if (status == null) return const SizedBox.shrink();
    final (icon, colour) = placeRuleLook(status.stem);
    final stem = status.stem;
    String pct(double step) => '${(step * 100).round()}';
    final tip = tr(ref, 'context_${stem}_tip')
        .replaceAll(
            '{a}',
            switch (stem) {
              'mist' => pct(mistTickStep),
              'heat' => pct(heatTickStep),
              'water' => pct(waterBlowStep),
              'holy' => pct(sanctifiedHealStep),
              _ => '$risingStartRound',
            })
        .replaceAll(
            '{b}',
            switch (stem) {
              'heat' => pct(1 - heatHealFactor),
              'water' => pct(waterEnemyStep),
              'holy' => pct(sanctifiedLightStep),
              _ => '',
            });
    final label = status.omen
        ? tr(ref, 'context_${stem}_omen_mark')
        : '${tr(ref, 'context_${stem}_mark')} ×${status.level}';
    return KeyedSubtree(
      key: Key('place_rule_mark_$stem'),
      child: _telegraphChip(
        icon,
        label,
        color: colour,
        badge: status.omen ? '!' : '${status.level}',
        tip: tip,
      ),
    );
  }

  /// The Tide (fight_length.dart), the last of the battle chips, by the
  /// round count: once it rises
  /// "Tide ×N" with what it adds to each side's blows; a few rounds before,
  /// when it will.
  Widget _buildTideMark() {
    final level = _tideNow;
    final bossFight = _enemies.any((e) => isBossEnemy(e.enemyId, e.data));
    String pct(double step, int n) => '${(step * n * 100).round()}';
    final enemyStep = bossFight ? tideBossEnemyStep : tideEnemyStep;
    final Widget chip;
    if (level > 0) {
      chip = _telegraphChip(
        Icons.waves,
        tr(ref, 'tide_mark').replaceAll('{n}', '$level'),
        color: Colors.cyan.shade600,
        badge: '$level',
        tip: tr(ref, 'tide_mark_tip')
            .replaceAll('{party}', pct(tidePartyStep, level))
            .replaceAll('{enemies}', '${_tideEnemyPercent(_roundsStarted)}'),
      );
    } else if (_tideOn &&
        tideStartRound - _roundsStarted <= 3 &&
        _roundsStarted > 0) {
      chip = _telegraphChip(
        Icons.waves,
        tr(
          ref,
          'tide_soon_mark',
        ).replaceAll('{n}', '${tideStartRound - _roundsStarted}'),
        color: Colors.blueGrey.shade300,
        badge: '${tideStartRound - _roundsStarted}',
        tip: tr(ref, 'tide_soon_tip')
            .replaceAll('{round}', '$tideStartRound')
            .replaceAll('{party}', pct(tidePartyStep, 1))
            .replaceAll('{enemies}', pct(enemyStep, 1)),
      );
    } else {
      return const SizedBox.shrink();
    }
    return KeyedSubtree(key: const Key('fight_tide_mark'), child: chip);
  }

  // --- Dice tray -----------------------------------------------------------

  /// The party combos and duo techniques the dice on the table make (see
  /// party_combos.dart and duo_techniques.dart): what confirming now adds.
  Widget _buildComboChips(_RoundPlan plan) {
    final lang = ref.watch(appLanguageProvider);
    final french = lang == AppLanguage.fr;
    final colorScheme = Theme.of(context).colorScheme;
    Widget chip(IconData icon, String label, String tooltip, Color color) =>
        Tooltip(
          message: tooltip,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.7)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: IconSize.s16, color: color),
                const SizedBox(width: 3),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final combo in plan.combos)
            chip(
              Icons.groups,
              trFor(lang, comboLabelKey(combo)),
              trFor(lang, comboDescriptionKey(combo)),
              colorScheme.primary,
            ),
          for (final duo in plan.duos)
            chip(
              Icons.handshake,
              duo.nameFor(french),
              duo.descriptionFor(french),
              Palette.arcane,
            ),
        ],
      ),
    );
  }

  /// With momentum full and more than one strike on the table, the player
  /// picks which one the guaranteed critical lands on.
  Widget _buildSurgePicker(List<_PartyMember> acting) {
    final striking = _strikerIds();
    final strikers = [
      for (final actor in acting)
        if (striking.contains(actor.id)) actor,
    ];
    if (strikers.length < 2) return const SizedBox.shrink();
    final recipient = _surgeRecipient();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            const Icon(Icons.auto_awesome, size: IconSize.s16),
            const SizedBox(width: 4),
            Text(
              tr(ref, 'surge_pick_label'),
              style: Theme.of(context).textTheme.labelMedium,
            ),
            for (final actor in strikers)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(actor.displayName),
                  selected: recipient == actor.id,
                  onSelected: (_) => _update(() => _surgeActorId = actor.id),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDieTile(
    _PartyMember actor,
    Map<String, dynamic> dice,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    bool canLock,
    _FacePreview? preview, {
    double cube = 46,
    Animation<double>? roll,
    DieAngles? Function(double u)? tumbleAt,
    double Function(double u)? squashAt,
    bool hideName = false,
  }) {
    final accent = _accentFor(actor);
    final face = _currentFaces[actor.id];
    final locked = _isDieLocked(actor.id);
    final spinning = _rolling && !locked;

    // The die as a cube (v1.214, see Die3D): it tumbles to the face it
    // rolled, which stands front, and a landed face lets go a burst fitted
    // to what it does; a skill face or a heavy blow lands bigger.
    final landing = spinning ? _rollingTo[actor.id] ?? face : face;
    final Widget inner = Die3D(
      key: ValueKey('die_cube_${actor.id}'),
      faces: _cubeFacesFor(actor, landing, accent),
      // A solid (d4, d8, d10, d12, d20) shows every face of the die.
      facets: dieSolidOf(dieShapeOf(actor.dieFaces.length)) == null
          ? null
          : _cubeFacesFor(actor, landing, accent, count: actor.dieFaces.length),
      accent: accent,
      size: cube,
      roll: roll ?? _rollController,
      tumbleAt: tumbleAt,
      squashAt: squashAt,
      glowScale: _foeTime(1000).inMilliseconds / 1000,
      rolling: spinning,
      // The simple pages add no burst round the die (fewer added lines).
      fx: face == null || _colossus != null || _simple
          ? null
          : dieFxOf(_faceKindOf(face)),
      big: face != null && (face.type == 'Skill' || face.value >= 8),
      dim: face == null && !spinning,
      still: MediaQuery.of(context).disableAnimations,
      // The die's own skin, a gold ring when kept, and what the landed face
      // adds to the burst: its rule words, its element, a surge, a curse.
      skin: TowerPanelStyle.of(context)
          ? inkDieSkin.withPlate(diePlateOf(actor.equippedDiceId))
          : dieSkinOf(actor.equippedDiceId),
      shape: dieShapeOf(actor.dieFaces.length),
      artId: actor.equippedDiceId,
      compactBurst: widget.modifiers.tower && cube < 70,
      held: locked,
      keywords: face?.keywords ?? const {},
      element: face == null ? 'None' : _elementFor(face, skills),
      surge: preview?.surge ?? false,
      cursed: face != null &&
          (_cursedFaces[actor.id]?.contains(face.faceIndex) ?? false),
    );
    final label = face == null || spinning
        ? ''
        : (face.faceName.isEmpty ? face.type : face.faceName);
    final tile = GestureDetector(
      key: ValueKey('die_tile_${actor.id}'),
      // A tap selects the die, a second locks it; a double tap releases a
      // lock until the next roll (die_locks.dart).
      onTap: face == null
          ? null
          : () => _onDieTap(actor, face, canLock, dice, skills, items),
      onLongPress: face == null
          ? null
          : () => _showFaceSheet(actor, face, dice, skills, items),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // No tile under the die: the cube stands on its own, and a kept
          // die shows its gold ring.
          SizedBox(
            key: _dieKey(actor.id),
            width: cube + 12,
            height: cube + 12,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // A picked die stands in a soft light pool.
                if (_dieLocks.selected == actor.id && !locked)
                  Positioned(
                    left: 6,
                    right: 6,
                    bottom: -3,
                    height: 12,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        key: Key('die_picked_${actor.id}'),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(40),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withValues(alpha: 0.6),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Center(child: inner),
                if (locked)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Icon(
                      _steadyActorIds.contains(actor.id)
                          ? Icons.anchor
                          : Icons.lock,
                      size: IconSize.inline,
                      color: accent,
                    ),
                  ),
                // A clan die's Resonance: lit (gold) or asleep (grey).
                if (actor.isPlayer &&
                    !spinning &&
                    _dieResonance != Resonance.none)
                  Positioned(
                    left: 2,
                    top: 2,
                    child: Tooltip(
                      key: Key(
                        _dieResonance == Resonance.lit
                            ? 'die_resonance_lit'
                            : 'die_resonance_asleep',
                      ),
                      message: tr(
                        ref,
                        _dieResonance == Resonance.lit
                            ? 'resonance_lit_tip'
                            : 'resonance_asleep_tip',
                      ),
                      child: Icon(
                        Icons.auto_awesome,
                        size: IconSize.s16,
                        color: _dieResonance == Resonance.lit
                            ? Palette.goldDark
                            : Colors.white38,
                      ),
                    ),
                  ),
                // The hero's profession core on the die: Flurry doubles an
                // attack face; the Trail shows the face coming next.
                if (actor.isPlayer &&
                    face != null &&
                    !spinning &&
                    _core.core == ProfessionCore.flurry &&
                    _faceKindOf(face) == FaceKind.attack)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: DieBadge(
                      text: '×2',
                      tooltip: tr(ref, 'flurry_tag_tip'),
                    ),
                  ),
                if (actor.isPlayer &&
                    !spinning &&
                    _core.core == ProfessionCore.trail &&
                    _core.aheadIndex != null &&
                    _core.aheadIndex! < actor.dieFaces.length)
                  Positioned(
                    left: 0,
                    bottom: 0,
                    child: Tooltip(
                      key: const Key('trail_next_face'),
                      message: tr(ref, 'trail_next_tip'),
                      child: Opacity(
                        opacity: 0.8,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: Colors.black54,
                            border: Border.all(
                              color: accent.withValues(alpha: 0.7),
                            ),
                          ),
                          child: Center(
                            child: _buildFaceGlyph(
                              _faceAhead(actor, _core.aheadIndex!),
                              size: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                // The landed face's keywords (see face_keywords.dart).
                if (face != null && !spinning && face.keywords.isNotEmpty)
                  Positioned(
                    top: 2,
                    left: 2,
                    child: FaceKeywordBadges(face.keywords, size: 11),
                  ),
              ],
            ),
          ),
          // The labels clear the landing ring: a little lower under a small die.
          SizedBox(height: widget.modifiers.tower && cube < 70 ? 16 : 3),
          // A fixed height: the name scales down with a big text setting
          // instead of pushing the tile's column past its box (#1100).
          SizedBox(
            width: cube + 24,
            height: 14,
            // On a board too short for the hint and the dice (the Tower at
            // 320, French, big text) the name is left out: it is on the
            // plate above, and the hint needs the room.
            child: hideName
                ? null
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      actor.displayName,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                    ),
                  ),
          ),
          // On a board too short for the hint and the dice (the Tower at 320,
          // French) the face's words and its number are left out with the
          // name: the hint is drawn there, and the die's tag and the bars say
          // what it does.
          SizedBox(
            width: cube + 24,
            height: 12,
            child: hideName
                ? null
                : Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14),
                  ),
          ),
          SizedBox(
            width: cube + 24,
            height: 13,
            child: hideName || face == null || spinning || preview == null
                ? null
                : _buildPreviewLine(preview, actor),
          ),
        ],
      ),
    );
    // The Tower's ink: a die is dragged onto the figure it should strike or
    // heal (a tap on the die and on a figure works as before).
    if (!TowerPanelStyle.of(context) ||
        face == null ||
        !canLock ||
        spinning ||
        locked ||
        _over) {
      return tile;
    }
    return Draggable<String>(
      key: Key('die_drag_${actor.id}'),
      data: actor.id,
      maxSimultaneousDrags: 1,
      // A drag up toward the figures starts on a vertical move, so a tap on
      // the die still picks it.
      affinity: Axis.vertical,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      onDragStarted: () => _update(() {
        _dieLocks.selected = actor.id;
        _draggingDie = actor.id;
      }),
      onDragEnd: (d) {
        _update(() => _draggingDie = null);
        // The simple pages confirm the throw with a swipe up: one that starts
        // on the die (this drag) and is dropped on no figure counts too.
        if ((_colossus != null || _simple) &&
            !d.wasAccepted &&
            d.velocity.pixelsPerSecond.dy < -250 &&
            _awaitingDecision &&
            !_rolling &&
            !_foesBusy &&
            _allTargetsPicked) {
          _confirmRoll(skills, items);
        }
      },
      feedback: IgnorePointer(
        child: Transform.translate(
          // Up and to the left of the finger, so the figure it is over stays
          // in sight.
          offset: const Offset(-34, -62),
          child: Container(
            key: const Key('die_drag_feedback'),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: inkBlack,
              border: Border.all(color: inkGold, width: 2),
            ),
            child: Center(child: _buildFaceGlyph(face, size: 22)),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: tile),
      child: tile,
    );
  }

  /// The one number a landed die is worth this round, under its name on
  /// the tile: the damage its target would take (marked when it would drop
  /// the target, starred when momentum makes it a guaranteed critical),
  /// or the healing, block or mana it gives.
  Widget _buildPreviewLine(_FacePreview preview, _PartyMember actor) {
    final result = preview.result;
    final IconData icon;
    final String text;
    final Color color;
    if (result.damageDealt > 0) {
      icon = preview.surge ? Icons.auto_awesome : Icons.bolt;
      // A full Fury, Edge or Aim: what Confirm will deal, with the bar's
      // own word and colour, and KO when it drops the target (#1745).
      final word = !preview.payoff
          ? ''
          : _tracker
              ? tr(ref, 'aim_label').toUpperCase()
              : _inker
                  ? tr(ref, 'edge_label').toUpperCase()
                  : tr(ref, 'fury_heavy');
      final shownText = '${word.isEmpty ? '' : '$word '}${preview.shown}';
      text = preview.lethal
          ? '$shownText ${tr(ref, 'preview_lethal_label')}'
          : shownText;
      // The bar's own colour, lightened where the stone would swallow it
      // (4.5:1, the same hue); a KO keeps its red.
      color = preview.lethal
          ? (TowerPanelStyle.of(context)
              ? _legibleOnStone(Colors.red.shade900)
              : Colors.red.shade900)
          : preview.payoff
              ? _legibleOnStone(
                  _tracker
                      ? Palette.aimGreen
                      : _inker
                          ? Palette.edgeSteel
                          : Palette.flame.shade900,
                )
              : FaceKind.attack.color;
    } else if (preview.healing > 0) {
      icon = FaceKind.heal.icon;
      color = FaceKind.heal.color;
      // Healing fatigue (fight_length.dart): each heal this member has given
      // heals less; the number shown is the tired one, dimmed. The cleric's
      // Watchfire doesn't tire.
      final before = actor.isPlayer && _core.core == ProfessionCore.watchfire
          ? 0
          : _length.healsBy(actor.id);
      if (before > 0) {
        final tired = fatiguedHeal(preview.healing, before);
        return Tooltip(
          message: tr(
            ref,
            'heal_fatigue_tip',
          ).replaceAll('{pct}', '${(healFatigueFactor(before) * 100).round()}'),
          child: Row(
            key: const Key('fatigued_heal'),
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: IconSize.inline,
                color: color.withValues(alpha: 0.45),
              ),
              const SizedBox(width: 2),
              Text(
                '+$tired',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  fontStyle: FontStyle.italic,
                  color: color.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        );
      }
      text = '+${preview.healing}';
    } else if (preview.block > 0) {
      icon = FaceKind.defend.icon;
      text = '${preview.block}';
      color = FaceKind.defend.color;
      // In a party fight the biggest Defend kept draws the enemies'
      // attacks (see _confirmRoll's taunt).
      if (_party.where((m) => !m.isKnockedOut).length > 1) {
        return Tooltip(
          message: tr(ref, 'defend_draws_attacks_hint'),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: IconSize.inline, color: color),
              const SizedBox(width: 2),
              Text(
                text,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(width: 2),
              Icon(Icons.my_location, size: IconSize.inline, color: color),
            ],
          ),
        );
      }
    } else if (result.manaGained > 0) {
      icon = manaIcon;
      color = manaColor;
      // A Drawer's Mana face pours its own value as it lands; what the face
      // is worth beyond it (Wisdom's bonus, a critical) comes at confirm:
      // say so, "+1 (+1)", with the sentence on a long press (QA #1671).
      final poured = _drawer && actor.isPlayer ? _drawerPoured : 0;
      final rest = result.manaGained - poured;
      if (poured > 0 && rest > 0) {
        return Tooltip(
          message: tr(
            ref,
            'mana_face_split_tip',
          ).replaceAll('{now}', '$poured').replaceAll('{rest}', '$rest'),
          child: Row(
            key: const Key('mana_face_split'),
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: IconSize.inline, color: color),
              const SizedBox(width: 2),
              Flexible(
                child: Text(
                  '+$poured (+$rest)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        );
      }
      text = '+${result.manaGained}';
    } else {
      return const SizedBox.shrink();
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: IconSize.inline, color: color),
        const SizedBox(width: 2),
        // The story's tile is as it was: ten points, ellipsis.
        if (!widget.modifiers.tower)
          Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          )
        else
          // A payoff with the bar's word ("HEAVY 20 KO") shrinks to the tile.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                maxLines: 1,
                // The payoff is the number that matters: a size up, the tile
                // unchanged (the text shrinks to it).
                style: TextStyle(
                  fontSize: preview.payoff && result.damageDealt > 0 ? 13 : 10,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// What [face] does, for its colour: the face's own type, or for a
  /// Skill face the skill it casts (see [skillKind]).
  FaceKind _faceKindOf(DiceFaceResult face) {
    if (face.type != 'Skill') return faceKind(face.type);
    final skills =
        ref.read(localizedDbProvider(skillsSchema)).value ?? const {};
    return skillKind(skills[_effectiveSkillId(face)] as Map<String, dynamic>?);
  }

  /// The six sides of [actor]'s die as a cube, [landed] (the face on the
  /// table, or the one the die is tumbling to) in front and the die's next
  /// faces round it; a die of fewer than six faces repeats them.
  List<DieCubeFace> _cubeFacesFor(
    _PartyMember actor,
    DiceFaceResult? landed,
    Color accent, {
    int count = 6,
  }) {
    final raws = actor.dieFaces;
    if (raws.isEmpty) {
      return List.filled(
        count,
        DieCubeFace(
          glyph: Icon(Icons.casino, size: IconSize.s32, color: accent),
          color: accent,
        ),
      );
    }
    final language = ref.read(appLanguageProvider);
    final start = landed?.faceIndex ?? 0;
    return [
      for (var slot = 0; slot < count; slot++)
        () {
          final index = (start + slot) % raws.length;
          final DiceFaceResult face;
          if (slot == 0 && landed != null) {
            face = landed;
          } else {
            final assigned = applyFaceAssignment(
              faceFromJson(raws[index], index).withFaceName(''),
              raws[index],
              actor.diceSkillAssignments[index.toString()],
              language: language,
            );
            face = (_cursedFaces[actor.id]?.contains(index) ?? false)
                ? cursedFace(assigned)
                : assigned;
          }
          // The Tower's ink: a blow's face in red, the others in grey.
          final inkTint =
              _faceKindOf(face) == FaceKind.attack ? inkRed : inkGrey;
          return DieCubeFace(
            glyph: _cubeGlyph(
              face,
              plated: diePlateOf(actor.equippedDiceId) != null,
            ),
            color:
                TowerPanelStyle.of(context) ? inkTint : _faceKindOf(face).color,
          );
        }(),
    ];
  }

  /// A side of the cube: a skill face holds the skill's own icon, large, on
  /// a pale plaque ringed in what the skill does so the pixel art reads on
  /// the dark stone (v1.214); any other face, its type icon over its value.
  Widget _cubeGlyph(DiceFaceResult face, {bool plated = false}) {
    // The new dice's empty face (rules 28): a dark inset and a dash.
    if (face.type == 'Skill' && towerShowsEmpty(face.linkedSkillID)) {
      return const EmptyFaceMark(size: 40);
    }
    // On a plate (v2.10.186) the type icon and value are cream with a dark
    // edge so they read on any texture; the kind is the tile's border.
    if (face.type != 'Skill') {
      return _buildFaceGlyph(face, size: 44, plated: plated);
    }
    final color = TowerPanelStyle.of(context)
        ? (_faceKindOf(face) == FaceKind.attack ? inkRed : inkGrey)
        : _faceKindOf(face).color;
    return Container(
      key: ValueKey('die_skill_${_effectiveSkillId(face)}'),
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Palette.amber88.withValues(alpha: 0.92),
        border: Border.all(color: color, width: 2),
      ),
      child: SkillPixelIcon(_effectiveSkillId(face), size: IconSize.s32),
    );
  }

  /// A rolled face as a glyph: its type icon over its value (a Skill face
  /// shows the skill's own pixel icon instead).
  Widget _buildFaceGlyph(
    DiceFaceResult face, {
    double size = 28,
    bool plated = false,
  }) {
    // The Empty Face (rules 28) as on the cube: the dashed inset, never the
    // blank skill's sparkles (#1982, the Tracker's next-face tile).
    if (face.type == 'Skill' && towerShowsEmpty(face.linkedSkillID)) {
      return EmptyFaceMark(size: size);
    }
    if (face.type == 'Skill') {
      return SkillPixelIcon(_effectiveSkillId(face), size: size);
    }
    final color = plated ? _platedGlyphColor : _faceKindOf(face).color;
    final shadows = plated ? _platedGlyphShadows : null;
    final showValue = face.value > 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          _faceTypeIcon(face.type),
          size: showValue ? size * 0.62 : size,
          color: color,
          shadows: shadows,
        ),
        if (showValue)
          Text(
            '${face.value}',
            style: TextStyle(
              fontSize: size * 0.42,
              fontWeight: FontWeight.bold,
              color: color,
              height: 1,
              shadows: shadows,
            ),
          ),
      ],
    );
  }

  /// The sheet behind a die tile: what confirming this face would do, which
  /// skill it resolves to, and every face of the die it came from -- the
  /// same read a long-press gives on a die in Slice & Dice.
  Future<void> _showFaceSheet(
    _PartyMember actor,
    DiceFaceResult rolled,
    Map<String, dynamic> dice,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
  ) {
    // The practice's "hold the die to read it" is done (practice_fight.dart).
    practiceNote(PracticeUntil.held);
    final lang = ref.read(appLanguageProvider);
    final availableSkills = _availableSkillsFor(actor, skills);
    final dieId = actor.equippedDiceId;
    // The die as smithed at the Hammersmith.
    final faces = actor.dieFaces;
    final accent = _accentFor(actor);
    final tablePreview = _previewShown(skills, items, lang)[actor.id];
    // What the sheet says of [face]: the tile's own preview when it is the
    // face on the table (the usual case); otherwise the face resolved on its
    // own, with no target. A tap on a face of the row below turns the sheet
    // to it (v2.10.309, the user: "tap on any face to see what it does").
    ({
      _FacePreview preview,
      String? targetLine,
      String element,
      bool onTable,
      int growth,
      bool cursed,
      DiceFaceResult? nudgeTo,
    }) infoOf(DiceFaceResult face) {
      final preview = tablePreview != null &&
              tablePreview.result.message.isNotEmpty &&
              _currentFaces[actor.id] == face
          ? tablePreview
          : _FacePreview(
              result: resolvePlayerFace(
                face,
                availableSkills,
                _totalDamageFor(actor, face, skills, items),
                language: lang,
                activeEffects: actor.statusEffects,
                wisdomHealBonus: wisdomHealBonusFor(actor.wisdom),
                wisdomManaBonus: wisdomManaBonusFor(actor.wisdom),
                alignmentLabel: _alignmentLabel,
              ),
              target: null,
              damage: 0,
              healing: 0,
              block: 0,
              surge: false,
            );
      final target = preview.target;
      final targetLine = target == null || preview.shown <= 0
          ? null
          : '${trFor(lang, 'preview_against_prefix')} ${target.displayName}'
              '${lang == AppLanguage.fr ? '\u00A0' : ''}: '
              '${preview.shown} ${trFor(lang, 'damage_word')}'
              '${preview.mayFell ? '' : preview.lethal ? ', ${trFor(lang, 'preview_lethal_label')}' : ', ${max(0, target.currentHealth - preview.shown)} ${trFor(lang, 'hp_label')} ${trFor(lang, 'preview_left_suffix')}'}';
      final onTable = _currentFaces[actor.id] == face;
      final canNudge =
          onTable && _awaitingDecision && !_rolling && _nudgesLeft > 0;
      return (
        preview: preview,
        targetLine: targetLine,
        element: _elementFor(face, availableSkills),
        onTable: onTable,
        growth: face.hasKeyword(FaceKeyword.growth)
            ? (_growthUses['${actor.id}:${face.faceIndex}'] ?? 0) * growthStep
            : 0,
        cursed: _cursedFaces[actor.id]?.contains(face.faceIndex) ?? false,
        nudgeTo: canNudge ? _nudgePreview(actor) : null,
      );
    }

    // The face the sheet is turned to: the one on the table until a tap.
    var shown = rolled;
    return _inkSheet<void>(
      context: context,
      scrollControlled: false,
      raised: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) {
          final theme0 = Theme.of(sheetContext);
          // Nothing under 14 dp on this sheet (the user: the panel opened from
          // the die is too small): the words 14 to 20, the faces larger.
          final theme = theme0.copyWith(
            textTheme: theme0.textTheme.copyWith(
              titleMedium: theme0.textTheme.titleMedium?.copyWith(fontSize: 20),
              titleSmall: theme0.textTheme.titleSmall?.copyWith(fontSize: 16),
              bodyMedium: theme0.textTheme.bodyMedium?.copyWith(fontSize: 16),
              bodySmall: theme0.textTheme.bodySmall?.copyWith(fontSize: 14),
              labelSmall: theme0.textTheme.labelSmall?.copyWith(fontSize: 14),
            ),
          );
          final face = shown;
          final info = infoOf(face);
          final preview = info.preview;
          final targetLine = info.targetLine;
          final element = info.element;
          final onTable = info.onTable;
          final growth = info.growth;
          final cursed = info.cursed;
          final nudgeTo = info.nudgeTo;
          // Scrolls: a face with keywords, a curse and a nudge to offer
          // runs taller than a phone's sheet.
          final newPage = _simple || _colossus != null;
          // The new pages: the six faces in one small row under the outcome,
          // no labels (the sheet has little room).
          final facesRow = faces.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trFor(lang, 'die_faces_label'),
                        style: theme.textTheme.labelSmall,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          for (var i = 0; i < faces.length; i++)
                            Expanded(
                              child: Center(
                                child: _buildMiniFace(
                                  faces[i],
                                  i,
                                  i == rolled.faceIndex,
                                  accent,
                                  actor,
                                  sheetContext,
                                  compact: true,
                                  isShown: i == face.faceIndex,
                                  onTap: (f) => setSheet(() => shown = f),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
          // The short sheet (pictures: fightDieSheetCompact): one header line,
          // the six faces in one row with the rolled one ringed in gold, one
          // result line with the element's icon; no title, no legend, no
          // scrolling.
          if (newPage && fightDieSheetCompact) {
            // The target is already ringed on the field: the sheet gives the
            // number and what is left, then what the face adds (a status, a
            // guard) in a few words.
            final shortLine = targetLine == null
                ? null
                : '${preview.shown} ${trFor(lang, 'damage_word')}'
                    '${preview.mayFell ? '' : preview.lethal ? ' \u00B7 ${trFor(lang, 'preview_lethal_label')}' : ' \u00B7 ${max(0, preview.target!.currentHealth - preview.shown)} ${trFor(lang, 'hp_label')} ${trFor(lang, 'preview_left_suffix')}'}';
            final status = preview.result.inflictedStatus;
            final statusWords = status == null
                ? null
                : switch (status.type) {
                    StatusEffectType.poison =>
                      '${trFor(lang, 'status_poison_label')} ${status.magnitude} x ${status.remainingTurns}',
                    StatusEffectType.stun => trFor(
                        lang,
                        status.remainingTurns == 1
                            ? 'status_stun_phrase_one'
                            : 'status_stun_phrase_many',
                      ).replaceAll('{n}', '${status.remainingTurns}'),
                    StatusEffectType.weaken =>
                      '${trFor(lang, 'status_weaken_label')} ${status.magnitude}% x ${status.remainingTurns}',
                    StatusEffectType.burn =>
                      '${trFor(lang, 'status_burn_label')} ${status.magnitude} x ${status.remainingTurns}',
                    StatusEffectType.chill => trFor(lang, 'status_chill_label'),
                    StatusEffectType.shock => trFor(lang, 'status_shock_label'),
                    StatusEffectType.frozen => trFor(
                        lang,
                        'status_frozen_label',
                      ),
                  };
            // A skill with no number to show (a stun on every foe, a ward) says
            // what it does in its own words, not its battle cry.
            final skillRecord = face.type == 'Skill'
                ? skills[_effectiveSkillId(face)] as Map<String, dynamic>?
                : null;
            final skillWords = skillRecord == null
                ? null
                : skillDescriptionOf(skillRecord, language: lang);
            final result = shortLine == null
                ? (skillWords != null && skillWords.isNotEmpty
                    ? skillWords
                    : preview.result.message)
                : statusWords == null
                    ? shortLine
                    : '$shortLine \u00B7 $statusWords';
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color:
                              _faceKindOf(face).color.withValues(alpha: 0.16),
                          border: Border.all(color: accent, width: 2),
                        ),
                        child: Center(child: _buildFaceGlyph(face, size: 22)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: face.faceName.isEmpty
                                    ? face.type
                                    : face.faceName,
                                style: theme.textTheme.titleSmall,
                              ),
                              // With large text the die's name gives way: the
                              // header keeps to one line.
                              if (MediaQuery.textScalerOf(sheetContext)
                                      .scale(10) <=
                                  11.5)
                                TextSpan(
                                  text:
                                      ' · ${actor.displayName} · ${dieDisplayName(dieId ?? '', language: lang)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: accent,
                                  ),
                                ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (faces.isNotEmpty)
                    Row(
                      children: [
                        for (var i = 0; i < faces.length; i++)
                          Expanded(
                            child: Center(
                              child: _buildMiniFace(
                                faces[i],
                                i,
                                i == rolled.faceIndex,
                                accent,
                                actor,
                                sheetContext,
                                compact: true,
                                isShown: i == face.faceIndex,
                                onTap: (f) => setSheet(() => shown = f),
                              ),
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (element != 'None') ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(elementIcon(element), size: IconSize.s24),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        // A tap on the line opens the glossary entry of its
                        // effect word (stun, weaken, poison, burn), when it has
                        // one; the word is dotted underneath.
                        child: Builder(
                          builder: (lineContext) {
                            final glossType = status?.type ??
                                statusEffectTypeFromString(
                                  skillRecord?['inflictsStatus']?.toString(),
                                );
                            final gloss = switch (glossType) {
                              StatusEffectType.poison => (
                                  'gloss_poison',
                                  FaceKind.poison,
                                ),
                              StatusEffectType.stun => (
                                  'gloss_stun',
                                  FaceKind.stun,
                                ),
                              StatusEffectType.weaken => (
                                  'gloss_weaken',
                                  FaceKind.weaken,
                                ),
                              StatusEffectType.burn => (
                                  'gloss_burn',
                                  FaceKind.attack,
                                ),
                              _ => null,
                            };
                            final style = theme.textTheme.bodyMedium?.copyWith(
                              color: preview.lethal && targetLine != null
                                  ? Palette.alert
                                  : null,
                              fontWeight:
                                  targetLine != null ? FontWeight.bold : null,
                            );
                            final dotted = style?.copyWith(
                              decoration: TextDecoration.underline,
                              decorationStyle: TextDecorationStyle.dotted,
                            );
                            final line = Text.rich(
                              TextSpan(
                                children: [
                                  if (statusWords != null &&
                                      shortLine != null) ...[
                                    TextSpan(text: '$shortLine \u00B7 '),
                                    TextSpan(text: statusWords, style: dotted),
                                  ] else
                                    TextSpan(text: result),
                                ],
                              ),
                              maxLines: 3,
                              textScaler: MediaQuery.textScalerOf(sheetContext)
                                  .clamp(maxScaleFactor: 1.15),
                              overflow: TextOverflow.ellipsis,
                              style: style,
                            );
                            if (gloss == null) return line;
                            return GestureDetector(
                              key: const Key('die_sheet_result_gloss'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                final box = lineContext.findRenderObject();
                                if (box is! RenderBox || !box.hasSize) return;
                                final (bodyKey, kind) = gloss;
                                showFightEffectPopin(
                                  lineContext,
                                  anchor:
                                      box.localToGlobal(Offset.zero) & box.size,
                                  leading: Icon(
                                    kind.icon,
                                    size: IconSize.s24,
                                    color: kind.color,
                                  ),
                                  color: kind.color,
                                  title: trFor(
                                      lang,
                                      switch (glossType!) {
                                        StatusEffectType.poison =>
                                          'status_poison_label',
                                        StatusEffectType.stun =>
                                          'status_stun_label',
                                        StatusEffectType.weaken =>
                                          'status_weaken_label',
                                        _ => 'status_burn_label',
                                      }),
                                  subtitle: '',
                                  body: trFor(lang, bodyKey),
                                  closeHint: trFor(lang, 'effect_popin_close'),
                                );
                              },
                              child: line,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  for (final keyword in face.keywords)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(keyword.icon, size: 16, color: keyword.color),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              trFor(lang, keywordLabelKey(keyword)),
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (cursed)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        trFor(lang, 'cursed_face_note'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Palette.danger,
                        ),
                      ),
                    ),
                  if (_steadyActorIds.contains(actor.id) && onTable)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        trFor(lang, 'steady_kept_note'),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  // How to keep the die through a reroll (the old sheet's last
                  // line), while a choice is waiting and the text is not large.
                  if (onTable &&
                      _awaitingDecision &&
                      MediaQuery.sizeOf(sheetContext).height >= 700 &&
                      MediaQuery.textScalerOf(sheetContext).scale(10) <= 11.5)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        trFor(lang, 'die_keep_hint'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  if (nudgeTo != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: FilledButton.tonalIcon(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          _nudge(actor);
                        },
                        icon: const Icon(Icons.swap_vert, size: IconSize.s16),
                        label: Text(
                          trFor(lang, 'nudge_button')
                              .replaceAll('{face}', nudgeTo.faceName)
                              .replaceAll('{n}', '$_nudgesLeft'),
                        ),
                      ),
                    ),
                ],
              ),
            );
          }
          return SafeArea(
            child: SingleChildScrollView(
              padding: newPage
                  ? EdgeInsets.zero
                  : const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color:
                              _faceKindOf(face).color.withValues(alpha: 0.16),
                          border: Border.all(color: accent, width: 2),
                        ),
                        child: Center(child: _buildFaceGlyph(face, size: 32)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              face.faceName.isEmpty ? face.type : face.faceName,
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              '${actor.displayName} · ${dieDisplayName(dieId ?? '', language: lang)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // The new pages: the six faces right under the header, in view
                  // whatever the outcome's length.
                  if (newPage) facesRow,
                  const SizedBox(height: 10),
                  Text(
                    preview.result.message,
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (targetLine != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      targetLine,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: preview.lethal ? Palette.alert : Palette.hot,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                  if (face.type == 'Skill') ...[
                    const SizedBox(height: 4),
                    Text(
                      face.isChanneled
                          ? trFor(lang, 'channeled_face_note').replaceAll(
                              '{face}',
                              trFor(
                                lang,
                                basicFaceLabelKey(face.channeledFrom),
                              ),
                            )
                          : '${trFor(lang, 'skill_label')}: '
                              '${skillDisplayName(_effectiveSkillId(face), language: lang)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  if (element != 'None') ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(elementIcon(element), size: IconSize.s16),
                        const SizedBox(width: 4),
                        Text(
                          '${trFor(lang, 'element_label')}'
                          '${lang == AppLanguage.fr ? '\u00A0' : ''}'
                          ': ${elementLabel(element, lang)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                  // The face's keywords, in full (see face_keywords.dart).
                  for (final keyword in face.keywords) ...[
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          keyword.icon,
                          size: IconSize.s16,
                          color: keyword.color,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${trFor(lang, keywordLabelKey(keyword))}: '
                            '${trFor(lang, keywordDescriptionKey(keyword))}'
                            '${keyword == FaceKeyword.growth && growth > 0 ? ' (+$growth)' : ''}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (cursed) ...[
                    const SizedBox(height: 4),
                    Text(
                      trFor(lang, 'cursed_face_note'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Palette.danger,
                      ),
                    ),
                  ],
                  if (_steadyActorIds.contains(actor.id) && onTable) ...[
                    const SizedBox(height: 4),
                    Text(
                      trFor(lang, 'steady_kept_note'),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  // A Luck nudge turns the die to its opposite face.
                  if (nudgeTo != null) ...[
                    const SizedBox(height: 10),
                    FilledButton.tonalIcon(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        _nudge(actor);
                      },
                      icon: const Icon(Icons.swap_vert, size: IconSize.s16),
                      label: Text(
                        trFor(lang, 'nudge_button')
                            .replaceAll('{face}', nudgeTo.faceName)
                            .replaceAll('{n}', '$_nudgesLeft'),
                      ),
                    ),
                  ],
                  if (!newPage && faces.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      trFor(lang, 'die_faces_label'),
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < faces.length; i++)
                          _buildMiniFace(
                            faces[i],
                            i,
                            i == rolled.faceIndex,
                            accent,
                            actor,
                            sheetContext,
                            isShown: i == face.faceIndex,
                            onTap: (f) => setSheet(() => shown = f),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  FaceColorLegend(language: lang),
                  const SizedBox(height: 10),
                  Text(
                    trFor(lang, 'lock_hint'),
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// One face of a whole die in [_showFaceSheet]'s grid.
  Widget _buildMiniFace(
    Map<String, dynamic> raw,
    int index,
    bool isRolled,
    Color accent,
    _PartyMember actor,
    BuildContext sheetContext, {
    bool isShown = false,
    bool compact = false,
    void Function(DiceFaceResult face)? onTap,
  }) {
    final assigned = applyFaceAssignment(
      faceFromJson(raw, index).withFaceName(''),
      raw,
      actor.diceSkillAssignments[index.toString()],
      language: ref.read(appLanguageProvider),
    );
    // A Curse shows on the face it fell on.
    final cursed = _cursedFaces[actor.id]?.contains(index) ?? false;
    final face = cursed ? cursedFace(assigned) : assigned;
    final colorScheme = Theme.of(sheetContext).colorScheme;
    return GestureDetector(
      key: Key('die_sheet_face_$index'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap == null ? null : () => onTap(face),
      child: SizedBox(
        width: compact ? 52 : 68,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: compact ? 46 : 52,
              height: compact ? 46 : 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: _faceKindOf(face)
                    .color
                    .withValues(alpha: isRolled ? 0.28 : 0.14),
                border: Border.all(
                  color: cursed
                      ? Palette.danger
                      : isRolled
                          ? (compact ? inkGold : accent)
                          : isShown
                              ? colorScheme.onSurface
                              : colorScheme.outlineVariant,
                  width: isRolled || cursed || isShown ? 2 : 1,
                ),
              ),
              child: Stack(
                children: [
                  Center(child: _buildFaceGlyph(face, size: compact ? 30 : 32)),
                  if (face.keywords.isNotEmpty)
                    Positioned(
                      top: 1,
                      left: 1,
                      child: FaceKeywordBadges(face.keywords, size: 12),
                    ),
                ],
              ),
            ),
            if (!compact) ...[
              const SizedBox(height: 2),
              Text(
                face.faceName.isEmpty ? face.type : face.faceName,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 9),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The setup page's scroll view, with the fighters standing at the bottom of
/// the screen when the page leaves room for them (the page is shorter than
/// the screen by a figure's height or more): no empty lower half before the
/// battle (QA, v1.915), and a page that fills the screen is as it was. The
/// room is measured after layout, so it never changes the page's own layout.
class _SetupBody extends StatefulWidget {
  const _SetupBody({required this.content, required this.figures, this.foot});

  final Widget content;
  final Widget figures;

  /// Pinned under the scrolling content, always in sight (the Tower's
  /// "Enter Battle", QA's L3 of 2.10.498 finding 4, #1764).
  final Widget? foot;

  @override
  State<_SetupBody> createState() => _SetupBodyState();
}

class _SetupBodyState extends State<_SetupBody> {
  static const double _padding = 16;
  static const double _need = 96 + 12;
  final _content = GlobalKey();
  double _room = 0;

  void _measure(double viewport) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final h = _content.currentContext?.size?.height;
      if (h == null) return;
      final room = viewport - 2 * _padding - h;
      if ((room - _room).abs() > 1) setState(() => _room = room);
    });
    // The callback waits for a frame: make sure one comes.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final body = _body(context);
    final foot = widget.foot;
    if (foot == null) return body;
    return Column(
      children: [
        // The page's foot fades out above the pinned button, so a page that
        // goes on below reads as going on (not cut).
        Expanded(
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, 1 - 28 / rect.height.clamp(28, double.infinity), 1],
              colors: const [Colors.black, Colors.black, Colors.transparent],
            ).createShader(rect),
            child: body,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(_padding, 4, _padding, 8),
          child: foot,
        ),
      ],
    );
  }

  Widget _body(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          _measure(box.maxHeight);
          return Stack(
            fit: StackFit.expand,
            children: [
              if (_room >= _need)
                Positioned(
                  left: _padding,
                  right: _padding,
                  bottom: _padding,
                  child: IgnorePointer(child: widget.figures),
                ),
              NotificationListener<SizeChangedLayoutNotification>(
                onNotification: (_) {
                  _measure(box.maxHeight);
                  return false;
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(_padding),
                  child: SizeChangedLayoutNotifier(
                    child: KeyedSubtree(key: _content, child: widget.content),
                  ),
                ),
              ),
            ],
          );
        },
      );
}

/// One rule on the Tower's pre-fight screen: a chip's words and colours.
class _SetupRule {
  const _SetupRule({
    required this.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.fill,
    required this.line,
    required this.ink,
    this.bitmap,
    this.sheetIcon,
    this.plaque,
  });

  final String key;
  final IconData icon;
  final String title, body;
  final Color fill, line, ink;

  /// The Tower's pixel plaque for this rule: its icon and its frame colour.
  final List<String>? bitmap;

  /// The icon of Art's sheet (pixel_ui.dart) that stands for it.
  final int? sheetIcon;
  final Color? plaque;
}

/// The pre-fight rules as one-line chips; a tap opens the rule's words under
/// them, a second tap closes them. One open at a time.
class _SetupRuleChips extends StatefulWidget {
  const _SetupRuleChips({super.key, required this.rules});

  final List<_SetupRule> rules;

  @override
  State<_SetupRuleChips> createState() => _SetupRuleChipsState();
}

class _SetupRuleChipsState extends State<_SetupRuleChips> {
  String? _open;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final open = widget.rules.where((r) => r.key == _open).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final r in widget.rules)
              if (r.bitmap != null)
                PixelPlaque(
                  key: Key('fight_setup_rule_${r.key}'),
                  color: r.plaque ?? r.line,
                  onTap: () =>
                      setState(() => _open = _open == r.key ? null : r.key),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      r.sheetIcon != null
                          ? PixelSheetIcon(
                              r.sheetIcon!,
                              color: r.plaque ?? r.line,
                              fallback: r.bitmap!,
                            )
                          : PixelBitmap(r.bitmap!, color: r.plaque ?? r.line),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          r.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'PixelifySans',
                            fontSize: 13,
                            color: Palette.pixelCream,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        _open == r.key ? Icons.expand_less : Icons.info_outline,
                        size: IconSize.s16,
                        color: Palette.pixelCream,
                      ),
                    ],
                  ),
                )
              else
                InkWell(
                  key: Key('fight_setup_rule_${r.key}'),
                  borderRadius: BorderRadius.circular(18),
                  onTap: () =>
                      setState(() => _open = _open == r.key ? null : r.key),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 36),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: r.fill,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: r.line,
                        width: _open == r.key ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(r.icon, size: IconSize.s16, color: r.ink),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            r.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: r.ink,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          _open == r.key
                              ? Icons.expand_less
                              : Icons.info_outline,
                          size: IconSize.s16,
                          color: r.ink,
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
        if (open != null)
          Padding(
            key: Key('fight_setup_rule_text_${open.key}'),
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(open.body, style: theme.textTheme.bodyMedium),
          ),
      ],
    );
  }
}

/// The Tower's mana line on the pre-fight screen, its long note behind an
/// info icon.
class _SetupManaLine extends StatefulWidget {
  const _SetupManaLine({super.key, required this.line, required this.note});

  final String line, note;

  @override
  State<_SetupManaLine> createState() => _SetupManaLineState();
}

class _SetupManaLineState extends State<_SetupManaLine> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(manaIcon, size: IconSize.s16, color: manaColor),
            const SizedBox(width: 4),
            Expanded(
              child: Text(widget.line, style: theme.textTheme.bodySmall),
            ),
            IconButton(
              key: const Key('fight_setup_mana_info'),
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              padding: EdgeInsets.zero,
              iconSize: IconSize.s16,
              icon: Icon(_open ? Icons.expand_less : Icons.info_outline),
              onPressed: () => setState(() => _open = !_open),
            ),
          ],
        ),
        if (_open)
          Text(
            widget.note,
            key: const Key('fight_setup_mana_note'),
            style: theme.textTheme.labelSmall,
          ),
      ],
    );
  }
}

/// [c] lightened, hue kept, until it reads at 4.5:1 on the fight's dark stone.
Color _legibleOnStone(Color c) {
  const stone = Color(0xFF1B222B);
  double contrast(Color a) {
    final l1 = a.computeLuminance(), l2 = stone.computeLuminance();
    return (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05);
  }

  var hsl = HSLColor.fromColor(c);
  var out = c;
  for (var i = 0; i < 20 && contrast(out) < 4.5; i++) {
    hsl = hsl.withLightness(min(1.0, hsl.lightness + 0.04));
    out = hsl.toColor();
  }
  return out;
}
