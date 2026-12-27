part of '../fight_screen.dart';

/// Finishing the fight: rewards, loot, the aftermath and leaving.
extension _FightRewards on _FightScreenState {
  /// Edit mode's shortcut: every enemy drops and the fight is won as if
  /// played out, with its rewards, chest and aftermath.
  void _autoWin(Map<String, dynamic> skills, Map<String, dynamic> items) {
    if (_over) return;
    if (!_started) _startFight(skills, items);
    _update(() {
      for (final enemy in _enemies) {
        enemy.currentHealth = 0;
      }
      _currentFaces.clear();
      _awaitingDecision = false;
      _log.add(
        _LogEntry(
          trFor(ref.read(appLanguageProvider), 'edit_auto_win_log'),
          _LogKind.info,
        ),
      );
    });
    _finishFight(won: true);
  }

  Future<void> _finishFight({required bool won}) async {
    // A round still settling when the fight already ended (edit mode's
    // auto-win) must not settle it a second time.
    if (_over) return;
    _update(() {
      _over = true;
      _won = won;
      if (won && widget.modifiers.tower) {
        _felledBosses.addAll([
          for (final e in _enemies)
            if (isBossEnemy(e.enemyId, e.data)) e.key,
        ]);
      }
    });
    // The foes as the fight ended (the "so close" line, fight_recap.dart).
    _events.fightEnded(
      FightEndedEvent(
        won: won,
        foeHealth: [for (final e in _enemies) max(0, e.currentHealth)],
        foeMaxHealth: [for (final e in _enemies) e.maxHealth],
      ),
    );
    try {
      await _settleFight(won: won);
      widget.onFinished?.call(won);
      // The Tower's death moment reads what onFinished just learned.
      if (mounted && !won && widget.towerDeathLine != null) _update(() {});
    } catch (error, stack) {
      // A reward that failed to pay (a save that threw) never strands the
      // party on a fight already over: the error is reported and the way
      // out opens, with nothing paid twice.
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'fight'),
      );
      if (mounted && !_settled) _update(() => _settled = true);
    }
  }

  /// What the fight leaves once it is over (see [_finishFight]): the
  /// outcome noted, the Ash Well drained, then [_settleWin] (the rewards)
  /// or [_settleLoss] (the cost).
  Future<void> _settleFight({required bool won}) async {
    _noteFightOutcome(won);

    final notifier = ref.read(playerSessionProvider.notifier);
    final player = _party.firstWhere((m) => m.isPlayer);
    // The mage's Ash Well: what is left of it after a win heals, and the
    // well is empty for the next fight (profession_cores.dart).
    if (won && _core.core == ProfessionCore.ashWell && _mana > 0) {
      player.currentHealth = min(
        player.maxHealth,
        player.currentHealth + ashWellHeal(_mana, player.maxHealth),
      );
      _mana = 0;
      unawaited(notifier.setMana(0));
    }
    if (won) {
      await _settleWin(notifier, player);
    } else {
      await _settleLoss(notifier, player);
    }
  }

  /// What this fight left behind, for the next scene's opening line.
  void _noteFightOutcome(bool won) {
    ref.read(lastFightOutcomeProvider.notifier).state = FightOutcome(
      won: won,
      enemyNames: [for (final e in _enemies) e.displayName],
      isElite: _isElite,
      isHunt: widget.modifiers.isHunt,
      isBoss:
          widget.modifiers.isZoneBoss ||
          _enemies.any((e) => e.phases.isNotEmpty),
      phasesCrossed: _phasesCrossed,
      knockedOutAllyName: _lastKnockedOutAllyName,
      flawless: !_potionUsed && !_anyKnockedOut,
      rounds: max(1, _roundsStarted),
      chapter: _chapter,
    );
  }

  /// A won fight: the spoils, the chest, the save, the log and the way out.
  Future<void> _settleWin(
    PlayerSessionNotifier notifier,
    _PartyMember player,
  ) async {
    // Every enemy that died (or fled) in this fight -- a pack's rewards
    // are summed across all of them, not just the one FightScreen was
    // originally constructed with.
    final defeated = _enemies.where((e) => !e.isAlive).toList();
    // The ladder's chest, then its place rules (feature_unlocks.dart).
    await notifier.noteFightWonOnLadder(tutorial: widget.modifiers.tutorial);
    if (!mounted) return;
    // A rival's hunter beaten yields: spared or finished
    // (hunter_mercy.dart). Spared, it keeps its gold and its loot.
    final spared = await _settleHunter(defeated);
    if (!mounted) return;
    var goldGain = 0;
    var xpGain = 0;
    // The last fall feeds a kill-heal sign before the health is saved.
    final signLog = <_LogEntry>[];
    _feedSignKills(signLog, ref.read(appLanguageProvider));
    // A boss beaten brings an offer from the clans (see offers.dart); a
    // hunt's quarry leaves a drop of Titan's Blood (see signs.dart), an
    // Elite sometimes. Not in the Tower (v1.910, QA's run): its wardens
    // and bosses are bosses, but the Tower has its own oath cards, and the
    // story's offer dialog, queued on the Tower's detached session, waited
    // for ever over the won fight.
    final bossBeaten =
        !widget.modifiers.isTest &&
        !widget.modifiers.tower &&
        (widget.modifiers.isZoneBoss ||
            defeated.any(
              (e) =>
                  !e.fled &&
                  (isBossEnemy(e.enemyId, e.data) ||
                      e.phases.isNotEmpty ||
                      zoneBossEnemyIds.contains(e.enemyId)),
            ));
    final titanBlood = widget.modifiers.isTest
        ? 0
        : widget.modifiers.isHunt ||
              (_isElite && _random.nextDouble() < eliteTitanBloodChance)
        ? 1
        : 0;
    // An Elite always drops its trophy on top of the spoils chest -- the
    // guaranteed "that was worth it" payoff for the harder fight, on top
    // of the reward multiplier applied per enemy and the chest's own
    // Silver floor. Elite is solo-only, so this never double-applies.
    // A boss -- a story duel, a solo-only unique, a zone's own (see
    // dropsBossTrophy), the one an expedition's boss fight is for --
    // leaves a Champion's Trophy, what the Hammersmith takes to inscribe
    // a die face (see face_smithing.dart). A test fight leaves nothing.
    final loot = <String>[
      if (_isElite) 'elite_trophy',
      if (!widget.modifiers.isTest)
        for (final enemy in defeated)
          if (!enemy.fled &&
              (dropsBossTrophy(enemy.enemyId) ||
                  (widget.modifiers.isZoneBoss && enemy == _enemies.first)))
            bossTrophyId,
    ];
    final session = ref.read(playerSessionProvider);
    final items = ref.read(localizedDbProvider(itemsSchema)).value ?? const {};
    final professions =
        ref.read(localizedDbProvider(professionsSchema)).value ?? const {};
    final preferredScalingStat =
        (professions[session.professionId]
                as Map<String, dynamic>?)?['preferredScalingStat']
            ?.toString() ??
        '';
    final rewardMultiplier =
        widget.modifiers.rewardMultiplier *
        chapterRewardMultiplier(_chapter) *
        goalRewardMultiplier(_goal.kind);
    final tally = _tallyDefeated(
      defeated,
      session,
      items,
      rewardMultiplier,
      loot,
    );
    goldGain += tally.gold;
    xpGain += tally.xp;
    final lootContext = _lootContextFor(
      player,
      session,
      tally,
      preferredScalingStat,
    );
    // On the feature ladder the lesson (105) brings no chest: the next
    // fight won does (feature_unlocks.dart).
    final noChest =
        spared ||
        widget.modifiers.tower ||
        (widget.modifiers.tutorial && !session.featureOpen(GameFeature.chest));
    final chest = noChest
        ? const LootBoxResult(
            tier: ChestTier.wooden,
            roll: 0,
            modifiers: [],
            gold: 0,
            itemIds: [],
            extraSlot: false,
          )
        : rollLootBox(lootContext, items, _random);
    loot.addAll(chest.itemIds);
    goldGain += chest.gold;
    // Plunderer and Quick Study (level-up perks) add their share, and so
    // do the signs (a pact's curse takes some gold back while it runs).
    goldGain = _signs.scaleGold(_perks.scaleGold(goldGain));
    // The Crow's Price: the gold stolen on the player's hits.
    final stolen = _signs.crowsGold(_crowsHits) + _core.gold;
    goldGain += stolen;
    if (spared) {
      goldGain = stolen;
      loot.clear();
    }
    // The Short Con (see doctrine.dart): whatever a thief still carries,
    // having fled or outlasted the fight, is missing from the spoils.
    final escaped = plunderLoss(
      goldGain: goldGain,
      escapedStashes: [
        for (final e in _enemies)
          if (e.stash > 0 && (e.isAlive || e.fled)) e.stash,
      ],
    );
    if (escaped > 0) {
      goldGain -= escaped;
      _log.add(
        _LogEntry(
          trFor(
            ref.read(appLanguageProvider),
            'plunder_loss_log',
          ).replaceAll('{n}', '$escaped'),
          _LogKind.enemyDamage,
        ),
      );
    }
    xpGain = _signs.scaleXp(_perks.scaleXp(xpGain));
    // A Tower floor pays in its own rewards, never in gold or XP.
    if (widget.modifiers.tower) {
      goldGain = 0;
      xpGain = 0;
    }

    final lang = ref.read(appLanguageProvider);
    final chestBanter = chest.isBigChest
        ? _rollBanter(kind: _BanterKind.chest)
        : null;
    // The saved auto-open choice, even on the first chest after a start.
    await ref.read(chestAutoOpenProvider.notifier).loaded;
    if (!mounted) return;
    final spoils = noChest
        ? SpoilsChoices.none
        : await showSpoilsChestDialog(
            context,
            result: chest,
            items: items,
            autoOpen: ref.read(chestAutoOpenProvider),
            autoPlay: true,
            language: lang,
            equippedItemIds: session.equippedItemIds,
            canEquip: (itemId) {
              final item = items[itemId] as Map<String, dynamic>?;
              return meetsItemStatRequirement(
                    item,
                    strength: session.strength,
                    dexterity: session.dexterity,
                    constitution: session.constitution,
                    intelligence: session.intelligence,
                  ) &&
                  meetsItemAlignment(item, session.alignmentLabel);
            },
            currentHealth: player.currentHealth,
            maxHealth: player.maxHealth,
            potionBonus: _potionBonus,
            // The spoils sheet counts what the whole loot changes.
            sheet: SpoilsSheetData(
              session: session,
              gold: goldGain,
              itemIds: List.of(loot),
              keepWounds: widget.modifiers.keepWounds,
              spells:
                  ref.read(localizedDbProvider(spellsSchema)).value ?? const {},
            ),
          );
    if (!mounted) return;

    // A potion drunk from the chest heals before the health is saved;
    // its charge is spent below, once the loot has been granted. In a
    // chain with no healing (see EncounterModifiers.keepWounds) nothing
    // mends between its fights: the potion is kept, no sign heals.
    final keepWounds = widget.modifiers.keepWounds;
    final drinks = keepWounds ? 0 : spoils.drinkItemIds.length;
    final hpAfterSpoils = healthAfterDrinks(
      health: player.currentHealth,
      maxHealth: player.maxHealth,
      drinks: drinks,
      potionBonus: _potionBonus,
    );
    // A sign that mends the party after a won fight.
    final signHeal = keepWounds ? 0 : _signs.afterFightHeal(player.maxHealth);
    final leveledUp = await notifier.applyCombatResult(
      keepWounds: keepWounds,
      hpAfter: min(player.maxHealth, hpAfterSpoils + signHeal),
      bossOffers: bossBeaten ? 1 : 0,
      titanBlood: titanBlood,
      pactFight: !widget.modifiers.isTest,
      enemyIds: defeated.map((e) => e.enemyId).toList(),
      goldGain: goldGain,
      xpGain: xpGain,
      itemsGained: loot,
      items: items,
      origin: itemOriginHere(ref),
      lootPityStreak: nextPityStreak(session.lootPityStreak, chest.tier),
      recentLootIds: nextRecentLootIds(session.recentLootIds, chest.itemIds),
      manaAfter: _mana,
      contractTally: ContractTally(
        defeatedEnemyIds: defeated.map((e) => e.enemyId).toList(),
        pack: _enemies.length > 1,
        flawless: !_potionUsed && !_anyKnockedOut,
        chargesBroken: _chargesBroken,
        weaknessHits: _weaknessHits,
        markedBeaten: defeated
            .where((e) => _isElite || e.affixes.isNotEmpty)
            .length,
      ),
    );
    // The chapter's goals (chapter_goals.dart, v2.5.0): a fight won may
    // meet some; each makes the chapter's chest a tier better.
    if (!widget.modifiers.isTest && !widget.modifiers.tower) {
      final goals = chapterGoalTable[_chapter] ?? const <ChapterGoal>[];
      if (goals.isNotEmpty) {
        final freshGoals = await notifier.noteChapterGoals(
          _chapter,
          goals,
          ChapterFightFacts(
            won: true,
            rounds: max(1, _roundsStarted),
            healthLeft: player.currentHealth,
            maxHealth: player.maxHealth,
            enemyIds: [for (final e in defeated) e.enemyId],
            firstTry: defeated.every(
              (e) => (session.bossDefeatCounts[e.enemyId] ?? 0) == 0,
            ),
            weaknessHits: _weaknessHits,
            potionUsed: _potionUsed,
          ),
        );
        // A goal met: a toast over the way out (the tick, the goal, how many).
        if (freshGoals.isNotEmpty && mounted) {
          final n = notifier.chapterGoalsMetIn(_chapter).length;
          final lang0 = ref.read(appLanguageProvider);
          for (final id in freshGoals) {
            final goal = goals.firstWhere((g) => g.id == id);
            ScaffoldMessenger.maybeOf(context)?.showSnackBar(
              SnackBar(
                key: Key('chapter_goal_toast_$id'),
                duration: const Duration(seconds: 4),
                content: Row(
                  children: [
                    const GoalTick(met: true, fresh: true),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        trFor(lang0, 'chapter_goal_toast')
                            .replaceAll(
                              '{goal}',
                              chapterGoalLine(lang0, _chapter, goal),
                            )
                            .replaceAll('{n}', '$n'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
        }
      }
    }
    final anyAllyRevived = await _settleAllies(notifier, leveledUp);
    final newlyUnlockedAchievement =
        anyAllyRevived && await notifier.unlockAchievement('ally_revival');
    // What the player chose in the chest: put gear on straight away and
    // drink potions (a level-up already healed fully, so a potion picked
    // then is kept instead of wasted).
    final spoilsLog = <String>[];
    for (final itemId in spoils.equipItemIds) {
      final item = items[itemId] as Map<String, dynamic>?;
      await notifier.equipItem(
        itemId,
        slot: item?['equipSlot']?.toString(),
        items: items,
      );
      spoilsLog.add(
        '${trFor(lang, 'loot_equipped_message')} '
        '${item?['itemName']?.toString() ?? itemId}.',
      );
    }
    if (keepWounds && spoils.drinkItemIds.isNotEmpty) {
      spoilsLog.add(trFor(lang, 'loot_potion_kept_message'));
    }
    if (drinks > 0) {
      if (leveledUp) {
        spoilsLog.add(trFor(lang, 'loot_potion_kept_message'));
      } else {
        for (var i = 0; i < drinks; i++) {
          await notifier.consumePotion();
        }
        spoilsLog.add(
          trFor(
            lang,
            'loot_drank_message',
          ).replaceAll('{hp}', '${hpAfterSpoils - player.currentHealth}'),
        );
      }
    }
    if (!mounted) return;
    final lootNames = [
      for (final id in loot)
        (items[id] as Map<String, dynamic>?)?['itemName']?.toString() ?? id,
    ];
    // A foe's last words (enemies.json `defeat`, a nemesis's champion's).
    final enemyRecords =
        ref.read(localizedDbProvider(enemiesSchema)).value ?? const {};
    final defeatLines = [
      for (final e in defeated)
        if ((enemyRecords[e.enemyId] as Map?)?['defeat'] case final String line
            when line.isNotEmpty)
          line,
    ];
    final victoryLine =
        '${trFor(lang, 'victory_prefix')} +$goldGain ${trFor(lang, 'gold_label')}, '
        '+$xpGain XP'
        '${lootNames.isNotEmpty ? ", ${trFor(lang, 'loot_label')}: ${lootNames.join(", ")}" : ""}.';
    // Kept for the next scene: the fight closes itself.
    final outcome = ref.read(lastFightOutcomeProvider);
    if (outcome != null && !widget.modifiers.tower) {
      ref.read(lastFightOutcomeProvider.notifier).state = outcome.withSpoils(
        victoryLine,
      );
    }
    _update(() {
      _spoils = FightSpoils(
        gold: goldGain,
        xp: xpGain,
        items: [
          for (final id in loot)
            SpoilItem(
              id,
              (items[id] as Map<String, dynamic>?)?['itemType']?.toString() ??
                  '',
              (items[id] as Map<String, dynamic>?)?['itemName']?.toString() ??
                  id,
            ),
        ],
      );
      for (final line in defeatLines) {
        _log.add(_LogEntry(line, _LogKind.banter));
      }
      _log.add(_LogEntry(victoryLine, _LogKind.victory));
      _log.add(
        _LogEntry(
          '${trFor(lang, chestTierLabelKey(chest.tier))} '
          '(${trFor(lang, 'fortune_roll_label')} ${chest.roll})',
          _LogKind.victory,
        ),
      );
      if (chestBanter != null) _log.add(chestBanter);
      for (final line in spoilsLog) {
        _log.add(_LogEntry(line, _LogKind.victory));
      }
      if (newlyUnlockedAchievement) {
        _log.add(
          _LogEntry(
            '${trFor(lang, 'achievement_unlocked_prefix')}: Not Dead Yet',
            _LogKind.victory,
          ),
        );
      }
      _log.addAll(signLog);
      if (signHeal > 0) {
        _log.add(
          _LogEntry(
            trFor(
              lang,
              'sign_log_after_fight',
            ).replaceAll('{n}', '${_signs.afterFightHealPercent}'),
            _LogKind.playerHeal,
          ),
        );
      }
      if (stolen > 0) {
        _log.add(
          _LogEntry(
            trFor(lang, 'sign_log_crows').replaceAll('{n}', '$stolen'),
            _LogKind.victory,
          ),
        );
      }
      if (bossBeaten) {
        _log.add(_LogEntry(trFor(lang, 'sign_log_offer'), _LogKind.victory));
      }
      if (titanBlood > 0) {
        _log.add(
          _LogEntry(trFor(lang, 'sign_log_titan_blood'), _LogKind.victory),
        );
      }
    });
    if (leveledUp) {
      // The level-up dialog opens the offer once it closes.
      final newLevel = ref.read(playerSessionProvider).level;
      unawaited(showLevelUpDialog(context, ref, newLevel: newLevel));
    } else if (bossBeaten) {
      unawaited(showOfferIfWaiting(context, ref));
    }
    _update(() => _settled = true);
    // The practice stays open for its coach's last word, whose End practice
    // leaves (practice_coach.dart).
    if (widget.modifiers.practice) {
      practiceSignals?.fightWon();
    } else {
      unawaited(_leaveAfterVictory());
    }
  }

  /// What the foes beaten leave, each by its own numbers: gold and XP
  /// (scaled, an Elite's raised, a ransom or a flight's share), the loot
  /// that drops on its own (added to [loot]) and what the chest weighs.
  ({
    int gold,
    int xp,
    int affixCount,
    bool anyFled,
    bool firstKill,
    bool hasBoss,
    List<String> signatureIds,
  })
  _tallyDefeated(
    List<_EnemyMember> defeated,
    PlayerSession session,
    Map<String, dynamic> items,
    double rewardMultiplier,
    List<String> loot,
  ) {
    var gold = 0;
    var xp = 0;
    var affixCount = 0;
    var anyFled = false;
    var firstKill = false;
    var hasBoss = false;
    final signatureIds = <String>[];
    for (final enemy in defeated) {
      var enemyGold = scaledReward(
        (enemy.data['goldReward'] as num?)?.toInt() ?? 0,
        _playerLevel,
      );
      var enemyXp = scaledReward(
        (enemy.data['xpReward'] as num?)?.toInt() ?? 0,
        _playerLevel,
      );
      if (_isElite) {
        enemyGold = (enemyGold * _eliteRewardMultiplier).round();
        enemyXp = (enemyXp * _eliteRewardMultiplier).round();
      }
      // A fighter who yielded pays a ransom instead of its spoils.
      if (enemy.yielded) {
        enemyGold = (enemyGold * ransomGoldMultiplier).round();
      }
      if (enemy.fled) {
        enemyGold = (enemyGold * skittishFledRewardShare).round();
        enemyXp = (enemyXp * skittishFledRewardShare).round();
        anyFled = true;
      }
      gold += (enemyGold * rewardMultiplier).round();
      xp += (enemyXp * rewardMultiplier).round();
      affixCount += enemy.affixes.length;
      if (soloOnlyEnemyIds.contains(enemy.enemyId)) hasBoss = true;
      if ((session.enemyKillCounts[enemy.enemyId] ?? 0) == 0) {
        firstKill = true;
      }
      // An enemy's loot table now only steers WHICH gear its chest
      // favors (see LootContext.signatureItemIds); the chest itself
      // decides whether anything drops at all.
      final lootTable = enemy.yielded
          ? const <Map<String, dynamic>>[]
          : (enemy.data['lootTable'] as List?)?.cast<Map<String, dynamic>>() ??
                const [];
      for (final entry in lootTable) {
        final itemId = entry['itemID']?.toString();
        if (itemId == null || itemId.isEmpty) continue;
        // A 100% entry is a guaranteed drop (a quest item such as the
        // High Warden's sealed letter), never a mere chest weighting.
        final dropRate = (entry['dropRate'] as num?)?.toDouble() ?? 0;
        if (dropRate >= 100) {
          loot.add(itemId);
        } else if (!isGear(items[itemId] as Map<String, dynamic>?)) {
          // A potion, an antidote, a scroll or iron ore is no chest
          // weighting either: it drops on its own, at its own odds.
          if (_random.nextDouble() * 100 < dropRate) loot.add(itemId);
        } else {
          signatureIds.add(itemId);
        }
      }
    }
    return (
      gold: gold,
      xp: xp,
      affixCount: affixCount,
      anyFled: anyFled,
      firstKill: firstKill,
      hasBoss: hasBoss,
      signatureIds: signatureIds,
    );
  }

  /// The chest's odds (loot_box.dart): who fought, how it went and what
  /// the party already owns.
  LootContext _lootContextFor(
    _PartyMember player,
    PlayerSession session,
    ({
      int gold,
      int xp,
      int affixCount,
      bool anyFled,
      bool firstKill,
      bool hasBoss,
      List<String> signatureIds,
    })
    tally,
    String preferredScalingStat,
  ) {
    var bestAllyLuck = 0;
    final ownedItemIds = <String>[
      ...session.inventoryItemIds,
      ...session.equippedItemIds,
    ];
    for (final member in _party) {
      if (member.isPlayer) continue;
      if (member.luck > bestAllyLuck) bestAllyLuck = member.luck;
      ownedItemIds.addAll(member.equippedItemIds);
    }
    final chapter = _chapter;
    return LootContext(
      chapter: chapter,
      playerLuck: player.luck,
      bestAllyLuck: bestAllyLuck,
      isElite: _isElite,
      hasBossOrUnique: tally.hasBoss,
      enemyCount: _enemies.length,
      flawless: !_potionUsed && !_anyKnockedOut,
      rounds: max(1, _roundsStarted),
      finalBlowCritical: _lastKillWasCritical,
      fullTelegraphRead: _fullTelegraphRead,
      firstKill: tally.firstKill,
      pityStreak: session.lootPityStreak,
      affixCount: tally.affixCount,
      conditionBonus: conditionFortuneBonus(_condition),
      tierFloor: widget.modifiers.chestTierFloor,
      tierShift: tally.anyFled ? -1 : 0,
      preferredScalingStat: preferredScalingStat,
      alignmentLabel: session.alignmentLabel,
      ownedItemIds: ownedItemIds,
      recentLootIds: session.recentLootIds,
      signatureItemIds: tally.signatureIds,
    );
  }

  /// A knocked-out ally is revived at partial health on a win; a
  /// survivor's ending health is simply persisted as-is. Level-ups
  /// already full-heal every recruited ally inside applyCombatResult
  /// itself, so skip writing each ally's stale pre-level-up battle-end
  /// HP over that full heal (and over the new, higher level-up max).
  Future<bool> _settleAllies(
    PlayerSessionNotifier notifier,
    bool leveledUp,
  ) async {
    var anyAllyRevived = false;
    for (final member in _party) {
      if (member.isPlayer) continue;
      if (member.isKnockedOut) anyAllyRevived = true;
      if (leveledUp) continue;
      final hpAfter = member.isKnockedOut
          ? (member.maxHealth * _reviveHealthFraction).round()
          : member.currentHealth;
      await notifier.applyAllyCombatResult(
        member.id,
        hpAfter: min(
          member.maxHealth,
          hpAfter + _signs.afterFightHeal(member.maxHealth),
        ),
      );
    }
    return anyAllyRevived;
  }

  /// A lost fight: no punishment but a boss's Resolve, a share of the XP.
  Future<void> _settleLoss(
    PlayerSessionNotifier notifier,
    _PartyMember player,
  ) async {
    // Ally HP changes from a lost fight are never persisted (mirrors the
    // player's own full-heal-on-loss below — neither side is punished
    // HP-wise by a loss).
    // A loss refills mana along with health -- neither is a lasting
    // punishment. A boss's win is remembered, though: Resolve stacks
    // against it next time (see party_bonus.dart).
    final bossIds = [
      for (final e in _enemies)
        if (isBossEnemy(e.enemyId, e.data)) e.enemyId,
    ];
    if (bossIds.isNotEmpty) await notifier.recordBossDefeat(bossIds);
    // A pact runs its fight down, won or lost. A link in a chain with no
    // healing keeps its wounds: the player is left standing, barely.
    final keepWounds = widget.modifiers.keepWounds;
    // A lost fight still teaches something: [lostFightXpShare] of its XP.
    final lostXp = widget.modifiers.isTest
        ? 0
        : (_enemies.fold<int>(
                    0,
                    (sum, e) =>
                        sum +
                        scaledReward(
                          (e.data['xpReward'] as num?)?.toInt() ?? 0,
                          _playerLevel,
                        ),
                  ) *
                  widget.modifiers.rewardMultiplier *
                  chapterRewardMultiplier(_chapter) *
                  lostFightXpShare)
              .round();
    await notifier.applyCombatResult(
      xpGain: lostXp,
      keepWounds: keepWounds,
      hpAfter: keepWounds ? max(1, player.currentHealth) : player.maxHealth,
      manaAfter: keepWounds ? _mana : _maxMana,
      pactFight: !widget.modifiers.isTest,
    );
    if (!mounted) return;
    _update(() {
      _log.add(
        _LogEntry(
          trFor(ref.read(appLanguageProvider), 'defeat_message'),
          _LogKind.defeat,
        ),
      );
      if (lostXp > 0) _log.add(_LogEntry('+$lostXp XP', _LogKind.info));
      _settled = true;
    });
  }

  /// Whether the party may still get away: the fight has begun and isn't
  /// over, and no boss stands in it -- a boss (a story duel, a zone's
  /// master) has to be faced. A Tower floor is won or lost: no one walks
  /// out of it mid-fight (leaving the run is the floor screen's).
  bool get _canRetreat =>
      !widget.modifiers.tower &&
      _started &&
      !_over &&
      !_enemies.any(
        (e) =>
            isBossEnemy(e.enemyId, e.data) ||
            zoneBossEnemyIds.contains(e.enemyId),
      );

  /// Getting away: after a confirmation that names the cost, a share of
  /// the purse is lost (see [retreatCostFor]) and the party leaves with
  /// the wounds it has. Nothing is won and no loss is recorded, so no
  /// defeat branch and no permadeath -- a detour is left behind, and a
  /// story fight waits where it was.
  Future<void> _retreat() async {
    final lang = ref.read(appLanguageProvider);
    final cost = retreatCostFor(ref.read(playerSessionProvider).gold);
    // A potion goes too, when the pack holds one.
    final dropsPotion = ref.read(playerSessionProvider).potionCount > 0;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(trFor(lang, 'retreat_confirm_title')),
        content: Text(
          trFor(lang, 'retreat_confirm_body')
              .replaceAll('{gold}', '$cost')
              .replaceAll(
                '{potion}',
                dropsPotion ? trFor(lang, 'retreat_potion_part') : '',
              ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(trFor(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(trFor(lang, 'retreat_button')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || !_canRetreat || _leaving) return;
    _leaving = true;
    final notifier = ref.read(playerSessionProvider.notifier);
    final player = _party.firstWhere((m) => m.isPlayer);
    await notifier.applyRetreat(
      hpAfter: player.currentHealth,
      goldLost: cost,
      manaAfter: _mana,
      dropPotion: dropsPotion,
    );
    for (final member in _party) {
      if (member.isPlayer) continue;
      await notifier.applyAllyCombatResult(
        member.id,
        hpAfter: max(1, member.currentHealth),
      );
    }
    // No aftermath is written for a fight left unfinished.
    ref.read(lastFightOutcomeProvider.notifier).state = null;
    ref.read(lastFightRetreatedProvider.notifier).state = true;
    if (!mounted) return;
    _update(() {
      _over = true;
      _settled = true;
    });
    Navigator.of(context).pop();
  }

  /// The watch broke the fight up with the party behind (context_rules.dart):
  /// both sides walk away, as from a retreat but at no cost. Nothing is won
  /// and no loss is recorded.
  Future<void> _brokenUp() async {
    if (_leaving || _over) return;
    _leaving = true;
    final notifier = ref.read(playerSessionProvider.notifier);
    final player = _party.firstWhere((m) => m.isPlayer);
    await notifier.applyRetreat(
      hpAfter: player.currentHealth,
      goldLost: 0,
      manaAfter: _mana,
    );
    for (final member in _party) {
      if (member.isPlayer) continue;
      await notifier.applyAllyCombatResult(
        member.id,
        hpAfter: max(1, member.currentHealth),
      );
    }
    ref.read(lastFightOutcomeProvider.notifier).state = null;
    ref.read(lastFightRetreatedProvider.notifier).state = true;
    if (!mounted) return;
    _update(() {
      _over = true;
      _settled = true;
    });
    Navigator.of(context).pop();
  }

  /// A rival's hunter among [defeated] (hunter_mercy.dart): it yields, and
  /// the party spares it or finishes it (never a betrayer twice, never in
  /// a test fight). Settles its clan's standing and, spared, the betrayal.
  /// Returns whether it was spared.
  Future<bool> _settleHunter(List<_EnemyMember> defeated) async {
    // The Tower has no bounty, no alignment and no road for a spared hunter
    // to come back on (v1.910, QA #956): its hunters fall like any foe.
    if (widget.modifiers.isTest || widget.modifiers.tower) return false;
    final hunter = defeated
        .where(
          (e) => !e.fled && (e.data['hunterClan']?.toString() ?? '').isNotEmpty,
        )
        .firstOrNull;
    if (hunter == null) return false;
    final lang = ref.read(appLanguageProvider);
    final session = ref.read(playerSessionProvider);
    final alignment = hunterAlignmentOf(hunter.data);
    var spared = false;
    if (sparable(hunter.enemyId, session.flags)) {
      final read = _bestPartyPerception() >= readAlignmentPerception
          ? readHunter(alignment, session.alignmentScore)
          : null;
      spared = await showMercyDialog(
        context,
        enemyId: hunter.enemyId,
        name: hunter.displayName,
        clan: ref
            .read(clanDataProvider)
            .faction(hunter.data['hunterClan'].toString()),
        lang: lang,
        read: read,
      );
      if (!mounted) return false;
    }
    await ref
        .read(playerSessionProvider.notifier)
        .settleHunter(
          hunter.enemyId,
          hunterClan: hunter.data['hunterClan'].toString(),
          alignment: alignment,
          spared: spared,
          data: ref.read(clanDataProvider),
          random: _random,
        );
    if (!mounted) return spared;
    _update(
      () => _log.add(
        _LogEntry(
          trFor(
            lang,
            spared ? 'mercy_spared_log' : 'mercy_finished_log',
          ).replaceAll('{name}', hunter.displayName),
          _LogKind.info,
        ),
      ),
    );
    return spared;
  }

  /// A won fight closes itself (the user's call, v1.412): once nothing
  /// above it waits on the player (the level-up, an offer, any dialog),
  /// after [victoryAutoLeaveDelay] for the rewards to be read -- at once
  /// with reduced motion. A dialog opened meanwhile starts the wait over;
  /// a tap ([_victoryTapArea]) leaves at once. The rewards stay in the
  /// log, and in the next scene's opening line ([FightOutcome.spoils]).
  Future<void> _leaveAfterVictory() async {
    const step = Duration(milliseconds: 100);
    var shown = Duration.zero;
    final hold = widget.towerWinLoot == null
        ? victoryAutoLeaveDelay
        : _towerWinHold();
    while (true) {
      if (!mounted || _leaving) return;
      final route = ModalRoute.of(context);
      if (route == null || route.isCurrent) {
        if (MediaQuery.of(context).disableAnimations || shown >= hold) {
          await _leaveFight();
          return;
        }
        shown += step;
      } else {
        shown = Duration.zero;
      }
      await Future<void>.delayed(step);
    }
  }

  /// How long a Tower win's packets and coins stay: 1.2 s at the Normal
  /// speed, the player's own pace scaling it (Slow 1.6 s, Fast 0.8 s) and the
  /// dice speed dividing it, never under 0.6 s (2x and 4x: 0.6 s). A tap leaves at once.
  Duration _towerWinHold() {
    final factor = ref.read(diceSpeedProvider).factor;
    return towerWinHold(PaceNow.action, factor);
  }

  /// The battle, which a tap leaves once the fight is won and settled.
  Widget _victoryTapArea(Widget child) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    onTap: _over && _won && _settled && !widget.modifiers.practice
        ? _leaveFight
        : null,
    child: child,
  );

  /// The end-of-fight button: back to the story on a win, retreat (or the
  /// permadeath flow) on a loss.
  Widget _buildReturnButton() {
    return ElevatedButton(
      onPressed: _settled ? _leaveFight : null,
      child: Text(
        _won
            ? tr(ref, 'victory_return_button')
            : widget.modifiers.lossContinues
            ? tr(ref, 'defeat_continue_button')
            : tr(ref, 'retreat_button'),
      ),
    );
  }

  /// Leaves a finished fight: back to the story with the result, or -- a
  /// loss with permadeath on -- the death screen. The return button and
  /// the system back gesture both come here, so neither can skip a loss.
  Future<void> _leaveFight() async {
    if (!_over || !_settled || _leaving) return;
    _leaving = true;
    // A fight with a story branch for its loss (see
    // StoryChoice.loseNextId) is a scene, not a death, even in permadeath.
    if (!_won &&
        ref.read(permadeathEnabledProvider) &&
        !widget.modifiers.isTest &&
        !widget.modifiers.lossContinues) {
      final nodesVisited = ref.read(storyPlayProvider).history.length + 1;
      final playerSession = ref.read(playerSessionProvider);
      final races =
          ref.read(localizedDbProvider(racesSchema)).value ?? const {};
      final professions =
          ref.read(localizedDbProvider(professionsSchema)).value ?? const {};
      final result = await ref
          .read(playerSessionProvider.notifier)
          .applyPermadeath(
            race:
                races[playerSession.raceId] as Map<String, dynamic>? ??
                const {},
            profession:
                professions[playerSession.professionId]
                    as Map<String, dynamic>? ??
                const {},
          );
      // The same character starts the story over: from the first scene
      // after character creation, never through it (creating a character
      // wipes the one who just died, level and all).
      final story = ref.read(storyDataProvider).value;
      ref
          .read(storyPlayProvider.notifier)
          .restart(
            story == null
                ? StoryRepository.startNodeId
                : firstSceneAfterCreation(story),
          );
      ref.read(homeTabIndexProvider.notifier).state = storyTabIndex(
        ref.read(appModeProvider),
      );
      // The dead character's last fight is the death screen's to tell,
      // not the next scene's.
      ref.read(lastFightOutcomeProvider.notifier).state = null;
      if (!mounted) return;
      await Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => DeathScreen(
            lostItemIds: result.lostItemIds,
            xpEarned: result.xpEarnedThisRun,
            skillsLost: result.skillsLost,
            signsLost: result.signsLost,
            nodesVisited: nodesVisited,
            // The foe that struck the hero last (#1402), the first foe when
            // none did (a death from a status alone).
            killerName: _lastStruckBy.isNotEmpty
                ? _lastStruckBy
                : _enemies.isEmpty
                ? ''
                : _enemies.first.displayName,
            narrationSeed: _random.nextInt(1 << 20),
          ),
        ),
        isGameRoute,
      );
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(_won);
  }
}
