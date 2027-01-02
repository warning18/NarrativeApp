part of '../sim_combat.dart';

// The party's half of a simulated round (simulateSimFight): the round's
// start (poison, stun, a potion, the telegraphed blows, the spell), the
// hero's die and the companions' dice.

extension _SimFightPartyTurn on _SimFight {
  /// The round's start, through the spell cast: the fight's outcome when
  /// it ends there, else null.
  SimFightOutcome? _openRound() {
    final ctx = this.ctx;
    specRound = rounds;
    ctxRound = rounds;
    silenced = silencePending;
    silencePending = false;
    for (final e in ens) {
      e.damageThisRound = 0;
      e.topHit = 0;
      e.parryBlock = 0;
      e.hitWeakness = false;
    }
    playedDefend = false;
    acted = false;
    // Only a Defend face played this round arms the guard signs.
    guardArmed = false;
    // The anomaly's ticks, as the round opens (the fight screen's
    // _groundRoundStart); none without one.
    groundTicks();
    // --- party round start: stacks fall, poison, stun ---
    c.statusEffects = decayStacks(c.statusEffects);
    for (final a in allies) {
      a.statusEffects = decayStacks(a.statusEffects);
    }
    // Poison, and a foe's Burn (status_effect.dart), tick as the round opens.
    final poison = poisonDamageFor(c.statusEffects) +
        nextTickFor(c.statusEffects, StatusEffectType.burn, sky: weather)
            .amount;
    if (poison > 0) {
      recap?.hit(
          foe: -1,
          skill: 'poison',
          damage: min(poison, c.currentHealth),
          round: rounds);
      c.currentHealth = max(0, c.currentHealth - poison);
      people?.hurt(poison);
    }
    if (c.isKnockedOut) return finish(false);
    // The Vigil's oath (rules 38): a heal as the round opens.
    final vigil = oath?.roundHeal ?? 0;
    oathStat('rounds');
    if (vigil > 0) {
      final before = c.currentHealth;
      c.currentHealth = min(c.maxHealth, c.currentHealth + vigil);
      if (c.currentHealth > before) {
        oathStat('gainActs');
        oathStat('gainAmt', c.currentHealth - before);
      }
    }
    // The stun rule: a round lost, the next one is played.
    if (stunRule && stunned) {
      c.statusEffects = withoutLostTurn(c.statusEffects);
    }
    stunned = isStunned(c.statusEffects);
    if (stunned) c.statusEffects = tickStatusEffects(c.statusEffects);
    // The peoples' skills (rules 39): the turn opens (the troll's day or
    // night, the naga's swell rising, a promise armed).
    if (_peopleOpenTurn(stunned)) return finish(true);
    // The companions' round start, as the hero's: poison, then a stun.
    for (final a in allies) {
      a.block = 0;
      a.stunned = false;
      if (a.isKnockedOut) continue;
      final aPoison = poisonDamageFor(a.statusEffects) +
          nextTickFor(a.statusEffects, StatusEffectType.burn, sky: weather)
              .amount;
      if (aPoison > 0) a.currentHealth = max(0, a.currentHealth - aPoison);
      if (a.isKnockedOut) continue;
      if (isStunned(a.statusEffects)) {
        a.stunned = true;
        a.statusEffects = tickStatusEffects(a.statusEffects);
      }
    }

    // The fight styles with the armour meter (armour_meter.dart): the
    // Briar Guard regains some, the Long Vigil adds some above half health.
    if (armourMeter && !c.isKnockedOut) {
      if (has(Spec.briarGuard)) meter = briarMeterRegained(meter, meterOpening);
      if (has(Spec.longVigil) && c.currentHealth * 2 > c.maxHealth) {
        addMeter(longVigilMeterPerRound);
      }
    }
    if (c.currentHealth < 0.4 * c.maxHealth && c.potions > 0) {
      c.potions--;
      potionsUsed++;
      final drink = healed(
          HealSource.potion, _potionHeal + s.potionBonus + perks.potionBonus,
          round: rounds + 1);
      // The Brimming Draught: what spills past full feeds the fire.
      if (healFeedsFire(
          source: HealSource.potion,
          watchfire: core == ProfessionCore.watchfire,
          brimmingDraught: has(Spec.brimmingDraught))) {
        fire = fireAfterHeal(
          fire: fire,
          healing: drink,
          currentHealth: c.currentHealth,
          maxHealth: c.maxHealth,
          beacon: has(Spec.beacon),
        );
      }
      overhealed(drink);
      c.currentHealth = min(c.maxHealth, c.currentHealth + drink);
    }

    // The enemies' coming blows are rolled ahead (telegraphed), so a
    // parry knows what it meets; an enemy with a reactive move is read
    // live.
    if (on('parry')) {
      for (final e in ens) {
        if (!e.isAlive ||
            e.planned != null ||
            e.charged != null ||
            e.staggered ||
            isStunned(e.statusEffects) ||
            _hasReactiveMoves(e.data)) {
          continue;
        }
        e.planned = foeRealDice
            ? rollFoeDie(
                enemyId: e.id,
                enemy: {...e.data, 'damage': e.damage},
                skills: skills,
                enemyCurrentHealth: e.health,
                enemyMaxHealth: e.maxHealth,
                random: random,
                heroCalling: c.professionId,
              ).move
            : resolveEnemyMove(
                enemy: {...e.data, 'damage': e.damage},
                skills: skills,
                enemyCurrentHealth: e.health,
                enemyMaxHealth: e.maxHealth,
                random: random,
                elementsHitThisRound: <String>{},
              );
      }
    }
    if (simWindUpReact > 0 &&
        c.potions > 0 &&
        c.currentHealth < c.maxHealth &&
        _windUpLoss(count: true) >= c.currentHealth) {
      c.potions--;
      potionsUsed++;
      c.currentHealth = min(
          c.maxHealth,
          c.currentHealth +
              healed(HealSource.potion,
                  _potionHeal + s.potionBonus + perks.potionBonus,
                  round: rounds + 1));
    }
    _goblinTurn();
    int castOnceRaw() => _castSpellIfWorth(
          c,
          ens,
          items,
          random,
          casts,
          itemSets: itemSets,
          signs: s,
          clash: clash,
          react: on('reaction'),
          round: rounds,
          // The heal rule (heal_rules.dart), the cleric's included: before
          // v1.866 its spells skipped the ground's rule here (not on screen).
          healed: (amount) => healed(HealSource.spell, amount),
          // The Watchfire: a spell's heal past full feeds the fire too.
          kindlerOverheal: kindlerOverheal,
          onSpellHeal: healFeedsFire(
                  source: HealSource.spell,
                  watchfire: core == ProfessionCore.watchfire)
              ? (heal) => fire = fireAfterHeal(
                    fire: fire,
                    healing: heal,
                    currentHealth: c.currentHealth,
                    maxHealth: c.maxHealth,
                    beacon: has(Spec.beacon),
                  )
              : null,
          // The sky and the anomaly first (the fight screen's _groundDamage),
          // then the ground's rule.
          partyBlow: ctx == null && weather == null && anomaly == null
              ? null
              : (raw, element) {
                  final grounded = ground(raw, element, byParty: true);
                  return ctx == null
                      ? grounded
                      : ctx.blow(grounded, rounds,
                          byParty: true,
                          element: element,
                          bossFight: bossFlags.any((b) => b));
                },
          ashWell: core == ProfessionCore.ashWell &&
              ashWellDiscountFor(c.professionId),
          fullWellMultiplier:
              has(Spec.burdenBearer) ? mods.burdenMultiplier : 1,
          fullWellHealShare: has(Spec.burdenBearer) ? mods.burdenHealShare : 0,
          spellLifeShare: has(Spec.tempestToll) ? mods.tempestShare : 0,
          // The mage's people rule: the next spell cheaper or stronger
          // (rules 39).
          spellDiscount: (has(Spec.tempestToll) ? mods.spellDiscount : 0) +
              (people?.spellDiscountPending ?? 0),
          spellBonus: people?.spellBonusPending ?? 0,
          fireReactionTimes: has(Spec.doubleKindling) ? 2 : 1,
          lingeringHex: has(Spec.lingeringHex),
          oath: oath,
          // Each foe a damage spell lands on: the Tempest's toll, and with
          // the app's fight (simMomentum) a point of momentum, as the fight
          // screen's spell cast (fight_actions.dart: hitsLanded++).
          onSpellHit: (has(Spec.tempestToll) && mods.spellsSteal) || simMomentum
              ? () {
                  if (has(Spec.tempestToll) && mods.spellsSteal) {
                    specGold += ledgerStealGold;
                  }
                  if (simMomentum) {
                    momentum = min(simMomentumNeeded,
                        momentum + (oath?.momentumRate ?? 1));
                  }
                }
              : null,
          sky: weather,
          drawerStarters: drawerStartersFor(c.professionId),
          rime: rimeHooks,
        );

    // The Kindler (kindler_core.dart, v2.10.427): a spell cast feeds the
    // Watchfire, as the fight screen's.
    int castOnce() {
      final before = casts.values.fold<int>(0, (a, b) => a + b);
      final block = highGround(castOnceRaw());
      // A spell cast: the people rule hears it (rules 39).
      if (casts.values.fold<int>(0, (a, b) => a + b) > before) {
        _peopleSpellCast();
      }
      if (kindlerOn &&
          kindlerSpells &&
          kindlerSpellKindle > 0 &&
          core == ProfessionCore.watchfire &&
          casts.values.fold<int>(0, (a, b) => a + b) > before) {
        fire = kindlerFireAfter(fire, kindlerSpellKindle, c.maxHealth);
      }
      return block;
    }

    simSpellsThisRound = 0;
    rimeExactUsed = false;
    simDrawerHandsUsed = false;
    if (rounds == 1) simDrawerLastElement = null;
    simDrawerVeinUsed = false;
    simDrawerBrimmed = false;
    simCarverOverflow = 0;
    simAimBreathUsed = false;
    simKindleWardUsed = false;
    simInkerQuickUsed = false;
    simInkerQuickUses = 0;
    simCarverFeetUsed = false;
    simCarverPriceUsed = false;
    simBastionOverbuiltUsed = false;
    int castRound() {
      var spellBlock = castOnce();
      // The spell-first player casts again while the mana pays (the fight
      // screen sets no limit a round), at most a handful of times.
      if (simSpellFirst) {
        for (var again = 0; again < 6; again++) {
          final before = casts.values.fold<int>(0, (a, b) => a + b);
          if (ens.every((e) => !e.isAlive)) break;
          final more = castOnce();
          if (casts.values.fold<int>(0, (a, b) => a + b) == before) break;
          spellBlock = max(spellBlock, more);
        }
      }
      return spellBlock;
    }

    // The Drawer pours as its die lands and casts after (drawer_core.dart:
    // the fight lets it cast between the rolls), so its spells wait for
    // the die (simDrawerCastsAfter).
    if (simDrawerCastsAfter && drawerCoreFor(c.professionId)) {
      block = 0;
      // Rime's spend-down (QA's bot): before the die, spells until the
      // die's Mana face can land the pool exactly full.
      if (rime && simRimeSpendDown) {
        final pour = rimeExpectedPour();
        while (pour > 0 && c.mana + pour > c.maxMana && c.mana > 0) {
          final before = c.mana;
          block += castOnce();
          if (c.mana == before || allDead()) break;
        }
      }
      pendingCasts = () => block += castRound();
    } else {
      block = castRound();
    }
    // A sign's block for the whole party as the fight opens.
    if (rounds == 1) block += s.partyStartBlock;
    block += goblinBlock;
    goblinBlock = 0;
    // The round's best hit, what a Mirror sends back: the spell's so far
    // (it hits each enemy once), then the die's.
    bestHit = ens.fold<int>(0, (best, e) => max(best, e.damageThisRound));
    advancePhases();
    noteSkittishFlights();
    feedKills();
    if (allDead()) return finish(true);
    return null;
  }

