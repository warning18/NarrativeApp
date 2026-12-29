part of '../fight_screen.dart';

/// The ground the fight is on (v1.241): its stage, drawn behind the battle,
/// and the anomaly that may break over it -- see field_anomaly.dart for the
/// rules and fight_backdrop.dart for the picture.
extension _FightGround on _FightScreenState {
  /// The place the story stands at (null with no place: a detour, a test).
  /// A Tower fight has none: the Tower never depends on where the story
  /// stands (its ground, light, holder and anomalies are the Tower's own, as
  /// the bot plays them).
  String? _placeIdHere() {
    if (!readsStoryPlace(widget.modifiers)) return null;
    final geography = ref.read(geographyProvider);
    final story = ref.read(storyDataProvider).value;
    final play = ref.read(storyPlayProvider);
    return geography.placeOfNode(story?.nodeFor(play.currentNodeId))?.id;
  }

  /// Where this fight is drawn (fight_ground_rule.dart): the scene's own
  /// stage, the place's, a town's streets, the biome's, open country.
  FightStage _stageHere() => fightStageAt(
        ref.read(geographyProvider),
        _placeIdHere(),
        forcedStage: widget.modifiers.forcedStage,
      );

  /// The light this fight is fought in (see place_traits.dart): the place's,
  /// else the day's.
  String _lightHere() {
    if (widget.modifiers.tutorial) return '';
    return ref.read(geographyProvider).lightOf(_placeIdHere());
  }

  /// Sets the stage and rolls (or takes the forced) anomaly, once, in
  /// [_ensureEnemiesBuilt]. A lesson meets none; a test fight, a fight
  /// whose circumstances the story set itself (a forced condition: the
  /// ambush of a sneak gone wrong) and a Tower floor meet one only when it
  /// is forced (rollsStoryAnomaly, fight_ground_rule.dart).
  void _setTheGround({required bool lesson}) {
    final modifiers = widget.modifiers;
    _stage = _stageHere();
    // A practice fight lasts as long as the player likes: no Tide.
    if (modifiers.practice) _length.rule = ContextRule.still;
    if (lesson) return;
    // The fight's context rule (context_rules.dart): a test fight keeps
    // the Tide alone.
    // On the feature ladder a place's rule waits for its fight; the Tide,
    // unmarked, plays meanwhile (feature_unlocks.dart).
    // A Tower fight plays the Tide, as the bot does (towerBotFight: no
    // place, no context).
    if (!modifiers.isTest) {
      _length.rule = fightContextRuleFor(
        modifiers,
        placeRulesOpen:
            ref.read(playerSessionProvider).featureOpen(GameFeature.placeRules),
        placeRule: _contextRuleHere,
      );
    }
    final forced = modifiers.forcedAnomaly;
    if (forced != null) {
      _anomaly = forced;
      return;
    }
    if (!rollsStoryAnomaly(modifiers)) return;
    final geography = ref.read(geographyProvider);
    final placeId = _placeIdHere();
    _anomaly = rollFieldAnomaly(
      stage: _stage,
      sky: _sky.kind == WeatherKind.clear ? null : _sky.kind,
      random: _random,
      // A dangerous place turns on its visitors more often; a holy one, a
      // haunted one or a ruin in its own way (see field_anomaly.dart).
      chanceFactor: dangerAnomalyFactor(geography.dangerOf(placeId)),
      tags: geography.tagsOf(placeId),
    );
  }

  /// The rule this fight plays by its place and foe (fight_ground_rule.dart):
  /// the watch in a city, a holy place's ground, the stage's own, the Tide
  /// where none applies or a boss is fought.
  ContextRule _contextRuleHere() => fightGroundAt(
        ref.read(geographyProvider),
        _placeIdHere(),
        forcedStage: _stage,
        bossFight: isBossFight(
          widget._allEnemyEntries,
          zoneBoss: widget.modifiers.isZoneBoss,
        ),
      ).rule;

