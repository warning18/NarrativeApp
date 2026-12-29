part of '../fight_screen.dart';

/// The on-screen effects: screen shake, and the effects played for
/// faces, enemy moves and spells.
/// The foes the Winter Hush froze in each fight (a display memory, so the rain
/// of swords that follows can shatter their ice): by the fight's state object.
final Expando<Set<String>> _icedFoes = Expando<Set<String>>('iced foes');

/// Whether the giant foot has stamped in each fight (the skeletons that follow
/// rise from its crack).
final Expando<bool> _footStamped = Expando<bool>('foot stamped');

/// Who has already been told "Burning!" this fight (by side and position).
final Expando<Set<String>> _burnWorded = Expando<Set<String>>();

extension _FightEffects on _FightScreenState {
  /// The mixes of two showpieces (v2.10.301), from what the fight already
  /// knows: the Winter Hush marks the foe it froze, and a Wrath of Dawn on that
  /// foe shatters the ice; the Arcane Convergence of a hero who also knows the
  /// Meteor pulls a meteor down its great pillar. Display only.
  PaintedFx? _mixedFx(PaintedFx? fx, _PartyMember actor, _EnemyMember? target) {
    if (fx == null) return null;
    final iced = _icedFoes[this] ??= <String>{};
    if (fx.effect == 'stroke_blizzard' && target != null) {
      iced.add(target.key);
    } else if (fx.effect == 'stroke_rain' &&
        target != null &&
        iced.remove(target.key)) {
      return fx.withMix('frozen');
    } else if (fx.effect == 'stroke_pillar' &&
        actor.skillTiers.containsKey('mage_meteor')) {
      return fx.withMix('meteor');
    } else if (fx.effect == 'giant_foot') {
      _footStamped[this] = true;
    } else if (fx.effect == 'show_skeletons' && (_footStamped[this] ?? false)) {
      _footStamped[this] = false;
      return fx.withMix('foot');
    } else if (fx.effect == 'show_hand' &&
        actor.skillTiers.containsKey('warrior_quarry_break')) {
      // A warrior of the Quarrymen's earth: the ground splits along the cut.
      return fx.withMix('crack');
    }
    return fx;
  }

  // ---- The Tower's panel effects (fight_panel_fx.dart) ----

  /// Listens to the fight's hits and poison ticks.
  void _panelFxStart() {
    panelFx.clear();
    final events = ref.read(fightEventsProvider);
    _fxHitSub = events.hits.listen(_onFxHit);
    _fxTickSub = events.ticks.listen(_onFxTick);
    _fxBurnSub = events.burns.listen(_onFxBurn);
    // The foes' turn, in words (the new pages' block under the foes).
    void note(String text) =>
        _foeNotes.add((text: text, round: _roundsStarted + 1));
    // With one foe its name is left out ("Guards (3)", "Burn: −1").
    String who(String key, String name, {Map<String, String> more = const {}}) {
      var t = tr(
        ref,
        _enemies.length == 1 ? '${key}_one' : key,
      ).replaceAll('{name}', name);
      more.forEach((k, v) => t = t.replaceAll(k, v));
      return t;
    }

    _foeEventSubs
      ..add(
        events.guards.listen(
          (e) => note(
            who('simple_ev_guards', e.name, more: {'{n}': '${e.amount}'}),
          ),
        ),
      )
      ..add(
        events.windupsLost.listen(
          (e) => note(
            who(
              e.why == FightWindupEnd.broken
                  ? 'simple_ev_broken'
                  : 'simple_ev_stunned',
              e.name,
            ),
          ),
        ),
      )
      ..add(
        events.ticks.listen((e) {
          if (!e.target.isFoe ||
              e.target.index >= _enemies.length ||
              e.amount <= 0) {
            return;
          }
          note(
            who(
              'simple_ev_tick',
              _enemies[e.target.index].displayName,
              more: {
                '{status}': tr(ref, 'status_${e.status.name}_label'),
                '{n}': '${e.amount}',
              },
            ),
          );
        }),
      );
    _wordHitSub = events.hits.listen(_onWordHit);
    _wordStatusSub = events.statuses.listen(_onWordStatus);
    _wordDouseSub = events.douses.listen(_onWordDouse);
    // The fight holds its next action until every word, number and effect
    // has played (fight_beat_queue.dart, the sync hook).
    _beatsHub = events..beatsIdle = _beats.idleNow;
    // A word comes as the hit's number fades, never over it.
    _words.holdWhile = () => _vfx.busy;
  }