  /// The spare die ([spareFaces]): rolled once, no reroll, its face played
  /// as the hero's die's would be, the hero's own die back after it.
  void _spareDieTurn() {
    final faces = c.diceFaces;
    final placed = c.diceSkillAssignments;
    c.diceFaces = spareFaces;
    c.diceSkillAssignments = spareAssignments;
    spareTurn = true;
    _heroTurn();
    spareTurn = false;
    c.diceFaces = faces;
    c.diceSkillAssignments = placed;
  }

  /// What the wind-ups the page tells now would take from the hero, with the
  /// armour and block as they stand ([simWindUpReact]).
  int _windUpLoss({bool count = false}) {
    if (simWindUpReact == 0) return 0;
    if (condition == BattlefieldCondition.ambush && rounds <= 1) return 0;
    var loss = 0;
    for (final e in ens) {
      if (!e.isAlive || e.staggered || isStunned(e.statusEffects)) continue;
      final held = e.charged;
      final move = held ?? e.planned;
      if (move == null || move.intent != EnemyIntent.charge) continue;
      if (held == null) {
        final tier = telegraphTierFor(
            c.perception + simFoeRead - (weather?.perceptionPenalty ?? 0),
            (e.data['guile'] as num?)?.toInt() ?? 0);
        final read =
            condition == BattlefieldCondition.dark ? darkenedTier(tier) : tier;
        if (read == TelegraphTier.none) {
          if (count) debugSimWindUpsNew++;
          if (simWindUpReact < 2) continue;
        }
      }
      if (count) debugSimWindUpsTold++;
      loss += ctx?.blow(move.damage, rounds + (held == null ? 1 : 0),
              byParty: false,
              element: move.element,
              bossFight: bossFlags.any((b) => b),
              enemyTideCap: tideCap) ??
          move.damage;
    }
    return max(0, loss - meter - block);
  }