  /// The context rule as a round starts (context_rules.dart): its omen the
  /// round before it rises, its level as it rises, the ground's toll on
  /// both sides; in a boss's fight, the boss enraged as the Tide turns.
  /// Returns the watch's verdict when it breaks the fight up: true for the
  /// party ahead (the enemies scatter), false for both walking away; null
  /// while the fight goes on.
  bool? _contextRoundStart(List<_LogEntry> entries, AppLanguage lang) {
    final rule = _length.rule;
    final round = _roundsStarted;
    // What the foe is (foe_kind.dart): a beast tires, the dead crumble.
    for (final enemy in _enemies.where((e) => e.isAlive)) {
      final boss = isBossEnemy(enemy.enemyId, enemy.data);
      if (round == foeRuleStartRound &&
          !boss &&
          foeKindOf(enemy.data) == FoeKind.beast) {
        entries.add(
          _LogEntry(
            trFor(
              lang,
              'foe_tiring_log',
            ).replaceAll('{name}', enemy.displayName),
            _LogKind.info,
          ),
        );
      }
      final dust = crumble(enemy.data, enemy.maxHealth, round, boss: boss);
      if (dust > 0) {
        enemy.currentHealth = afterTick(enemy.currentHealth, dust);
        entries.add(
          _LogEntry(
            trFor(lang, 'foe_crumbles_log')
                .replaceAll('{name}', enemy.displayName)
                .replaceAll('{n}', '$dust'),
            _LogKind.playerDamage,
          ),
        );
      }
    }
    if (round == tideStartRound &&
        _enemies.any((e) => e.isAlive && isBossEnemy(e.enemyId, e.data))) {
      entries.add(_LogEntry(trFor(lang, 'boss_enraged_log'), _LogKind.info));
    }
    // The holder's people join in (context_rules.dart's reinforcements).
    if (!widget.modifiers.isTest) _reinforcements(entries, lang, round);
    final stem = rule.logStem;
    if (stem == null) return null;
    final start =
        rule == ContextRule.risingWater ? waterStartRound : risingStartRound;
    if (round == start - 1) {
      entries.add(
        _LogEntry(trFor(lang, 'context_${stem}_omen'), _LogKind.info),
      );
    }
    if (rule.guardsCome(round)) {
      int sum(Iterable<int> values) => values.fold(0, (a, b) => a + b);
      final ahead = partyAheadOnHealth(
        partyHealth: sum(_party.map((m) => max(0, m.currentHealth))),
        partyMax: sum(_party.map((m) => m.maxHealth)),
        enemyHealth: sum(
          _enemies.where((e) => e.isAlive).map((e) => e.currentHealth),
        ),
        enemyMax: sum(_enemies.map((e) => e.maxHealth)),
      );
      entries.add(
        _LogEntry(
          trFor(lang, ahead ? 'context_guards_won_log' : 'context_guards_log'),
          _LogKind.info,
        ),
      );
      if (ahead) {
        for (final e in _enemies.where((e) => e.isAlive)) {
          e.fled = true;
          e.currentHealth = 0;
        }
      }
      return ahead;
    }
    final level = rule.levelAt(round);
    final rising = rule == ContextRule.risingWater
        ? level > 0 && level <= waterMaxLevel && round < start + waterMaxLevel
        : level > 0;
    if (!rising) return null;
    entries.add(
      _LogEntry(
        trFor(lang, 'context_${stem}_log').replaceAll('{n}', '$level'),
        _LogKind.info,
      ),
    );
    // The mist's and the heat's toll, on both sides: it never finishes.
    final party = _party.where((m) => !m.isKnockedOut);
    for (final member in party) {
      member.currentHealth = afterTick(
        member.currentHealth,
        rule.tick(member.maxHealth, round),
      );
    }
    for (final enemy in _enemies.where((e) => e.isAlive)) {
      enemy.currentHealth = afterTick(
        enemy.currentHealth,
        rule.tick(enemy.maxHealth, round),
      );
    }
    return null;
  }

  /// The people of the clan that holds the place, joining the fight in
  /// [round] (context_rules.dart's reinforcements): on the party's side when
  /// it stands Friend or better with them, against it when they hunt it;
  /// never in a boss's fight, and never the finishing blow.
  void _reinforcements(List<_LogEntry> entries, AppLanguage lang, int round) {
    final bossFight = widget.modifiers.isZoneBoss ||
        _enemies.any(
          (e) =>
              isBossEnemy(e.enemyId, e.data) ||
              zoneBossEnemyIds.contains(e.enemyId),
        );
    if (!reinforcementsCome(round, bossFight: bossFight)) return;
    final geography = ref.read(geographyProvider);
    final politics = ref.read(politicsProvider);
    final data = ref.read(clanDataProvider);
    final placeId = _placeIdHere();
    final who = reinforcementAt(placeId, geography, politics, data);
    if (who == Reinforcement.none) return;
    final clan =
        data.faction(holderOf(placeId, geography, politics))?.nameOfFor(lang) ??
            '';
    if (who == Reinforcement.allies) {
      var struck = 0;
      for (final enemy in _enemies.where((e) => e.isAlive)) {
        final blow = allyStrike(enemy.maxHealth, round);
        enemy.currentHealth = afterTick(enemy.currentHealth, blow);
        struck = max(struck, blow);
      }
      entries.add(
        _LogEntry(
          trFor(
            lang,
            'reinforce_allies_log',
          ).replaceAll('{of}', clan).replaceAll('{n}', '$struck'),
          _LogKind.playerDamage,
        ),
      );
    } else {
      var struck = 0;
      for (final member in _party.where((m) => !m.isKnockedOut)) {
        final blow = foeStrike(member.maxHealth, round);
        member.currentHealth = afterTick(member.currentHealth, blow);
        struck = max(struck, blow);
      }
      entries.add(
        _LogEntry(
          trFor(
            lang,
            'reinforce_foes_log',
          ).replaceAll('{of}', clan).replaceAll('{n}', '$struck'),
          _LogKind.enemyDamage,
        ),
      );
    }
  }