  void _panelFxStop() {
    _fxHitSub?.cancel();
    _fxTickSub?.cancel();
    _fxBurnSub?.cancel();
    for (final sub in _foeEventSubs) {
      sub.cancel();
    }
    _foeEventSubs.clear();
    _wordHitSub?.cancel();
    _wordStatusSub?.cancel();
    _wordDouseSub?.cancel();
    _beats.release();
    _beatsHub?.beatsIdle = null;
    _words.holdWhile = null;
    _beatsHub = null;
    _words.clear();
    panelFx.clear();
  }

  // ---- The effect words (effect_word.dart) ----

  /// Pops [kind]'s word over [target]'s head, in the lettering the player
  /// chose; nothing with the fight's effects off.
  void _word(
    EffectWordKind kind,
    GlobalKey target, {
    int delayMs = 0,
    bool beside = false,
  }) {
    if (!mounted || !_effectsOn) return;
    // The zone of whoever it is about (effectWordInZone): the hero's side
    // or the foes'.
    final ally = _party.any((m) => _memberAimKey(m.id) == target);
    _words.show(
      trFor(ref.read(appLanguageProvider), 'word_${kind.name}'),
      kind,
      target,
      delayMs: delayMs,
      beside: beside,
      ally: ally,
      zone: ally
          ? [for (final m in _party) _memberAimKey(m.id)]
          : [for (final e in _enemies) _enemyAimKey(e.key)],
    );
  }

  /// Whether [m] losing the round is told in the die's place (_roundLostLine:
  /// the hero, with nobody else to roll): no small word on them then (#1842).
  bool _lineTellsLostRound(_PartyMember m) =>
      m.isPlayer &&
      (_simple || _colossus != null) &&
      !_party.any((o) => !o.isPlayer && !o.isKnockedOut);

  /// The aim key of whoever [t] names (null when they have left the fight).
  GlobalKey? _aimOf(FightTarget t) {
    if (t.isFoe) {
      return t.index < _enemies.length
          ? _enemyAimKey(_enemies[t.index].key)
          : null;
    }
    return t.index < _party.length ? _memberAimKey(_party[t.index].id) : null;
  }

  /// A dodge, a critical, a poisoning hit, a sky that fed or dampened the
  /// element.
  void _onWordHit(FightHitEvent e) {
    final key = _aimOf(e.target);
    if (key == null) return;
    if (e.dodged) {
      _word(EffectWordKind.dodge, key);
      return;
    }
    if (e.crit) _word(EffectWordKind.crit, key);
    if (e.weatherMod == WeatherMod.boosted && e.element == 'Electricity') {
      _word(EffectWordKind.charged, key);
    } else if (e.weatherMod == WeatherMod.reduced && e.element == 'Fire') {
      _word(EffectWordKind.doused, key);
    }
    if (e.target.isFoe && e.amount > 0) {
      final skills = ref.read(localizedDbProvider(skillsSchema)).value;
      final data =
          e.skillId == null || e.skillId!.isEmpty ? null : skills?[e.skillId];
      if (data is Map &&
          (data['inflictsStatus'] == 'Poison' || data['vfx'] == 'poison')) {
        _word(EffectWordKind.poison, key);
      }
    }
  }

