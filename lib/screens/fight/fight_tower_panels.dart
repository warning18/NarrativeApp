part of '../fight_screen.dart';

/// The Tower's fight board in ink (v1.1008, the approved version A): the foes
/// and the party each stand in a slanted picture panel on the floor's plate,
/// their chibi in it and their nameplates (FightBlock's ink plate) laid over
/// the top. The cards are the usual slots with their taps and keys; only
/// their place changed. Used instead of [_buildSlots] under the Tower.
/// How one fighter panel is filled: [wide] today's (the plate beside the
/// figure), [slim] the plate only, [stacked] the plate over a tall figure.
enum _PanelMode { wide, slim, stacked }

/// The height of the hero's slim plate on a boss floor: his name, his health
/// and the row of his effects (statuses, stacks, a shield) in full, under a
/// straight bottom edge (the user: "just need the bottom bar of the player
/// panel to be fully horizontal"). The boss's panel keeps its size: the board
/// grows by what the plate needs.
const double _heroPlateH = 112;

extension _TowerPanels on _FightScreenState {
  static const double _panelGap = 4;

  Widget _buildTowerPanels(
      Map<String, dynamic> items, Map<String, _FacePreview> previews) {
    // Art's painted scene of the band: the foes' panel shows its middle, the
    // hero's its floor (v1.1008).
    final plate =
        towerFightScene(FightPlateOverride.maybeOf(context)?.floor ?? 1);
    // A short phone has no room for the figures under the plates.
    // Under 700 px tall (320 x 640) the panels are slim, without the
    // fighters' figures, so the dice board keeps the die whole (2.10.432).
    final figures =
        !_shortPhone && MediaQuery.sizeOf(context).height >= towerTagsUnderH;
    // A tall phone gives the pictures more room, so the figures stand bigger.
    final tall = MediaQuery.sizeOf(context).height >= 740;
    // One fighter on a side stands beside its plate, whole, feet on the floor
    // line; several stand under theirs.
    final foeLone = _enemies.length == 1;
    final partyLone = _party.length == 1;
    // A tall phone's spare height goes to the two panels (the dice board keeps
    // the rest): up to about 120 px more, a little more to the foe's.
    final spare =
        figures ? towerPanelSpare(MediaQuery.sizeOf(context).height) : 0.0;
    // A phone under 700 px tall (320 x 640) gives the dice board its room:
    // the panels a little shorter, the odds tags where they were (QA #1731).
    final roomy = MediaQuery.sizeOf(context).height >= towerTagsUnderH;
    final foeH = (figures
            ? (foeLone
                // A lone foe on a tall phone: the spare board height goes
                // back to the scene (the zones round).
                ? (tall
                    ? 172.0
                    : roomy
                        ? 150.0
                        : 110.0)
                : (tall
                    ? (_enemies.length >= 3 ? 166.0 : 184.0)
                    // Two foes' plates grow with the text size (on a phone under
                    // 400 px wide they get the line of 454 instead, below).
                    : 128.0 *
                        (_enemies.length == 2 &&
                                MediaQuery.sizeOf(context).width >=
                                    towerTwoFoesNarrowW
                            ? min(
                                MediaQuery.textScalerOf(context).scale(1), 1.3)
                            : 1.0)))
            // Slim: room for the foe's name row and its intent chips (a slim
            // panel between 620 and 700 px tall, 2.10.432).
            // 320 px wide, French, 1.3x text: the plates of three foes (name
            // on two lines, marks, bar, the blow's tile) need their height.
            : (_enemies.length >= 3
                ? 139.0 * min(MediaQuery.textScalerOf(context).scale(1), 1.3)
                : (_shortPhone ? 84.0 : 96.0))) +
        // Two foes on a narrow phone: their plates show the plain name with
        // the marks on a line under it (#1766).
        (_enemies.length == 2 &&
                MediaQuery.sizeOf(context).width < towerTwoFoesNarrowW
            ? 24.0
            : 0.0) +
        spare * 0.55;
    // The odds tags go under the hero's plate, not over it (QA #1731): the
    // panel is a tag's height taller for them.
    final partyH = (figures
            ? (partyLone
                ? (tall
                    ? 166.0
                    : roomy
                        ? 150.0
                        : 108.0)
                : (tall ? 192.0 : 132.0))
            // Slim: the hero's card whole, its armour row too (2.10.432).
            // (and a hand more under 700 px, where the armour box and the
            // flame must not meet the frame)
            : 92.0) +
        spare * 0.45;
    final figureH = (tall ? 84.0 : 56.0) + spare * 0.3;
    // The figure the picked die is aimed at (a foe it strikes, a hero it
    // heals or guards) and the heroes a blow is on its way to.
    final aimedFigure = _towerAimedFigure();
    final hitAllies = _towerHitAllies(items);
    // The layout of the two panels (null: today's, foe above and "You" under).
    // The fight's own layout: a rival's two panels side by side (one foe), a
    // boss's tall panel, an Elite's small step; a forced one wins (pictures,
    // tests).
    final layout = towerPanelLayout.value ??
        (widget.rival && _enemies.length == 1
            ? TowerPanelLayout.rival
            : _enemies.any((e) => isBossEnemy(e.enemyId, e.data))
                ? TowerPanelLayout.boss
                : _isElite
                    ? TowerPanelLayout.elite
                    : TowerPanelLayout.ordinary);
    final total = foeH + _panelGap + partyH;
    Widget panel(
      double height,
      bool foes,
      List<Widget> cards, {
      _PanelMode mode = _PanelMode.wide,
      double figScale = 1,
      double figBottom = 22,
      bool mirror = false,
      double plateInset = 0,
      bool insetAtGutterRight = false,
      double plateRight = 0,
      bool showPips = true,
      bool straightBottom = false,
      Widget? overlay,
      List<Offset> Function(double w, double h)? shape,
    }) =>
        LayoutBuilder(builder: (context, box) {
          final w = box.maxWidth;
          // Slanted edges: the foes' panel rises to the right, the party's
          // falls, so the two read as one cut picture.
          final pts = shape?.call(w, height) ??
              (foes
                  ? [
                      const Offset(6, 14),
                      Offset(w - 6, 6),
                      Offset(w - 6, height - 6),
                      Offset(6, height - 6),
                    ]
                  : [
                      const Offset(6, 6),
                      Offset(w - 6, 6),
                      Offset(w - 6, height - 6),
                      Offset(6, straightBottom ? height - 6 : height - 14),
                    ]);
          final wide = mode == _PanelMode.wide;
          final stacked = mode == _PanelMode.stacked;
          final showFigure = figures && mode != _PanelMode.slim;
          // One hero on a wide panel: the odds tags sit right under the plate
          // (in its column), so a tall plate never covers them.
          final pipsUnder = towerOddsOnPlate &&
              roomy &&
              figures &&
              !foes &&
              _party.isNotEmpty &&
              showPips &&
              wide &&
              cards.length == 1;
          Widget figure = FightFigures(
            scene: true,
            allies: foes ? const [] : [for (final m in _party) _headIdFor(m)],
            foes: foes ? [for (final e in _enemies) e.enemyId] : const [],
            height: figureH * figScale,
            allyKeys: foes ? null : [for (final m in _party) _figureKey(m.id)],
            foeKeys:
                foes ? [for (final e in _enemies) _figureKey(e.key)] : null,
            aimedAlly: aimedFigure != null && !aimedFigure.foe && !foes
                ? aimedFigure.index
                : null,
            aimedFoe: aimedFigure != null && aimedFigure.foe && foes
                ? aimedFigure.index
                : null,
            hitAllies: foes ? const {} : hitAllies,
            onTap: aimedFigure == null ? null : _towerTapFigure,
            dragging: _draggingDie != null,
            felled: foes
                ? {
                    for (var i = 0; i < _enemies.length; i++)
                      if (_felledBosses.contains(_enemies[i].key)) i,
                  }
                : const {},
            canDrop: _towerCanDrop,
            onDrop: _towerDrop,
          );
          if (mirror) {
            figure = Transform.flip(flipX: true, child: figure);
          }
          // The snow falls between the plate and the figures: the scope's
          // overlay hands its flakes to the panels (SnowFlakesHandOff).
          final snow = inkSnowFieldOf(context);
          return SnowFlakesHandOff(
            child: PanelFxShake(
              foe: foes,
              child: InkSlantPanel(
                key: foes
                    ? PanelFxKeys.of(context).foe
                    : PanelFxKeys.of(context).party,
                size: Size(w, height),
                points: pts,
                knockOn: panelFx,
                knockWhen: () => panelFx.hitOn(foes),
                child: Stack(fit: StackFit.expand, children: [
                  Image.asset(plate,
                      fit: BoxFit.cover,
                      alignment: foes
                          ? const Alignment(0, 0.25)
                          : Alignment.bottomCenter,
                      filterQuality: FilterQuality.none,
                      errorBuilder: (c, e, s) =>
                          const ColoredBox(color: inkDeep)),
                  if (snow != null)
                    Positioned.fill(
                        child:
                            SnowFlakesLayer(field: snow, salt: foes ? 1 : 2)),
                  if (overlay != null) overlay,
                  if (figures && foes)
                    Positioned(
                      right: 14,
                      bottom: 14,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        for (final e in _enemies)
                          if (e.isAlive)
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: _towerEye(e),
                            ),
                      ]),
                    ),
                  // Under 700 px tall the tags are not drawn at the panel's
                  // foot, where a tall plate half covers them: they are in
                  // the plate's sheet (2.10.432).
                  if (roomy &&
                      figures &&
                      !foes &&
                      _party.isNotEmpty &&
                      showPips &&
                      !pipsUnder)
                    Positioned(
                      left: 96,
                      // Off the slanted gutter when the player stands left.
                      right: 14 + (insetAtGutterRight ? plateInset : 0),
                      bottom: 14,
                      child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: _towerOddsPips()),
                    ),
                  if (showFigure)
                    Positioned(
                      // A lone fighter: a box 176 wide holds its half (84) at the
                      // panel's edge; several share the whole width.
                      left: stacked || !(cards.length == 1 && foes) ? 8 : null,
                      right:
                          stacked || !(cards.length == 1 && !foes) ? 8 : null,
                      width:
                          cards.length == 1 && !stacked ? 176 * figScale : null,
                      bottom: figBottom,
                      child: IgnorePointer(
                        ignoring: aimedFigure == null,
                        child: stacked ? Center(child: figure) : figure,
                      ),
                    ),
                  Positioned(
                    // One fighter's plate leaves its picture room to stand
                    // beside it (the hero left, a lone foe right), as in the
                    // approved A.
                    // [plateInset] keeps a plate off the slanted gutter: on the
                    // party's side by default, on the left panel's right edge
                    // and the right panel's left edge in the rival layout.
                    left: 12 +
                        (insetAtGutterRight
                            ? (foes ? plateInset : 0)
                            : (!foes ? plateInset : 0)) +
                        (wide && !foes && figures && cards.length == 1
                            ? 96
                            : 0),
                    right: 12 +
                        plateRight +
                        (insetAtGutterRight
                            ? (!foes ? plateInset : 0)
                            : (foes ? plateInset : 0)) +
                        (wide && foes && figures && cards.length == 1 ? 96 : 0),
                    top: foes ? 18 : 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < cards.length; i++) ...[
                              if (i > 0) const SizedBox(width: 6),
                              Expanded(child: cards[i]),
                            ],
                          ],
                        ),
                        if (pipsUnder)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: _towerOddsPips()),
                          ),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          );
        });

    // A fighter with no sprite is anchored on its card (figure_anchors.dart).
    for (final e in _enemies) {
      FigureAnchors.setCard(_figureKey(e.key), _enemyCardKey(e.key));
    }
    for (final m in _party) {
      FigureAnchors.setCard(_figureKey(m.id), _memberCardKey(m.id));
    }
    // The boss scene (a lone boss with its art, the hero's back view, room for
    // figures) draws the beaten boss's ribbon over its figure.
    _bossSceneOn = layout == TowerPanelLayout.boss &&
        _enemies.length == 1 &&
        bossSouthAsset(_enemies.first.enemyId) != null &&
        heroNorthAsset(heroWalkOf(context)) != null &&
        figures;
    final foeCards = [
      for (final e in _enemies)
        KeyedSubtree(
          key: _enemyCardKey(e.key),
          // The practice coach points at the first foe's panel ('fight.foe').
          child: TutorialTarget(
            id: identical(e, _enemies.first) ? 'fight.foe' : 'fight.foe.more',
            child: VfxRecoil(
              controller: _vfx,
              anchor: _enemyCardKey(e.key),
              flash: false,
              child: _buildEnemySlot(e, previews),
            ),
          ),
        ),
    ];
    final partyCards = [
      for (final m in _party)
        KeyedSubtree(
          key: _memberCardKey(m.id),
          child: VfxRecoil(
            controller: _vfx,
            anchor: _memberCardKey(m.id),
            child: m.isPlayer
                ? TowerVicaTarget(
                    id: 'plate', child: _buildPartySlot(m, items, previews))
                : _buildPartySlot(m, items, previews),
          ),
        ),
    ];
    switch (layout) {
      case TowerPanelLayout.ordinary:
        break;
      case TowerPanelLayout.elite:
        // A small step: the foe's panel a fifth taller.
        final fh = foeH * 1.2;
        return Column(children: [
          SizedBox(
              height: fh, child: panel(fh, true, foeCards, figScale: 1.15)),
          const SizedBox(height: _panelGap),
          // The hero's panel keeps its height (its odds tags under the
          // plate, 2.10.432): the foe's fifth is added, not taken from it.
          SizedBox(height: partyH, child: panel(partyH, false, partyCards)),
        ]);
      case TowerPanelLayout.boss:
        // The boss scene: the boss facing the viewer in its tall panel, the hero
        // from behind in the strip under it, offset to the right so he never
        // covers the boss, his head and shoulders over the seam.
        final bossFrame = _enemies.length == 1
            ? bossSouthAsset(_enemies.first.enemyId)
            : null;
        final heroFrame = heroNorthAsset(heroWalkOf(context));
        if (bossFrame != null && heroFrame != null && figures) {
          // The boss's panel is what it was (a 70 px strip under it); the
          // hero's plate takes what it needs on top.
          const stripH = _heroPlateH;
          final bh = total - 70.0 - _panelGap;
          panelFx.loneFoeX = 0.5;
          return SizedBox(
            height: bh + _panelGap + stripH,
            child: Stack(clipBehavior: Clip.none, children: [
              Column(children: [
                SizedBox(
                    height: bh,
                    child: panel(bh, true, foeCards, mode: _PanelMode.slim)),
                const SizedBox(height: _panelGap),
                SizedBox(
                    height: stripH,
                    child: LayoutBuilder(
                        builder: (context, box) =>
                            panel(stripH, false, partyCards,
                                mode: _PanelMode.slim,
                                // The odds (Crit, Block...) are drawn over
                                // the hero, below: he must not hide one.
                                showPips: false,
                                straightBottom: true,
                                plateRight: box.maxWidth * 0.3))),
              ]),
              // The boss stands over its panel's header strip (name, health
              // bar), to the right of the bar's numbers, so his head is seen
              // (the user's "the boss should be over the health bar").
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: bh,
                child: PanelFxShake(
                  foe: true,
                  child: Align(
                    alignment: const Alignment(0.42, 1),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: FigureAnchorMark(
                        figure: _enemies.isEmpty
                            ? null
                            : _figureKey(_enemies.first.key),
                        ally: false,
                        child: BossAnimFigure(
                            key: const Key('boss_scene_foe'),
                            asset: bossFrame,
                            enemyId: _enemies.first.enemyId,
                            attacking: _foeActing == _enemies.first.key,
                            felled: _felledBosses.contains(_enemies.first.key),
                            // Under the nameplate: its name and health bar
                            // (about 46 px at the top of the panel) stay clear.
                            height: bh - 56),
                      ),
                    ),
                  ),
                ),
              ),
              // The beaten boss's ribbon, over its figure.
              if (_felledBosses.contains(_enemies.first.key))
                Positioned(
                  left: 0,
                  right: 0,
                  top: 14,
                  child: IgnorePointer(
                    child: Center(
                      child: BossRibbon(
                          word: tr(ref, 'boss_beaten'), delay: Motion.slow * 2),
                    ),
                  ),
                ),
              // The hero, over the seam (outside the panels' clip).
              Positioned(
                left: 0,
                right: 0,
                bottom: 6,
                child: PanelFxShake(
                  foe: false,
                  child: Align(
                    alignment: const Alignment(0.62, 0),
                    child: FigureAnchorMark(
                      figure: _party.isEmpty
                          ? null
                          : _figureKey(_party
                              .firstWhere((m) => m.isPlayer,
                                  orElse: () => _party[0])
                              .id),
                      ally: true,
                      child: BossSceneFigure(
                          key: const Key('boss_scene_hero'),
                          asset: heroFrame,
                          height: 92),
                    ),
                  ),
                ),
              ),
              // The odds of the strip, over the hero.
              Positioned(
                left: 0,
                right: 14,
                bottom: 9,
                child: LayoutBuilder(
                  builder: (context, box) => Padding(
                    padding: EdgeInsets.only(left: box.maxWidth * 0.3),
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: _towerOddsPips()),
                  ),
                ),
              ),
            ]),
          );
        }
        panelFx.loneFoeX = 0.74;
        // The foe's panel one and a half times taller, "You" slim under it.
        final fh = foeH * 1.5;
        final ph = max(total - fh - _panelGap, _heroPlateH);
        return Column(children: [
          SizedBox(height: fh, child: panel(fh, true, foeCards, figScale: 1.5)),
          const SizedBox(height: _panelGap),
          SizedBox(
              height: ph,
              child: panel(ph, false, partyCards,
                  mode: _PanelMode.slim, straightBottom: true)),
        ]);
      case TowerPanelLayout.rival:
        // Two tall panels side by side, facing each other, a slanted gutter:
        // the player on the left, the rival on the right (the user's ask, 6
        // December). Each figure stands as drawn (the hero faces right, the
        // foe left), so no mirroring.
        const slant = 16.0;
        List<Offset> left(double w, double h) => [
              const Offset(6, 6),
              Offset(w - 6, 6),
              Offset(w - 6 - slant, h - 6),
              Offset(6, h - 6),
            ];
        List<Offset> right(double w, double h) => [
              const Offset(6 + slant, 6),
              Offset(w - 6, 6),
              Offset(w - 6, h - 6),
              Offset(6, h - 6),
            ];
        return FightNameWrap(
          child: SizedBox(
            height: total,
            child: Row(children: [
              Expanded(
                child: panel(total, false, partyCards,
                    mode: _PanelMode.stacked,
                    figScale: 2.3,
                    figBottom: 12,
                    plateInset: slant + 6,
                    insetAtGutterRight: true,
                    shape: left),
              ),
              Expanded(
                child: panel(total, true, foeCards,
                    mode: _PanelMode.stacked,
                    figScale: 2.3,
                    figBottom: 12,
                    plateInset: slant + 6,
                    insetAtGutterRight: true,
                    shape: right),
              ),
            ]),
          ),
        );
    }

    return Column(children: [
      // A lone foe fills its panel, and a lone hero stands tall in its own.
      SizedBox(
          height: foeH,
          child: panel(foeH, true, foeCards,
              figScale:
                  foeLone && figures ? max(1.0, foeH * 1.0 / figureH) : 1.0)),
      const SizedBox(height: _panelGap),
      SizedBox(
          height: partyH,
          child: panel(partyH, false, partyCards,
              figScale: partyLone && figures
                  ? max(1.0, partyH * 0.8 / figureH)
                  : 1.0)),
    ]);
  }

  /// The eye of a foe's telegraph tier (what the party reads of its blow).
  Widget _towerEye(_EnemyMember foe) {
    final tier = _effectiveTierFor(foe);
    return InkEyeMark(tier,
        key: Key('tower_eye_${foe.key}'),
        tip: tr(ref, 'fight_eye_${tier.name}'));
  }

  /// The hero's odds as three small plates: dodge, crit, block (a calling with
  /// no block shows two).
  Widget _towerOddsPips() {
    final hero = _party.firstWhere((m) => m.isPlayer, orElse: () => _party[0]);
    final odds = heroCombatOdds(hero);
    Widget pip(String key, double value) => InkOddsPip(
          key: Key('tower_odds_$key'),
          label: tr(ref, 'fight_odds_$key'),
          percent: value.round(),
          tip: tr(ref, 'fight_odds_${key}_tip')
              .replaceAll('{n}', '${value.round()}'),
        );
    // The odds plates arrive with the third fight (the discovery).
    if (!towerOddsOnPlate || !towerShows(ref, 'odds')) {
      return const SizedBox.shrink();
    }
    return TowerVicaTarget(
        id: 'odds',
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          pip('dodge', odds.dodge),
          const SizedBox(width: 3),
          pip('crit', odds.crit),
          if (odds.block > 0) ...[
            const SizedBox(width: 3),
            pip('block', odds.block),
          ],
        ]));
  }

  /// The key of the figure of the fighter [id] (a party member's id, a foe's
  /// key): where the aim line ends and where the targeting marks stand.
  GlobalKey _figureKey(String id) =>
      _cardKeys.putIfAbsent('figure:$id', GlobalKey.new);

  /// The figure the picked die is aimed at: the foe it strikes, the hero it
  /// heals, or (a guard, a ward) its own hero. Null with no die picked, or
  /// while the dice fly.
  ({bool foe, int index})? _towerAimedFigure() {
    final id = _dieLocks.selected;
    if (id == null || _rolling || !_awaitingDecision || _over) return null;
    final actor = _memberById(id);
    if (actor == null || _currentFaces[id] == null || _isDieLocked(id)) {
      return null;
    }
    if (_strikerIds().contains(id)) {
      final target = _strikeTargetFor(actor);
      if (target != null) {
        final i = _enemies.indexWhere((e) => e.key == target.key);
        if (i >= 0) return (foe: true, index: i);
      }
    }
    final heals = _healAimable(id);
    final who = heals ? _healTargetFor(actor) : actor;
    final i = _party.indexWhere((m) => m.id == who.id);
    return i < 0 ? null : (foe: false, index: i);
  }

  /// The blows the party reads at some tier: each living foe that will strike
  /// a hero standing, with that hero and how much of the blow is read.
  List<({_EnemyMember foe, _PartyMember hero, TelegraphTier tier})>
      _towerThreats() {
    if (_over || _rolling || !_awaitingDecision) return const [];
    return [
      for (final e in _enemies)
        if (e.isAlive && !e.staggered && e.pendingMove != null)
          if (_memberById(e.pendingMove!.targetId) case final hero?)
            if (!hero.isKnockedOut &&
                _effectiveTierFor(e) != TelegraphTier.none)
              (foe: e, hero: hero, tier: _effectiveTierFor(e)),
    ];
  }

  /// The heroes a blow the party reads is on its way to (tinted red).
  Set<int> _towerHitAllies(Map<String, dynamic> items) => {
        for (final t in _towerThreats())
          if (_party.indexWhere((m) => m.id == t.hero.id) case final i
              when i >= 0)
            i,
      };

  /// Whether the die being dragged may be dropped on a figure: a striking die
  /// on a living foe, a healing die on a hero.
  bool _towerCanDrop(bool foe, int index) {
    final id = _draggingDie;
    final actor = id == null ? null : _memberById(id);
    if (actor == null || _foesBusy) return false;
    if (foe) {
      return index < _enemies.length &&
          _enemies[index].isAlive &&
          _strikerIds().contains(id);
    }
    return index < _party.length && _healAimable(id);
  }

  /// A die dropped on a figure aims it there.
  void _towerDrop(bool foe, int index, String dieId) =>
      _towerAim(dieId, foe, index);

  /// A tap on a figure with a die picked: the same as a tap on its card.
  void _towerTapFigure(bool foe, int index) {
    final id = _dieLocks.selected;
    if (id != null) _towerAim(id, foe, index);
  }

  void _towerAim(String id, bool foe, int index) {
    final picked = _memberById(id);
    if (picked == null || _foesBusy) return;
    _update(() {
      _draggingDie = null;
      if (foe) {
        if (index >= _enemies.length) return;
        final enemy = _enemies[index];
        if (_enemies.length > 1 &&
            enemy.isAlive &&
            _strikerIds().contains(picked.id) &&
            (picked.isPlayer || !_companionsAutoAim) &&
            _selectedTargets.containsKey(picked.id)) {
          _selectedTargets[picked.id] = enemy.key;
          _selectedActorId = picked.id;
          _autoAssignTargets();
        }
      } else if (index < _party.length && _healAimable(id)) {
        _setHealTarget(id, _party[index].id);
      }
    });
  }

  /// The kept dice in one strip under the board, in the Tower's ink (the
  /// user: "the die stored instead of the faces"): "Kept 0/1" and "No die
  /// kept", or the die kept with the face it holds. A double tap puts it back
  /// while it can be; a long press on it (or on the die on the board) opens
  /// its faces ([_showFaceSheet]).
  /// [hint]: on a short board (under 700 px tall) the board's hint, said here
  /// in place of "No die kept" so it never lies over the die (2.10.432).
  /// The Kept strip no longer says the board's hint (zones): the hint is
  /// said once, on the board.
  bool _towerHintInStrip(List<_PartyMember> acting) => false;

  Widget _buildTowerKeptStrip(List<_PartyMember> acting, {String? hint}) {
    final kept = [
      for (final a in acting)
        if (_lockedActorIds.contains(a.id)) a,
    ];
    final any = kept.isNotEmpty;
    // The strip appears with the first die kept (the discovery).
    if (any) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(towerDiscoveryProvider.notifier).reach('kept');
        }
      });
    }
    if (!towerShows(ref, 'kept')) return const SizedBox.shrink();
    // One die: it stays on the board under its gold ring; no strip.
    if (acting.length == 1) return const SizedBox.shrink();
    // ZONES (picture): no strip while nothing is kept and no face tip speaks.
    if (!any && !(_faceTipBox() != null && _faceTip != null)) {
      return const SizedBox.shrink();
    }
    const label = TextStyle(
        fontFamily: InkFonts.display,
        fontSize: 11,
        height: 1.15,
        color: inkPaper);
    return TowerVicaTarget(
        id: 'kept',
        child: Container(
          key: const Key('tower_kept_strip'),
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.fromLTRB(10, 3, 10, 3),
          // Slimmer on a phone under 700 px tall: the die keeps its room.
          constraints: BoxConstraints(
              minHeight: MediaQuery.sizeOf(context).height < towerTagsUnderH
                  ? 36
                  : 40),
          decoration: BoxDecoration(
            color: inkDark,
            border:
                Border.all(color: any ? inkGold : inkIron, width: any ? 2 : 1),
          ),
          child: Row(children: [
            Text(
                '${tr(ref, 'dice_kept_label')}\n${kept.length}/${acting.length}',
                style: label),
            const SizedBox(width: 12),
            if (!any &&
                _towerTipInStrip &&
                _faceTipBox() != null &&
                _faceTip != null)
              Expanded(
                child: TowerVicaTarget(
                  id: 'facetip',
                  child: Text(_faceTip!,
                      key: const Key('fight_face_tip'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontFamily: InkFonts.prose,
                          fontSize: 12,
                          color: inkGold)),
                ),
              )
            else if (!any && hint != null && hint.isNotEmpty)
              Expanded(
                child: Text(hint,
                    key: const Key('tower_kept_hint'),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontFamily: InkFonts.prose,
                        fontSize: 11.5,
                        height: 1.2,
                        color: inkPaper)),
              )
            else if (!any)
              Expanded(
                child: Text(tr(ref, 'dice_kept_none'),
                    style: const TextStyle(
                        fontFamily: InkFonts.prose,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: inkGrey)),
              )
            else ...[
              for (final actor in kept) _keptDie(actor),
              Expanded(
                child: Text(
                    [
                      for (final actor in kept)
                        if (_currentFaces[actor.id] case final f?)
                          '${f.faceName.isEmpty ? f.type : f.faceName} ${f.value}',
                    ].join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontFamily: InkFonts.prose,
                        fontSize: 12,
                        color: inkPaper)),
              ),
            ],
          ]),
        ));
  }

  /// The hero's sheet, one tap on its plate (the Tower's lighter nameplates
  /// keep only the name and a thin bar): the health in numbers, the armour
  /// and the damage, and the status marks with their own popins.
  Future<void> _showTowerHeroSheet(
      _PartyMember member, int armor, int damage, List<Widget> icons) {
    final theme = Theme.of(context);
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: inkBlack,
      shape: const RoundedRectangleBorder(),
      builder: (sheet) => Theme(
        data: theme,
        child: TowerPanelStyle(
          child: SafeArea(
            child: SingleChildScrollView(
              key: Key('tower_hero_sheet_${member.id}'),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member.displayName,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(color: inkPaper)),
                  const SizedBox(height: 10),
                  Text('${member.currentHealth} / ${member.maxHealth}',
                      key: const Key('tower_hero_sheet_hp'),
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(color: inkPaper)),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.shield_outlined,
                        size: IconSize.s16, color: inkPaper),
                    Text(' $armor   ',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(color: inkPaper)),
                    const Icon(Icons.bolt, size: IconSize.s16, color: inkRed),
                    Text(' $damage',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(color: inkPaper)),
                  ]),
                  const SizedBox(height: 10),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    for (final (k, v) in [
                      ('dodge', heroCombatOdds(member).dodge),
                      ('crit', heroCombatOdds(member).crit),
                      if (heroCombatOdds(member).block > 0)
                        ('block', heroCombatOdds(member).block),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: InkOddsPip(
                            key: Key('tower_odds_$k'),
                            label: tr(ref, 'fight_odds_$k'),
                            percent: v.round(),
                            tip: tr(ref, 'fight_odds_${k}_tip')
                                .replaceAll('{n}', '${v.round()}')),
                      ),
                  ]),
                  if (icons.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(spacing: 4, runSpacing: 4, children: icons),
                  ],
                  // Every mark the panel shows, said once (v2.10.311).
                  FightMarkLegend(
                    title: tr(ref, 'mark_legend_title'),
                    rows: [
                      (
                        mark: const FightBracketMark(),
                        text: tr(ref, 'mark_aim_brackets')
                      ),
                      (
                        mark: const Icon(Icons.shield_outlined,
                            size: IconSize.s24, color: inkPaper),
                        text: tr(
                            ref,
                            _armourMeterOn
                                ? 'armour_meter_tip'
                                : 'armour_flat_tip')
                      ),
                      (
                        mark: const Icon(Icons.trending_up,
                            size: IconSize.s24, color: inkPaper),
                        text: tr(ref, 'momentum_tip')
                      ),
                      (
                        mark: const Icon(Icons.flag_outlined,
                            size: IconSize.s24, color: inkPaper),
                        text: tr(ref, 'round_tip')
                            .replaceAll('{n}', '$tideStartRound')
                      ),
                      (
                        mark: const Icon(Icons.more_horiz,
                            size: IconSize.s24, color: inkPaper),
                        text: tr(ref, 'mark_top_row')
                      ),
                      (
                        mark: const Text('-5',
                            style: TextStyle(
                                fontFamily: InkFonts.display,
                                fontSize: 15,
                                color: inkRed)),
                        text: tr(ref, 'mark_damage_popup')
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How much taller the Tower fight's two panels stand on a screen
/// [screenHeight] tall: nothing under 780 px, then 0.6 px for every px of
/// height above, up to 120 px (a 980 px screen). The dice board keeps the rest.
/// From this height the odds tags sit under the hero's plate (the panel a
/// tag taller); under it the panels are slim and the dice board short (the
/// face tip's words and the hint go in the Kept strip, not over the die).
const double towerTagsUnderH = 620;

/// Under this height the Tower's fight has one header row: the foe's name and
/// the floor on the left, the icon tiles beside them, the way a short phone
/// keeps about 100 px for the fight (P3b, 2.10.457).
const double towerCompactHeaderH = 10000;

/// ZONES (picture): the odds leave the plates for the hero's sheet.
const bool towerOddsOnPlate = false;

double towerPanelSpare(double screenHeight) =>
    (screenHeight - 700).clamp(0.0, 200.0) * 0.9;

/// Vica's dock in the Tower fight (tower_vica.dart): shown only while
/// nothing moves (no dice in the air, no foe's turn, no fast round), and the
/// face tip's first time is hers to present.
extension _TowerVica on _FightScreenState {
  void _noteOddsUp() {
    if (!towerDiscoveryOn || widget.modifiers.towerFloor < 3 || !_started) {
      return;
    }
    final d = ref.read(towerDiscoveryProvider);
    if (!d.loaded ||
        d.unlocked.contains('oddsup_dodge') ||
        d.unlocked.contains('oddsup_crit')) {
      return;
    }
    final hero = _party.where((m) => m.isPlayer);
    if (hero.isEmpty) return;
    final odds = heroCombatOdds(hero.first);
    if (odds.dodge <= towerOddsBase && odds.crit <= towerOddsBase) return;
    final dodge = odds.dodge >= odds.crit;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final n = ref.read(towerDiscoveryProvider.notifier);
      n.reach(dodge ? 'oddsup_dodge' : 'oddsup_crit');
      n.reach(dodge ? 'oddsup_crit' : 'oddsup_dodge', tell: false);
    });
  }

  Widget _buildTowerVica() {
    final tipUp = _faceTip != null &&
        _dieLocks.selected == _faceTipDie &&
        !_rolling &&
        _awaitingDecision;
    if (tipUp) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(towerDiscoveryProvider.notifier).reach('facetip');
      });
    }
    _noteOddsUp();
    return TowerVicaDock(
        tipUp: tipUp,
        calm: _started && !_rolling && !_over && _foeActing == null);
  }
}

/// The odds' base (the screenshot's 5%): Vica says one line, once, the first
/// time Dodge or Crit is above it, never before floor 3 (depth 3 in the
/// Descent); the higher of the two if both are.
const double towerOddsBase = 5;

/// Under this width, two foes' slim panel is a line taller (#1766).
const double towerTwoFoesNarrowW = 400;
