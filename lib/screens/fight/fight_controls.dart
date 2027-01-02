part of '../fight_screen.dart';

/// Pictures only (the user's note 3): the die's sheet rises over the hero and
/// the mana row, to the foes' feet, so its faces and words have room.
bool fightDieSheetRaised = true;

/// True while a raised sheet stands over the ring captions ("Potion"): the
/// words go, so none is left cut by the panel's edge.
final ValueNotifier<bool> fightRingWordsHidden = ValueNotifier(false);

/// Pictures only: the die's sheet is short (one header line, one row of six
/// faces, one result line).
bool fightDieSheetCompact = true;

/// The log ticker, the bottom bar, the mana meter and the spell buttons.
extension _FightControls on _FightScreenState {
  // --- Log ticker ----------------------------------------------------------

  /// The log behind an icon (play mode): the history, with a dot while
  /// there are lines not yet read.
  Widget _buildLogButton() {
    final unread = _log.length > _logSeen;
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: tr(ref, 'battle_log_title'),
      excludeSemantics: true,
      child: GestureDetector(
        key: const Key('fight_log_button'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          _update(() => _logSeen = _log.length);
          _showFullLog();
        },
        child: Padding(
          padding: const EdgeInsets.only(
              top: _stripReachTop, bottom: 5 + _stripReachBottom),
          child: SizedBox(
            width: 32,
            height: 32,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Icon(Icons.history,
                        size: IconSize.s16, color: scheme.onSurfaceVariant),
                  ),
                ),
                if (unread)
                  Positioned(
                    right: 2,
                    top: 2,
                    child: Container(
                      key: const Key('fight_log_unread'),
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle, color: Palette.orange52),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The last two log lines, tappable for the whole log.
  Widget _buildLogTicker() {
    final colorScheme = Theme.of(context).colorScheme;
    final recent = _log.length <= 2 ? _log : _log.sublist(_log.length - 2);
    return GestureDetector(
      onTap: _showFullLog,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          border: Border.all(color: colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final entry in recent)
                    Row(
                      children: [
                        Icon(_logIcon(entry.kind),
                            size: IconSize.inline,
                            color: _logColor(context, entry.kind)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            entry.text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: _logColor(context, entry.kind),
                              fontWeight: entry.kind == _LogKind.info
                                  ? FontWeight.normal
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (recent.isEmpty)
                    Text(tr(ref, 'battle_log_title'),
                        style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
            Icon(Icons.unfold_more,
                size: IconSize.s16, color: colorScheme.outline),
          ],
        ),
      ),
    );
  }

  /// The strings' key of a Rime passive's name (its sentence is `_tip`).
  String _rimePassiveKey(DrawerRimeSkill s) => switch (s) {
        DrawerRimeSkill.brittle => 'rime_brittle',
        DrawerRimeSkill.rimeBite => 'rime_bite',
        DrawerRimeSkill.glassShards => 'rime_glass_shards',
        DrawerRimeSkill.absoluteZero => 'rime_absolute_zero',
      };

  /// The strings' key of a Drawer starter's name (its sentence is `_tip`).
  String _starterKey(DrawerStarter s) => switch (s) {
        DrawerStarter.brimmingHand => 'drawer_starter_brimming_hand',
        DrawerStarter.openVein => 'drawer_starter_open_vein',
        DrawerStarter.twoHands => 'drawer_starter_two_hands',
      };

  /// The Drawer's three starters in one sheet: icon, name, sentence, and
  /// whether it is still to use this round.
  Future<void> _showDrawerStarters() {
    return _inkSheet<void>(
      context: context,
      scrollControlled: false,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final used = {
          DrawerStarter.brimmingHand: _drawerBrimmed,
          DrawerStarter.openVein: _drawerVeinUsed,
          DrawerStarter.twoHands: _drawerHandsUsed,
        };
        return SafeArea(
          child: Padding(
            key: const Key('drawer_starters_sheet'),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr(ref, 'drawer_starters_title'),
                    style: theme.textTheme.titleMedium),
                Text(tr(ref, 'drawer_starter_kind'),
                    style: theme.textTheme.labelSmall),
                for (final s in DrawerStarter.values) ...[
                  const SizedBox(height: 12),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    DrawerStarterIcon(s, size: 32),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              '${tr(ref, _starterKey(s))} · '
                              '${tr(ref, used[s]! ? 'drawer_starter_used' : 'drawer_starter_ready')}',
                              style: theme.textTheme.titleSmall),
                          Text(tr(ref, '${_starterKey(s)}_tip'),
                              style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ]),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  /// A Rime passive's sentence, in a sheet.
  Future<void> _showRimePassive(DrawerRimeSkill s) {
    final key = _rimePassiveKey(s);
    return _inkSheet<void>(
      context: context,
      scrollControlled: false,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return SafeArea(
          child: Padding(
            key: Key('rime_passive_sheet_${s.name}'),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  RimePassiveIcon(s, size: 32),
                  const SizedBox(width: 10),
                  Text(tr(ref, key), style: theme.textTheme.titleMedium),
                ]),
                const SizedBox(height: 2),
                Text(
                    '${tr(ref, 'rime_passive_unlocked')} ${rimeSkillFloors[s]}',
                    style: theme.textTheme.labelSmall),
                const SizedBox(height: 8),
                Text(tr(ref, '${key}_tip'), style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showFullLog() {
    final lang = ref.read(appLanguageProvider);
    final onStrip = _simple || _colossus != null;
    Widget lineOf(BuildContext context, _LogEntry entry) {
      var color = _logColor(context, entry.kind);
      // On the iron frame's dark fill every line reads at 4.5:1 at least.
      if (onStrip) color = _legibleOn(color, inkPopupFill);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(_logIcon(entry.kind), size: IconSize.s16, color: color),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                entry.text,
                style: TextStyle(
                  color: color,
                  fontWeight: entry.kind == _LogKind.info
                      ? FontWeight.normal
                      : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return _inkSheet<void>(
      context: context,
      builder: (sheetContext) {
        final title = Text(trFor(lang, 'battle_log_title'),
            style: Theme.of(sheetContext).textTheme.titleMedium);
        // On the strip the sheet scrolls itself: the lines, newest first, take
        // the room they need (an empty log shows no scrollbar or chevron).
        if (onStrip) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title,
              const SizedBox(height: 8),
              if (_log.isEmpty)
                Text(trFor(lang, 'battle_log_empty'),
                    key: const Key('battle_log_empty'),
                    style: Theme.of(sheetContext).textTheme.bodyMedium)
              else
                for (final entry in _log.reversed) lineOf(sheetContext, entry),
            ],
          );
        }
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.6,
            child: Column(
              children: [
                title,
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: _log.length,
                    itemBuilder: (context, index) =>
                        lineOf(context, _log[_log.length - 1 - index]),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Bottom bar ----------------------------------------------------------

  /// A button's words on one line, shrunk to fit: at 320 px in French the
  /// two Expanded buttons beside the potions were too narrow, and "Relancer"
  /// broke in the middle of the word (#891).
  Widget _oneLine(String text) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, maxLines: 1, softWrap: false),
      );

  /// Mana and spells on the first line; potion/antidote, reroll and confirm
  /// (or roll) on the second -- everything the player can press, in one
  /// place, like the action bar under a Slice & Dice fight.
  Widget _buildBottomBar(
    List<_PartyMember> acting,
    bool anyDieAvailable,
    Map<String, dynamic> dice,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    PlayerSession session,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    if (_over) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
        child: _buildReturnButton(),
      );
    }
    if (_quick) return _buildQuickBar();
    final rollsLeft = _rollCap - _rollCount;
    final allLocked = acting.isNotEmpty &&
        acting.every((a) => _lockedActorIds.contains(a.id));
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_rime && _rimeSkills.isNotEmpty) ...[
            RimePassivesStrip(
              skills: _rimeSkills,
              title: tr(ref, 'rime_passives_label'),
              nameOf: (s) => tr(ref, _rimePassiveKey(s)),
              onTap: _showRimePassive,
            ),
            const SizedBox(height: 4),
          ],
          // The practice fight's coach lights the calling's meter up here.
          TutorialTarget(
            id: 'fight.meter',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ..._buildCoreBar(),
                _buildManaRow(session, skills, items),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // A tap on the row's greyed buttons during the turn counts as a
          // tap on the board (v2.10.460): a lit button always takes its own
          // tap first.
          GestureDetector(
            key: const Key('fight_grey_row'),
            behavior: HitTestBehavior.translucent,
            onTap: _greyRowTap,
            child: Row(
              children: [
                _buildConsumableButton(
                  icon: Icons.local_drink,
                  count: session.potionCount,
                  tooltip: tr(ref, 'potion_button_prefix'),
                  enabled: session.potionCount > 0 && !_rolling && !_foesBusy,
                  onTap: _usePotion,
                ),
                if (session.inventoryItemIds.contains(fireballScrollId)) ...[
                  const SizedBox(width: 6),
                  _buildConsumableButton(
                    icon: Icons.local_fire_department,
                    count: session.inventoryItemIds
                        .where((id) => id == fireballScrollId)
                        .length,
                    tooltip:
                        fireballScroll.nameFor(ref.watch(appLanguageProvider)),
                    enabled: !_rolling && !_over && !_foesBusy,
                    onTap: () => _castSpell(fireballScroll, skills, items,
                        scrollItemId: fireballScrollId),
                  ),
                ],
                if (_party.first.statusEffects.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  _buildConsumableButton(
                    icon: Icons.healing,
                    count: session.antidoteCount,
                    tooltip: tr(ref, 'antidote_button_prefix'),
                    enabled:
                        session.antidoteCount > 0 && !_rolling && !_foesBusy,
                    onTap: _useAntidote,
                  ),
                ],
                const SizedBox(width: 8),
                if (_awaitingDecision) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: (_rolling ||
                              _foePhase ||
                              _foeTurn ||
                              rollsLeft <= 0 ||
                              allLocked)
                          ? null
                          : () => _rollDice(dice, skills, items),
                      icon: const Icon(Icons.refresh, size: IconSize.s16),
                      label:
                          _oneLine('${tr(ref, 'reroll_button')} ($rollsLeft)'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: (_rolling || _foesBusy || !_allTargetsPicked)
                          ? null
                          : () {
                              if (_justHurried) return;
                              _confirmRoll(skills, items);
                            },
                      icon: const Icon(Icons.check, size: IconSize.s16),
                      label: _oneLine(tr(ref, 'confirm_roll_button')),
                    ),
                  ),
                ] else
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: (!anyDieAvailable ||
                              _rolling ||
                              _settlingRound ||
                              _landing ||
                              _foePhase ||
                              _foeTurn)
                          ? null
                          : () {
                              // A tap that hurried the turn never presses Roll
                              // as it lights (v2.10.460).
                              if (_justHurried) return;
                              _rollDice(dice, skills, items);
                            },
                      icon: _heritageRollIcon() ??
                          const Icon(Icons.casino, size: IconSize.s16),
                      // The Tower's automatic first roll: the round rolls
                      // itself (a tap still rolls at once).
                      label: _oneLine(
                        widget.modifiers.autoFirstRoll
                            ? tr(ref, 'fight_auto_rolling')
                            : acting.length > 1
                                ? '${tr(ref, 'roll_dice_button')} (${acting.length}×)'
                                : tr(ref, 'roll_dice_button'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A square icon button with a count badge -- potions and antidotes.
  Widget _buildConsumableButton({
    required IconData icon,
    required int count,
    required String tooltip,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    // The Tower's ink: a square block, a paper icon.
    final inked = TowerPanelStyle.of(context);
    return Tooltip(
      message: '$tooltip ($count)',
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(inked ? 0 : 8),
        child: Opacity(
          opacity: enabled ? 1 : 0.4,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(inked ? 0 : 8),
              border: Border.all(color: inked ? inkPaper : colorScheme.outline),
              color: inked ? inkBlack : colorScheme.surface,
            ),
            child: Stack(
              children: [
                Center(
                    child: Icon(icon,
                        size: IconSize.s16,
                        color: inked ? inkPaper : Palette.good)),
                Positioned(
                  right: 2,
                  bottom: 1,
                  child: Text(
                    '$count',
                    style: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The mana meter and one "Spells n/m" button that opens the list (the
  /// user's pick, 18 December): no chip to cut or swipe. A Drawer's starters
  /// sit by the meter as three small ready/used glyphs.
  Widget _buildManaRow(
    PlayerSession session,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
  ) {
    // The Carver has no mana: its row is the Fury bar and its arts.
    if (_carver) return _buildFuryRow();
    final known = <SpellSpec>[
      for (final id in _drawerKnownSpellIds(session))
        if (_spells[id] != null) _spells[id]!,
    ];
    return ValueListenableBuilder<int>(
      valueListenable: _drawerTick,
      builder: (context, _, __) {
        final castable = known.where(_canPaySpell).length;
        return Row(
          key: _manaRowKey,
          children: [
            _buildManaMeter(),
            if (_drawerStarters) ...[
              const SizedBox(width: 6),
              StarterGlyphs(
                ready: {
                  DrawerStarter.brimmingHand: !_drawerBrimmed,
                  DrawerStarter.openVein: !_drawerVeinUsed,
                  DrawerStarter.twoHands: !_drawerHandsUsed,
                },
                lockedFloor: {
                  for (final e in const {
                    DrawerStarter.brimmingHand: 'brim',
                    DrawerStarter.openVein: 'vein',
                    DrawerStarter.twoHands: 'hands',
                  }.entries)
                    if (!starterOpen('mage', e.value))
                      e.key: _starterFloor('mage', e.value),
                },
                onTap: _showDrawerStarters,
              ),
            ],
            const SizedBox(width: 8),
            Expanded(
              // Only the mage is told it has no spells: the others keep the
              // pool (a relic, a Mana face) without the empty line.
              child: known.isEmpty && !_drawer
                  ? const SizedBox.shrink()
                  : known.isEmpty
                      ? Text(
                          tr(ref, 'no_spells_hint'),
                          maxLines: 2,
                          style: Theme.of(context).textTheme.labelSmall,
                        )
                      : Align(
                          alignment: Alignment.centerRight,
                          // On a narrow phone the button shrinks to the room
                          // left of the meter and the glyphs, never overflows.
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: SpellsButton(
                              key: const Key('spells_button'),
                              label: tr(ref, 'spells_button_label'),
                              castable: castable,
                              known: known.length,
                              fresh: _freshSpellIds(known).isNotEmpty,
                              color: manaColor,
                              onTap: _foesBusy || _over
                                  ? null
                                  : () =>
                                      _openSpellsPanel(known, skills, items),
                            ),
                          ),
                        ),
            ),
          ],
        );
      },
    );
  }

  /// No save of what was seen, and the climb is on floor 3 or higher: a player
  /// who predates the dots.
  bool get _predatesDots =>
      ref.read(newThingsSeenProvider.notifier).absent &&
      widget.modifiers.towerFloor >= 3;

  /// The spells that arrived and have not been seen (the Tower only: the gold
  /// dot on the button, the tag on the row; new_things_provider.dart).
  Set<String> _freshSpellIds(List<SpellSpec> known) {
    if (!widget.modifiers.tower) return const {};
    final seen = ref.read(newThingsSeenProvider);
    if (seen == null) return const {};
    if (_predatesDots) {
      // Already well into the Tower when the dots came: nothing is new.
      Future.microtask(() => ref
          .read(newThingsSeenProvider.notifier)
          .seedVeteran([for (final spell in known) spell.id]));
      return const {};
    }
    return {
      for (final spell in known)
        if (!seen.contains(spell.id)) spell.id
    };
  }

  /// The calling's starters that opened and have not been seen (the (i)'s gold
  /// dot, the tag in its sheet).
  Set<String> _freshStarterIds(String calling) {
    if (!widget.modifiers.tower) return const {};
    final seen = ref.read(newThingsSeenProvider);
    if (seen == null) return const {};
    if (_predatesDots) {
      Future.microtask(
          () => ref.read(newThingsSeenProvider.notifier).seedVeteran([
                for (final id in starterOrder[calling] ?? const <String>[])
                  if (starterOpen(calling, id)) 'starter:$calling:$id'
              ]));
      return const {};
    }
    return {
      for (final id in starterOrder[calling] ?? const <String>[])
        if (starterOpen(calling, id) && !seen.contains('starter:$calling:$id'))
          id
    };
  }

  /// [child] with the gold dot on its corner when [fresh].
  Widget _withNewDot(bool fresh, Widget child) => fresh
      ? Stack(clipBehavior: Clip.none, children: [
          child,
          const Positioned(top: 4, right: 4, child: NewDot())
        ])
      : child;

  /// The open list: it rises from the meter row over the lower floor of the
  /// board (the dice and Roll stay visible); a tap casts a spell and closes
  /// it, a tap outside closes it. A Drawer's hold previews the cost on the
  /// meter, which stays in view under the list.
  Future<void> _openSpellsPanel(
    List<SpellSpec> known,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
  ) {
    // Without the meter on screen the list rises from the lower third. Places
    // are the overlay's, never the screen's (the app lies between the bars).
    final manaRect = _stripFirstRow();
    final top =
        manaRect == null ? overlaySizeOf(context).height * 0.66 : manaRect.top;
    // The new pages open it downward: its top edge under the mana row, over
    // the die strip (the foes, their plates, the hero's plate and the meter
    // stay in sight); the old pages keep it rising from the meter.
    final down = manaRect != null && (_simple || _colossus != null);
    // Never over a fighter's feet (on the giants' page the hero stands on the
    // meter's row).
    // The list takes the strip from its top (the mana row's own place: the
    // strip is short now): the mana reads in the list's first line instead.
    var downTop = down ? manaRect.top + 2 : 0.0;
    if (down) {
      final room = overlaySizeOf(context).height;
      for (final key in [
        for (final m in _party) _figureKey(m.id),
        for (final e in _enemies) _figureKey(e.key),
      ]) {
        final b = FigureAnchors.boxOf(key);
        if (b == null) continue;
        final feet = rectToOverlay(context, b).bottom;
        if (feet < room * 0.9) downTop = max(downTop, feet + 2);
      }
    }
    final lang = ref.read(appLanguageProvider);
    // What arrived and has not been seen: tagged in the list, which opens on
    // the first of them, then seen for good (new_things_provider.dart).
    final fresh = _freshSpellIds(known);
    final firstFresh = known.where((s) => fresh.contains(s.id)).firstOrNull;
    final scrollTo = GlobalKey();
    if (fresh.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final c = scrollTo.currentContext;
        if (c != null && c.mounted) {
          Scrollable.ensureVisible(c, alignment: 0.5, duration: Duration.zero);
        }
        if (mounted) {
          ref
              .read(newThingsSeenProvider.notifier)
              .markSeen(known.map((spell) => spell.id));
        }
      });
    }
    // The Tower's pages wear the iron frame (consistency PR 6), read from
    // the page: a general dialog does not carry its theme.
    final look = InkPopupLook.of(context);
    // Measured now: the tree is not walked while the sheet builds.
    final rings = _ringsRect();
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: tr(ref, 'spells_button_label'),
      barrierColor: Colors.transparent,
      transitionDuration: Motion.fast,
      transitionBuilder: (c, anim, _, child) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
              position: Tween(begin: const Offset(0, 0.06), end: Offset.zero)
                  .animate(anim),
              child: child)),
      pageBuilder: (dialogContext, _, __) {
        final scheme = Theme.of(dialogContext).colorScheme;
        Widget rowOf(SpellSpec spell, bool compact) {
          final row = SpellRow(
            freshLabel: fresh.contains(spell.id) ? tr(ref, 'new_tag') : null,
            key: Key('spell_row_${spell.id}'),
            infoKey: Key('spell_info_${spell.id}'),
            compact: compact,
            name: spell.nameFor(lang),
            cost: _spellCost(spell),
            color: look == null
                ? spellEffectColor(spell.effect)
                : spellEffectColorOnIron(spell.effect),
            enabled: _canPaySpell(spell) && !_rolling && !_over && !_foesBusy,
            affordable: _canPaySpell(spell),
            // What it does, by sign and number, beside its price.
            // (The story's page keeps its list as it was: no effect, the
            // old padding.)
            effect: !widget.modifiers.tower
                ? null
                : switch (spell.effect) {
                    SpellEffectKind.damage => (
                        (z, c) => Icon(Icons.bolt, size: z, color: c),
                        '${_spellAmountNow(spell, items)}'
                      ),
                    SpellEffectKind.heal => (
                        (z, c) => Icon(Icons.favorite, size: z, color: c),
                        '+${_spellAmountNow(spell, items)}'
                      ),
                    SpellEffectKind.block => (
                        (z, c) =>
                            Icon(Icons.shield_outlined, size: z, color: c),
                        '+${_spellAmountNow(spell, items)}'
                      ),
                    SpellEffectKind.status => (
                        (z, c) => Icon(Icons.sick, size: z, color: c),
                        ''
                      ),
                    // The game's own sign for cleansing: the antidote's (the ring's).
                    SpellEffectKind.cleanse => (
                        (z, c) => Icon(Icons.healing, size: z, color: c),
                        ''
                      ),
                  },
            needsLabel: '${tr(ref, 'spell_needs_label')} ${_spellCost(spell)}',
            // Ink one drop short: Open Nib pays it in health,
            // said on the row (the December review).
            blood: _mana < _spellCost(spell) && _veinPays(spell)
                ? tr(ref, 'spell_blood_cost')
                    .replaceAll('{n}', '$drawerVeinHealth')
                : null,
            onCast: () {
              Navigator.of(dialogContext).pop();
              _castSpell(spell, skills, items);
            },
            onHold: (held) {
              _update(() => _poolPreview = held && _drawer ? spell : null);
            },
            onInfo: () {
              if (!down) {
                _showSpellSheet(spell, items);
                return;
              }
              // One frame at a time: the list steps aside for the sheet and
              // comes back when it closes.
              Navigator.of(dialogContext).pop();
              _showSpellSheet(spell, items).then((_) {
                if (mounted && !_over && !_foesBusy) {
                  _openSpellsPanel(known, skills, items);
                }
              });
            },
          );
          return spell.id == firstFresh?.id
              ? KeyedSubtree(key: scrollTo, child: row)
              : row;
        }

        // Two columns from four spells (one while the text is large: the names
        // would be cut); the old page's list stays one.
        final twoCols = down &&
            known.length >= 4 &&
            MediaQuery.textScalerOf(dialogContext).scale(14) <= 14 * 1.15;
        final scroller = Scrollbar(
          thumbVisibility: true,
          child: SingleChildScrollView(
            child: AnimatedBuilder(
              animation: _drawerTick,
              builder: (_, __) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // The mana, where the strip's own meter lies under the list.
                  if (down)
                    Padding(
                        padding: const EdgeInsets.fromLTRB(10, 4, 10, 2),
                        child: Align(
                            alignment: Alignment.centerRight,
                            child: Row(
                                key: const Key('spells_mana'),
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(manaIcon,
                                      size: IconSize.s16, color: manaColor),
                                  const SizedBox(width: 3),
                                  Text('$_mana/$_maxMana',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color:
                                              _mana >= _maxMana && _maxMana > 0
                                                  ? inkGold
                                                  : manaColor)),
                                ]))),
                  if (twoCols)
                    for (var i = 0; i < known.length; i += 2)
                      Row(children: [
                        Expanded(child: rowOf(known[i], true)),
                        Expanded(
                            child: i + 1 < known.length
                                ? rowOf(known[i + 1], true)
                                : const SizedBox.shrink()),
                      ])
                  else
                    for (final spell in known) rowOf(spell, false),
                ],
              ),
            ),
          ),
        );
        return Stack(children: [
          Positioned(
            left: 12,
            right: 12,
            top: down ? downTop : null,
            bottom: down ? 6 : overlaySizeOf(dialogContext).height - top + 6,
            child: Material(
              key: const Key('spells_panel'),
              color: look == null ? scheme.surface : inkPopupFill,
              elevation: look == null ? 3 : 0,
              borderRadius: look == null ? BorderRadius.circular(14) : null,
              shape: look == null ? null : InkPopupBorder(pixel: look.pixel),
              clipBehavior: Clip.antiAlias,
              child: Container(
                decoration: look == null
                    ? BoxDecoration(
                        border:
                            Border.all(color: manaColor.withValues(alpha: 0.7)),
                        borderRadius: BorderRadius.circular(14),
                      )
                    : null,
                padding: look == null
                    ? const EdgeInsets.symmetric(vertical: 6)
                    // The ring's drawn edge at the sides; above and below
                    // the paper's own 6, the rows' padding keeping the
                    // words clear: the list stands no taller than the
                    // paper did, so the foe's health above stays in sight.
                    : EdgeInsets.symmetric(
                        horizontal: (InkPopupBorder(pixel: look.pixel)
                                .dimensions as EdgeInsets)
                            .left,
                        vertical: 6),
                // A long list stays on screen: it scrolls under the page's
                // top, its bar shown so one knows there is more.
                child: down
                    ? Padding(
                        // The frame's drawn ring clips what lies under it: the
                        // viewport stands inside it.
                        padding: EdgeInsets.symmetric(
                            vertical: look == null
                                ? 0
                                : max(
                                    0.0,
                                    InkPopupBorder(pixel: look.pixel).inset -
                                        6)),
                        child: _FadeAtFoot(sign: true, child: scroller))
                    : ConstrainedBox(
                        constraints:
                            BoxConstraints(maxHeight: max(120.0, top - 24)),
                        child: scroller),
              ),
            ),
          ),
          // The way out sits on the frame's top edge, in the meter row's free
          // middle (the list covers the button that opened it).
          if (down)
            Positioned(
                top: downTop - 40,
                left: _closeLeft(
                    overlaySizeOf(dialogContext).width, downTop - 40, rings),
                width: 48,
                height: 48,
                child: IconButton(
                    key: const Key('spells_close'),
                    tooltip: tr(ref, 'close_button'),
                    padding: EdgeInsets.zero,
                    alignment: const Alignment(0, 0.5),
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    icon: const DecoratedBox(
                        decoration: BoxDecoration(
                            color: Color(0xFF0E1018),
                            shape: BoxShape.circle,
                            border: Border.fromBorderSide(BorderSide(
                                color: Color(0xFF6B7F8C), width: 2))),
                        child: SizedBox(
                            width: 30,
                            height: 30,
                            child: Icon(Icons.close,
                                size: IconSize.s16, color: Colors.white70))))),
        ]);
      },
    ).whenComplete(() {
      if (mounted) _update(() => _poolPreview = null);
    });
  }

  /// What a tap on a mark, a tag or a sign says: on the new pages over the die
  /// strip (same place and frame as the spells list), the scene untouched;
  /// elsewhere the centred card.
  void _fightNotice(BuildContext c,
      {required IconData icon, required String message, Duration? duration}) {
    if (!(_simple || _colossus != null)) {
      showImmersiveNotice(c,
          icon: icon,
          message: message,
          // Until a tap (2.10.551: no timed notice); timed in the tests.
          duration: noticeStay(duration ?? const Duration(milliseconds: 2200)));
      return;
    }
    _fightNoticeShow(icon, message);
  }

  void _fightNoticeShow(IconData icon, String message) {
    unawaited(_openStripSheet<void>(
        builder: (c, close) =>
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                  padding: const EdgeInsets.only(top: 2, right: 12),
                  child: Icon(icon, size: IconSize.s16, color: Colors.white70)),
              Expanded(
                  child: Text(message,
                      style: const TextStyle(
                          fontSize: 15, height: 1.3, color: Colors.white))),
            ])));
  }

  /// Where a sheet over the die strip starts: 4 dp under the mana row, and
  /// under every fighter's feet (the hero stands on that row on the giants'
  /// page).
  double? _stripSheetTop({bool raised = false}) {
    final first = _stripFirstRow();
    final room = overlaySizeOf(context).height;
    // Under the strip's first row (the mana row, the Carver's Fury row); with
    // none on screen, from the middle: the fighters' feet still decide below.
    var top = first == null ? room * 0.5 : first.bottom + 4;
    // A raised sheet (the die's) covers the mana row and the potion, never the
    // hero nor the foes.
    if (raised) top = room * 0.3;
    for (final key in [
      for (final m in _party) _figureKey(m.id),
      for (final e in _enemies) _figureKey(e.key),
    ]) {
      final b = FigureAnchors.boxOf(key);
      if (b == null) continue;
      final feet = rectToOverlay(context, b).bottom;
      if (feet < room * 0.9) top = max(top, feet + 2);
    }
    // A raised sheet keeps off every plate too (the hero's health first), its
    // close button (it stands above the frame) included.
    if (raised) {
      void visit(Element e) {
        final k = e.widget.key;
        if (k is ValueKey<String> &&
            (k.value.startsWith('party_slot_') ||
                k.value.startsWith('enemy_slot_'))) {
          final box = e.renderObject;
          if (box is RenderBox && box.attached && box.hasSize) {
            final bottom = rectOnOverlay(context, box).bottom;
            if (bottom < room * 0.9) top = max(top, bottom + 28);
          }
        }
        e.visitChildElements(visit);
      }

      if (mounted) context.visitChildElements(visit);
    }
    return top;
  }

  /// The die strip's first row on the overlay: the mana row (or the Carver's
  /// Fury row) when it stands there, else the strip's own top 44 dp (the
  /// giants' page with an old core line), else null.
  Rect? _stripFirstRow() {
    final row = _manaRowKey.currentContext?.findRenderObject();
    if (row is RenderBox && row.attached && row.hasSize) {
      return rectOnOverlay(context, row);
    }
    final strip = _stripKey.currentContext?.findRenderObject();
    if (strip is RenderBox && strip.attached && strip.hasSize) {
      final r = rectOnOverlay(context, strip);
      // A short screen has its gauge on the ledge above the strip: the strip
      // starts with the dice, and the list may cover them from its top.
      return Rect.fromLTWH(
          r.left, r.top, r.width, overlaySizeOf(context).height < 700 ? 0 : 44);
    }
    return null;
  }

  /// A sheet over the die strip, in the spells list's place and iron frame,
  /// only as tall as [builder]'s content (it scrolls when that is longer than
  /// the room). A tap outside or the close button on the frame's edge closes it; with
  /// [pickAt] a tap in the scene may choose instead: it gets the place tapped
  /// (the overlay's) and returns the result, or null to just close.
  Future<T?> _openStripSheet<T>({
    required Widget Function(
            BuildContext dialogContext, void Function([T?]) close)
        builder,
    T? Function(Offset overlayPoint)? pickAt,
    String? label,
    bool raised = false,
    bool grow = false,
    double? topAt,
    double? growTo,
  }) {
    // [topAt]: a sheet from a set height (the effects' glossary, tall
    // version); [growTo]: how high an info sheet may grow (the plates'
    // effects panel, tall version: over the hero, under the foes' plates).
    final top = topAt ?? _stripSheetTop(raised: raised);
    // [grow] (an info sheet: a skill, a face, a foe's blow, a status, a
    // gauge; the user's note of 30 December 2026): as tall as its words need,
    // up from the strip, never higher than the die's raised sheet (under the
    // plates and the fighters' feet); it scrolls only past that.
    final highest =
        growTo ?? (grow && !raised ? _stripSheetTop(raised: true) : null);
    final look = InkPopupLook.of(context);
    final stripBox = _stripKey.currentContext?.findRenderObject();
    final stripBottom =
        stripBox is RenderBox && stripBox.attached && stripBox.hasSize
            ? rectOnOverlay(context, stripBox).bottom
            : double.infinity;
    // A dialog route does not carry the page's theme: the sheet's words wear
    // it again (the ink pages' light-on-dark text).
    final base = Theme.of(context);
    final themed = look == null
        ? base
        : base.copyWith(
            textTheme: base.textTheme
                .apply(bodyColor: inkPopupText, displayColor: inkPopupText));
    // An info sheet's words a step larger: it has the room now.
    // Only where it has room to grow: on a short phone or the giants' page,
    // a larger letter would only scroll more.
    final roomy = highest != null && top != null && highest < top - 24;
    final pageTheme = !roomy
        ? themed
        : themed.copyWith(
            textTheme: themed.textTheme.apply(fontSizeFactor: 1.1));
    // Measured now: the tree is not walked while the sheet builds.
    final rings = _ringsRect();
    if (raised) fightRingWordsHidden.value = true;
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: pickAt == null,
      barrierLabel: label ?? tr(ref, 'close_button'),
      barrierColor: Colors.transparent,
      transitionDuration: Motion.fast,
      transitionBuilder: (c, anim, _, child) =>
          FadeTransition(opacity: anim, child: child),
      pageBuilder: (dialogContext, _, __) {
        final size = overlaySizeOf(dialogContext);
        final at = top ?? size.height * 0.5;
        final grows = highest != null && highest < at;
        void close([T? value]) => Navigator.of(dialogContext).pop(value);
        Widget closeButton() => IconButton(
            key: const Key('strip_sheet_close'),
            tooltip: tr(ref, 'close_button'),
            padding: EdgeInsets.zero,
            alignment: const Alignment(0, 0.5),
            onPressed: close,
            icon: const DecoratedBox(
                decoration: BoxDecoration(
                    color: Color(0xFF0E1018),
                    shape: BoxShape.circle,
                    border: Border.fromBorderSide(
                        BorderSide(color: Color(0xFF6B7F8C), width: 2))),
                child: SizedBox(
                    width: 30,
                    height: 30,
                    child: Icon(Icons.close,
                        size: IconSize.s16, color: Colors.white70))));
        final ringV = look == null
            ? 0.0
            : max(0.0, InkPopupBorder(pixel: look.pixel).inset - 6);
        return Theme(
            data: pageTheme,
            child: Stack(children: [
              if (pickAt != null)
                Positioned.fill(
                    child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapUp: (d) => close(pickAt(d.localPosition)))),
              Positioned(
                  left: 12,
                  right: 12,
                  top: grows ? null : at,
                  bottom: grows ? 6 : null,
                  child: _withClose(
                      grows,
                      _closeLeft(size.width, at - 40, rings) - 12,
                      closeButton(),
                      ConstrainedBox(
                          // Fills the strip: nothing of the strip shows under a short
                          // sheet. An info sheet grows up to [highest].
                          constraints: BoxConstraints(
                              minHeight: min(max(80.0, size.height - at - 6),
                                  max(80.0, stripBottom - at)),
                              maxHeight: max(80.0,
                                  size.height - (grows ? highest : at) - 6)),
                          child: Material(
                              key: const Key('strip_sheet'),
                              color: look == null
                                  ? Theme.of(dialogContext).colorScheme.surface
                                  : inkPopupFill,
                              shape: look == null
                                  ? null
                                  : InkPopupBorder(pixel: look.pixel),
                              clipBehavior: Clip.antiAlias,
                              child: Padding(
                                  // Close to the frame: the sheet has little room.
                                  padding: EdgeInsets.fromLTRB(
                                      look == null
                                          ? 8
                                          : (InkPopupBorder(pixel: look.pixel)
                                                      .dimensions as EdgeInsets)
                                                  .left +
                                              8,
                                      ringV + 8,
                                      look == null
                                          ? 8
                                          : (InkPopupBorder(pixel: look.pixel)
                                                      .dimensions as EdgeInsets)
                                                  .right +
                                              8,
                                      ringV + 4),
                                  child: _FadeAtFoot(
                                      sign: true,
                                      child: Scrollbar(
                                          thumbVisibility: true,
                                          child: SingleChildScrollView(
                                              // Clear of the scrollbar's thumb.
                                              padding: const EdgeInsets.only(
                                                  right: 8),
                                              child: Builder(
                                                  builder: (inner) =>
                                                      builder(inner, close)))))))))),
              if (!grows)
                Positioned(
                    top: at - 40,
                    left: _closeLeft(size.width, at - 40, rings),
                    width: 48,
                    height: 48,
                    child: closeButton()),
            ]));
      },
    ).whenComplete(() => fightRingWordsHidden.value = false);
  }

  /// A page's own sheet (a fighter's, a spell's, the log, a rule): on the new
  /// pages over the die strip, in the place and frame of the spells list, so
  /// the hero, the foes and their plates stay in sight (it scrolls when long);
  /// elsewhere the ink bottom sheet.
  Future<T?> _inkSheet<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool scrollControlled = true,
    double? maxWidth,
    bool raised = false,
  }) {
    if (!(_simple || _colossus != null)) {
      return showInkSheet<T>(
          context: context,
          builder: builder,
          scrollControlled: scrollControlled,
          maxWidth: maxWidth);
    }
    return _openStripSheet<T>(
        builder: (c, close) => builder(c),
        raised: raised && fightDieSheetRaised,
        grow: true);
  }

  /// A plain modal sheet of the page's own (the hero's): over the die strip on
  /// the new pages, a bottom sheet elsewhere.
  Future<T?> _hereSheet<T>(WidgetBuilder builder) =>
      (_simple || _colossus != null)
          ? _openStripSheet<T>(builder: (c, close) => builder(c), grow: true)
          : showModalBottomSheet<T>(context: context, builder: builder);

  /// Where the close button of a sheet over the die strip stands (its left
  /// edge): in the middle, the meter row's free part; on the giants' page at
  /// the right, since the calling's line stands in the middle there.
  double _closeLeft(double width, double top, Rect? rings) {
    final placed = _colossus == null
        ? (width - 48) / 2
        // On a short screen the potion stands at the right edge: the button
        // keeps left of it, right of the calling's line.
        : overlaySizeOf(context).height < 700
            ? width * 0.66
            : width - 12 - 56;
    // The potion and antidote rings: where the button's box would stand on
    // them (a narrow phone, the giant's page; #1966), it moves 8 left of them.
    if (rings == null || !Rect.fromLTWH(placed, top, 48, 48).overlaps(rings)) {
      return placed;
    }
    return max(12.0, rings.left - 8 - 48);
  }

  /// The potion and antidote rings on the page, as drawn (null with none).
  Rect? _ringsRect() {
    const keys = {
      'simple_potion',
      'simple_antidote',
      'colossus_potion',
      'colossus_antidote',
    };
    Rect? found;
    void visit(Element e) {
      final k = e.widget.key;
      if (k is ValueKey<String> && keys.contains(k.value)) {
        final box = e.renderObject;
        if (box is RenderBox && box.attached && box.hasSize) {
          final r = box.localToGlobal(Offset.zero) & box.size;
          found = found == null ? r : found!.expandToInclude(r);
        }
      }
      e.visitChildElements(visit);
    }

    if (mounted) context.visitChildElements(visit);
    return found;
  }

  Widget _buildManaMeter() {
    // The ink the Ink Pump's jet brings counts up on the crescent's frame.
    final mana =
        _hpTimers.containsKey('goblin_mana') ? (_manaHold ?? _mana) : _mana;
    final showPips = _maxMana <= 10 && !_drawer;
    // The Drawer's pool is plain Mana, not the Ash Well of its old core.
    final well = _core.core == ProfessionCore.ashWell && !_drawer;
    return Tooltip(
      message: well
          ? '${tr(ref, 'ash_well_label')} $mana / $_maxMana\n${tr(ref, 'ash_well_tip')}'
          : '${tr(ref, 'mana_label')} $mana / $_maxMana',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(manaIcon, size: IconSize.s16, color: manaColor),
          const SizedBox(width: 2),
          // The Ash Well: named, and said empty while it still is.
          if (well) ...[
            Text(
              mana == 0
                  ? '${tr(ref, 'ash_well_label')} · ${tr(ref, 'ash_well_empty')}'
                  : tr(ref, 'ash_well_label'),
              key: const Key('ash_well_label'),
              style: TextStyle(
                  fontSize: 10,
                  fontStyle: FontStyle.italic,
                  color: manaColor.withValues(alpha: 0.85)),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            '$mana/$_maxMana',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                // A full pool says so in gold (no word) on the new pages.
                color: (_simple || _colossus != null) &&
                        _maxMana > 0 &&
                        mana >= _maxMana
                    ? inkGold
                    : manaColor),
          ),
          if (_drawer && _maxMana <= 10) ...[
            const SizedBox(width: 4),
            ValueListenableBuilder<int>(
              valueListenable: _drawerTick,
              builder: (_, __, ___) => _buildPoolMeter(),
            ),
          ],
          if (showPips) ...[
            const SizedBox(width: 4),
            for (var i = 0; i < _maxMana; i++)
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(right: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      i < mana ? manaColor : manaColor.withValues(alpha: 0.2),
                ),
              ),
          ],
        ],
      ),
    );
  }

  /// The Tower floor that opens [calling]'s starter [id] (1, then 5, 10).
  int _starterFloor(String calling, String id) {
    final i = starterOrder[calling]?.indexOf(id) ?? 0;
    return switch (i) {
      0 => 1,
      1 => starterSecondFloor,
      _ => starterThirdFloor
    };
  }

  /// A calling's starters as glyphs, in unlock order: locked (the floor on
  /// it) until their floor, then ready or used ([m]: an icon and, where the
  /// starter has a state, whether it is used).
  List<CoreStarterSpec> _coreStarters(
      String calling, Map<String, (IconData, bool?)> m) {
    return [
      for (final id in starterOrder[calling] ?? const <String>[])
        if (m[id] != null)
          CoreStarterSpec(
            calling: calling,
            id: id,
            icon: m[id]!.$1,
            floor: _starterFloor(calling, id),
            state: !starterOpen(calling, id)
                ? StarterState.locked
                : (m[id]!.$2 ?? false)
                    ? StarterState.used
                    : StarterState.ready,
          ),
    ];
  }

  /// "Ready: Quick Hands · Twist the Knife": the starters open on this floor
  /// and still to use, by name (nothing when none is).
  List<String> _startersCaption(String calling, List<String> ids) {
    final used = switch (calling) {
      'rogue' => {'quick': _edgeApi?.quickUsed() ?? false},
      'cleric' => {'ward': _fireApi?.wardUsed() ?? false},
      _ => {
          'breath': _aimApi?.breathUsed() ?? false,
          'patience': _aimApi?.patienceUsed() ?? false,
        },
    };
    final ready = [
      for (final id in ids)
        if (starterOpen(calling, id) && !(used[id] ?? false))
          tr(ref, 'starter_${calling}_$id'),
    ];
    return ready.isEmpty
        ? const []
        : ['${tr(ref, 'starters_ready')}: ${ready.join(' · ')}'];
  }

  /// The sheet that names a calling's three starters (its (i)).
  Future<void> _showCoreStarters(String calling, String titleKey,
      {String? rule}) {
    final fresh = _freshStarterIds(calling);
    if (fresh.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(newThingsSeenProvider.notifier).markSeen([
          for (final id in starterOrder[calling] ?? const <String>[])
            if (starterOpen(calling, id)) 'starter:$calling:$id'
        ]);
      });
    }
    return _inkSheet<void>(
      context: context,
      scrollControlled: false,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return SafeArea(
          child: Padding(
            key: const Key('core_starters_sheet'),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The calling's rule first, when the page has it (the new page).
                if (rule != null) ...[
                  Text(rule, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 12),
                ],
                Text(tr(ref, 'drawer_starters_title'),
                    style: theme.textTheme.titleMedium),
                for (final id in starterOrder[calling] ?? const <String>[]) ...[
                  const SizedBox(height: 12),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CoreStarterPicture(
                        CoreStarterSpec(
                            calling: calling,
                            id: id,
                            icon: Icons.help_outline,
                            state: StarterState.ready),
                        size: 32),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Flexible(
                                child: Text(
                                    '${tr(ref, 'starter_${calling}_$id')} · '
                                    '${starterOpen(calling, id) ? tr(ref, 'drawer_starter_ready') : tr(ref, 'starter_locked').replaceAll('{n}', '${_starterFloor(calling, id)}')}',
                                    style: theme.textTheme.titleSmall)),
                            if (fresh.contains(id)) ...[
                              const SizedBox(width: 8),
                              NewTag(tr(ref, 'new_tag'))
                            ]
                          ]),
                          Text(tr(ref, 'starter_${calling}_${id}_tip'),
                              style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ]),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  /// The rogue's Edge, the cleric's Fire or the ranger's Aim above the mana
  /// row (widgets/core_bars.dart); nothing for the other callings. Each shows
  /// only while its calling's core is live in this fight.
  List<Widget> _buildCoreBar() {
    // An Inker's Edge or a Tracker's Aim asleep in the Green Descent
    // (EncounterModifiers.towerCoreSleeps): one line in the bar's place.
    if (widget.modifiers.tower && widget.modifiers.towerCoreSleeps) {
      return [
        Padding(
          key: const Key('fight_core_sleeps'),
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            tr(ref, 'core_sleeps_line').replaceAll(
                '{core}',
                tr(
                    ref,
                    ref.read(playerSessionProvider).professionId ==
                            inkerCallingId
                        ? 'edge_label'
                        : 'aim_label')),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ),
      ];
    }
    if (!_inker && !_kindler && !_tracker) return const [];
    final tick = _inker
        ? _inkerTick
        : _kindler
            ? _kindlerTick
            : _trackerTick;
    final heroes = _party.where((m) => m.isPlayer);
    return [
      if (heroes.isNotEmpty)
        CorePopHost(
          listenable: tick,
          value: () => _inker
              ? _inkerEdge
              : _kindler
                  ? _core.fire
                  : _trackerAim,
          label: tr(
                  ref,
                  _inker
                      ? 'edge_label'
                      : _kindler
                          ? 'fire_label'
                          : 'aim_label')
              .toUpperCase(),
          color: _inker
              ? Palette.edgeSteel
              : _kindler
                  ? Palette.flame.shade900
                  : Palette.aimGreen,
          anchor: _memberAimKey(heroes.first.id),
          middle: !FigureAnchors.hasSprite(_figureKey(heroes.first.id)),
        ),
      PayoffFlare(
          trigger: _payoffFlare,
          enabled: _effectsOn,
          child: ValueListenableBuilder<int>(
            valueListenable: tick,
            builder: (context, _, __) {
              if (_inker) {
                return CoreBar(
                  onDark: TowerPanelStyle.of(context),
                  title: tr(ref, 'edge_label'),
                  pip: CorePip.dagger,
                  count: _inkerEdge,
                  top: inkerEdgeTop,
                  color: Palette.edgeSteel,
                  readyLabel: tr(ref, 'edge_ready'),
                  captions: _startersCaption(
                      'rogue', const ['quick', 'twist', 'lowblow']),
                  starters: _coreStarters('rogue', {
                    'quick': (Icons.back_hand_outlined, _edgeApi?.quickUsed()),
                    'twist': (Icons.content_cut, null),
                    'lowblow': (Icons.trending_down, null),
                  }),
                  onInfo: () => _showCoreStarters('rogue', 'edge_label'),
                );
              }
              if (_kindler) {
                final cap = _fireApi?.cap() ?? 0;
                return CoreBar(
                  onDark: TowerPanelStyle.of(context),
                  title: tr(ref, 'fire_label'),
                  pip: CorePip.flame,
                  count: _core.fire.clamp(0, cap),
                  top: cap,
                  color: Palette.flame.shade900,
                  showCount: true,
                  readyLabel: tr(ref, 'fire_full'),
                  captions: [
                    if (_core.fire > 0) tr(ref, 'fire_hint'),
                    ..._startersCaption(
                        'cleric', const ['ward', 'coals', 'sanctuary']),
                  ],
                  starters: _coreStarters('cleric', {
                    'ward': (Icons.shield_outlined, _fireApi?.wardUsed()),
                    'coals': (Icons.local_fire_department_outlined, null),
                    'sanctuary': (Icons.add_circle_outline, null),
                  }),
                  onInfo: () => _showCoreStarters('cleric', 'fire_label'),
                );
              }
              return CoreBar(
                onDark: TowerPanelStyle.of(context),
                title: tr(ref, 'aim_label'),
                pip: CorePip.reticle,
                count: _trackerAim,
                top: trackerAimTop,
                color: Palette.aimGreen,
                // Only while the face on the table would fire it (#1814): the
                // next strike to land scatters a full Aim.
                readyLabel:
                    _trackerShotOnTable() ? tr(ref, 'aim_called_shot') : null,
                warn: (_aimApi?.nextScatters() ?? false)
                    ? tr(ref, 'aim_scatter_warn')
                    : null,
                captions: _startersCaption(
                    'ranger', const ['breath', 'hobble', 'patience']),
                starters: _coreStarters('ranger', {
                  'breath': (Icons.air, _aimApi?.breathUsed()),
                  'hobble': (Icons.call_split, null),
                  'patience': (Icons.hourglass_empty, _aimApi?.patienceUsed()),
                }),
                onInfo: () => _showCoreStarters('ranger', 'aim_label'),
              );
            },
          )),
      const SizedBox(height: 4),
    ];
  }

  /// How many chips the Fury row shows now (Blood Price and the arts), as
  /// [_buildFuryRow] builds them.
  int _furyChipCount() {
    final api = _furyApi;
    if (api == null) return 0;
    return (_carverPriceOn && api.canPayPrice() ? 1 : 0) +
        [
          'brace',
          'shoulderIn',
          'ram',
        ].where(api.isArtUnlocked).length;
  }

  /// Whether the giants' page draws the arts on two rows: four chips on a
  /// phone narrower than 400 dp (QA's last giants' sheets).
  bool get _colossusArtRows =>
      _colossus != null &&
      _carver &&
      MediaQuery.sizeOf(context).width < 400 &&
      _furyChipCount() >= 4;

  /// [child], scaled down to its slot's width when [fit] (never up).
  Widget _fitIf(bool fit, Widget child) => fit
      ? FittedBox(
          fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: child)
      : child;

  /// The Carver's Fury bar and chips (widgets/fury_meter.dart; carver_core.dart's
  /// hooks): Blood Price while it can be paid, Bastion's arts in the kit.
  /// [part]: on the simple page the meter line and the arts row are placed
  /// apart: 'meter' draws the meter (and Blood Price) alone, 'arts' the arts.
  Widget _buildFuryRow({bool scrollArts = false, String? part}) {
    final api = _furyApi;
    return ValueListenableBuilder<int>(
      valueListenable: _carverTick,
      builder: (context, _, __) {
        final fury = _core.fury;
        final spend = _furySpendPreview;
        String? line;
        var hot = false;
        if (spend > 0) {
          final left = (fury - spend).clamp(0, furyMax);
          line = '$fury→$left';
          if (fury >= furyMax && left < furyMax) {
            line = '$line ${tr(ref, 'fury_delays_heavy')}';
            hot = true;
          }
        } else if (_furyGainPreview) {
          line = '$fury→$furyMax';
        }
        final chips = <Widget>[
          if (api != null && _carverPriceOn && api.canPayPrice())
            _furyChip(
              keyName: 'blood_price',
              name: tr(ref, 'fury_blood_price'),
              tipKey: 'fury_blood_price_tip',
              cost: 0,
              color: Palette.flame.shade900,
              enabled: true,
              short: false,
              gain: true,
              onUse: api.payPrice,
            ),
          if (api != null)
            for (final art in const [
              ('brace', 'fury_art_brace', 2),
              ('shoulderIn', 'fury_art_shoulder_in', 2),
              ('ram', 'fury_art_ram', 4),
            ])
              if (api.isArtUnlocked(art.$1))
                _furyChip(
                  keyName: art.$1,
                  name: tr(ref, art.$2),
                  // Dimmed because it would do nothing now: its reason.
                  tipKey: api.artDud(art.$1) ?? '${art.$2}_tip',
                  cost: art.$3,
                  color: switch (art.$1) {
                    'brace' => const Color(0xFF3C6E96),
                    'shoulderIn' => const Color(0xFF7846A0),
                    _ => const Color(0xFFBE5028),
                  },
                  enabled: api.canUseArt(art.$1),
                  short: fury < art.$3,
                  onUse: () => api.useArt(art.$1),
                ),
        ];
        final price = chips.isNotEmpty &&
                api != null &&
                _carverPriceOn &&
                api.canPayPrice()
            ? chips.first
            : null;
        final arts = price == null ? chips : chips.sublist(1);
        if (part == 'arts') {
          // The split row (the Tower's page, the giants'): Blood Price is a
          // chip among the arts, never a second line under the meter (it
          // broke the 44 dp gauge line by 6 px).
          // Every chip whole (QA's last giants' sheets: "Ram" ran off at
          // 800 in English, four chips at 640 in French): the row draws a
          // little smaller where it would not fit, never past the edge.
          final row = [if (price != null) price, ...arts];
          if (_colossus != null) {
            // The giants' page: never under 10 dp of text (a chip's 11 drawn
            // at 10/11 at least); what would need more goes to a second row.
            return LayoutBuilder(
                builder: (context, box) => FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                        constraints:
                            BoxConstraints(maxWidth: box.maxWidth * 11 / 10),
                        child: Wrap(
                            key: const Key('fury_arts_rows'),
                            runSpacing: 2,
                            children: row))));
          }
          return FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(children: row));
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 6,
              children: [
                PayoffFlare(
                    trigger: _payoffFlare,
                    enabled: _effectsOn,
                    // The meter alone in its slot (the Tower's and giants'
                    // pages): a long word after the notches ("LOURD…") draws
                    // it a little smaller rather than past the slot.
                    child: _fitIf(
                        part == 'meter',
                        FuryMeter(
                          onDark: TowerPanelStyle.of(context),
                          fury: fury,
                          overflow: _carverOverflow,
                          spend: spend,
                          gain: _furyGainPreview ? furyMax - fury : 0,
                          title: tr(ref, 'fury_label').toUpperCase(),
                          heavyLabel: tr(ref, 'fury_heavy'),
                          overLabel: tr(ref, 'fury_over'),
                          line: line,
                          lineHot: hot,
                        ))),
                const SizedBox(width: 8),
                if (price != null && part == null) price,
              ],
            ),
            if (arts.isNotEmpty && part == null) ...[
              const SizedBox(height: 6),
              // The arts stay direct chips (once a round, the decision itself):
              // they wrap rather than hide behind a swipe; on the simple
              // page they are one row that scrolls.
              if (scrollArts)
                SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: arts))
              else
                Wrap(runSpacing: 6, children: arts),
            ],
          ],
        );
      },
    );
  }

  Widget _furyChip({
    required String keyName,
    required String name,
    required String tipKey,
    required int cost,
    required Color color,
    required bool enabled,
    required bool short,
    required VoidCallback onUse,
    bool gain = false,
  }) {
    return FuryChip(
      onDark: TowerPanelStyle.of(context),
      // Two rows of arts on the giants' page: a thin tap margin, so both
      // rows stand whole in the strip (each chip as tall as on the page).
      tapPad:
          _colossus != null ? (_colossusArtRows ? 3 : 9) : (_simple ? 7 : 0),
      compact: (_simple || _colossus != null) &&
          MediaQuery.sizeOf(context).width < 400,
      key: Key('fury_chip_$keyName'),
      infoKey: Key('fury_info_$keyName'),
      name: name,
      cost: cost,
      color: color,
      enabled: enabled,
      short: short,
      onUse: onUse,
      // The new pages: a dimmed art says why at a tap (Core's artDud reason).
      onDisabledTap: (_simple || _colossus != null) &&
              !enabled &&
              tipKey.startsWith('bastion_dud')
          ? () =>
              _fightNotice(context, icon: Icons.block, message: tr(ref, tipKey))
          : null,
      onHold: (held) => _update(() {
        _furySpendPreview = held && !gain ? cost : 0;
        _furyGainPreview = held && gain;
      }),
      onInfo: () => _showFuryChipSheet(name, tipKey, cost),
    );
  }

  Future<void> _showFuryChipSheet(String name, String tipKey, int cost) {
    return _inkSheet<void>(
      context: context,
      scrollControlled: false,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return SafeArea(
          child: Padding(
            key: const Key('fury_chip_sheet'),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleMedium),
                if (cost > 0)
                  Text(
                      '${tr(ref, 'fury_costs')} $cost ${tr(ref, 'fury_label')}',
                      style: theme.textTheme.labelSmall),
                const SizedBox(height: 8),
                Text(tr(ref, tipKey), style: theme.textTheme.bodyMedium),
                const SizedBox(height: 6),
                Text(tr(ref, 'fury_once_round'),
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        );
      },
    );
  }

  /// The Drawer's pool pips (widgets/pool_meter.dart), with a held spell
  /// chip's cost previewed on them.
  Widget _buildPoolMeter() {
    final spell = _poolPreview;
    String? line;
    var spend = 0;
    if (spell != null) {
      final cost = _spellCost(spell);
      if (_mana >= cost) {
        spend = cost;
        final left = _mana - cost;
        line = '$_mana→$left '
            '${tr(ref, left == 0 ? 'pool_empty' : 'pool_dry')}';
      } else {
        line = '${tr(ref, 'pool_need')} $cost';
      }
    }
    return PoolMeter(
      onDark: TowerPanelStyle.of(context),
      mana: _mana,
      maxMana: _maxMana,
      overflow: _drawerOverflow,
      spend: spend,
      fullLabel: tr(ref, 'pool_full'),
      showFull: !(_simple || _colossus != null),
      overLabel: tr(ref, 'pool_over'),
      spiltLabel: tr(ref, 'pool_spilt'),
      spendLine: line,
    );
  }

  /// A spell's full description, numbers as they'd land right now.
  Future<void> _showSpellSheet(SpellSpec spell, Map<String, dynamic> items) {
    final lang = ref.read(appLanguageProvider);
    final amount = _spellAmountNow(spell, items);
    final status = spellStatusFor(spell, level: _playerLevel);
    final color = spellEffectColor(spell.effect);
    return _inkSheet<void>(
      context: context,
      scrollControlled: false,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: (_simple || _colossus != null)
                ? EdgeInsets.zero
                : const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(spellEffectIcon(spell.effect),
                        color: color, size: IconSize.s32),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(spell.nameFor(lang),
                          style: theme.textTheme.titleMedium),
                    ),
                    const Icon(manaIcon, size: IconSize.s16, color: manaColor),
                    const SizedBox(width: 2),
                    Text('${_spellCost(spell)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: manaColor)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(spell.descriptionFor(lang),
                    style: theme.textTheme.bodyMedium),
                const SizedBox(height: 6),
                Text(
                  '${trFor(lang, spellEffectLabelKey(spell.effect))}'
                  '${amount > 0 ? ' $amount' : ''}'
                  ' · ${trFor(lang, spellTargetLabelKey(spell.target))}'
                  '${spell.element != 'None' ? ' · ${elementLabel(spell.element, lang)}' : ''}',
                  style: theme.textTheme.bodySmall,
                ),
                // The status it gives is in its sentence ("+2 Chill"): the
                // fight's own line ("The enemy is chilled! (1)") said it again,
                // with its turns as a bare number (the user's note of 30
                // December 2026). A poison keeps it: its strength ("1 x 3")
                // is said nowhere else.
                if (status != null && status.type == StatusEffectType.poison)
                  Text(
                    '${_statusInflictedMessage(status, trFor(lang, 'the_enemy_label'), lang)}'
                    ' (${status.magnitude} x ${status.remainingTurns})',
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// [c] lightened towards white until it reads on [bg] at 4.5:1 (WCAG AA).
Color _legibleOn(Color c, Color bg) {
  double ratio(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    return (max(la, lb) + .05) / (min(la, lb) + .05);
  }

  var out = c;
  for (var i = 0; i < 10 && ratio(out, bg) < 4.5; i++) {
    out = Color.lerp(out, Colors.white, .12)!;
  }
  return out;
}

/// [child] (a scrolling list) with a fade over its foot while more lies below,
/// so the cut last row reads as "there is more".
class _FadeAtFoot extends StatefulWidget {
  const _FadeAtFoot({required this.child, this.sign = false});
  final Widget child;

  /// A small arrow at the foot's corner too (the sheets): it scrolls.
  final bool sign;

  @override
  State<_FadeAtFoot> createState() => _FadeAtFootState();
}

class _FadeAtFootState extends State<_FadeAtFoot> {
  bool _more = false;

  bool _read(ScrollMetrics m) {
    final more = m.extentAfter > 4;
    if (more != _more) setState(() => _more = more);
    return false;
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
        NotificationListener<ScrollMetricsNotification>(
            onNotification: (n) => _read(n.metrics),
            child: NotificationListener<ScrollNotification>(
                onNotification: (n) => _read(n.metrics), child: widget.child)),
        if (_more)
          Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 12,
              child: IgnorePointer(
                  child: DecoratedBox(
                      key: const Key('spells_fade'),
                      decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                            inkPopupFill.withValues(alpha: 0.1),
                            inkPopupFill,
                          ]))))),
        if (_more && widget.sign)
          const Positioned(
              right: 2,
              bottom: 0,
              child: IgnorePointer(
                  child: Icon(Icons.keyboard_arrow_down,
                      key: Key('sheet_more'),
                      size: IconSize.s16,
                      color: inkGold))),
      ]);
}

/// A growing info sheet with its close button on its top edge (the button
/// follows the sheet up, its box half over the frame as on the strip's
/// sheet); [grows] false: the sheet alone (its button stands by itself).
Widget _withClose(bool grows, double left, Widget button, Widget sheet) {
  if (!grows) return sheet;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: 40,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
              left: max(0.0, left),
              top: 0,
              width: 48,
              height: 48,
              child: button),
        ]),
      ),
      sheet,
    ],
  );
}