  /// A status the hit just published set or triggered, in the fight's order
  /// (hit, then its status, then its trigger): Burning!, Frozen!, Shatter!,
  /// Shocked!, Chain!, Resists! (a freeze a boss shrugs off). The stacks that only count up (Chill, Charge) say
  /// nothing: their chip on the plate does.
  void _onWordStatus(FightStatusEvent e) {
    final kind = switch (e.kind) {
      FightStatusKind.burned => EffectWordKind.burn,
      FightStatusKind.frozen => EffectWordKind.frozen,
      FightStatusKind.shattered => EffectWordKind.shatter,
      FightStatusKind.shocked => EffectWordKind.shocked,
      FightStatusKind.chained => EffectWordKind.chain,
      // A boss at full Frost holds: it says so (#1842).
      FightStatusKind.freezeResisted => EffectWordKind.resists,
      _ => null,
    };
    if (kind == null) return;
    final key = _aimOf(e.target);
    if (key == null) return;
    if (kind == EffectWordKind.frozen &&
        !e.target.isFoe &&
        _lineTellsLostRound(_party[e.target.index])) {
      return;
    }
    // "Burning!" is said when the burn is first set, not at every tick that
    // renews it: the small number says the rest. The mark is forgotten once
    // the fighter no longer burns.
    if (kind == EffectWordKind.burn) {
      final said = _burnWorded[this] ??= <String>{};
      bool burns(String id) =>
          (id[0] == 'f'
                  ? _enemies
                      .elementAtOrNull(int.parse(id.substring(1)))
                      ?.statusEffects
                  : _party
                      .elementAtOrNull(int.parse(id.substring(1)))
                      ?.statusEffects)
              ?.any((x) => x.type == StatusEffectType.burn) ??
          false;
      said.removeWhere((id) => !burns(id));
      final id = '${e.target.isFoe ? 'f' : 'p'}${e.target.index}';
      if (!said.add(id)) return;
    }
    _word(kind, key);
  }

  /// A Burn put out (Water or Ice, or a storm at the end of the round).
  void _onWordDouse(FightDouseEvent e) {
    final key = _aimOf(e.target);
    if (key != null) _word(EffectWordKind.putout, key);
  }

  /// Plays a hit on the panel it landed on: Fire for a Fire skill or spell, the
  /// poison fist for a poisoning skill, else the plain blow; strong on a crit
  /// or a strong or mighty hit.
  void _onFxHit(FightHitEvent e) {
    if (!mounted || !_effectsOn || !TowerPanelStyle.of(context)) return;
    if (e.dodged) return;
    final onFoe = e.target.isFoe;
    var skill = PanelFxSkill.basic;
    if (onFoe) {
      final skills = ref.read(localizedDbProvider(skillsSchema)).value;
      final data =
          e.skillId == null || e.skillId!.isEmpty ? null : skills?[e.skillId];
      final poisons = data is Map &&
          (data['inflictsStatus'] == 'Poison' || data['vfx'] == 'poison');
      if (e.element == 'Fire') {
        skill = PanelFxSkill.fire;
      } else if (poisons) {
        skill = PanelFxSkill.poison;
      }
    }
    // The bar's big hit draws no blade or line: its word is the blow.
    if (_isPayoffHit(e) || _felling(e)) return;
    panelFx.play(
      skill: skill,
      onFoe: onFoe,
      index: e.target.index,
      count: onFoe ? _enemies.length : _party.length,
      // A boss's last blow has no big ring: the figure crumbles instead.
      strong: !_felling(e) &&
          (e.crit || e.tier == VfxTier.strong || e.tier == VfxTier.mighty),
      crit: e.crit && !_felling(e),
      // The bar's big hit says its word and number once (LOURD 20), so the
      // plain "-20" is not drawn over it.
      text: e.amount > 0 && !_isPayoffHit(e) ? '-${e.amount}' : '',
    );
  }

  /// Whether [e] is the blow that beats a boss.
  bool _felling(FightHitEvent e) {
    if (!widget.modifiers.tower ||
        !e.target.isFoe ||
        e.target.index >= _enemies.length) {
      return false;
    }
    final foe = _enemies[e.target.index];
    return (!foe.isAlive || foe.currentHealth <= e.amount) &&
        isBossEnemy(foe.enemyId, foe.data);
  }

  /// Whether [e] is the hero's blow that spent a class bar this round.
  bool _isPayoffHit(FightHitEvent e) {
    if (_payoffWord == null || !e.target.isFoe) return false;
    final source = e.source;
    if (source == null || source.isFoe) return false;
    final hero = _party.indexWhere((m) => m.isPlayer);
    return hero >= 0 && source.index == hero;
  }

  /// Pulses the bar of a poisoned fighter when its poison ticks.
  /// The Kindler's fire burning a foe as the round opens: a flame and the
  /// health it took, on the new pages (the older page has its log line).
  void _onFxBurn(FightWatchfireBurnEvent e) {
    if (!mounted || !_effectsOn || !(_simple || _colossus != null)) return;
    final aim = _aimOf(e.target);
    if (aim == null || e.amount <= 0) return;
    _fx(
      e.light ? VfxStyle.radiance : VfxStyle.flame,
      aim,
      text: '-${e.amount}',
      textKind: VfxTextKind.damage,
    );
  }