  /// The anomaly's phase in the round now under way.
  AnomalyPhase get _anomalyPhase =>
      _anomaly?.phaseAt(_roundsStarted) ?? AnomalyPhase.quiet;

  /// [amount] of [element] after the day's sky and the anomaly (when it is
  /// upon the fight), struck by the party or by an enemy.
  /// [round]: the round it lands in, this one when not said.
  int _groundDamage(
    int amount,
    String element, {
    required bool byParty,
    int? round,
  }) {
    final skied = _sky.damage(amount, element);
    final plan = _anomaly;
    if (plan == null) return skied;
    return plan.damage(
      skied,
      element,
      byParty: byParty,
      round: round ?? _roundsStarted,
    );
  }

  /// What is taken off the party's Perception by the sky and the anomaly.
  int get _groundPerceptionPenalty =>
      _sky.perceptionPenalty +
      (_anomaly?.perceptionPenalty(_roundsStarted) ?? 0);

  bool get _readsTheOmen =>
      _bestPartyPerception() - _sky.perceptionPenalty >= anomalyReadsSide;

  // --- Round by round ---------------------------------------------------------

  /// At the start of every party round: the omen, the break, the ticks and
  /// the end of the anomaly, in the log. Wounds never finish anyone.
  void _groundRoundStart(List<_LogEntry> entries, AppLanguage lang) {
    final plan = _anomaly;
    if (plan == null) return;
    final round = _roundsStarted;
    final name = trFor(lang, 'anomaly_${plan.anomaly.id}');
    switch (plan.phaseAt(round)) {
      case AnomalyPhase.quiet:
        return;
      case AnomalyPhase.omen:
        final omen = trFor(
          lang,
          'anomaly_omen_${plan.anomaly.family.name}',
        ).replaceAll('{name}', name);
        final favour = trFor(
          lang,
          _readsTheOmen ? _favourKey(plan) : 'anomaly_for_unknown',
        );
        entries.add(_LogEntry('$omen $favour', _LogKind.info));
        _showAnomalyToast(
          _AnomalyToast(
            family: plan.anomaly.family,
            omen: true,
            title: omen,
            line: favour,
          ),
        );
      case AnomalyPhase.active:
        if (round == plan.onset) {
          final effect = anomalyEffectText(plan, lang).join(' · ');
          entries.add(_LogEntry('$name: $effect', _LogKind.phase));
          _showAnomalyToast(
            _AnomalyToast(
              family: plan.anomaly.family,
              omen: false,
              // French sets a narrow no-break space before "!".
              title: lang == AppLanguage.fr ? '$name\u202F!' : '$name!',
              line: effect,
              rounds: plan.rounds,
            ),
          );
        }
        _applyTicks(plan, name, entries, lang);
      case AnomalyPhase.over:
        if (round == plan.last + 1) {
          entries.add(
            _LogEntry(
              trFor(lang, 'anomaly_over').replaceAll('{name}', name),
              _LogKind.info,
            ),
          );
        }
    }
  }

  String _favourKey(FieldAnomalyPlan plan) => switch (plan.helpsParty) {
        true => 'anomaly_for_party',
        false => 'anomaly_for_enemies',
        null => 'anomaly_for_both',
      };