  /// The hero's die: rolled, shaped by the signs, cores and
  /// specialisations, and played.
  void _heroTurn() {
    final ctx = this.ctx;
    final trail = this.trail;
    acted = true;
    DiceFaceResult face;
    var verdict = false, firstOfRun = false;
    var rolls = 0;
    // Windwalker's roll, granted to this round (simBonusRolls).
    if (simBonusRolls) {
      bonusRolls = bonusRollsNext;
      bonusRollsNext = 0;
    }
    // The Dominion's oath (rules 38): a roll fewer, never under one.
    // The troll's day and night (rules 39): a roll more, a roll fewer.
    final maxRolls = _peopleRolls(max(1,
        _maxRolls + (simBonusRolls ? bonusRolls : 0) - (oath?.rollsLess ?? 0)));
    var redraw = false;
    var again = false;
    final drawer = drawerCoreFor(c.professionId);
    // Brimming Hand (drawer_core.dart): once a round, a pour that leaves
    // the pool one short of full tops it up.
    final starters = drawerStartersFor(c.professionId);
    void brim() {
      if (!starters) return;
      final add = drawerBrimOf(c.mana, c.maxMana, used: simDrawerBrimmed);
      if (add > 0) {
        c.mana += add;
        simDrawerBrimmed = true;
      }
    }

    // The Carver (carver_core.dart): whether a landed face strikes, and
    // its notch.
    final carver = core == ProfessionCore.fury && carverOn;
    bool strikes(DiceFaceResult f) {
      final assigned = applyFaceAssignment(f, c.diceFaces[f.faceIndex],
          c.diceSkillAssignments[f.faceIndex.toString()]);
      if (simCarverAttackOnly) return assigned.type == 'Attack';
      final id = assigned.linkedSkillID.isEmpty
          ? 'heavy_attack'
          : assigned.linkedSkillID;
      return carverFaceStrikes(
          assigned.type, availableSkills[id] as Map<String, dynamic>?);
    }

    // The Inker's Edge (inker_core.dart): the live rules when the climb
    // plays it ([inkerOn]), else the sweep's own switches.
    final edgeTop = core != ProfessionCore.flurry
        ? 0
        : inkerOn
            ? inkerEdgeTop
            : simInkerEdgeTop;
    bool inkSt(String id) =>
        inkerOn ? inkerStarter(id) : simInkerStarters.contains(id);
    final lowBlow = inkerOn ? inkerLowBlowPercent : simInkerLowBlow;

    // The Inker (the rogue's rework): the last face rolled away this turn
    // is the shadow; Flurry's second hit plays it.
    final inker = core == ProfessionCore.flurry && simInkerOn;
    DiceFaceResult? shadow;

    // Whether a landed face kindles (a Mana face, or a Skill face that
    // heals or gives mana).
    bool kindles(DiceFaceResult f) {
      final assigned = applyFaceAssignment(f, c.diceFaces[f.faceIndex],
          c.diceSkillAssignments[f.faceIndex.toString()]);
      if (assigned.type == 'Mana' || assigned.type == 'Heal') return true;
      if (assigned.type != 'Skill') return false;
      final skill = availableSkills[assigned.linkedSkillID.isEmpty
          ? 'heavy_attack'
          : assigned.linkedSkillID] as Map<String, dynamic>?;
      return ((skill?['healAmount'] as num?) ?? 0) > 0 ||
          ((skill?['manaGain'] as num?) ?? 0) > 0;
    }

    void carve(DiceFaceResult f) {
      if (!strikes(f)) return;
      final cut = carverCarve(fury);
      fury = cut.fury;
      simCarverCount.update('notch', (n) => n + 1, ifAbsent: () => 1);
      if (cut.overflow > 0) {
        simCarverOverflow++;
        simCarverCount.update('overflow', (n) => n + 1, ifAbsent: () => 1);
      }
    }

    // Set Your Feet: a Defend face rolled away keeps its block in the
    // meter, once a round.
    void feet(DiceFaceResult f) {
      if (simCarverFeetUsed ||
          !armourMeter ||
          !carverStarterFor(c.professionId, 'feet')) {
        return;
      }
      final assigned = applyFaceAssignment(f, c.diceFaces[f.faceIndex],
          c.diceSkillAssignments[f.faceIndex.toString()]);
      if (assigned.type != 'Defend') return;
      simCarverFeetUsed = true;
      addMeter(s.guardValue(assigned.value, bank: guardBank));
      simCarverCount.update('feet', (n) => n + 1, ifAbsent: () => 1);
    }

    // Whether [f] lands blank under the Curses and this round's Silence
    // (a cursed blank strikes; a silenced skill face of its own is blank).
    bool blank(DiceFaceResult f) =>
        _tamperedFace(f, cursedFaces, silenced).type == 'Empty';
    // With [rerollWeakFaces], a face worth less to the hero than the die's
    // mean is rolled again too (simFaceValue; the round's last roll kept).
    final caster = c.knownSpells.isNotEmpty;
    final mean = rerollWeakFaces
        ? simDieValue(c.diceFaces, c.diceSkillAssignments, skills,
            damage: c.baseDamage, caster: caster, maxHealth: c.maxHealth)
        : 0.0;
    // A device that stands, hardly worn: its face is a plain hit.
    bool fresh(DiceFaceResult f) =>
        device != null &&
        device!.turns <= 1 &&
        _deviceOfFace(applyFaceAssignment(f, c.diceFaces[f.faceIndex],
                c.diceSkillAssignments['${f.faceIndex}'])) !=
            null;
    bool weak(DiceFaceResult f) =>
        rerollWeakFaces &&
        (fresh(f) && c.baseDamage < mean ||
            simFaceValue(
                    c.diceFaces, f.faceIndex, c.diceSkillAssignments, skills,
                    damage: c.baseDamage,
                    caster: caster,
                    maxHealth: c.maxHealth) <
                mean);
    // A wind-up told that would cost a quarter of the health left: a guard or
    // a heal is sought, and kept.
    final braces = simWindUpReact > 0 &&
        simWindUpGuards &&
        !spareTurn &&
        _windUpLoss() * 4 >= c.currentHealth;
    bool shelters(DiceFaceResult f) =>
        const {'Defend', 'Heal'}.contains(applyFaceAssignment(
                f,
                c.diceFaces[f.faceIndex],
                c.diceSkillAssignments[f.faceIndex.toString()])
            .type);
    final canShelter = braces &&
        c.diceFaces.any((f) => const {'Defend', 'Heal'}.contains(f['type']));
    do {
      rolls++;
      if (trail != null && !spareTurn) {
        final index = trail.draw();
        face = faceFromJson(c.diceFaces[index], index);
        verdict = trail.drewVerdict;
        firstOfRun = trail.drewFirst;
      } else {
        face = rollDie(c.diceFaces, random);
      }
      // A Hex laid last turn rolls the first die to land again at once
      // (a plain roll, the Trail's included), unless it landed Steady.
      if (rolls == 1 && hexPending) {
        hexPending = false;
        final steady = _landsSteady(c, face, s, cursedFaces, silenced);
        if (hexVictim({if (!steady) 'hero': 0}) != null) {
          face = rollDie(c.diceFaces, random);
        }
      }
      // An Echo plays last round's face, its meter counting the copy.
      face = echoed(face);
      // The troll's face turns the sky the moment it lands (rules 39).
      _peopleLanded(face);
      // The Second Broadside: once a fight, a face that would not strike
      // goes back, and the Trail draws again.
      redraw = trail != null &&
          !spareTurn &&
          has(Spec.secondBroadside) &&
          !broadsideUsed &&
          !blank(face) &&
          !faceStrikes(face.type);
      if (redraw) broadsideUsed = true;
      // The fishing Carver (simCarverFish) rerolls for Fury: the notch of
      // a striking face stays, so it rolls again while one more could not
      // reach the top.
      final edgeFish = edgeTop > 0 &&
          core == ProfessionCore.flurry &&
          simInkerFish == 1 &&
          strikes(face) &&
          fury < edgeTop &&
          rolls < maxRolls;
      final inkFish = (inker || simInkerSharpen > 0) &&
          core == ProfessionCore.flurry &&
          simInkerFish > 0 &&
          (simInkerFish >= 2 || shadow == null) &&
          (simInkerFish >= 2 || strikes(face)) &&
          rolls < maxRolls;
      final carveFish = carver &&
          simCarverFish > 0 &&
          (simCarverFish >= 2 || strikes(face)) &&
          fury + (strikes(face) ? 1 : 0) < furyMax;
      // The fishing Drawer (simDrawerFish) rerolls for the pour.
      final fish = drawer &&
          simDrawerFish > 0 &&
          c.mana < c.maxMana &&
          (simDrawerFish >= 2 || face.type == 'Mana');
      // Rules 28's Empty Face with nothing set casts nothing: a player
      // always rolls it again while a roll is left.
      final emptyFace = !spareTurn &&
          face.faceIndex < c.diceFaces.length &&
          isTowerEmptyFace(c.diceFaces[face.faceIndex],
              assigned: c.diceSkillAssignments, index: face.faceIndex);
      if (emptyFace) debugSimEmptyFaceRolled++;
      again = !spareTurn &&
          (blank(face) ||
              emptyFace ||
              redraw ||
              (canShelter ? !shelters(face) : weak(face)) ||
              fish ||
              // A human's promise armed: the bot seeks a strike to keep
              // it (the cleric's a guard or a heal; the mage's is kept by
              // a spell).
              ((people?.vowArmed ?? false) &&
                  !people!.mage &&
                  !(people!.cleric ? shelters(face) : strikes(face))) ||
              // The naga's swell at its first level: the bot waits.
              _peopleHoldSwell(face) ||
              carveFish ||
              inkFish ||
              edgeFish) &&
          rolls < maxRolls &&
          !(aimTop > 0 &&
              core == ProfessionCore.trail &&
              fury >= aimTop &&
              !blank(face));
      // The Tracker troll sees the next face (the Trail): it draws the
      // troll's face when it wants the other sky, and keeps away from it
      // when it does not (rules 39).
      if (_rangerWantsNight case final wantNight?
          when trail != null && !spareTurn && rolls < maxRolls) {
        if (_trollFaceAt(trail.peek())) {
          final aimFull = aimTop > 0 && fury >= aimTop;
          if (wantNight != people!.night && !again && !aimFull) {
            again = true;
            _peopleStat('skyFish');
          } else if (wantNight == people!.night &&
              again &&
              !blank(face) &&
              !emptyFace) {
            again = false;
            _peopleStat('skyAvoid');
          }
        }
      }
      // The Drawer's core (drawer_core.dart): a Mana face pours as it
      // lands, so one rolled away keeps its mana in the pool.
      if (again && drawer && face.type == 'Mana' && !blank(face)) {
        final pour =
            drawerPourOf(s.manaValue(face.value), wisdomManaBonusFor(c.wisdom));
        final overflow = max(0, c.mana + pour - c.maxMana);
        c.mana = min(c.maxMana, c.mana + pour);
        brim();
        rimeAfterPour(overflow);
      }
      // The Carver's core (carver_core.dart): a striking face carves as
      // it lands, the one rolled away included.
      // Aim (the Tracker): a striking face carves 1 as it lands; past the
      // top the Aim scatters.
      // Steady Breath (a Tracker starter): once a turn, a face that does
      // not strike carves 1 too.
      final breath = aimTop > 0 &&
          core == ProfessionCore.trail &&
          !blank(face) &&
          !strikes(face) &&
          !simAimBreathUsed &&
          aimSt('breath') &&
          fury < aimTop;
      if (breath) {
        simAimBreathUsed = true;
        fury++;
        simAimCount.update('breath', (n) => n + 1, ifAbsent: () => 1);
      }
      if (aimTop > 0 &&
          core == ProfessionCore.trail &&
          !blank(face) &&
          strikes(face)) {
        if (fury < aimTop) {
          fury++;
        } else if (aimBust) {
          // Patience (a Tracker starter): once a fight, a scatter keeps half.
          if (aimSt('patience') && !simAimPatienceUsed) {
            simAimPatienceUsed = true;
            fury = aimTop ~/ 2;
          } else {
            fury = 0;
          }
          simAimCount.update('scatter', (n) => n + 1, ifAbsent: () => 1);
        }
      }
      // Kindle (the cleric's rework): a kindling face feeds the Watchfire
      // as it lands, the one rolled away included.
      // Ember Ward (a Kindler starter): once a turn, a Defend face rolled
      // away kindles too.
      final wardKindles = kindleFire > 0 &&
          core == ProfessionCore.watchfire &&
          again &&
          !simKindleWardUsed &&
          kindleSt('ward') &&
          applyFaceAssignment(face, c.diceFaces[face.faceIndex],
                      c.diceSkillAssignments[face.faceIndex.toString()])
                  .type ==
              'Defend';
      if (wardKindles) simKindleWardUsed = true;
      if (kindleFire > 0 &&
          core == ProfessionCore.watchfire &&
          !blank(face) &&
          (kindles(face) || wardKindles)) {
        fire =
            min((c.maxHealth * watchfireCapShare).round(), fire + kindleFire);
        simKindleCount.update('kindle', (n) => n + 1, ifAbsent: () => 1);
      }
      // Quick Hands (an Inker starter): once a turn, a face rolled away
      // that does not strike carves 1 Edge too.
      if (edgeTop > 0 &&
          core == ProfessionCore.flurry &&
          again &&
          !blank(face) &&
          !strikes(face) &&
          (!simInkerQuickUsed ||
              (simInkerKit.contains('sly') && simInkerQuickUses < 2)) &&
          inkSt('quick') &&
          fury < edgeTop) {
        simInkerQuickUsed = true;
        simInkerQuickUses++;
        fury++;
        simInkerCount.update('quick', (n) => n + 1, ifAbsent: () => 1);
      }
      // Edge (the Inker): a striking face carves 1 as it lands (the
      // Carver's fury counter, which the rogue does not use otherwise).
      if (edgeTop > 0 &&
          core == ProfessionCore.flurry &&
          !blank(face) &&
          strikes(face)) {
        if (fury < edgeTop) {
          fury++;
        } else {
          simInkerCount.update('edgeOver', (n) => n + 1, ifAbsent: () => 1);
        }
      }
      if (inker && again && !blank(face)) {
        shadow = applyFaceAssignment(face, c.diceFaces[face.faceIndex],
            c.diceSkillAssignments[face.faceIndex.toString()]);
      }
      if (carver && !blank(face)) {
        carve(face);
        if (again) feet(face);
      }
    } while (again);
    // Studies: the Dominion's cost bites when the hero ran out of rolls.
    if ((oath?.rollsLess ?? 0) > 0 && rolls >= maxRolls) oathStat('costActs');
    // Tests only: an unset Empty Face kept with a roll left (a Tracker at
    // full Aim keeps what it rolls, its Aim at stake).
    if (!spareTurn &&
        rolls < maxRolls &&
        face.faceIndex < c.diceFaces.length &&
        !(aimTop > 0 && core == ProfessionCore.trail && fury >= aimTop) &&
        isTowerEmptyFace(c.diceFaces[face.faceIndex],
            assigned: c.diceSkillAssignments, index: face.faceIndex)) {
      debugSimEmptyFaceKeptEarly++;
    }
    face = applyFaceAssignment(
      face,
      c.diceFaces[face.faceIndex],
      c.diceSkillAssignments[face.faceIndex.toString()],
    );
    face = echoed(face);
    // The people skill (rules 39): its side or version, its rule played.
    _goblinAssemble(face);
    final PeopleCast? peopleCast;
    (face, peopleCast) = _peopleCast(face);
    // The Writ (v1.212): every third round the skill faces fall silent.
    if (doctrine?.rule == DoctrineRule.writ &&
        writSilencesRound(rounds) &&
        face.type == 'Skill') {
      face = silencedFace(face);
    }
    // The strike signs: an Attack face takes their keywords, and their
    // element when it has none of its own.
    if (face.type == 'Attack') {
      if (s.strikeKeywords.isNotEmpty) {
        face = face.withKeywords({...face.keywords, ...s.strikeKeywords});
      }
      if (s.strikeElement.isNotEmpty && face.element == 'None') {
        face = face.withElement(s.strikeElement);
      }
    }
    // The Berserker's Attack faces are Pain strikes.
    if (has(Spec.berserker) && face.type == 'Attack') {
      face = face.withKeywords({...face.keywords, FaceKeyword.pain});
    }
    // The enemies' tampering, last as on the fight screen: a Curse on the
    // face, then the round's Silence.
    face = _tamperedFace(face, cursedFaces, silenced);
    // The face played, for next round's Echo.
    lastPlayed = face;
    playedDefend = face.type == 'Defend';
    final attack = face.type == 'Attack';
    if (face.hasKeyword(FaceKeyword.steady) &&
        (attack || face.type == 'Defend' || face.type == 'Heal')) {
      face = face.withValue(face.value + steadyBonus);
    }
    // Growth, as on the fight screen: the face gains growthStep for each
    // time it was played before in this fight.
    if (face.hasKeyword(FaceKeyword.growth) &&
        (attack || face.type == 'Defend' || face.type == 'Heal')) {
      final uses = growthUses[face.faceIndex] ?? 0;
      if (uses > 0) face = face.withValue(face.value + uses * growthStep);
      growthUses[face.faceIndex] = uses + 1;
    }
    // The guard, mend and spell signs on the face's number.
    face = switch (face.type) {
      'Defend' => face.withValue(s.guardValue(face.value, bank: guardBank)),
      'Heal' => face.withValue(s
          .mendValue(face.value, wisdomHealBonusFor(c.wisdom), bank: mendBank)),
      'Mana' => face.withValue(s.manaValue(face.value)),
      _ => face,
    };
    final skillId =
        face.linkedSkillID.isEmpty ? 'heavy_attack' : face.linkedSkillID;
    var element =
        faceHitElement(face.type, face.element, availableSkills[skillId]);
    // A Water or Ice skill puts its player's own burn out.
    if (face.type == 'Skill') {
      c.statusEffects = selfDouse(c.statusEffects, element);
    }
    // The sky and the anomaly dampen or feed the element (the fight
    // screen's _totalDamageFor); unchanged without them.
    var damageBase = ground(
        c.casterDamage(items, element, itemSets: itemSets), element,
        byParty: true);
    if (attack || face.type == 'Skill') {
      damageBase = s.strikeBase(
        damageBase,
        face.value,
        attackFace: attack,
        bank: strikeBank,
        percent: s.strikePercentFor(
          attackFace: attack,
          currentHealth: c.currentHealth,
          maxHealth: c.maxHealth,
          firstRound: rounds == 1,
        ),
      );
    }
    // The Dominion's oath (rules 38): an Attack face hits harder.
    final oathBonus = attack
        ? oath?.attackBonus ?? 0
        : face.type == 'Skill'
            ? oath?.skillBonus ?? 0
            : 0;
    damageBase += oathBonus;
    if (oathBonus > 0) {
      oathStat('gainActs');
      oathStat('gainAmt', oathBonus);
    }
    // The Relicbreaker's mana makes a sure critical of the strike.
    final sureCrit = has(Spec.relicbreaker) &&
        c.mana >= mods.relicThreshold &&
        (attack || face.type == 'Skill');
    if (sureCrit) c.mana -= mods.relicThreshold;
    // Sharpen (the Inker): each face rolled away this turn sharpens its
    // strikes.
    final sharpen = core == ProfessionCore.flurry && simInkerSharpen > 0
        ? simInkerSharpen * (rolls - 1)
        : 0;
    if (sharpen > 0) {
      simInkerCount.update('sharpen', (n) => n + rolls - 1,
          ifAbsent: () => rolls - 1);
    }
    PlayerActionResult rollFace({bool sure = false}) => resolvePlayerFace(
          face,
          availableSkills,
          damageBase,
          activeEffects: c.statusEffects,
          wisdomHealBonus: wisdomHealBonusFor(c.wisdom),
          wisdomManaBonus: wisdomManaBonusFor(c.wisdom),
          luck: c.luck,
          random: random,
          critChanceBonus: gear.critChance +
              perceptionCritBonus(c.professionId, c.perception) +
              ledgerChain +
              sharpen,
          forceCritical: sure,
          // With the armour meter, a skill that strikes from armour (Bastion
          // Slam) reads the meter as it stands.
          armor: armourMeter ? meter : 0,
        );
    // Edge at the top: the strike's Flurry hits are both sure criticals.
    final edgeCrit = edgeTop > 0 &&
        core == ProfessionCore.flurry &&
        fury >= edgeTop &&
        (attack || face.type == 'Skill');
    // Momentum (simMomentum): a full momentum cashes in as a sure critical
    // on the strike, and starts over.
    final surge = simMomentum &&
        momentum >= simMomentumNeeded &&
        (attack || face.type == 'Skill');
    if (surge) {
      momentum = 0;
      countAppFight('surge');
    }
    var result = rollFace(sure: sureCrit || edgeCrit || surge);
    // The cores on the face (profession_cores.dart), and their
    // specialisations (specialisations.dart).
    var crits = 0;
    var pitched = false;
    if (core == ProfessionCore.flurry && result.damageDealt > 0) {
      // The Inker: a striking shadow is the second hit (a shadow that does
      // not strike leaves the copy, as today).
      final shadowHits = inker && shadow != null && strikes(shadow);
      if (shadowHits) {
        simInkerCount.update('shadow', (n) => n + 1, ifAbsent: () => 1);
      }
      final second = shadowHits
          ? resolvePlayerFace(
              shadow,
              availableSkills,
              damageBase -
                  (attack ? face.value : 0) +
                  (shadow.type == 'Attack' ? shadow.value : 0),
              activeEffects: c.statusEffects,
              luck: c.luck,
              random: random,
              critChanceBonus: gear.critChance +
                  perceptionCritBonus(c.professionId, c.perception) +
                  ledgerChain +
                  sharpen,
              armor: armourMeter ? meter : 0,
            )
          : rollFace(sure: edgeCrit);
      // The Pitch Hand: the second hit slows its target.
      pitched = has(Spec.pitchHand) && second.damageDealt > 0;
      int hit(PlayerActionResult r) {
        if (!r.isCritical) {
          if (has(Spec.ledgerKnife)) ledgerChain += mods.ledgerStep;
          return r.damageDealt;
        }
        crits++;
        if (!has(Spec.ledgerKnife)) return r.damageDealt;
        if (mods.critsSteal) specGold += ledgerStealGold;
        if (!mods.chainKept) ledgerChain = 0;
        return ledgerCritical(r.damageDealt);
      }

      result = coreResult(
        result,
        damage: flurryDamage(hit(result), hit(second)),
      );
    }
    if (edgeCrit && result.damageDealt > 0) {
      fury = 0;
      simInkerCount.update('edgeCrit', (n) => n + 1, ifAbsent: () => 1);
    }
    // Bastion's arts (carver_bastion.dart), after the die as the fight
    // lets them: the bot keeps a full bar for the heavy blow and spends 2
    // to 3 Fury on Shoulder In (a strike, a wall to lean on) or Brace (a
    // thin wall).
    final kit = simBastionKit;
    if (carver && simBastionArts && fury >= 2 && fury < furyMax) {
      if (kit.contains(BastionSkill.shoulderIn) &&
          result.damageDealt > 0 &&
          fury == 2 &&
          bastionShoulderBonus(meter) >= 4) {
        fury -= bastionShoulderCost;
        result = coreResult(result,
            damage: result.damageDealt + bastionShoulderBonus(meter));
        simCarverCount.update('shoulder', (n) => n + 1, ifAbsent: () => 1);
      } else if (kit.contains(BastionSkill.brace) &&
          armourMeter &&
          result.damageDealt <= 0 &&
          meter < bastionBraceMeter) {
        fury -= bastionBraceCost;
        addMeter(bastionBraceMeter);
        simCarverCount.update('brace', (n) => n + 1, ifAbsent: () => 1);
      }
    }
    // Twist the Knife (an Inker starter): an Edge strike on a foe below
    // half its health hits 2 harder.
    if (edgeCrit && result.damageDealt > 0 && inkSt('twist')) {
      final t = dieTarget();
      if (t != null && t.health * 2 < t.maxHealth) {
        result = coreResult(result, damage: result.damageDealt + 2);
        simInkerCount.update('twist', (n) => n + 1, ifAbsent: () => 1);
      }
    }
    // The Tracker's Called Shot: at the top, the strike hits harder and
    // Pierces, and spends the Aim.
    final called = aimTop > 0 &&
        core == ProfessionCore.trail &&
        fury >= aimTop &&
        result.damageDealt > 0;
    if (called) {
      result =
          coreResult(result, damage: (result.damageDealt * aimMult).round());
      fury = 0;
      simAimCount.update('called', (n) => n + 1, ifAbsent: () => 1);
    }
    var heavy = false;
    // Blood Price: one short of the top, a striking face may buy the last
    // notch with Pain's cost (the bot pays above half health).
    if (carver &&
        result.damageDealt > 0 &&
        fury == furyMax - 1 &&
        !simCarverPriceUsed &&
        carverStarterFor(c.professionId, 'price') &&
        c.currentHealth * 2 > c.maxHealth) {
      final cost = max(1, (c.maxHealth * painHealthShare).round());
      if (c.currentHealth > cost) {
        c.currentHealth -= cost;
        simCarverPriceUsed = true;
        fury = furyMax;
        simCarverCount.update('price', (n) => n + 1, ifAbsent: () => 1);
      }
    }
    final cleanEdge = carver &&
        fury >= furyMax &&
        simCarverOverflow == 0 &&
        carverStarterFor(c.professionId, 'edge');
    if (carver && result.damageDealt > 0 && fury >= furyMax) {
      simCarverCount.update('heavy', (n) => n + 1, ifAbsent: () => 1);
    }
    if (core == ProfessionCore.fury && result.damageDealt > 0) {
      if (fury >= furyMax) {
        result = coreResult(
          result,
          damage: (result.damageDealt *
                  (has(Spec.lanternVanguard)
                      ? vanguardHeavyMultiplier
                      : furyHeavyMultiplier))
              .round(),
        );
        fury = 0;
        heavy = true;
        // The Lantern Vanguard's heavy blow raises the armour meter.
        if (armourMeter && has(Spec.lanternVanguard)) {
          addMeter((result.damageDealt * vanguardMeterShare).floor());
        }
      } else if (!carver) {
        fury++;
      }
    }
    // The weak links' Fury: the Vigil's Defend face, the Penitents' Mana
    // face.
    if (core == ProfessionCore.fury &&
        fury < furyMax &&
        ((has(Spec.standfast) && face.type == 'Defend') ||
            (has(Spec.burningPenance) && face.type == 'Mana'))) {
      fury++;
    }
    // The Lantern Vanguard's heavy blow is Fire and Pierces; the
    // Corsair's Verdict counts double and Pierces.
    // Bastion's Ram: 4 Fury, short of the heavy blow, for the whole meter
    // as damage on the strike's foe; the meter falls to half.
    if (carver &&
        simBastionArts &&
        !heavy &&
        kit.contains(BastionSkill.ram) &&
        result.damageDealt > 0 &&
        fury >= bastionRamCost &&
        meter >= 10) {
      fury -= bastionRamCost;
      result = coreResult(result, damage: result.damageDealt + meter);
      meter ~/= 2;
      simCarverCount.update('ram', (n) => n + 1, ifAbsent: () => 1);
    }
    var piercing = face.hasKeyword(FaceKeyword.pierce);
    if (called) piercing = true;
    final extras = result.extras;
    // The app's fight: the blows landed build the momentum, Hawk's Mark
    // fills it; a ward rides on the shield raised; Windwalker grants a
    // roll to the next round.
    // (The blows that land build it below, once the strike has landed.)
    if (simMomentum) {
      if (extras.chargesMomentum && momentum < simMomentumNeeded) {
        momentum = simMomentumNeeded;
        countAppFight('charge');
      }
    }
    if (simWardBite) {
      ward = result.blockAmount > 0 ? extras.reflect : null;
      if (extras.reflect != null) countAppFight('wardFace');
      if (ward != null) countAppFight('wardSet');
    }
    if (simBonusRolls && extras.bonusRolls > 0) {
      bonusRollsNext += extras.bonusRolls;
      countAppFight('bonusRoll');
    }
    void countExtra(String key) =>
        debugSimExtras.update(key, (n) => n + 1, ifAbsent: () => 1);
    if (simSkillExtras && extras.pierces && result.damageDealt > 0) {
      piercing = true;
      countExtra('pierce');
    }
    // True Edge: a heavy blow with no overflow this round Pierces.
    if (heavy && cleanEdge) {
      piercing = true;
      simCarverCount.update('edge', (n) => n + 1, ifAbsent: () => 1);
    }
    if (heavy && has(Spec.lanternVanguard)) {
      element = vanguardElement;
      piercing = true;
    }
    if (verdict && has(Spec.corsairsEye) && result.damageDealt > 0) {
      result = coreResult(
        result,
        damage: (result.damageDealt * mods.verdict).round(),
      );
      piercing = true;
    }
    if (crits > 0 && has(Spec.relicbreaker)) {
      final before = c.mana;
      c.mana = min(c.maxMana, c.mana + crits * mods.relicMana);
      manaGained += c.mana - before;
      c.currentHealth = min(
          c.maxHealth,
          c.currentHealth +
              (c.maxHealth * mods.relicHealShare * crits).round());
    }
    if (core == ProfessionCore.ashWell && result.manaGained > 0) {
      result = coreResult(
        result,
        mana: result.manaGained *
            (drawer ? drawerAshWellMultiplier : ashWellManaMultiplier),
      );
    }
    // Pain: the strike hits for double and costs its roller.
    final pain = face.hasKeyword(FaceKeyword.pain) && result.damageDealt > 0;
    var dealt =
        pain ? result.damageDealt * painDamageMultiplier : result.damageDealt;
    // A human's vow armed meets this blow (rules 39).
    dealt += _peopleVow(dealt,
        guards: result.blockAmount > 0, heals: result.healingDone > 0);
    // The rogue's kept promise: its bonus on this strike.
    dealt += people?.takeWordBonus(dealt) ?? 0;
    // By night the troll's strike deals more (rules 39).
    dealt += people?.strikeBonus(dealt) ?? 0;
    // The ranger troll's readied shot: it ignores guard and hits harder.
    if (people?.takeReadied(dealt) ?? false) {
      dealt += peopleReadiedShot;
      piercing = true;
      _peopleStat('readiedShot');
    }
    // The Tower's sky (rules 29), an Attack or Skill face's.
    if (weather != null && (attack || face.type == 'Skill')) {
      dealt = weather!.strike(dealt);
    }
    if (ctx != null) {
      dealt = ctx.blow(dealt, rounds,
          byParty: true, element: element, bossFight: bossFlags.any((b) => b));
    }
    // The Vigil's oath (rules 38): the hero's hits deal less.
    if (oath != null) dealt = oath!.hitAfterCost(dealt);
    // The Compact's riposte: the store rides the hero's hit, spent once the
    // hit lands (below).
    final riposte = oath?.riposteFrom(oathStore) ?? 0;
    if (dealt > 0) dealt += riposte;
    if (pain) {
      final cost = painCost(
        maxHealth: c.maxHealth,
        currentHealth: c.currentHealth,
      );
      // The Berserker with the armour meter pays from the meter first.
      if (armourMeter && has(Spec.berserker)) {
        final paid = painFromMeter(cost, meter);
        meter = paid.meter;
        c.currentHealth -= paid.life;
      } else {
        c.currentHealth -= cost;
      }
      // The Berserker's life paid feeds Fury (and, Tar-Hands, bleeds the
      // enemy).
      if (has(Spec.berserker) && cost > 0 && core == ProfessionCore.fury) {
        fury = min(furyMax, fury + mods.painFury);
        if (mods.painBleeds) dealt += cost;
      }
    }
    final target = dieTarget();
    // The Compact edge breaks a raised guard outright, while it lasts.
    if (target != null &&
        dealt > 0 &&
        edge > 0 &&
        target.guard > 0 &&
        !piercing) {
      edge--;
      target.guard = 0;
    }
    // A Fire strike sets its Burn (status_effect.dart), a skill that traded
    // its hit for one included.
    if (target != null && target.isAlive) {
      target.statusEffects = burnAfterStrike(
          target.statusEffects,
          burnForStrike(
              faceType: face.type,
              element: element,
              skill: face.type == 'Skill'
                  ? availableSkills[skillId] as Map<String, dynamic>?
                  : null,
              baseDamage: c.baseDamage,
              dealt: dealt));
    }
    if (target != null && dealt > 0) {
      final pierce = piercing;
      // An Armored foe shrugs off a point of an Attack face (not a Pierce).
      final plain = pierce
          ? dealt
          : strikeDamageAfterAffixes(dealt, face.type,
              armored: target.has(EnemyAffix.armored));
      // Rime's Brittle: a Frozen foe takes more.
      final struck = plain + rimeHitBonus(target, plain);
      final landed = clash
          ? target.landHit(
              struck,
              element,
              rounds,
              pierce: pierce,
              react: on('reaction'),
            )
          : target.takeHit(struck, element, pierce: pierce);
      if (landed > 0) crowsHits++;
      if (landed > 0 && riposte > 0) {
        oathStore = 0;
        oathStat('gainActs');
        oathStat('gainAmt', riposte);
      }
      if (landed > 0) oathStat('dealt', landed);
      // The Mire's oath (rules 38): the hero's hit poisons.
      if (landed > 0 && (oath?.poisonOnHit ?? 0) > 0 && target.isAlive) {
        oathStat('gainActs');
        oathStat('gainAmt', oath!.poisonOnHit);
        target.statusEffects = applyStatusEffect(
            target.statusEffects,
            StatusEffect(
                type: StatusEffectType.poison,
                remainingTurns: oathMirePoisonTurns,
                magnitude: oathMirePoisonAfter(
                    target.statusEffects
                        .where((e) => e.type == StatusEffectType.poison)
                        .fold<int>(0, (m, e) => max(m, e.magnitude)),
                    oath!.poisonOnHit)));
      }
      // The app's fight (simMomentum): a strike that lands builds the
      // momentum, one a blow (an Inker's two Flurry hits are one strike, as
      // the screen merges them); a blow stopped whole builds none.
      if (simMomentum && landed > 0) {
        // The Crows' oath (rules 38): it builds faster.
        final int blows = (extras.strikes < 1 ? 1 : extras.strikes) *
            (oath?.momentumRate ?? 1);
        if ((oath?.momentumRate ?? 1) > 1) oathStat('gainActs');
        momentum = momentum + blows > simMomentumNeeded
            ? simMomentumNeeded
            : momentum + blows;
      }
      if (!clash) target.health = max(0, target.health - landed);
      // An Ice or Electricity strike stacks, a physical one shatters
      // (element_stacks.dart).
      if (target.isAlive && (chillOn || shockOn)) {
        final stacked = stackAfterHit(target.statusEffects, element,
            landed: landed,
            power: stackPowerOf(
                face.type == 'Skill'
                    ? availableSkills[skillId] as Map<String, dynamic>?
                    : null,
                element),
            sky: weather,
            resists: target.resistsStacks,
            strikerBase: c.baseDamage,
            roll: random.nextDouble);
        target.statusEffects = stacked.effects;
        if (stacked.bonus > 0) {
          target.health = max(0, target.health - stacked.bonus);
        }
        // Rime: the ice holds against the Drawer's own Shatter, and Glass
        // Shards splashes the other foes.
        if (rime &&
            stacked.events.any((e) => e.kind == StackEventKind.shattered)) {
          target.statusEffects = rimeAfterOwnShatter(target.statusEffects);
          rimeShards(target, landed + stacked.bonus);
        }
      }
      // Low Blow (an Inker starter): an Edge strike Weakens its target.
      if (edgeCrit && inkSt('lowblow') && target.isAlive) {
        target.statusEffects = applyWeakenOver(
            target.statusEffects,
            StatusEffect(
                type: StatusEffectType.weaken,
                remainingTurns: 1,
                magnitude: lowBlow));
        simInkerCount.update('lowblow', (n) => n + 1, ifAbsent: () => 1);
      }
      // Venom (the Inker's kit): an Edge strike poisons its target.
      if (edgeCrit && simInkerKit.contains('venom') && target.isAlive) {
        target.statusEffects = applyStatusEffect(
            target.statusEffects,
            StatusEffect(
                type: StatusEffectType.poison,
                remainingTurns: 2,
                magnitude: simInkerVenomPower));
        simInkerCount.update('venom', (n) => n + 1, ifAbsent: () => 1);
      }
      // Hobble (a Tracker starter): a Called Shot slows its target.
      if (called && aimSt('hobble') && target.isAlive) {
        target.statusEffects = applyWeakenOver(target.statusEffects, pitchSlow);
      }
      if (pitched && target.isAlive) {
        target.statusEffects =
            applyStatusEffect(target.statusEffects, pitchSlow);
      }
      // Against an Evil foe the Vanguard's heavy blow heals; the
      // Inquisition's weakens.
      if (heavy && has(Spec.lanternVanguard)) {
        if (isEvilFoe(target.data)) {
          c.currentHealth = min(c.maxHealth,
              c.currentHealth + (landed * mods.vanguardEvilHeal).round());
        }
        if (mods.vanguardWeakens && target.isAlive) {
          target.statusEffects =
              applyStatusEffect(target.statusEffects, specWeaken);
        }
      }
      // The Fever Blade's Rot, a stack for each critical hit.
      if (has(Spec.feverBlade) && target.isAlive) {
        for (var i = 0; i < crits; i++) {
          target.statusEffects =
              mods.withRotOf(target.statusEffects, (landed / 2).round());
        }
      }
      // The Trail's Verdict stuns (Trapwright: the Scaffolders a second
      // foe, the Quarrymen through the guard); its first face poisons
      // (Fen Guide; the Heron's Wake slows too).
      if (verdict && has(Spec.trapwright)) {
        final stunned = [
          target,
          ...ens.where((e) => !identical(e, target)),
        ].where((e) => e.isAlive).take(mods.stunTargets);
        for (final e in stunned) {
          e.statusEffects = applyStatusEffect(e.statusEffects, mods.stun);
          if (mods.trapBreaksGuard) e.guard = 0;
        }
      }
      if (target.isAlive && firstOfRun && has(Spec.fenGuide)) {
        target.statusEffects = applyStatusEffect(
            target.statusEffects, mods.fenPoisonFor((landed / 2).round()));
        if (mods.fenSlows) {
          target.statusEffects =
              applyStatusEffect(target.statusEffects, specWeaken);
        }
      }
      bestHit = max(bestHit, landed);
      if (element != 'None') target.elementsHit.add(element);
      final drained = gear.lifestealFor(landed);
      if (drained > 0) {
        c.currentHealth = min(c.maxHealth, c.currentHealth + drained);
      }
      if (gear.manaOnHit > 0) {
        final before = c.mana;
        c.mana = min(c.maxMana, c.mana + gear.manaOnHit);
        manaGained += c.mana - before;
      }
      // Cleave: every other enemy standing takes a share of the blow.
      if (face.hasKeyword(FaceKeyword.cleave)) {
        for (final other in ens) {
          if (identical(other, target) || !other.isAlive) continue;
          final splash = (dealt * cleaveSplashShare).round();
          if (clash) {
            other.landHit(splash, element, rounds, react: on('reaction'));
          } else {
            other.health = max(
              0,
              other.health - other.takeHit(splash, element),
            );
          }
        }
      }
      // A skill's splash (#1798): the other foes standing take a
      // share, all of them or as many as it names.
      if (simSkillExtras && extras.splashShare > 0) {
        var hit = 0;
        for (final other in ens) {
          if (identical(other, target) || !other.isAlive) continue;
          if (extras.splashTargets > 0 && hit >= extras.splashTargets) break;
          hit++;
          final splash = (dealt * extras.splashShare).round();
          if (splash <= 0) continue;
          if (clash) {
            other.landHit(splash, element, rounds, react: on('reaction'));
          } else {
            other.health = max(
              0,
              other.health - other.takeHit(splash, element),
            );
          }
        }
        if (hit > 0) countExtra('splash');
      }
      if (attack && landed > 0) rollStatuses(s.strikeStatuses, target);
    }
    // The people skill after the blow (rules 39): an explosion, a price
    // back.
    _peopleAfter(peopleCast);
    final inflicted = result.inflictedStatus;
    if (target != null && inflicted != null && target.isAlive) {
      target.statusEffects = applyStatusEffect(
        target.statusEffects,
        s.playerInflicted(inflicted),
      );
    }
    // A skill's status on every foe, its second status, its cleanse
    // (#1798), as the fight plays them (fight_rounds.dart).
    if (simSkillExtras && target != null) {
      final laid = [
        if (inflicted != null) s.playerInflicted(inflicted),
        if (extras.secondStatus != null) extras.secondStatus!,
      ];
      if (extras.secondStatus != null) countExtra('second');
      if (extras.statusAll && laid.isNotEmpty) countExtra('statusAll');
      for (final enemy in extras.statusAll ? ens : [target]) {
        if (!enemy.isAlive) continue;
        for (final status in laid) {
          // The struck foe has its first status already.
          if (identical(enemy, target) &&
              inflicted != null &&
              identical(status, laid.first)) {
            continue;
          }
          enemy.statusEffects = applyStatusEffect(enemy.statusEffects, status);
        }
      }
    }
    if (simSkillExtras && extras.cleanse.isNotEmpty) {
      final before = c.statusEffects.length;
      c.statusEffects = extras.cleansed(c.statusEffects);
      if (c.statusEffects.length < before) countExtra('cleanse');
    }
    // A heal mends the most wounded member standing (heal_target.dart),
    // and what heals past full counts on them.
    final healTo = result.healingDone > 0 &&
            result.damageDealt == 0 &&
            result.blockAmount == 0
        ? healTargetOf(0)
        : 0;
    final mended = healTo < 0 ? 0 : healTo;
    // A mend sign turns healing past full into block, and lifts
    // afflictions.
    if (face.type == 'Heal' && result.healingDone > 0) {
      block += s.shieldFromOverheal(
        healing: result.healingDone,
        currentHealth: currentOf(mended),
        maxHealth: maxOf(mended),
      );
      if (s.mendCleanse > 0) {
        c.statusEffects = c.statusEffects.skip(s.mendCleanse).toList();
      }
    }
    // The heal rule (heal_rules.dart): the Anvil-Deaf's wall takes no Heal
    // faces; the Watchfire's heals from the die don't tire, they are its
    // fire.
    final heal = healed(HealSource.face, result.healingDone,
        noHealFaces:
            mods.noHealFaces && has(Spec.briarGuard) && face.type == 'Heal',
        round: rounds);
    if (core == ProfessionCore.watchfire && heal > 0) {
      // Every heal from the die burns (under the Beacon, every enemy);
      // the part past full feeds the fire.
      for (final burnTarget in [
        if (has(Spec.beacon))
          ...ens.where((e) => e.isAlive)
        else if (firstLiving() case final first?)
          first,
      ]) {
        final burn = (heal *
                (kindleFire > 0 ? kindleHealBurn : watchfireHealBurnShare) *
                (has(Spec.beacon) ? mods.beaconBurn : 1))
            .round();
        burnTarget.health = max(
          0,
          burnTarget.health -
              (burnsLight()
                  ? burnTarget.takeHit(burn, beaconElement, pierce: true)
                  : burn),
        );
      }
      if (has(Spec.ashenHand)) {
        ashenHand((heal * watchfireHealBurnShare).round());
      }
      fire = fireAfterHeal(
        fire: fire,
        healing: heal,
        currentHealth: currentOf(mended),
        maxHealth: maxOf(mended),
        beacon: has(Spec.beacon),
      );
    }
    overhealed(heal, current: currentOf(mended), full: maxOf(mended));
    mend(mended, heal);
    // The High Ground: what the face blocks, before the parry and the meter.
    final faceBlock =
        people?.machine?.guardOf(highGround(result.blockAmount)) ??
            highGround(result.blockAmount);
    // A Defend face meets the strongest blow coming at it as a parry,
    // worth half again as much, instead of guarding the first to strike.
    var parried = false;
    if (on('parry') && face.type == 'Defend' && result.blockAmount > 0) {
      _SimEnemy? mark;
      var markBlow = 0;
      for (final e in ens) {
        if (!e.isAlive) continue;
        final blow = e.charged ?? e.planned;
        if (blow == null || blow.intent != EnemyIntent.attack) continue;
        if (blow.damage >= markBlow) {
          mark = e;
          markBlow = blow.damage;
        }
      }
      if (mark != null) {
        mark.parryBlock += parryAmount(faceBlock);
        parried = true;
      }
    }
    // With the armour meter, the Glacial Ward and a Defend face dealt as
    // the ranger's Verdict count double into it.
    final doubled = armourMeter &&
        (face.linkedSkillID == glacialWardSkillId ||
            (verdict && face.type == 'Defend'));
    if (!parried) block += faceBlock * (doubled ? 2 : 1);
    // By day the troll's guard blocks more (rules 39).
    if (face.type == 'Defend' && faceBlock > 0) {
      block += people?.dayGuardNow ?? 0;
    }
    // The Last Watch: a Defend face feeds the fire.
    if (face.type == 'Defend' &&
        has(Spec.longVigil) &&
        mods.defendFeedsFire &&
        result.blockAmount > 0) {
      fire = min((c.maxHealth * watchfireCapShare).round(), fire + faceBlock);
    }
    // A Defend face arms the guard signs, and may heal.
    if (face.type == 'Defend' && result.blockAmount > 0) {
      guardArmed = !s.isEmpty;
      c.currentHealth = min(c.maxHealth, c.currentHealth + s.guardHeal);
    }
    if (result.manaGained > 0) {
      // The armour meter: a share of a Mana face's mana wards the hero.
      if (armourMeter) addMeter(armourMeterFromMana(result.manaGained));
      final before = c.mana;
      final overflow = c.mana + result.manaGained - c.maxMana;
      c.mana = min(c.maxMana, c.mana + result.manaGained);
      if (face.type == 'Mana') brim();
      if (drawer && face.type == 'Mana') rimeAfterPour(max(0, overflow));
      manaGained += c.mana - before;
      // The Censer Mage: mana past full burns the enemy (the
      // Inquisition's smoke weakens it).
      final burnTarget = firstLiving();
      if (has(Spec.censerMage) && overflow > 0 && burnTarget != null) {
        burnTarget.health = max(
            0, burnTarget.health - mods.censerBurnFor(overflow, damageBase));
        if (mods.censerWeakens && burnTarget.isAlive) {
          burnTarget.statusEffects =
              applyStatusEffect(burnTarget.statusEffects, specWeaken);
        }
        phasesEntered += burnTarget.advancePhases();
      }
    }
    c.statusEffects = tickStatusEffects(c.statusEffects);
  }