  void _onFxTick(FightStatusTickEvent e) {
    if (!mounted || !_effectsOn || !TowerPanelStyle.of(context)) return;
    panelFx.play(
      skill: PanelFxSkill.poison,
      kind: PanelFxKind.tick,
      onFoe: e.target.isFoe,
      index: e.target.index,
      count: e.target.isFoe ? _enemies.length : _party.length,
      text: e.amount > 0 ? '-${e.amount}' : '',
    );
  }

  /// What the effect layer draws on: the fighters' cards and who is poisoned.
  PanelFxTargets get _panelFxTargets => PanelFxTargets(
        cardOf: (foe, i) => foe
            ? (i < _enemies.length
                ? globalRectOf(_enemyCardKey(_enemies[i].key))
                : null)
            : (i < _party.length
                ? globalRectOf(_memberCardKey(_party[i].id))
                : null),
        poisoned: (foe, i) => foe
            ? i < _enemies.length &&
                _enemies[i].isAlive &&
                _enemies[i].statusEffects.any(
                      (s) => s.type == StatusEffectType.poison,
                    )
            : i < _party.length &&
                _party[i].statusEffects.any(
                      (s) => s.type == StatusEffectType.poison,
                    ),
      );

  /// Where an effect on [key]'s foe lands: its figure, the Tower's panel and
  /// the Story board's alike, else its card (a panel too narrow to draw the
  /// figure keeps the card as the target).
  GlobalKey _enemyAimKey(String key) {
    final figure = _figureKey(key);
    FigureAnchors.setCard(figure, _enemyCardKey(key));
    return FigureAnchors.hasSprite(figure) ? figure : _enemyCardKey(key);
  }

  /// The same for a party member: their figure, else their card.
  GlobalKey _memberAimKey(String id) {
    final figure = _figureKey(id);
    FigureAnchors.setCard(figure, _memberCardKey(id));
    return FigureAnchors.hasSprite(figure) ? figure : _memberCardKey(id);
  }

  bool get _effectsOn => ref.read(combatEffectsEnabledProvider) && !_quick;

  void _triggerShake() {
    if (!ref.read(trembleEnabledProvider)) return;
    _shakeController.forward(from: 0);
  }

  /// A mighty blow landing, as the effect layer plays it: the screen
  /// shakes and the phone gives a heavy tap, both under the tremble
  /// setting.
  void _onVfxImpact(VfxImpact impact) {
    if (!mounted || !impact.hit || impact.tier != VfxTier.mighty) return;
    if (!ref.read(trembleEnabledProvider)) return;
    _shakeController.forward(from: 0);
    HapticFeedback.heavyImpact();
  }

  /// The weapon [actor] holds, as its family and its rarity (lowercase,
  /// for [vfxPowerFor]): the equipped one that hits hardest, so a shield
  /// held beside it does not count. Null with none, a bare-handed blow.
  (WeaponFamily, String)? _weaponOf(_PartyMember actor) {
    final items = ref.read(localizedDbProvider(itemsSchema)).value;
    if (items == null) return null;
    Map<String, dynamic>? best;
    var bestDamage = 0;
    for (final id in actor.equippedItemIds) {
      final item = items[id];
      if (item is! Map<String, dynamic> || item['itemType'] != 'Weapon') {
        continue;
      }
      final damage = (item['attackDamage'] as num?)?.toInt() ?? 0;
      if (damage > bestDamage) {
        best = item;
        bestDamage = damage;
      }
    }
    if (best == null) return null;
    final family = weaponFamilyOf(
      best['id']?.toString() ?? '',
      best['itemName']?.toString() ?? '',
      bestDamage,
    );
    return (family, best['rarity']?.toString().toLowerCase() ?? 'common');
  }