  void _applyTicks(
    FieldAnomalyPlan plan,
    String name,
    List<_LogEntry> entries,
    AppLanguage lang,
  ) {
    final style = anomalyVfxStyle(plan.anomaly);
    var delay = 0;
    for (final hit in plan.ticksAt(_roundsStarted)) {
      if (hit.onParty) {
        final living = [
          for (final member in _party)
            if (!member.isKnockedOut) member,
        ];
        for (final member in _tickTargets(living, hit)) {
          final amount = hit.amountFor(member.maxHealth);
          final before = member.currentHealth;
          member.currentHealth = hit.mend
              ? min(member.maxHealth, before + amount)
              : healthAfterHurt(before, amount);
          final change = (member.currentHealth - before).abs();
          if (change == 0) continue;
          _notes.add((
            name: name,
            who: member.displayName,
            foe: false,
            you: member.isPlayer,
            change: change,
            mend: hit.mend,
            round: _roundsStarted,
          ));
          _fx(
            hit.mend ? VfxStyle.heal : style,
            _memberAimKey(member.id),
            delayMs: delay += 140,
            text: '${hit.mend ? '+' : '-'}$change',
            textKind: hit.mend ? VfxTextKind.heal : VfxTextKind.hurt,
          );
          entries.add(
            _tickEntry(
              lang,
              hit.mend,
              name,
              member.displayName,
              change,
              hit.mend ? _LogKind.playerHeal : _LogKind.enemyDamage,
            ),
          );
        }
      } else {
        final living = [
          for (final enemy in _enemies)
            if (enemy.isAlive) enemy,
        ];
        for (final enemy in _tickTargets(living, hit)) {
          final amount = hit.amountFor(enemy.maxHealth);
          final before = enemy.currentHealth;
          enemy.currentHealth = hit.mend
              ? min(enemy.maxHealth, before + amount)
              : healthAfterHurt(before, amount);
          final change = (enemy.currentHealth - before).abs();
          if (change == 0) continue;
          _notes.add((
            name: name,
            who: enemy.displayName,
            foe: true,
            you: false,
            change: change,
            mend: hit.mend,
            round: _roundsStarted,
          ));
          _fx(
            hit.mend ? VfxStyle.heal : style,
            _enemyAimKey(enemy.key),
            // Never over a wind-up's ring: a foe holding a blow takes its
            // heal a beat later.
            delayMs: delay += 140 + (enemy.chargedBlow != null ? 900 : 0),
            text: '${hit.mend ? '+' : '-'}$change',
            textKind: hit.mend ? VfxTextKind.heal : VfxTextKind.damage,
          );
          entries.add(
            _tickEntry(
              lang,
              hit.mend,
              name,
              enemy.displayName,
              change,
              hit.mend ? _LogKind.enemyDamage : _LogKind.playerDamage,
            ),
          );
        }
      }
    }
  }

  /// Who a tick falls on: everyone standing, or one of them by the roll.
  List<T> _tickTargets<T>(List<T> living, AnomalyTickHit hit) {
    if (living.isEmpty || !hit.one) return living;
    return [living[_random.nextInt(living.length)]];
  }

  _LogEntry _tickEntry(
    AppLanguage lang,
    bool mend,
    String name,
    String who,
    int amount,
    _LogKind kind,
  ) {
    return _LogEntry(
      trFor(lang, mend ? 'anomaly_mends_line' : 'anomaly_hurts_line')
          .replaceAll('{name}', name)
          .replaceAll('{who}', who)
          .replaceAll('{n}', '$amount')
          .replaceAll('{hp}', trFor(lang, 'hp_label')),
      kind,
    );
  }

  // --- On screen ----------------------------------------------------------------

  /// The picture behind the fight: the Tower's when it dresses the fight,
  /// else the stage's at the fight's place (fightPlaceOf).
  String _plateHere() {
    final override = FightPlateOverride.maybeOf(context)?.asset;
    if (override != null) return override;
    final place = fightPlaceOf(widget.modifiers, _placeIdHere());
    return fightPlateAsset(
      _stage,
      ref.read(geographyProvider).locationOf(place)?.id,
      placeId: place,
    );
  }

  /// The stage whose ground skin the dice board wears: the stage's own, the
  /// Tower's stone when it dresses the fight. A look only.
  FightStage _boardStage() =>
      FightPlateOverride.maybeOf(context)?.boardStage ?? _stage;

