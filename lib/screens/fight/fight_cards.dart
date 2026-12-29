part of '../fight_screen.dart';

/// Tests only: the last [_heroLossSplit] the hero's plate read (its blow,
/// what his defences take, the status tick and its kind).
@visibleForTesting
({
  int blow,
  int blocked,
  int tick,
  StatusEffectType? tickKind
})? debugHeroLossSplit;

/// The party's and the enemies' cards, and the enemy sheet.
extension _FightCards on _FightScreenState {
  // --- Party column --------------------------------------------------------

  /// A small labelled state chip on an enemy card: winding up, staggered,
  /// rallied.
  Widget _stateChip(
    IconData icon,
    String label,
    Color color, {
    String? tooltip,
  }) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: IconSize.inline, color: color),
          const SizedBox(width: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
    return tooltip == null ? chip : Tooltip(message: tooltip, child: chip);
  }

  /// The name of a foe's group in the player's language, for its emblem: a
  /// clan's is its faction's name, every other look has a string of its own
  /// (`enemy_group_<id>`).
  String _groupNameFor(EnemyGroup group) {
    final lang = ref.watch(appLanguageProvider);
    // A clan's look (it wears the clan's banner) is named by the faction.
    if (group.banner != null) {
      final factions = ref.watch(localizedDbProvider(factionsSchema)).value;
      final name = (factions?[group.id] as Map?)?['name']?.toString();
      if (name != null && name.isNotEmpty) return name;
    }
    return trFor(lang, enemyGroupNameKey(group.id));
  }

  /// The element of the die the player has picked, or null.
  String? _pickedDieElement() {
    final id = _dieLocks.selected;
    final actor = id == null ? null : _memberById(id);
    final face = id == null ? null : _currentFaces[id];
    if (actor == null || face == null) return null;
    final skills = ref.read(localizedDbProvider(skillsSchema)).value ??
        const <String, dynamic>{};
    final e = _elementFor(face, _availableSkillsFor(actor, skills));
    return e == 'None' ? null : e;
  }

  /// The first living foe the picked die's element is weak against.
  _EnemyMember? _weakFoeForPickedDie() {
    final e = _pickedDieElement();
    if (e == null) return null;
    for (final foe in _enemies) {
      if (foe.isAlive && enemyWeaknesses(foe.data).contains(e)) return foe;
    }
    return null;
  }

  /// The elements the living party can strike with: their dice's faces
  /// and the skills set on them, and the hero's known damage spells
  /// (a spell's element meets a weakness too, fight_actions.dart), whatever
  /// the ink left, so a mark does not blink as the ink comes and goes.
  Set<String> _partyStrikeElements() {
    final skills = ref.read(localizedDbProvider(skillsSchema)).value ??
        const <String, dynamic>{};
    final session = ref.read(playerSessionProvider);
    return {
      for (final m in _party)
        if (!m.isKnockedOut)
          ...dieElements(m.dieFaces, m.diceSkillAssignments, skills),
      for (final id in _drawerKnownSpellIds(session))
        if (_spells[id] case final spell?
            when spell.effect == SpellEffectKind.damage &&
                spell.element != 'None')
          spell.element,
    };
  }

  /// The weakness (red, ×3) and resistance (grey, ×½) marks on [enemy]'s
  /// nameplate. A weak mark is ringed while the picked die has its element.
  List<FightMark> _elementMarks(_EnemyMember enemy) {
    final lang = ref.watch(appLanguageProvider);
    final known = _knownElementsFor(enemy);
    final picked = _pickedDieElement();
    final usable = _partyStrikeElements();
    return [
      // A weakness only when the party has a strike of it (QA's newcomer
      // review, finding 5: "×3" for an element the hero cannot use is a
      // riddle); the foe's sheet still says it.
      for (final e in known.weak)
        if (usable.contains(e))
          FightMark(
            icon: elementIcon(e),
            text: '×${weaknessMultiplier.round()}',
            weak: true,
            lit: e == picked,
            tip: [
              trFor(
                lang,
                'tower_weak_tip_title',
              ).replaceAll('{element}', elementLabel(e, lang)),
              trFor(lang, 'tower_weak_tip_body')
                  .replaceAll('{element}', elementLabel(e, lang))
                  .replaceAll('{n}', '${weaknessMultiplier.round()}'),
              trFor(
                lang,
                'tower_weak_tip_glow',
              ).replaceAll('{element}', elementLabel(e, lang)),
              trFor(lang, 'tower_resist_tip'),
            ].join('\n'),
          ),
      for (final e in known.resist)
        FightMark(
          icon: elementIcon(e),
          text: '×½',
          weak: false,
          tip: '${trFor(lang, 'resists_label')} ${elementLabel(e, lang)}',
        ),
    ];
  }

  /// What the blows aimed at [member] this round would take off, after
  /// armor, resist and block, from the enemies the party reads in full (see
  /// [telegraphTierFor]); each blow is figured on its own, as on its
  /// enemy's intent box. Zero when none is read or none is aimed here.
  /// On the Tower's pages a wind-up's blow is told whatever the party reads,
  /// so it counts too (#1920). [losses]: each foe's share, by its key; what
  /// the foes' plates say, so they always add up to [net].
  /// [unbroken]: Bastion's Unbroken will have been spent.
  ({
    int net,
    int absorbed,
    int meter,
    int meterAfter,
    Map<String, int> losses,
    bool unbroken,
  }) _incomingBreakdown(_PartyMember member, Map<String, dynamic> items) {
    if (member.isKnockedOut) {
      return (
        net: 0,
        absorbed: 0,
        meter: member.armourMeter,
        meterAfter: member.armourMeter,
        losses: const {},
        unbroken: _bastionUnbrokenUsed,
      );
    }
    final skills =
        ref.read(localizedDbProvider(skillsSchema)).value ?? const {};
    var sum = 0, soaked = 0;
    // The armour meter drains blow after blow (armour_meter.dart): the
    // meter as the foes' turn finds it (this turn's block in it), then each
    // read blow takes what it can.
    final metered = _armourMeterOn;
    var meter = member.armourMeter, meterAfter = meter;
    var first = true;
    final losses = <String, int>{};
    var fire = member.isPlayer ? _core.fire : 0;
    var unbroken = _bastionUnbrokenUsed;
    final tellsWindUps = _simple || _colossus != null;
    for (final enemy in _enemies) {
      final pending = enemy.pendingMove;
      // Only the blow that lands this round, as far as the party reads it
      // (the foe's die read, early floors' dice read included: where its die
      // says "Strike 4" the bar says -4, and nothing where the die shows
      // nothing): not a wind-up being charged, a blow already landed, nor a
      // stunned foe's.
      if (!enemy.isAlive ||
          enemy.staggered ||
          enemy.pendingSpent ||
          pending == null ||
          pending.targetId != member.id ||
          !(pending.release || pending.move.intent == EnemyIntent.attack) ||
          isStunned(enemy.statusEffects) ||
          (!(pending.release && tellsWindUps) &&
              _shownTierFor(enemy, read: widget.modifiers.foeDiceRead) !=
                  TelegraphTier.full)) {
        continue;
      }
      final hit = _expectedHit(enemy, skills, items);
      if (hit == null) continue;
      if (metered) {
        if (first) {
          meter = hit.meter;
          meterAfter = hit.meter;
          first = false;
        }
        final soak = _metered(
          member,
          hit.net + hit.absorbed,
          meterAfter,
          unbroken: unbroken,
        );
        final loss = _afterCapAndFire(member, soak.damage, fire);
        fire = loss.fire;
        unbroken = soak.unbroken;
        losses[enemy.key] = loss.damage;
        sum += loss.damage;
        soaked += meterAfter - soak.meter;
        meterAfter = soak.meter;
      } else {
        final loss = _afterCapAndFire(member, hit.net, fire);
        fire = loss.fire;
        losses[enemy.key] = loss.damage;
        sum += loss.damage;
        soaked += hit.absorbed;
      }
    }
    return (
      net: sum,
      absorbed: soaked,
      meter: meter,
      meterAfter: meterAfter,
      losses: losses,
      unbroken: unbroken,
    );
  }

  /// A told blow of [cut] met by [member]'s [meter], as the foes' turn meets
  /// it (_takeEnemyTurn): the Standfast's soak, and Bastion's Unbroken while
  /// it is not spent ([unbroken]).
  ({int damage, int meter, bool unbroken}) _metered(
    _PartyMember member,
    int cut,
    int meter, {
    required bool unbroken,
  }) {
    final soak = member.isPlayer && _core.has(Spec.standfast)
        ? standfastSoak(cut, meter)
        : armourMeterSoak(cut, meter);
    if (cut > 0 &&
        member.isPlayer &&
        _bastionKit.contains(BastionSkill.unbroken) &&
        !unbroken &&
        meter > 0 &&
        soak.meter == 0) {
      return (damage: soak.damage ~/ 2, meter: 1, unbroken: true);
    }
    return (damage: soak.damage, meter: soak.meter, unbroken: unbroken);
  }

  /// What is left of a told blow once the Tower's blow cap and the Watchfire
  /// ([fire]) have met it, as in the foes' turn.
  ({int damage, int fire}) _afterCapAndFire(
    _PartyMember member,
    int damage,
    int fire,
  ) {
    final cap = widget.modifiers.towerBlowCap;
    final capped = member.isPlayer && cap != null
        ? min(damage, max(1, (member.maxHealth * cap).round()))
        : damage;
    final soaked = min(fire, capped);
    return (damage: capped - soaked, fire: fire - soaked);
  }

  /// The blow a foe's plate tells: its own number, before any armour, block
  /// or resistance of the hero's (it never moves while the hero's die
  /// changes; what the blow does to the hero is told on the hero's own bar).
  int? _toldBlowRaw(_EnemyMember foe) {
    final pending = foe.pendingMove;
    if (pending == null) return null;
    final items = ref.read(localizedDbProvider(itemsSchema)).value ?? const {};
    final skills =
        ref.read(localizedDbProvider(skillsSchema)).value ?? const {};
    if (pending.move.intent == EnemyIntent.charge && !pending.release) {
      final plan = _plannedFaces(skills, items);
      return _incomingDamage(
        foe,
        pending.move,
        leaderStanding: _leaderStanding,
        announced: true,
        plan: plan,
        round: _roundsStarted + 1,
      );
    }
    final hit = _expectedHit(foe, skills, items);
    return hit?.raw;
  }

  /// The foe's blow is stopped whole by the hero's armour (the flat cut
  /// takes all of it: nothing reaches the health, the meter is not touched):
  /// its plate keeps the blow's number and adds a small shield.
  bool _toldStopped(_EnemyMember foe) {
    final pending = foe.pendingMove;
    if (pending == null ||
        !(pending.release || pending.move.intent == EnemyIntent.attack)) {
      return false;
    }
    final items = ref.read(localizedDbProvider(itemsSchema)).value ?? const {};
    final skills =
        ref.read(localizedDbProvider(skillsSchema)).value ?? const {};
    final hit = _expectedHit(foe, skills, items);
    return hit != null && hit.raw > 0 && hit.net == 0 && hit.absorbed == 0;
  }

  /// What [foe]'s next blow takes from its target's health, for the plates:
  /// its share of the hero plate's loss when it lands this round; for a
  /// wind-up, the blow it releases in the next round, that round's Tide and
  /// all, against the armour then left. Null when it has no blow to tell.
  int? _toldLoss(_EnemyMember foe) {
    final pending = foe.pendingMove;
    final target = pending == null ? null : _memberById(pending.targetId);
    if (pending == null || target == null || target.isKnockedOut) return null;
    final items = ref.read(localizedDbProvider(itemsSchema)).value ?? const {};
    final now = _incomingBreakdown(target, items);
    if (pending.move.intent != EnemyIntent.charge || pending.release) {
      return now.losses[foe.key];
    }
    final plan = _plannedFaces(
      ref.read(localizedDbProvider(skillsSchema)).value ?? const {},
      items,
    );
    final raw = _incomingDamage(
      foe,
      pending.move,
      leaderStanding: _leaderStanding,
      announced: true,
      plan: plan,
      round: _roundsStarted + 1,
    );
    if (!_armourMeterOn) {
      return _afterCapAndFire(
        target,
        max(0, raw - _mitigationFor(target, pending.move.element, items)),
        0,
      ).damage;
    }
    final armour = _armourOf(target, items);
    // The Briar Guard's armour comes back as the round opens.
    final left =
        now.losses.isEmpty ? _meterAtFoesTurn(target, plan) : now.meterAfter;
    var meter = target.isPlayer && _core.has(Spec.briarGuard)
        ? briarMeterRegained(left, target.armourOpening)
        : left;
    var unbroken = now.unbroken;
    var damage = 0;
    // The foes strike in their order: the wind-ups told before this one's
    // meet the armour first (#1924).
    for (final e in _enemies) {
      final move = e.pendingMove;
      final own = e.key == foe.key;
      if (move == null ||
          !own && (!_tellsWindUpNext(e) || move.targetId != target.id)) {
        continue;
      }
      final blow = own
          ? raw
          : _incomingDamage(
              e,
              move.move,
              leaderStanding: _leaderStanding,
              announced: true,
              plan: plan,
              round: _roundsStarted + 1,
            );
      final resist =
          _elementalResist(move.move.element, target.equippedItemIds, items) +
              armourMeterFlatCut(armour);
      final soak = _metered(
        target,
        max(0, blow - resist),
        meter,
        unbroken: unbroken,
      );
      meter = soak.meter;
      unbroken = soak.unbroken;
      damage = soak.damage;
      if (own) break;
    }
    return _afterCapAndFire(target, damage, 0).damage;
  }

  /// What the hero's plate says [hero] loses by the next roll: the blows told
  /// ([_incomingBreakdown]), then the poison and the burn that tick as the
  /// round opens, the ones those blows bring counted in (#1924). The foes'
  /// plates tell their blows alone. Always [_heroLossSplit]'s
  /// blow - blocked + tick.
  int _heroLossTold(_PartyMember hero, Map<String, dynamic> items) {
    final split = _heroLossSplit(hero, items);
    debugHeroLossSplit = split;
    return split.blow - split.blocked + split.tick;
  }

  /// [_heroLossTold] in its parts, for a plate whose sum adds up (QA's
  /// newcomer review, finding 5; no rule of its own): [blow], the told blows
  /// at the hero as the foes' plates show them (before his defences:
  /// _expectedHit's raw); [blocked], what his Block, armour, the meter and
  /// the fire take off them; [tick], the poison and the burn that tick as
  /// the round opens, those the blows lay counted in; [tickKind], the larger
  /// of the two (the burn on a tie), null when nothing ticks.
  ({int blow, int blocked, int tick, StatusEffectType? tickKind})
      _heroLossSplit(_PartyMember hero, Map<String, dynamic> items) {
    final told = _incomingBreakdown(hero, items);
    final skills =
        ref.read(localizedDbProvider(skillsSchema)).value ?? const {};
    var raw = 0;
    for (final e in _enemies) {
      if (!told.losses.containsKey(e.key)) continue;
      raw += _expectedHit(e, skills, items)?.raw ?? told.losses[e.key]!;
    }
    final blow = max(raw, told.net);
    if (hero.isKnockedOut) {
      return (blow: blow, blocked: blow - told.net, tick: 0, tickKind: null);
    }
    // His own turn counts his effects down before the foes strike.
    var effects = _foeTurn || _foeActing != null
        ? hero.statusEffects
        : tickStatusEffects(hero.statusEffects);
    for (final e in _enemies) {
      final loss = told.losses[e.key];
      final move = e.pendingMove?.move;
      if (loss == null || move == null) continue;
      effects = burnAfterFoeBlow(
        effects,
        skillId: move.skillId,
        element: move.element,
        skill: skills[move.skillId] as Map<String, dynamic>?,
        foeDamage: e.damage,
        dealt: loss,
      );
      final laid = move.inflictedStatus ??
          (e.hasAffix(EnemyAffix.venomous) ? _venomousPoison : null);
      if (laid != null) {
        effects = applyStatusEffect(
          effects,
          applyWisdomResistance(laid, hero.wisdom),
        );
      }
    }
    final poison = poisonDamageFor(effects);
    final burn = nextTickFor(effects, StatusEffectType.burn, sky: _sky).amount;
    return (
      blow: blow,
      blocked: blow - told.net,
      tick: poison + burn,
      tickKind: burn > 0 && burn >= poison
          ? StatusEffectType.burn
          : poison > 0
              ? StatusEffectType.poison
              : null,
    );
  }

  /// A told blow in the foe's sheet: its strength, then what the hero would
  /// lose of it when his armour takes a part ("29 damage, 17 after armour").
  String _toldSentence(int raw, int? loss) => '$raw ${tr(ref, 'damage_word')}'
      '${loss == null || loss == raw ? '' : ', ${tr(ref, 'told_after_armour').replaceAll('{n}', '$loss')}'}';

  /// A member's health bar; the blow the party can read is drawn on it as
  /// the part it would take off, with "−N" at its end and the sentence on a
  /// long press.
  Widget _buildPartyHp(_PartyMember member, Map<String, dynamic> items) {
    final breakdown = _incomingBreakdown(member, items);
    final incoming = breakdown.net;
    final metered = _armourMeterOn;
    final bar = _buildHpBar(
      member.currentHealth,
      member.maxHealth,
      pending: incoming,
      // The meter's soak shows on the chip (its number), not on the bar.
      absorbed: metered ? 0 : breakdown.absorbed,
      statuses: member.statusEffects,
      holdId: 'm:${member.id}',
    );
    // The Tower's armour chip under the bar: the meter and what the read
    // blows will drain of it, or the flat armour with the meter off.
    final chip = TowerPanelStyle.of(context) && !member.isKnockedOut
        ? Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: InkArmourChip(
                key: Key('armour_chip_${member.id}'),
                value: metered
                    ? member.armourMeter
                    : _mitigationFor(member, 'None', items),
                after: metered ? breakdown.meterAfter : null,
                tip: tr(ref, metered ? 'armour_meter_tip' : 'armour_flat_tip'),
              ),
            ),
          )
        : null;
    if (incoming <= 0) {
      return chip == null
          ? bar
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [bar, chip],
            );
    }
    final colorScheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tr(
        ref,
        'incoming_tip',
      ).replaceAll('{name}', member.displayName).replaceAll('{n}', '$incoming'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            key: Key('incoming_${member.id}'),
            children: [
              Expanded(child: bar),
              const SizedBox(width: 4),
              Text(
                '-$incoming',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.error,
                ),
              ),
            ],
          ),
          if (chip != null) chip,
        ],
      ),
    );
  }

  /// A health bar with its numbers inside -- shared by both columns.
  /// With [pending] damage on the way (the dice aimed at an enemy, see
  /// [_previewRoll]) the slice about to go is painted [_previewColor] and
  /// the numbers read "now → after / max".
  Widget _buildHpBar(
    int current,
    int maxValue, {
    double height = 14,
    int pending = 0,
    int absorbed = 0,
    List<StatusEffect> statuses = const [],
    bool executeLine = false,
    bool foe = false,
    String? holdId,
  }) {
    // A blow's number reads before the bar moves (fight_foe_dice.dart).
    if (holdId != null) current = _shownHp(holdId, current);
    // The Tower's ink: a taller bar with the numbers inside it (v2.10.43).
    final thin = TowerPanelStyle.of(context);
    if (thin) height = 15;
    final rawRatio = maxValue <= 0 ? 0.0 : current / maxValue;
    final ratio = rawRatio.clamp(0.0, 1.0);
    final after = max(0, current - pending);
    final afterRatio = maxValue <= 0 ? 0.0 : (after / maxValue).clamp(0.0, 1.0);
    // A foe's bar reads red and orange, so it never passes for an ally's green.
    final inked = TowerPanelStyle.of(context);
    // The Tower's bar is the main readout (v2.10.222): its own widget.
    if (thin) {
      return InkHpBar(
        current: current,
        max: maxValue,
        pending: pending,
        absorbed: absorbed,
        poisonTick: statuses
            .where((e) => e.type == StatusEffectType.poison)
            .fold<int>(0, (sum, e) => sum + e.magnitude),
        poisoned: statuses.any((e) => e.type == StatusEffectType.poison),
        stunned: statuses.any((e) => e.type == StatusEffectType.stun),
        weakened: statuses.any((e) => e.type == StatusEffectType.weaken),
        height: height,
        executeShare: executeLine ? executeShare : null,
      );
    }
    final barColor = inked
        // The Tower's ink: a foe red, a friend slate grey, red when low.
        ? (foe || ratio <= 0.25 || thin ? inkRed : inkSlate)
        : foe
            ? (ratio > 0.5
                ? Palette.alert
                : (ratio > 0.25 ? Palette.hot : Palette.flame))
            : (ratio > 0.5
                ? Palette.good
                : (ratio > 0.25 ? Palette.flame : Palette.alert));
    return ClipRRect(
      borderRadius: BorderRadius.circular(inked ? 0 : height / 2),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: barColor.withValues(alpha: 0.18),
          border: Border.all(color: barColor.withValues(alpha: 0.5)),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            LayoutBuilder(
              builder: (context, constraints) => Stack(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: Motion.base,
                      curve: Curves.easeOut,
                      width: constraints.maxWidth * ratio,
                      height: height,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [barColor.withValues(alpha: 0.75), barColor],
                        ),
                      ),
                    ),
                  ),
                  if (pending > 0 && ratio > afterRatio)
                    Positioned(
                      left: constraints.maxWidth * afterRatio,
                      width: constraints.maxWidth * (ratio - afterRatio),
                      top: 0,
                      bottom: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: (inked ? inkGrey : _previewColor).withValues(
                            alpha: 0.9,
                          ),
                          border: Border(
                            left: BorderSide(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                      ),
                    ),
                  // Where a struck foe falls (fight_length.dart's execute).
                  if (executeLine)
                    Positioned(
                      key: const Key('execute_tick'),
                      left: constraints.maxWidth * executeShare - 0.75,
                      width: 1.5,
                      top: 0,
                      bottom: 0,
                      child: ColoredBox(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                ],
              ),
            ),
            if (thin)
              Text(
                inkBarText(current, after, maxValue),
                style: const TextStyle(
                  fontFamily: InkFonts.display,
                  fontSize: 10.5,
                  height: 1,
                  shadows: [Shadow(color: inkBlack, blurRadius: 2)],
                  color: inkPaper,
                ),
              )
            else
              Text(
                pending > 0
                    ? '$current → $after / $maxValue'
                    : '$current / $maxValue',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: height * 0.68,
                  height: 1,
                  shadows: const [Shadow(color: Colors.black54, blurRadius: 2)],
                  color: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Overlays a floating "-N" on [child] for the combatant that was just
  /// hit -- fading with the screen shake for the party, static for an enemy.
  Widget _withDamagePopup(
    Widget child, {
    required bool show,
    required int amount,
    bool fade = false,
  }) {
    if (!show) return child;
    final label = Text(
      '-$amount',
      style: const TextStyle(color: Palette.alert, fontWeight: FontWeight.bold),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          right: 4,
          top: -6,
          child: fade
              ? AnimatedBuilder(
                  animation: _shakeController,
                  builder: (context, _) => Opacity(
                    opacity: (1 - _shakeController.value).clamp(0.0, 1.0),
                    child: label,
                  ),
                )
              : label,
        ),
      ],
    );
  }

  // --- Enemy column --------------------------------------------------------

  /// The enemy's intent for its next turn, at whatever detail the party's
  /// Perception reads it (see [telegraphTierFor]): a "?" box when nothing
  /// can be read, the target's name from the first tier, a move-category
  /// icon from the second, and the damage number, element and the move's
  /// own words at the full tier.
  Widget _buildIntentBox(_EnemyMember enemy, {bool compact = false}) {
    final colorScheme = Theme.of(context).colorScheme;
    final pending = enemy.pendingMove;
    final tier = pending == null ? TelegraphTier.none : _shownTierFor(enemy);
    final hit = tier == TelegraphTier.full
        ? _expectedHit(
            enemy,
            ref.read(localizedDbProvider(skillsSchema)).value ?? const {},
            ref.read(localizedDbProvider(itemsSchema)).value ?? const {},
          )
        : null;
    final textStyle = TextStyle(
      fontSize: 10,
      color: colorScheme.onErrorContainer,
      fontWeight: FontWeight.w600,
    );

    Widget content;
    if (enemy.staggered) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.sync_problem,
            size: IconSize.inline,
            color: colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              tr(ref, 'intent_staggered_label'),
              style: textStyle,
              maxLines: 2,
            ),
          ),
        ],
      );
    } else if (pending != null &&
        pending.release &&
        tier == TelegraphTier.none) {
      // A wind-up is plain to see, whatever the party can read of the rest.
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.warning_amber,
            size: IconSize.inline,
            color: colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              tr(ref, 'intent_charged_label'),
              style: textStyle,
              maxLines: 2,
            ),
          ),
        ],
      );
    } else if (pending == null || tier == TelegraphTier.none) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.help_outline,
            size: IconSize.inline,
            color: colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              tr(
                ref,
                compact ? 'intent_unknown_short' : 'intent_unknown_label',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle,
            ),
          ),
        ],
      );
    } else {
      final targetName = _memberById(pending.targetId)?.displayName ?? '?';
      final showCategory =
          tier == TelegraphTier.category || tier == TelegraphTier.full;
      final categoryIcon = pending.release
          ? Icons.warning_amber
          : switch (categoryFor(pending.move)) {
              MoveCategory.attack => Icons.bolt,
              MoveCategory.healSelf => Icons.healing,
              MoveCategory.statusDebuff => Icons.sick,
              MoveCategory.guard => Icons.shield_outlined,
              MoveCategory.charge => Icons.hourglass_top,
              MoveCategory.rally => Icons.campaign,
              MoveCategory.tamper => Icons.auto_fix_off,
              MoveCategory.mirror => Icons.flip,
            };
      // A heal, guard, wind-up or rally doesn't swing at anyone this turn;
      // a Hex or a Silence falls on the whole party's dice, a Curse on the
      // target's.
      final swings =
          pending.release || pending.move.intent == EnemyIntent.attack;
      final hitsParty = swings || pending.move.tamper == DiceTamper.curse;
      final tamper = pending.move.tamper;
      final stanceLabel = switch (categoryFor(pending.move)) {
        MoveCategory.healSelf => tr(ref, 'telegraph_category_heal'),
        MoveCategory.guard => tr(ref, 'telegraph_category_guard'),
        MoveCategory.charge => tr(ref, 'telegraph_category_charge'),
        MoveCategory.rally => tr(ref, 'telegraph_category_rally'),
        MoveCategory.tamper => tier == TelegraphTier.full && tamper != null
            ? tr(ref, tamperLabelKey(tamper))
            : tr(ref, 'telegraph_category_tamper'),
        _ => enemy.displayName,
      };
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                showCategory ? categoryIcon : Icons.visibility,
                size: IconSize.inline,
                color: colorScheme.onErrorContainer,
              ),
              if (swings && tier == TelegraphTier.full && hit != null) ...[
                const SizedBox(width: 2),
                // What lands after armor, resist and block, then (dimmed)
                // what the blow carries before them.
                Text('${hit.net}', style: textStyle),
                if (hit.net != hit.raw)
                  Text(
                    '/${hit.raw}',
                    style: textStyle.copyWith(
                      fontWeight: FontWeight.w400,
                      color: colorScheme.onErrorContainer.withValues(
                        alpha: 0.7,
                      ),
                    ),
                  ),
                if (hit.net == 0)
                  Padding(
                    padding: const EdgeInsets.only(left: 2),
                    child: Icon(
                      Icons.shield,
                      size: IconSize.inline,
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
              ],
              const SizedBox(width: 3),
              Icon(
                Icons.arrow_forward,
                size: IconSize.inline,
                color: colorScheme.onErrorContainer,
              ),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  hitsParty
                      ? targetName
                      : showCategory
                          ? stanceLabel
                          : enemy.displayName,
                  style: textStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (swings &&
                  tier == TelegraphTier.full &&
                  pending.move.element != 'None')
                Icon(
                  elementIcon(pending.move.element),
                  size: IconSize.inline,
                  color: colorScheme.onErrorContainer,
                ),
            ],
          ),
          if (tier == TelegraphTier.full && !compact)
            Text(
              pending.move.message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9,
                fontStyle: FontStyle.italic,
                color: colorScheme.onErrorContainer,
              ),
            ),
        ],
      );
    }
    // Open Eyes: the move after, at the category the party reads.
    final then = enemy.nextMove;
    if (!compact &&
        then != null &&
        !enemy.staggered &&
        (tier == TelegraphTier.category || tier == TelegraphTier.full)) {
      final label = switch (categoryFor(then.move)) {
        MoveCategory.attack => 'telegraph_category_attack',
        MoveCategory.healSelf => 'telegraph_category_heal',
        MoveCategory.statusDebuff => 'telegraph_category_debuff',
        MoveCategory.guard => 'telegraph_category_guard',
        MoveCategory.charge => 'telegraph_category_charge',
        MoveCategory.rally => 'telegraph_category_rally',
        MoveCategory.tamper => 'telegraph_category_tamper',
        MoveCategory.mirror => 'tamper_mirror',
      };
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          content,
          Row(
            key: Key('intent_then_${enemy.key}'),
            children: [
              Icon(
                Icons.double_arrow,
                size: IconSize.inline,
                color: colorScheme.onErrorContainer,
              ),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  '${tr(ref, 'intent_then_label')} ${tr(ref, label)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle.copyWith(fontWeight: FontWeight.w400),
                ),
              ),
            ],
          ),
        ],
      );
    }
    final box = Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: compact ? 2 : 4),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: colorScheme.error.withValues(alpha: 0.35)),
      ),
      child: content,
    );
    // The compact box sits in the plate's 20 dp row: its words keep their size
    // there (the full intent is a tap away, in the sheet), or at 1.3x text it
    // overflowed that row by 5 dp (#1141).
    return compact
        ? MediaQuery.withClampedTextScaling(maxScaleFactor: 1.0, child: box)
        : box;
  }

  Widget _telegraphChip(
    IconData icon,
    String label, {
    String? tip,
    String? badge,
    Color? color,
    String subtitle = '',
    Key? key,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return FightStatusTile(
      key: key,
      icon: icon,
      color: color ?? scheme.tertiary,
      label: label,
      badge: badge,
      subtitle: subtitle,
      body: tip ?? label,
      closeHint: tr(ref, 'effect_popin_close'),
      reachTop: _stripReachTop,
      reachBottom: _stripReachBottom,
    );
  }

  /// The sheet behind an enemy card: its numbers, every affix's rules text,
  /// its active status effects and its readable intent, in full sentences.
  Future<void> _showEnemySheet(_EnemyMember enemy) {
    final lang = ref.read(appLanguageProvider);
    final pending = enemy.pendingMove;
    final tier =
        pending == null ? TelegraphTier.none : _effectiveTierFor(enemy);
    final targetName = pending == null
        ? ''
        : _memberById(pending.targetId)?.displayName ?? '?';
    // "It is about to go for You" reads badly (and worse in French, where
    // the pronoun goes before the verb): the hero has a sentence of its own.
    final targetPhrase = targetName == trFor(lang, 'you_label')
        ? trFor(lang, 'intent_target_you')
        : '${trFor(lang, 'intent_target_prefix')} $targetName';
    final categoryLabel = pending == null
        ? ''
        : trFor(
            lang,
            switch (categoryFor(pending.move)) {
              MoveCategory.attack => 'telegraph_category_attack',
              MoveCategory.healSelf => 'telegraph_category_heal',
              MoveCategory.statusDebuff => 'telegraph_category_debuff',
              MoveCategory.guard => 'telegraph_category_guard',
              MoveCategory.charge => 'telegraph_category_charge',
              MoveCategory.rally => 'telegraph_category_rally',
              MoveCategory.tamper => pending.move.tamper != null
                  ? tamperLabelKey(pending.move.tamper!)
                  : 'telegraph_category_tamper',
              MoveCategory.mirror => 'tamper_mirror',
            });
    final intentText = switch (tier) {
      TelegraphTier.none => trFor(lang, 'intent_unknown_desc'),
      TelegraphTier.target => '$targetPhrase.',
      TelegraphTier.category => '$targetPhrase ($categoryLabel).',
      TelegraphTier.full => pending!.move.tamper != null
          ? '$categoryLabel: ${pending.move.message} '
              '(${trFor(lang, tamperDescriptionKey(pending.move.tamper!))})'
          : pending.release || pending.move.intent == EnemyIntent.attack
              ? '$targetPhrase: '
                  '${pending.move.message} '
                  '(${_toldSentence(_toldFace(enemy, foeDieFaceOfMove(pending.move)).damage, _toldLoss(enemy))}'
                  '${pending.move.element != 'None' ? ', ${elementLabel(pending.move.element, lang)}' : ''}).'
              : '$categoryLabel: ${pending.move.message}',
    };
    final stateLines = <String>[
      if (enemy.staggered) trFor(lang, 'intent_staggered_label'),
      if (pending?.release ?? false) trFor(lang, 'winding_up_tooltip'),
      if (enemy.guard > 0)
        '${trFor(lang, 'enemy_guard_tooltip')} (${enemy.guard})',
      if (enemy.rallyStacks > 0)
        '${trFor(lang, 'rallied_label')} ×${enemy.rallyStacks}',
    ];
    final bigHit = _bigHitOf(enemy);
    final known = _knownElementsFor(enemy);
    final elementLine = [
      if (known.weak.isNotEmpty)
        '${trFor(lang, 'weak_to_label')} '
            '${known.weak.map((e) => elementLabel(e, lang)).join(', ')} '
            '(×${weaknessMultiplier.round()})',
      if (known.resist.isNotEmpty)
        '${trFor(lang, 'resists_label')} '
            '${known.resist.map((e) => elementLabel(e, lang)).join(', ')} (×½)',
    ].join(' · ');
    return _inkSheet<void>(
      context: context,
      scrollControlled: false,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return SafeArea(
          child: SingleChildScrollView(
            padding: _simple || _colossus != null
                ? EdgeInsets.zero
                : const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_simple || _colossus != null) ...[
                  // The plate above shows the figure: the sheet opens on what
                  // it does not say (v2).
                  Text(
                    enemy.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  // Health, damage and weakness first: the foe's sentence can
                  // take three lines and must not push them out.
                  Text(
                    '${trFor(lang, 'hp_label')} ${enemy.currentHealth} / ${enemy.maxHealth}'
                    ' · ${trFor(lang, 'damage_label')} ${enemy.damage}'
                    '${elementLine.isEmpty ? '' : ' · $elementLine'}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    trFor(lang, 'intent_label'),
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(intentText, style: theme.textTheme.bodyMedium),
                  // A wind-up's number on a foe not yet read: with the move.
                  if (bigHit != null)
                    Text(
                      trFor(
                        lang,
                        'foe_sheet_big_hit',
                      ).replaceAll('{n}', bigHit),
                      style: theme.textTheme.bodyMedium,
                    ),
                  const SizedBox(height: 6),
                ] else
                  Row(
                    children: [
                      // The new page shows the same front picture as the scene.
                      if (_simple &&
                          (bossSouthAsset(enemy.enemyId) ??
                                  _frontAssetOf(enemy.enemyId)) !=
                              null)
                        Image.asset(
                          bossSouthAsset(enemy.enemyId) ??
                              _frontAssetOf(enemy.enemyId)!,
                          key: const Key('enemy_sheet_front'),
                          width: IconSize.s64,
                          height: IconSize.s64,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.none,
                        )
                      else
                        EnemyPixelIcon(enemy.enemyId, size: IconSize.s64),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          enemy.displayName,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                if (!(_simple || _colossus != null)) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${trFor(lang, 'hp_label')} ${enemy.currentHealth} / ${enemy.maxHealth}'
                    ' · ${trFor(lang, 'damage_label')} ${enemy.damage}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
                if (bigHit != null && !(_simple || _colossus != null))
                  Text(
                    trFor(lang, 'foe_sheet_big_hit').replaceAll('{n}', bigHit),
                    style: theme.textTheme.bodyMedium,
                  ),
                if (elementLine.isNotEmpty &&
                    !(_simple || _colossus != null)) ...[
                  const SizedBox(height: 4),
                  Text(elementLine, style: theme.textTheme.bodySmall),
                ],
                for (final line in stateLines)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(line, style: theme.textTheme.bodySmall),
                  ),
                if (enemy.affixes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final affix in enemy.affixes)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '${trFor(lang, affixLabelKey(affix))}: '
                        '${trFor(lang, affixDescriptionKey(affix))}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                ],
                if (enemy.statusEffects.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final effect in enemy.statusEffects)
                        _StatusEffectChip(effect: effect, sky: _sky),
                    ],
                  ),
                ],
                if (enemy.phases.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    enemy.currentPhase == null
                        ? '${trFor(lang, 'phases_label')}: ${enemy.phases.length} '
                            '· ${trFor(lang, 'phases_hint')}'
                        : '${trFor(lang, 'phase_chip_prefix')} '
                            '${enemy.phaseIndex}/${enemy.phases.length} — '
                            '${enemy.currentPhase!.nameFor(lang)}: '
                            '${enemy.currentPhase!.messageFor(lang)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Palette.arcane,
                    ),
                  ),
                ],
                if (!(_simple || _colossus != null)) ...[
                  const SizedBox(height: 10),
                  Text(
                    trFor(lang, 'intent_label'),
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(intentText, style: theme.textTheme.bodySmall),
                ],
                // The new page's plates: what their marks mean.
                if (_simple)
                  FightMarkLegend(
                    title: trFor(lang, 'mark_legend_title'),
                    rows: [
                      if (known.weak.isNotEmpty)
                        (
                          mark: Icon(
                            elementIcon(known.weak.first),
                            size: IconSize.s24,
                            color: Palette.alert,
                          ),
                          text: trFor(lang, 'tower_weak_tip_body')
                              .replaceAll(
                                '{element}',
                                elementLabel(known.weak.first, lang),
                              )
                              .replaceAll(
                                '{n}',
                                '${weaknessMultiplier.round()}',
                              ),
                        ),
                      (
                        mark: const Icon(
                          Icons.bolt,
                          size: IconSize.s24,
                          color: Palette.alert,
                        ),
                        text: trFor(lang, 'simple_legend_next'),
                      ),
                      (
                        mark: const Icon(
                          Icons.help_outline,
                          size: IconSize.s24,
                          color: Palette.alert,
                        ),
                        text: trFor(lang, 'simple_cannot_read'),
                      ),
                      (
                        mark: const Icon(
                          Icons.hourglass_top,
                          size: IconSize.s24,
                          color: Palette.alert,
                        ),
                        text: trFor(lang, 'foe_windup_line'),
                      ),
                    ],
                  )
                // Every mark the foe's panel shows, said once (v2.10.311).
                else if (TowerPanelStyle.of(context))
                  FightMarkLegend(
                    title: trFor(lang, 'mark_legend_title'),
                    rows: [
                      if (known.weak.isNotEmpty)
                        (
                          mark: Icon(
                            elementIcon(known.weak.first),
                            size: IconSize.s24,
                            color: Palette.alert,
                          ),
                          text: trFor(lang, 'tower_weak_tip_body')
                              .replaceAll(
                                '{element}',
                                elementLabel(known.weak.first, lang),
                              )
                              .replaceAll(
                                '{n}',
                                '${weaknessMultiplier.round()}',
                              ),
                        ),
                      (
                        mark: const Icon(
                          Icons.star,
                          size: IconSize.s24,
                          color: inkGold,
                        ),
                        text: trFor(lang, 'mark_rank_star'),
                      ),
                      (
                        mark: Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: inkViolet,
                            border: Border.all(color: inkPaper),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            '?',
                            style: TextStyle(
                              fontFamily: InkFonts.display,
                              fontSize: 14,
                              color: inkPaper,
                            ),
                          ),
                        ),
                        text: trFor(lang, 'mark_foe_die'),
                      ),
                      (
                        mark: const Text(
                          '-5',
                          style: TextStyle(
                            fontFamily: InkFonts.display,
                            fontSize: 15,
                            color: Palette.alert,
                          ),
                        ),
                        text: trFor(lang, 'mark_damage_popup'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Small helpers -------------------------------------------------------

  static const List<Color> _allyAccents = [
    Palette.lagoon,
    Palette.arcane,
    Palette.flame,
    Palette.rose,
    Palette.earth,
  ];

  /// The color that stands for [member] everywhere on the battle screen:
  /// their die tile, their card, their target dot on an enemy.
  Color _accentFor(_PartyMember member) {
    // The player's own colour, clear of the gold that marks an elite foe
    // and a victory.
    if (member.isPlayer) return Theme.of(context).colorScheme.secondary;
    final index = _party.indexWhere((m) => m.id == member.id) - 1;
    return _allyAccents[max(0, index) % _allyAccents.length];
  }
}