  /// What one party member's die looks like on screen: the face's (or its
  /// skill's) effect on the enemy it hit with the damage floating off it,
  /// a critical's starburst, the status it left, a heal, a shield or mana
  /// on the member, and a lifesteal drawn back to them. Each plays at the
  /// power of the skill behind it (see [vfxPowerFor]): its rarity, its
  /// upgrades, how much of the target's health it takes, a critical; a
  /// mighty blow also shakes the screen as it lands (see [_onVfxImpact]).
  void _playFaceEffects({
    required _PartyMember actor,
    required DiceFaceResult face,
    required Map<String, dynamic> skills,
    required String element,
    required PlayerActionResult result,
    required _EnemyMember? target,
    required int dealt,
    required int healing,
    required int block,
    required int drained,
    required int delayMs,
  }) {
    if (!_effectsOn) return;
    final actorKey = _memberAimKey(actor.id);
    final skill = face.type == 'Skill'
        ? skills[_effectiveSkillId(face)] as Map<String, dynamic>?
        : null;
    final weapon = _weaponOf(actor);
    final style = styleForFace(face.type, skill, weapon: weapon?.$1);
    final support = isSupportSkill(skill);
    // The skill's painted effect (v2.10.264, see painted_fx.dart): a plain
    // strike plays the basic strike's. An enemy's skill has none.
    final painted = _mixedFx(
      paintedFxFor(
        face.type == 'Skill'
            ? _effectiveSkillId(face)
            : face.type == 'Attack'
                ? 'basic_strike'
                : null,
      ),
      actor,
      target,
    );
    var paintedUsed = false;
    final fit = _paintedFit(painted);
    final pace = _foeTime(1000).inMilliseconds / 1000;
    // A plain strike plays at the weight of the weapon in hand.
    final rarity =
        skill == null ? weapon?.$2 : skill['rarity']?.toString().toLowerCase();
    final tier = skill == null ? 0 : actor.skillTiers[_effectiveSkillId(face)];
    double powerFor(int amount, int maxHealth, {bool critical = false}) =>
        vfxPowerFor(
          rarity: rarity,
          tier: tier ?? 0,
          amount: amount,
          targetMaxHealth: maxHealth,
          critical: critical,
        );
    if (target != null) {
      final targetKey = _enemyAimKey(target.key);
      // The hero steps in with its blow (see fight_figure.dart).
      if (actor.isPlayer) {
        // The caster glows first (the Tower's paced turn: 0.3 s before the
        // effect leaves).
        _vfx.cue(
          _memberCardKey(actor.id),
          PortraitCue.lunge,
          delayMs: _hpLag
              ? max(0, delayMs - _foeTime(playerActGlowMs).inMilliseconds)
              : delayMs,
        );
      }
      if (dealt > 0) {
        final payoff = actor.isPlayer && _payoffWord != null;
        final power = powerFor(
          dealt,
          target.maxHealth,
          critical: result.isCritical,
        );
        // A Tower boss's last blow draws no big ring: the figure crumbles.
        final felling = widget.modifiers.tower &&
            !payoff &&
            !target.isAlive &&
            isBossEnemy(target.enemyId, target.data);
        if (felling) {
          _vfx.play(
            style: VfxStyle.slash,
            target: targetKey,
            source: actorKey,
            delayMs: delayMs,
            text: '-$dealt',
            landed: true,
            hit: false,
            timeScale: pace,
          );
          paintedUsed = true;
        } else if (payoff) {
          // The bar's big hit (the Tower): no strokes, no blade, no rising
          // number; its word and number land large on the foe's plate in the
          // bar's colour, as the blow arrives.
          _vfx.play(
            style: VfxStyle.slash,
            // On the simple page the word stands above the foe's head, over its
            // line, so it never covers the face.
            target: _simple && _foeTopKey(target.key).currentContext != null
                ? _foeTopKey(target.key)
                : _enemyCardKey(target.key),
            source: actorKey,
            delayMs: delayMs +
                (_hpLag ? _foeTime(playerFlightMs).inMilliseconds : 0),
            text: '$_payoffWord $dealt',
            textColor: _payoffColor,
            landed: true,
            hit: false,
            timeScale: pace,
          );
          // The simple pages (the giants', version C) play the die face's own
          // effect as well, a touch bigger than a plain blow: the heaviest
          // blow is their best moment, not only a word.
          if (_colossus != null || _simple) {
            // A Fury heavy blow plays Art's heavy slash; any other payoff keeps
            // its face's own effect.
            final heavy = _payoffWord == tr(ref, 'fury_heavy').toUpperCase();
            _vfx.play(
              style: heavy
                  ? VfxStyle.heavySlash
                  : (support ? VfxStyle.slash : style),
              target: targetKey,
              source: actorKey,
              element: element,
              delayMs: delayMs,
              power: power * 1.25,
              accent: vfxAccentOf(skill),
              timeScale: pace,
              painted: heavy ? null : painted,
            );
            paintedUsed = !heavy && painted != null;
          } else {
            // No painted blade either.
            paintedUsed = true;
          }
        } else {
          final hitStyle = support ? VfxStyle.slash : style;
          // A rogue's chain (v2.10.294): one small burst and one small number
          // for each hit; the numbers add up to the damage dealt, the last
          // hit takes the remainder. Display only.
          final parts = painted == null || painted.split < 2
              ? const <int>[]
              : splitDamage(dealt, painted.split);
          if (parts.length > 1) {
            final gap = (painted!.gap * pace).round();
            for (var i = 0; i < parts.length; i++) {
              final last = i == parts.length - 1;
              final amount = parts[i];
              _vfx.play(
                style: hitStyle,
                target: targetKey,
                source: actorKey,
                element: element,
                delayMs: delayMs + i * gap,
                text: '-$amount',
                textKind: last && result.isCritical
                    ? VfxTextKind.crit
                    : VfxTextKind.damage,
                power: last ? power : powerFor(amount, target.maxHealth),
                accent: vfxAccentOf(skill),
                timeScale: pace,
                painted: painted.forHit(i, parts.length),
                scale: fit,
              );
            }
          } else {
            _vfx.play(
              style: hitStyle,
              target: targetKey,
              source: actorKey,
              element: element,
              delayMs: delayMs,
              text: '-$dealt',
              textKind:
                  result.isCritical ? VfxTextKind.crit : VfxTextKind.damage,
              power: power,
              accent: vfxAccentOf(skill),
              // The same pace as the rest of the turn: FAST and the Dice speed
              // shorten the blow's new moves with it.
              timeScale: pace,
              painted: painted,
              scale: fit,
            );
          }
          paintedUsed = painted != null;
          if (result.isCritical) {
            _vfx.play(
              style: VfxStyle.crit,
              target: targetKey,
              delayMs: delayMs + 250,
            );
          }
        }
      } else if (result.damageDealt > 0) {
        // A blow the foe's guard took whole. A face that deals no damage by
        // nature (a prayer, a ward, a hush) draws nothing on the foe.
        _vfx.play(style: VfxStyle.miss, target: targetKey, delayMs: delayMs);
      }
      final inflicted = result.inflictedStatus;
      if (inflicted != null) {
        _vfx.play(
          style: styleForStatus(inflicted.type),
          target: targetKey,
          delayMs: delayMs + 350,
        );
        if (inflicted.type == StatusEffectType.stun) {
          _word(EffectWordKind.stun, targetKey, delayMs: delayMs + 350);
        }
        // A status laid on every foe (Winter Hush) shows on each.
        for (final other in _alsoStruck(skill, target)) {
          final key = _enemyAimKey(other.key);
          _vfx.play(
            style: styleForStatus(inflicted.type),
            target: key,
            delayMs: delayMs + 350,
          );
          if (inflicted.type == StatusEffectType.stun) {
            _word(EffectWordKind.stun, key, delayMs: delayMs + 350);
          }
        }
      }
      if (drained > 0) {
        _vfx.play(
          style: VfxStyle.drain,
          target: targetKey,
          source: actorKey,
          element: 'Void',
          delayMs: delayMs + 300,
        );
        _vfx.play(
          style: VfxStyle.heal,
          target: actorKey,
          delayMs: delayMs + 700,
          text: '+$drained',
          textKind: VfxTextKind.heal,
        );
      }
    }
    if (healing > 0) {
      _vfx.play(
        style: support ? style : VfxStyle.heal,
        target: actorKey,
        element: support ? element : 'None',
        delayMs: delayMs +
            (dealt > 0 && !support
                ? ((painted?.mendAfterMs ?? 250) * pace).round()
                : 0),
        text: '+$healing',
        textKind: VfxTextKind.heal,
        power: powerFor(healing, actor.maxHealth),
        accent: vfxAccentOf(skill),
        timeScale: pace,
        painted: paintedUsed ? null : painted,
      );
      paintedUsed = paintedUsed || painted != null;
    }
    if (block > 0) {
      _vfx.play(
        style: VfxStyle.shield,
        target: actorKey,
        delayMs: delayMs,
        text: '+$block',
        textKind: VfxTextKind.block,
        power: powerFor(block, actor.maxHealth),
        timeScale: pace,
        // The shield's aura is as big as the block it gives.
        painted: paintedUsed
            ? null
            : painted?.sized(auraSizeOf(block, actor.maxHealth)),
      );
      paintedUsed = paintedUsed || painted != null;
    }
    // A Drawer's Mana face poured into the pool as it landed (the meter
    // already moved): the confirm shows only what it still adds (a critical's
    // extra), so the number and the meter agree.
    final manaShown = _drawer && actor.isPlayer
        ? drawerManaAtConfirm(result.manaGained, _drawerPoured)
        : result.manaGained;
    if (manaShown > 0) {
      _vfx.play(
        style: VfxStyle.mana,
        target: actorKey,
        delayMs: delayMs,
        text: '+$manaShown',
        textKind: VfxTextKind.mana,
        timeScale: pace,
        painted: paintedUsed ? null : painted,
      );
      paintedUsed = paintedUsed || painted != null;
    }
    // A skill with no number of its own (a shout, a stance) still plays its
    // painted effect: on the hero, or on the foe it was aimed at.
    if (painted != null && !paintedUsed && face.type != 'Empty') {
      // A face that only mends or guards and gave nothing this time (health
      // already full) still plays on the hero, never on the foe.
      final own = result.damageDealt <= 0 &&
          result.inflictedStatus == null &&
          skill != null &&
          (((skill['healAmount'] as num?) ?? 0) > 0 ||
              ((skill['blockAmount'] as num?) ?? 0) > 0 ||
              ((skill['manaGain'] as num?) ?? 0) > 0);
      final onFoe = !(painted.onHero || target == null || own);
      _vfx.play(
        style: style,
        target: onFoe ? _enemyAimKey(target.key) : actorKey,
        source: actorKey,
        element: element,
        delayMs: delayMs,
        hit: false,
        timeScale: pace,
        painted: painted,
        scale: fit,
      );
      // An effect with no number that reaches every foe draws on each.
      if (onFoe) {
        for (final other in _alsoStruck(skill, target)) {
          _mixedFx(painted, actor, other);
          _vfx.play(
            style: style,
            target: _enemyAimKey(other.key),
            source: actorKey,
            element: element,
            delayMs: delayMs,
            hit: false,
            timeScale: pace,
            painted: painted,
            scale: fit,
          );
        }
      }
    }
    if (face.type == 'Empty') {
      _vfx.play(style: VfxStyle.miss, target: actorKey, delayMs: delayMs);
    }
  }