  /// The ground behind the battle, under a veil that keeps the cards and
  /// the log readable in either theme.
  Widget _buildBackdrop({double veil = 0.4}) {
    final scheme = Theme.of(context).colorScheme;
    // The pictures are brighter and busier than the painted stages were: the
    // light theme's cream veil is stronger over them so names and cards read.
    if (scheme.brightness == Brightness.light) veil += 0.22;
    // The Tower's ink: the plate sits further back, so the text reads on it.
    if (TowerPanelStyle.of(context)) veil += 0.3;
    final plate = _plateHere();
    final floorVeil = FightPlateImages.floorVeilOf(plate);
    return Stack(
      fit: StackFit.expand,
      children: [
        FightBackdrop(
          key: const Key('fight_backdrop'),
          stage: _stage,
          plate: plate,
          light: lightLevel(_light),
          weather: false,
          events: false,
        ),
        if (widget.landLayers != null) _buildLand(widget.landLayers!),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                scheme.surface.withValues(alpha: veil + 0.2),
                scheme.surface.withValues(alpha: veil - 0.12),
                scheme.surface.withValues(alpha: veil + 0.25),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        ),
        if (floorVeil > 0)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  scheme.surface.withValues(alpha: 0),
                  scheme.surface.withValues(alpha: 0),
                  scheme.surface.withValues(alpha: floorVeil),
                  scheme.surface.withValues(alpha: floorVeil),
                ],
                stops: const [0.0, 0.64, 0.74, 1.0],
              ),
            ),
          ),
      ],
    );
  }

  /// The land of the road the fight is met on (the side-view kit at the
  /// camera's x), across the upper part of the screen and faded into the
  /// stage's ground below, standing still.
  Widget _buildLand(List<SideLayer> layers) {
    return LayoutBuilder(
      builder: (context, box) {
        final height = (box.maxHeight * 0.5).clamp(160.0, 340.0);
        return Align(
          alignment: Alignment.topCenter,
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              // Softer than the scene is on its own, so the names and bars
              // over it keep their contrast.
              colors: [
                Color(0xB3FFFFFF),
                Color(0xB3FFFFFF),
                Palette.alpha00Paper100,
              ],
              stops: [0, 0.6, 1],
            ).createShader(rect),
            child: SideViewScene(
              key: const Key('fight_land'),
              layers: layers,
              moving: false,
              height: height,
            ),
          ),
        );
      },
    );
  }

  /// The sky the fight draws: the day's, or in the Tower the floor's own
  /// (tower_sky.dart; a look only before rules 13, the rules read [_sky],
  /// clear there; on rules 13 [_sky] is that same sky).
  WeatherKind get _visualSky {
    final tower = FightPlateOverride.maybeOf(context);
    if (tower == null) return _sky.kind;
    final run = ref.read(towerProvider).value?.run;
    return towerSkyOfRun(run, tower.floor).kind;
  }

  /// The day's weather over the whole screen, cards and board included: it
  /// takes no touch and is read through, except over the dice: they are solid
  /// (v2.2.2), nothing falls across them, in flight or at rest.
  Widget _buildWeatherOverlay() {
    final kind = _visualSky;
    if (kind == WeatherKind.clear) return const SizedBox.shrink();
    return IgnorePointer(
      child: ClipPath(
        key: _weatherKey,
        clipper: DiceHoles(_diceHoles, _rollController),
        child: FightBackdrop(
          key: const Key('fight_weather'),
          // The hall's own particles are skipped (its plate has its snow
          // painted in); the Tower's sky is drawn over it all the same, the
          // layer being the weather alone (ground and events off).
          stage: FightPlateOverride.maybeOf(context) != null
              ? FightStage.fields
              : _stage,
          sky: kind,
          heavy: FightPlateOverride.maybeOf(context) != null,
          ground: false,
          events: false,
        ),
      ),
    );
  }

  /// Where the dice are now, in the weather layer's own space (empty until
  /// both are laid out).
  List<Rect> _diceHoles() {
    // An element on its way out has no render object to ask (a die leaving
    // the board in the middle of a frame): no hole for it.
    RenderBox? boxOf(BuildContext? c) {
      try {
        final r = c?.findRenderObject();
        return r is RenderBox && r.attached && r.hasSize ? r : null;
      } catch (_) {
        return null;
      }
    }

    final layer = boxOf(_weatherKey.currentContext);
    if (layer == null) return const [];
    final holes = <Rect>[];
    for (final entry in _cardKeys.entries) {
      if (!entry.key.startsWith('die:')) continue;
      final box = boxOf(entry.value.currentContext);
      if (box == null) continue;
      final from = layer.globalToLocal(box.localToGlobal(Offset.zero));
      holes.add((from & box.size).inflate(14));
    }
    return holes;
  }

  /// Shows [toast] (the omen, then the break) until the player's next tap
  /// (2.10.551: no timed notice; that tap goes on to the fight), about two
  /// seconds in the tests. The break takes the omen's place.
  void _showAnomalyToast(_AnomalyToast toast) {
    _anomalyToastTimer?.cancel();
    _anomalyToastUntap?.call();
    _anomalyToast.value = toast;
    void hide() {
      if (mounted) _anomalyToast.value = null;
    }

    if (noticeStay(const Duration(milliseconds: 2400)) case final s?) {
      _anomalyToastTimer = Timer(s, hide);
    } else {
      _anomalyToastUntap = onNextTap(hide);
    }
  }

  /// The anomaly's atmosphere over the whole fight, above the panels and the
  /// board and under the face row and the action bar (they stay at full
  /// brightness): 30 % on the omen, full while it is active.
  Widget _buildAnomalyAtmosphere() {
    final plan = _anomaly;
    final phase = _anomalyPhase;
    if (plan == null ||
        (phase != AnomalyPhase.omen && phase != AnomalyPhase.active)) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: ClipRect(
        clipper: _AboveControls(_atmosphereKey, _faceStripKey, _actionsKey),
        child: SizedBox.expand(
          key: _atmosphereKey,
          child: AnomalyAtmosphere(
            family: plan.anomaly.family,
            level: phase == AnomalyPhase.omen ? 0.3 : 1.0,
          ),
        ),
      ),
    );
  }

  /// The warning toast: the anomaly's icon, a title and one line, at the top
  /// of the fight; it shows for about two seconds and fades.
  Widget _buildAnomalyToast() {
    if (!_toastPortal.isShowing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_toastPortal.isShowing) _toastPortal.show();
      });
    }
    // The toast lives in the route's overlay, above the Tower's snow, which
    // is painted over the whole screen; a follower keeps it at the top of
    // the fight.
    return Positioned(
      top: 6,
      left: 12,
      right: 12,
      child: OverlayPortal(
        controller: _toastPortal,
        overlayChildBuilder: (_) => Positioned(
          left: 0,
          top: 0,
          child: CompositedTransformFollower(
            link: _toastLink,
            showWhenUnlinked: false,
            child: IgnorePointer(
              child: SizedBox(
                width: _toastWidth,
                child: ValueListenableBuilder<_AnomalyToast?>(
                  valueListenable: _anomalyToast,
                  builder: (context, toast, _) => AnimatedOpacity(
                    opacity: toast == null ? 0 : 1,
                    duration: Motion.base,
                    child: toast == null
                        ? const SizedBox(height: 0)
                        : _anomalyToastBody(context, toast),
                  ),
                ),
              ),
            ),
          ),
        ),
        child: CompositedTransformTarget(
          link: _toastLink,
          child: LayoutBuilder(
            builder: (_, c) {
              _toastWidth = c.maxWidth;
              return const SizedBox(width: double.infinity, height: 0);
            },
          ),
        ),
      ),
    );
  }

  Widget _anomalyToastBody(BuildContext context, _AnomalyToast toast) {
    final inked = TowerPanelStyle.of(context);
    final theme = Theme.of(context);
    return Container(
      key: Key(toast.omen ? 'anomaly_toast_omen' : 'anomaly_toast_active'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: inkBlack.withValues(alpha: 0.92),
        border: Border.all(color: toast.omen ? inkGold : inkRed, width: 2),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: inkPaper, width: 1.5),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(
              anomalyIcon(toast.family),
              size: IconSize.s32 - 8,
              color: inkPaper,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  toast.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: (theme.textTheme.titleSmall ?? const TextStyle())
                      .copyWith(
                    fontFamily: inked ? InkFonts.display : null,
                    color: inkPaper,
                  ),
                ),
                Text(
                  toast.line,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: (theme.textTheme.bodySmall ?? const TextStyle())
                      .copyWith(color: inkGrey),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            color: toast.omen ? inkGold : inkRed,
            child: Text(
              toast.omen ? '!' : '${toast.rounds}',
              style: TextStyle(
                fontFamily: inked ? InkFonts.display : null,
                fontWeight: FontWeight.w800,
                color: toast.omen ? inkBlack : inkPaper,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The anomaly (an earth break, a storm, a glare) on the dice board alone.
  Widget _buildBoardEvent() {
    final plan = _anomaly;
    if (plan == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: FightBackdrop(
        key: const Key('fight_board_event'),
        stage: _stage,
        anomaly: plan.anomaly,
        phase: _anomalyPhase,
        ground: false,
        weather: false,
      ),
    );
  }

  /// The anomaly's chip over the battle once it is announced: its name, in
  /// green when it favours the party, in red when it favours the enemies,
  /// with its effects in the tooltip.
  Widget? _anomalyChip() {
    final plan = _anomaly;
    if (plan == null) return null;
    final phase = _anomalyPhase;
    if (phase != AnomalyPhase.omen && phase != AnomalyPhase.active) {
      return null;
    }
    final lang = ref.watch(appLanguageProvider);
    final name = trFor(lang, 'anomaly_${plan.anomaly.id}');
    final reads = phase == AnomalyPhase.active || _readsTheOmen;
    final favour = reads ? plan.helpsParty : null;
    final scheme = Theme.of(context).colorScheme;
    final colour = switch (favour) {
      true => Palette.good,
      false => scheme.error,
      null => scheme.tertiary,
    };
    final left = max(0, plan.last - _roundsStarted + 1);
    final soon = phase == AnomalyPhase.omen
        ? trFor(lang, 'anomaly_soon')
        : '$left${trFor(lang, 'anomaly_rounds_left')}';
    return _telegraphChip(
      anomalyIcon(plan.anomaly.family),
      name,
      key: const Key('fight_anomaly_chip'),
      color: colour,
      badge: phase == AnomalyPhase.omen ? '!' : '$left',
      subtitle: soon,
      // The Tower and the Descent: the side stays unsaid here too while the
      // omen cannot be read (#1842).
      tip: anomalyEffectText(
        plan,
        lang,
        knowsSide: reads || !widget.modifiers.tower,
        strikeNote: widget.modifiers.tower,
      ).join('\n'),
    );
  }

  /// The fight's title with the ground under it (its stage and the day's
  /// sky), for the app bar: it adds no height to the setup screen.
  String _groundName(AppLanguage lang) {
    final tower = FightPlateOverride.maybeOf(context);
    return tower == null
        ? trFor(lang, 'stage_${_stage.name}')
        : (ref.read(towerProvider).value?.run?.isDescent ?? false)
            // The Green Descent says its own name and depth (QA #1728).
            ? trFor(
                lang,
                'descent_fight_ground',
              ).replaceAll('{n}', '${tower.floor}')
            : trFor(lang, 'tower_fight_ground')
                .replaceAll('{n}', '${tower.floor}');
  }

  Widget _buildTitle() {
    final lang = ref.watch(appLanguageProvider);
    final sky = _sky.kind == WeatherKind.clear
        ? ''
        : ' · ${trFor(lang, 'weather_${_sky.kind.name}')}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FitTitle('${tr(ref, 'fight_prefix')}: ${_battleTitle()}'),
        LayoutBuilder(
          builder: (context, box) {
            final style = Theme.of(context).textTheme.labelSmall;
            var line = '${_groundName(lang)}$sky';
            // The Descent's line, shortened only when the full one does not
            // fit (French at 360, 2.10.438).
            final descent =
                ref.read(towerProvider).value?.run?.isDescent ?? false;
            final tower = FightPlateOverride.maybeOf(context);
            if (descent && tower != null) {
              final painter = TextPainter(
                text: TextSpan(text: line, style: style),
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
                maxLines: 1,
              )..layout();
              if (painter.width > box.maxWidth) {
                line =
                    '${trFor(lang, 'descent_fight_ground_short').replaceAll('{n}', '${tower.floor}')}$sky';
              }
              painter.dispose();
            }
            return Text(
              line,
              key: const Key('fight_ground_strip'),
              style: style,
            );
          },
        ),
      ],
    );
  }
}

/// The effect of the anomaly shown for each side, one clause per line, in
/// [lang]: elements, what a side deals, Perception, and the tick. Without
/// [knowsSide] the lines of the side it picks give way to
/// 'anomaly_for_unknown'. [strikeNote] adds what a percentage counts on for
/// the party's strikes, when one reaches them (#1842).
List<String> anomalyEffectText(
  FieldAnomalyPlan plan,
  AppLanguage lang, {
  bool knowsSide = true,
  bool strikeNote = false,
}) {
  final anomaly = plan.anomaly;
  String pct(num factor) {
    final n = ((factor - 1) * 100).round();
    final sign = n >= 0 ? '+' : '−';
    return lang == AppLanguage.fr ? '$sign${n.abs()} %' : '$sign${n.abs()}%';
  }

  final colon = lang == AppLanguage.fr ? '\u00A0:' : ':';
  String element(String name) =>
      trFor(lang, 'element_name_${name.toLowerCase()}');
  String who(AnomalySide side) => trFor(lang, 'anomaly_who_${side.name}');
  final lines = <String>[];
  final elements = {for (final e in anomaly.elements.entries) e.key: e.value};
  if (elements.isNotEmpty) {
    lines.add(
      [for (final e in elements.entries) '${element(e.key)} ${pct(e.value)}']
          .join(', '),
    );
  }
  if (anomaly.picksSide && knowsSide) {
    final side = plan.side;
    final sideLine = <String>[
      for (final e in anomaly.sideElements.entries)
        '${element(e.key)} ${pct(e.value)}',
      if (anomaly.sideDamage != 1)
        '${trFor(lang, 'anomaly_damage_word')} ${pct(anomaly.sideDamage)}',
    ];
    if (sideLine.isNotEmpty) {
      lines.add('${who(side)}$colon ${sideLine.join(', ')}');
    }
  }
  final onParty = elements.isNotEmpty ||
      (anomaly.picksSide &&
          knowsSide &&
          plan.side != AnomalySide.enemies &&
          (anomaly.sideElements.isNotEmpty || anomaly.sideDamage != 1));
  if (strikeNote && onParty) lines.add(trFor(lang, 'ground_strike_note'));
  if (anomaly.perception > 0) {
    lines.add('${trFor(lang, 'perception_label')} −${anomaly.perception}');
  }
  final tick = anomaly.tick;
  if (tick != null && (knowsSide || !anomaly.picksSide)) {
    final n = '${tick.mend ? '+' : '−'}${tick.percent}'
        '${lang == AppLanguage.fr ? ' ' : ''}%';
    final one = tick.one ? trFor(lang, 'anomaly_one_suffix') : '';
    lines.add(
      '${who(plan.side)}${lang == AppLanguage.fr ? ' ' : ''}: '
      '$n ${trFor(lang, 'anomaly_health_round')}$one',
    );
  }
  if (!knowsSide && anomaly.picksSide) {
    lines.add(trFor(lang, 'anomaly_for_unknown'));
  }
  return lines;
}

/// The effect that plays for an anomaly's omen and its ticks.
VfxStyle anomalyVfxStyle(FieldAnomaly anomaly) => switch (anomaly.id) {
      'thunderstorm' || 'sea_storm' => VfxStyle.lightning,
      'rockslide' ||
      'cliff_fall' ||
      'collapse' ||
      'earth_break' ||
      'sinking_ground' ||
      'brine_crust' =>
        VfxStyle.quake,
      'heatstroke' ||
      'ember_pits' ||
      'scalding_vent' ||
      'blaze' =>
        VfxStyle.flame,
      'whiteout' || 'black_ice' || 'hailstorm' => VfxStyle.frost,
      'sandstorm' || 'tailwind' || 'ash_storm' => VfxStyle.wind,
      'flash_flood' ||
      'racing_tide' ||
      'downpour' ||
      'fog_bank' =>
        VfxStyle.splash,
      'eclipse' => VfxStyle.shadow,
      'marsh_lights' => VfxStyle.voidRift,
      'salt_glare' || 'glass_field' || 'sunburst' => VfxStyle.radiance,
      'wellspring' => VfxStyle.heal,
      _ => VfxStyle.impact,
    };

IconData anomalyIcon(AnomalyFamily family) => switch (family) {
      AnomalyFamily.storm => Icons.thunderstorm_outlined,
      AnomalyFamily.ground => Icons.landscape,
      AnomalyFamily.cold => Icons.ac_unit,
      AnomalyFamily.heat => Icons.local_fire_department,
      AnomalyFamily.water => Icons.water,
      AnomalyFamily.light => Icons.wb_sunny_outlined,
    };

/// What the anomaly's warning toast says.
class _AnomalyToast {
  const _AnomalyToast({
    required this.family,
    required this.omen,
    required this.title,
    required this.line,
    this.rounds = 0,
  });

  final AnomalyFamily family;
  final bool omen;
  final String title, line;

  /// How many rounds it lasts (the break's badge).
  final int rounds;
}

/// Clips the atmosphere at the top of the face row (the Tower) or of the
/// action bar, so those controls are never under a veil.
class _AboveControls extends CustomClipper<Rect> {
  const _AboveControls(this.layer, this.faceStrip, this.actions);

  final GlobalKey layer, faceStrip, actions;

  @override
  Rect getClip(Size size) {
    // A key's context can be inactive as the fight screen closes (still
    // mounted, so `mounted` does not tell): asking it for its render object
    // then asserts in a debug build (#1648). The default clip below covers
    // that last frame.
    RenderObject? renderOf(BuildContext? c) {
      if (c == null || !c.mounted) return null;
      try {
        return c.findRenderObject();
      } on AssertionError {
        return null;
      }
    }

    final box = renderOf(layer.currentContext);
    final target =
        renderOf(faceStrip.currentContext) ?? renderOf(actions.currentContext);
    if (box is RenderBox &&
        box.attached &&
        target is RenderBox &&
        target.attached &&
        target.hasSize) {
      final y = box.globalToLocal(target.localToGlobal(Offset.zero)).dy;
      return Rect.fromLTWH(0, 0, size.width, y.clamp(0.0, size.height));
    }
    return Rect.fromLTWH(0, 0, size.width, max(0.0, size.height - 150));
  }

  @override
  bool shouldReclip(_AboveControls old) => true;
}