  // The companions' turns (sim_companions.dart), as the fight screen
  // plays an auto-aiming party: each rolls their signature die (again on
  // a blank face, as the hero), the face cast with their own skills at
  // their damage on the enemy the hero aims at; a Heal mends them, a
  // Defend guards them, a Mana face fills the shared pool.
  void _companionsTurn() {
    final ctx = this.ctx;
    alliesActing = 0;
    alliesDefending = 0;
    guardian = null;
    for (final a in allies) {
      if (a.isKnockedOut || a.stunned || a.faces.isEmpty) continue;
      alliesActing++;
      var face = rollDie(a.faces, random);
      for (var r = 1; face.type == 'Empty' && r < _maxRolls; r++) {
        face = rollDie(a.faces, random);
      }
      face = applyFaceAssignment(face, a.faces[face.faceIndex], null);
      if (doctrine?.rule == DoctrineRule.writ &&
          writSilencesRound(rounds) &&
          face.type == 'Skill') {
        face = silencedFace(face);
      }
      a.facesPlayed[face.type] = (a.facesPlayed[face.type] ?? 0) + 1;
      final skillId =
          face.linkedSkillID.isEmpty ? 'heavy_attack' : face.linkedSkillID;
      final element =
          faceHitElement(face.type, face.element, a.skills[skillId]);
      if (face.type == 'Skill') {
        a.statusEffects = selfDouse(a.statusEffects, element);
      }
      if (face.type == 'Skill') {
        a.skillsCast[skillId] = (a.skillsCast[skillId] ?? 0) + 1;
      }
      final result = resolvePlayerFace(
        face,
        a.skills,
        a.damage,
        activeEffects: a.statusEffects,
        wisdomHealBonus: wisdomHealBonusFor(a.wisdom),
        wisdomManaBonus: wisdomManaBonusFor(a.wisdom),
        luck: a.luck,
        random: random,
        critChanceBonus: perceptionCritBonus(a.professionId, a.perception),
        armor: a.armor,
      );
      var dealt = face.hasKeyword(FaceKeyword.pain) && result.damageDealt > 0
          ? result.damageDealt * painDamageMultiplier
          : result.damageDealt;
      if (ctx != null) {
        dealt = ctx.blow(dealt, rounds,
            byParty: true,
            element: element,
            bossFight: bossFlags.any((b) => b));
      }
      final target = on('squad') ? _focusTarget(ens) : firstLiving();
      if (target != null) {
        target.statusEffects = burnAfterStrike(
            target.statusEffects,
            burnForStrike(
                faceType: face.type,
                element: element,
                skill: face.type == 'Skill'
                    ? a.skills[skillId] as Map<String, dynamic>?
                    : null,
                baseDamage: a.damage,
                dealt: dealt));
      }
      if (target != null && dealt > 0) {
        final pierce = face.hasKeyword(FaceKeyword.pierce);
        final struck = pierce
            ? dealt
            : strikeDamageAfterAffixes(dealt, face.type,
                armored: target.has(EnemyAffix.armored));
        final landed = clash
            ? target.landHit(struck, element, rounds,
                pierce: pierce, react: on('reaction'))
            : target.takeHit(struck, element, pierce: pierce);
        if (!clash) target.health = max(0, target.health - landed);
        if (target.isAlive && (chillOn || shockOn)) {
          final stacked = stackAfterHit(target.statusEffects, element,
              landed: landed,
              power: stackPowerOf(
                  face.type == 'Skill'
                      ? a.skills[skillId] as Map<String, dynamic>?
                      : null,
                  element),
              sky: weather,
              resists: target.resistsStacks,
              strikerBase: a.damage,
              roll: random.nextDouble);
          target.statusEffects = stacked.effects;
          if (stacked.bonus > 0) {
            target.health = max(0, target.health - stacked.bonus);
          }
        }
        a.damageDealt += landed;
        bestHit = max(bestHit, landed);
        if (element != 'None') target.elementsHit.add(element);
      }
      final inflicted = result.inflictedStatus;
      if (target != null && inflicted != null && target.isAlive) {
        target.statusEffects =
            applyStatusEffect(target.statusEffects, inflicted);
      }
      var heal = result.healingDone;
      if (condition == BattlefieldCondition.shrine) {
        heal = (heal * shrineHealMultiplier).round();
      }
      heal = ctx?.heal(heal, rounds) ?? heal;
      if (on('fatigue') && heal > 0) heal = fatiguedHeal(heal, a.healsGiven++);
      // A companion's heal mends the most wounded member standing too.
      final allyIndex = allies.indexOf(a) + 1;
      final allyHealTo =
          heal > 0 && result.damageDealt == 0 && result.blockAmount == 0
              ? healTargetOf(allyIndex)
              : allyIndex;
      mend(allyHealTo < 0 ? allyIndex : allyHealTo, heal);
      a.block += highGround(result.blockAmount);
      if (face.type == 'Defend' && result.blockAmount > 0) {
        alliesDefending++;
        if (guardian == null || a.block > guardian!.block) guardian = a;
      }
      if (result.manaGained > 0) {
        final before = c.mana;
        c.mana = min(c.maxMana, c.mana + result.manaGained);
        manaGained += c.mana - before;
      }
      a.statusEffects = tickStatusEffects(a.statusEffects);
    }
  }
}