  /// Plays one effect when effects are on.
  void _fx(
    VfxStyle style,
    GlobalKey target, {
    GlobalKey? source,
    String element = 'None',
    int delayMs = 0,
    String? text,
    VfxTextKind textKind = VfxTextKind.info,
    bool big = false,
    double? power,
  }) {
    if (!_effectsOn) return;
    _vfx.play(
      style: style,
      target: target,
      source: source,
      element: element,
      delayMs: delayMs,
      // A heal that mends nothing (a foe at full health) says no "+0".
      text: text == '+0' ? null : text,
      textKind: textKind,
      big: big,
      power: power,
    );
  }

  /// How big [fx] is drawn beside its usual size: the serpent of Venomous
  /// Ambush stood taller than the foe and over the plates, so it is brought
  /// down to its target.
  double _paintedFit(PaintedFx? fx) =>
      fx?.effect == 'show_serpent' ? vfxSerpentFit : 1.0;

  /// The other living foes a skill that lays its status on all of them
  /// (statusAll) reaches beside [target].
  Iterable<_EnemyMember> _alsoStruck(
    Map<String, dynamic>? skill,
    _EnemyMember target,
  ) =>
      skill?['statusAll'] == true
          ? _enemies.where((e) => e.isAlive && e.key != target.key)
          : const [];

  /// A blow's share on a neighbour (a chain, a cleave, a volley): the skill's
  /// own effect, smaller, with its number; never a round target.
  void _splashFx(
    _EnemyMember other,
    int landed, {
    DiceFaceResult? face,
    Map<String, dynamic> skills = const {},
    String element = 'None',
  }) {
    if (!_effectsOn) return;
    final skill = face?.type == 'Skill'
        ? skills[_effectiveSkillId(face!)] as Map<String, dynamic>?
        : null;
    final painted = face == null
        ? null
        : paintedFxFor(
            face.type == 'Skill'
                ? _effectiveSkillId(face)
                : face.type == 'Attack'
                    ? 'basic_strike'
                    : null,
          );
    _vfx.play(
      style: face == null
          ? VfxStyle.slash
          : isSupportSkill(skill)
              ? VfxStyle.slash
              : styleForFace(face.type, skill),
      target: _enemyAimKey(other.key),
      element: element,
      delayMs: 200,
      text: '-$landed',
      textKind: VfxTextKind.damage,
      power: vfxSplashPower,
      timeScale: _foeTime(1000).inMilliseconds / 1000,
      painted: painted,
      scale: vfxSplashScale * _paintedFit(painted),
    );
  }

  /// What an enemy's move looks like on screen: its skill's effect (a
  /// claw-and-blade strike for a plain attack) on the member it hit, the
  /// damage floating off them, a shield when their guard or a ward took it
  /// all, a puff when they dodged, and the status it left.
  void _playEnemyMoveEffects({
    required _EnemyMember enemy,
    required _PartyMember target,
    required String skillId,
    required String element,
    required Map<String, dynamic> skills,
    required bool dodged,
    required bool warded,
    required int damage,
    required StatusEffect? inflicted,
    required int delayMs,
  }) {
    if (!_effectsOn) return;
    final targetKey = _memberAimKey(target.id);
    final lang = ref.read(appLanguageProvider);
    // The enemy lunges at whom it strikes, as the blow sets off.
    final from = globalRectOf(_enemyAimKey(enemy.key));
    final to = globalRectOf(targetKey);
    _vfx.cue(
      _enemyCardKey(enemy.key),
      PortraitCue.lunge,
      delayMs: delayMs,
      dir: from == null || to == null
          ? const Offset(-1, 0)
          : to.center - from.center,
    );
    if (dodged) {
      _vfx.play(
        style: VfxStyle.miss,
        target: targetKey,
        delayMs: delayMs,
        text: trFor(lang, 'vfx_dodge_label'),
      );
      return;
    }
    final style = styleForEnemyMove(skillId, skills);
    final skill = skills[skillId] as Map<String, dynamic>?;
    _vfx.play(
      style: style,
      target: targetKey,
      source: _enemyAimKey(enemy.key),
      element: skillId.isEmpty ? 'Enemy' : element,
      delayMs: delayMs,
      text: damage > 0 ? '-$damage' : null,
      textKind: VfxTextKind.hurt,
      // A boss's blows, and a blow that takes much of the member's health,
      // play bigger; a plain enemy's scratch smaller.
      power: vfxPowerFor(
        rarity: skill?['rarity']?.toString(),
        amount: damage,
        targetMaxHealth: target.maxHealth,
        boss: isBossEnemy(enemy.enemyId, enemy.data),
      ),
      // The foe's skill plays the closest painted effect (v2.10.281, Art's
      // table of the foe-only skills); a move with none keeps its drawn one.
      painted: paintedFxFor(skillId),
      scale: _paintedFit(paintedFxFor(skillId)),
    );
    if (damage <= 0 || warded) {
      _vfx.play(
        style: VfxStyle.shield,
        target: targetKey,
        delayMs: delayMs + 250,
        text: '0',
        textKind: VfxTextKind.block,
      );
    }
    if (inflicted != null && damage > 0 && !target.isKnockedOut) {
      _vfx.play(
        style: styleForStatus(inflicted.type),
        target: targetKey,
        delayMs: delayMs + 350,
      );
      // What a foe's blow left on the hero: its word at their head.
      if (inflicted.type == StatusEffectType.stun) {
        if (!_lineTellsLostRound(target)) {
          _word(EffectWordKind.stun, targetKey, delayMs: delayMs + 350);
        }
      } else if (inflicted.type == StatusEffectType.poison) {
        _word(EffectWordKind.poison, targetKey, delayMs: delayMs + 350);
      }
    }
  }
}
