part of '../fight_screen.dart';

/// The colossus fights (the user's layout, 23-24 Dec 2026): a giant that fills
/// the whole screen, a small hero on its ledge, one thin line each, and the
/// dark strip under the ledge for the die. Look only: the rules, the numbers,
/// the dice and the foes' turns are the fight's own (this page calls the same
/// handlers as the bottom bar).
enum _Colossus { titan, statue, hollow }

/// The sky above a colossus plate (360 x 640 dp, never stretched) on a screen
/// [height] dp tall: two fifths of the spare height, at most 100 dp.
double _colossusSkyH(double height) => min(max(0.0, height - 640) * .4, 100.0);

/// The colossus of [enemyId] (Tower floors 20 and 30, Descent depth 18), or null.
_Colossus? _colossusOf(String enemyId) => switch (enemyId) {
      'descent_waking_finger' => _Colossus.titan,
      'claimant_morrow' => _Colossus.statue,
      'void_sovereign' => _Colossus.hollow,
      _ => null,
    };

/// Which colossus page a fight uses, by name ('titan', 'statue', 'hollow'), or
/// null: only a Tower or Descent fight ([tower]: the Tower's modifiers, the
/// Descent's too) against one of the three giants alone. The story has foes
/// of the same ids (claimant_morrow, void_sovereign) and keeps its page.
String? colossusPageOf(String enemyId,
    {required bool tower, required int foes}) {
  if (!tower || foes != 1) return null;
  return _colossusOf(enemyId)?.name;
}

extension _FightColossus on _FightScreenState {
  _Colossus? get _colossus {
    final name = colossusPageOf(_enemies.isEmpty ? '' : _enemies.first.enemyId,
        tower: widget.modifiers.tower, foes: _enemies.length);
    return name == null ? null : _Colossus.values.byName(name);
  }

  Widget _buildColossusBattle(
    Map<String, dynamic> dice,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    PlayerSession session,
  ) {
    final kind = _colossus!;
    // A blow on a giant: the effects play at about twice their size.
    _vfx.powerScale = 2.2;
    final acting = _actingParty;
    final foe = _enemies.first;
    final hero = _party.firstWhere((m) => m.isPlayer, orElse: () => _party[0]);
    final plan = _shownPlan(skills, items, ref.watch(appLanguageProvider));
    final preview = plan.previews[hero.id];
    final canLock = _awaitingDecision && !_rolling && _rollCount < _rollCap;
    final anyDie = acting.any((m) =>
        m.equippedDiceId != null &&
        (((dice[m.equippedDiceId] as Map<String, dynamic>?)?['faces'] as List?)
                ?.isNotEmpty ??
            false));
    final rollsLeft = max(0, _rollCap - _rollCount);
    final allLocked = acting.isNotEmpty &&
        acting.every((a) => _lockedActorIds.contains(a.id));
    final heroBlow =
        _awaitingDecision && !_rolling && preview != null ? preview.shown : 0;
    final box = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final foeFrac =
        foe.maxHealth <= 0 ? 0.0 : foe.currentHealth / foe.maxHealth;
    final pale = foe.maxHealth <= 0
        ? 0.0
        : min(heroBlow, foe.currentHealth) / foe.maxHealth;
    final heroFrac =
        hero.maxHealth <= 0 ? 0.0 : hero.currentHealth / hero.maxHealth;
    // The strip under the ledge: what the plate leaves (about 86 dp on a 640
    // screen), at least 150 where there is room.
    final tight = box.height < 700;
    final dieZone = tight
        ? max(80.0, box.height - (_colossusSkyH(box.height) + 554) - pad.bottom)
        : max(150.0, box.height * 0.22);

    Widget line(double w, double frac, {double pale = 0}) => SizedBox(
        width: w,
        height: 5,
        child: DecoratedBox(
          decoration: BoxDecoration(
              color: const Color(0xFF461014),
              border: Border.all(color: const Color(0xFF08080C), width: 1)),
          child: Stack(children: [
            Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                    widthFactor: frac.clamp(0.0, 1.0),
                    heightFactor: 1,
                    child: const ColoredBox(color: Color(0xFFCD2828)))),
            if (pale > 0)
              Positioned(
                  left: (frac - pale).clamp(0.0, 1.0) * (w - 2),
                  width: min(pale, frac) * (w - 2),
                  top: 0,
                  bottom: 0,
                  child: const ColoredBox(color: Color(0xFFE79090))),
          ]),
        ));

    TextStyle ts(double s, {Color c = const Color(0xFFECE4D0)}) => TextStyle(
            fontFamily: 'PixelifySans',
            fontSize: s,
            color: c,
            fontWeight: FontWeight.w600,
            shadows: const [
              Shadow(color: Color(0xFF0A0A0E), offset: Offset(1, 0)),
              Shadow(color: Color(0xFF0A0A0E), offset: Offset(-1, 0)),
              Shadow(color: Color(0xFF0A0A0E), offset: Offset(0, 1)),
              Shadow(color: Color(0xFF0A0A0E), offset: Offset(0, -1)),
            ]);

    Widget dot(Color c) => Container(
        width: 7,
        height: 7,
        margin: const EdgeInsets.only(right: 3),
        decoration: BoxDecoration(
            color: c,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF08080C), width: 1)));
    Widget dots(int blue, int orange) => Row(children: [
          for (var i = 0; i < blue; i++) dot(const Color(0xFF468CEB)),
          for (var i = 0; i < orange; i++) dot(const Color(0xFFEE8C28)),
        ]);
    final heroAfflictions = hero.statusEffects.length;
    final foeAfflictions = foe.statusEffects.length;
    final heroGuard = hero.block > 0 ? 1 : 0;

    // The next blow of the giant, one number: what its die shows (read at the
    // party's tier), else nothing.
    final nextBlow = _colossusNextBlow(foe);
    final windingUp = _foeWindingUp(foe);

    final battle = Stack(clipBehavior: Clip.hardEdge, children: [
      Positioned.fill(
          child: _ColossusScene(
              key: ValueKey('colossus_scene_$kind'),
              kind: kind,
              foeHealth: foe.currentHealth,
              striking: _foeActing == foe.key)),
      // The giant's anchor: effects and numbers land on its chest.
      Positioned(
          left: box.width * .30,
          top: pad.top + box.height * .34,
          width: box.width * .40,
          height: box.height * .14,
          child: FigureAnchorMark(
              figure: _figureKey(foe.key),
              ally: false,
              child: KeyedSubtree(
                  key: _enemyCardKey(foe.key),
                  child: const SizedBox.expand()))),
      // Its line: at the crown, right of the head, over the sky.
      Positioned(
          left: box.width * .56,
          top: pad.top + box.height * (kind == _Colossus.titan ? .105 : .085),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Semantics(
                  label:
                      '${foe.displayName} ${foe.currentHealth} / ${foe.maxHealth}',
                  child: line(box.width * .27, foeFrac, pale: pale)),
              const SizedBox(height: 3),
              dots(foeAfflictions > 0 ? 0 : 0, foeAfflictions),
            ]),
            const SizedBox(width: 5),
            // A wind-up (a blow being charged) shows an hourglass in orange and
            // the damage it will release; a plain blow, its mark.
            Semantics(
                label: windingUp
                    ? '${tr(ref, 'foe_windup_title')} ${foe.chargedBlow?.damage ?? ''}'
                    : null,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(windingUp ? Icons.hourglass_bottom : Icons.flare,
                      size: 14,
                      color: windingUp
                          ? const Color(0xFFEE8C28)
                          : const Color(0xFFECE4D0)),
                  Text(
                      ' ${windingUp ? (foe.chargedBlow?.damage ?? nextBlow ?? '?') : (nextBlow ?? '?')}',
                      style: ts(13,
                          c: windingUp
                              ? const Color(0xFFFFB36B)
                              : const Color(0xFFECE4D0))),
                ])),
          ])),
      // The hero: small, on the ledge at the left; one thin line over him.
      Positioned(
          left: 60,
          top: _colossusSkyH(box.height) + 554 - 96,
          child: GestureDetector(
              key: const Key('colossus_hero'),
              behavior: HitTestBehavior.opaque,
              onTap: () {
                final scaling = equipmentScalingBonusFor(
                  hero.equippedItemIds,
                  items,
                  strength: hero.strength,
                  dexterity: hero.dexterity,
                  constitution: hero.constitution,
                  intelligence: hero.intelligence,
                );
                _showTowerHeroSheet(
                    hero,
                    hero.armor +
                        equipmentBonusFor(
                            hero.equippedItemIds, items, 'armor') +
                        scaling.armorBonus,
                    hero.baseDamage +
                        equipmentBonusFor(
                            hero.equippedItemIds, items, 'attackDamage') +
                        scaling.damageBonus,
                    _partyEffectIcons(hero));
              },
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('${hero.currentHealth}', style: ts(12)),
                  const SizedBox(width: 4),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                            label:
                                '${hero.displayName} ${hero.currentHealth} / ${hero.maxHealth}',
                            child: line(52, heroFrac)),
                        const SizedBox(height: 3),
                        dots(heroGuard, heroAfflictions),
                      ]),
                ]),
                const SizedBox(height: 4),
                FigureAnchorMark(
                    figure: _figureKey(hero.id),
                    ally: true,
                    child: KeyedSubtree(
                        key: _memberCardKey(hero.id),
                        child: Image.asset(
                            'assets/visuals/colossus/hero_back.png',
                            width: 36,
                            height: 68,
                            fit: BoxFit.fill,
                            filterQuality: FilterQuality.none))),
              ]))),
      // The sky and the anomaly: one line of tags at the top left (an anomaly
      // changes the rules, so it is never silent); a tap explains each.
      if (_sky.effectKey != null || _anomalyChip() != null)
        Positioned(
            left: 8,
            top: pad.top + 4,
            right: 64,
            child: Material(
                type: MaterialType.transparency,
                child: Wrap(spacing: 6, runSpacing: 2, children: [
                  if (_sky.effectKey != null)
                    GestureDetector(
                        key: const Key('colossus_sky_tag'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => showImmersiveNotice(context,
                            icon: Icons.cloud_outlined,
                            message: _skyTip() ?? ''),
                        child: Text(tr(ref, 'weather_${_sky.kind.name}'),
                            style: ts(12, c: const Color(0xFFB6DCF2)))),
                  if (_anomalyChip() case final chip?) chip,
                ]))),
      // Allies stand beside the hero, each with its thin line.
      for (final (i, ally) in _party.where((m) => !m.isPlayer).indexed)
        Positioned(
            left: 60 + 52.0 * (i + 1),
            top: _colossusSkyH(box.height) + 554 - 96,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              line(
                  40,
                  ally.maxHealth <= 0
                      ? 0
                      : ally.currentHealth / ally.maxHealth),
              const SizedBox(height: 3),
              dots(0, ally.statusEffects.length),
              const SizedBox(height: 4),
              Opacity(
                  opacity: ally.isKnockedOut ? .35 : 1,
                  child: FigureAnchorMark(
                      figure: _figureKey(ally.id),
                      ally: true,
                      child: KeyedSubtree(
                          key: _memberCardKey(ally.id),
                          child: SizedBox(
                              width: 36,
                              height: 68,
                              child: FightFigures(
                                  allies: [_headIdFor(ally)],
                                  foes: const [],
                                  height: 68))))),
            ])),
      // Potions and the like: three small rings at the top left of the strip.
      Positioned(
          left: 8,
          bottom: pad.bottom + dieZone - (tight ? 4 : 38),
          child: Row(children: [
            if (session.potionCount > 0)
              _buildConsumableButton(
                  icon: Icons.local_drink,
                  count: session.potionCount,
                  tooltip: tr(ref, 'potion_button_prefix'),
                  enabled: !_rolling && !_foesBusy,
                  onTap: _usePotion),
            if (_party.first.statusEffects.isNotEmpty &&
                session.antidoteCount > 0) ...[
              const SizedBox(width: 4),
              _buildConsumableButton(
                  icon: Icons.healing,
                  count: session.antidoteCount,
                  tooltip: tr(ref, 'antidote_button_prefix'),
                  enabled: !_rolling && !_foesBusy,
                  onTap: _useAntidote),
            ],
          ])),
      // The calling's gauge and the spells, as small as they go (the fight's
      // own widgets, scaled down).
      Positioned(
          left: 6,
          right: 6,
          bottom: pad.bottom + 2,
          height: tight ? 30 : 40,
          child: Material(
              type: MaterialType.transparency,
              child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                      width: 340,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        ..._buildCoreBar(),
                        _buildManaRow(session, skills, items),
                      ]))))),
      // The dice zone: the dark strip under the ledge.
      Positioned(
          left: 0,
          right: 0,
          bottom: pad.bottom,
          height: dieZone,
          child: _buildColossusDice(acting, dice, skills, items, canLock,
              anyDie, rollsLeft, allLocked, preview, heroBlow, ts, tight)),
    ]);

    return PanelFxKeysScope(
        keys: _panelFxKeys,
        child: Stack(children: [
          Positioned.fill(child: battle),
          Positioned.fill(child: _buildAnomalyAtmosphere()),
          Positioned.fill(child: _buildWeatherOverlay()),
          Positioned.fill(
              child: IgnorePointer(
                  child: CombatVfxLayer(
                      controller: _vfx,
                      reducedMotion:
                          MediaQuery.of(context).disableAnimations))),
          Positioned.fill(child: EffectWords(controller: _words)),
          if (_foePhase)
            Positioned.fill(
                child: GestureDetector(
                    key: const Key('colossus_foe_tap'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _closeFoePhase)),
          if (_foeActing != null)
            Positioned.fill(
                child: GestureDetector(
                    key: const Key('foe_turn_skip'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _skipFoeBeat)),
          if (_towerTapSkips)
            Positioned.fill(
                child: GestureDetector(
                    key: const Key('tower_tap_skip'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _towerTap)),
          // _buildAnomalyToast(),
          if (_over && !_won && _settled) ..._buildTowerDeathMoment(),
        ]));
  }

  /// The giant's next blow, as one number (its die read at the party's tier).
  String? _colossusNextBlow(_EnemyMember foe) {
    final next = foe.nextMove;
    if (next == null) return null;
    final face = FoeDieFaceView.of(foeDieFaceOfMove(next.move),
        _effectiveTierFor(foe, read: widget.modifiers.foeDiceRead));
    final d = face.damage;
    return d == null || d <= 0 ? null : '$d';
  }

  Widget _buildColossusDice(
    List<_PartyMember> acting,
    Map<String, dynamic> dice,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    bool canLock,
    bool anyDie,
    int rollsLeft,
    bool allLocked,
    _FacePreview? preview,
    int heroBlow,
    TextStyle Function(double, {Color c}) ts,
    bool tight,
  ) {
    final rolled = _awaitingDecision || _rolling;
    // On a tight screen the dice row is scaled down into the 56 dp the plate
    // leaves above the calling's bar.
    Widget fit(Widget w) => tight
        ? SizedBox(
            height: 62,
            child: OverflowBox(
                alignment: Alignment.topCenter,
                maxHeight: 130,
                child: Transform.scale(
                    scale: .64, alignment: Alignment.topCenter, child: w)))
        : w;
    final players = acting;
    Widget circle(IconData ic, VoidCallback? onTap, Key key,
            {String? sub, required String label}) =>
        Semantics(
            button: true,
            enabled: onTap != null,
            label: label,
            excludeSemantics: true,
            child: Opacity(
                opacity: onTap == null ? .45 : 1,
                child: GestureDetector(
                    key: key,
                    behavior: HitTestBehavior.opaque,
                    onTap: onTap,
                    child: SizedBox(
                        width: 64,
                        height: 76,
                        child: Column(children: [
                          Container(
                              width: 48,
                              height: 48,
                              margin: const EdgeInsets.only(top: 6),
                              decoration: BoxDecoration(
                                  color: inkBlack,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: const Color(0xFFECE4D0),
                                      width: 2)),
                              child: Icon(ic,
                                  color: const Color(0xFFECE4D0), size: 26)),
                          if (sub != null) Text(sub, style: ts(12)),
                        ])))));
    final firstLockable = players.firstWhere(
        (a) => !_lockedActorIds.contains(a.id),
        orElse: () => players.first);
    return GestureDetector(
        key: const Key('colossus_dice_zone'),
        behavior: HitTestBehavior.translucent,
        // A swipe up throws the kept dice (Confirm); a second tap on the
        // glowing die does the same for those who cannot swipe.
        onVerticalDragEnd: (d) {
          if ((d.primaryVelocity ?? 0) < -250 &&
              _awaitingDecision &&
              !_rolling &&
              !_foesBusy &&
              _allTargetsPicked) {
            _confirmRoll(skills, items);
          }
        },
        child: Stack(
            alignment: tight ? const Alignment(0, -1) : Alignment.center,
            children: [
              if (!rolled)
                fit(Semantics(
                    button: true,
                    label: tr(ref, 'roll_dice_button'),
                    excludeSemantics: true,
                    child: GestureDetector(
                        key: const Key('colossus_roll'),
                        behavior: HitTestBehavior.opaque,
                        onTap: (!anyDie ||
                                _rolling ||
                                _settlingRound ||
                                _landing ||
                                _foePhase ||
                                _foeTurn)
                            ? null
                            : () => _rollDice(dice, skills, items),
                        child: Opacity(
                            opacity:
                                (_foePhase || _foeTurn || _foesBusy) ? .45 : 1,
                            child: _buildDieTile(players.first, dice, skills,
                                items, false, preview,
                                cube: 76, hideName: true))))),
              if (rolled)
                fit(Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  circle(
                      Icons.refresh,
                      (_rolling ||
                              _foePhase ||
                              _foeTurn ||
                              rollsLeft <= 0 ||
                              allLocked)
                          ? null
                          : () => _rollDice(dice, skills, items),
                      const Key('colossus_reroll'),
                      sub: '$rollsLeft',
                      label: '${tr(ref, 'reroll_button')} ($rollsLeft)'),
                  SizedBox(
                      width: players.length > 1
                          ? (tight ? 120 : 168)
                          : (tight ? 84 : 112),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (final a in players)
                              Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 2),
                                  child: _buildDieTile(
                                      a,
                                      dice,
                                      skills,
                                      items,
                                      canLock,
                                      _previewShown(skills, items,
                                          ref.read(appLanguageProvider))[a.id],
                                      cube: players.length > 1
                                          ? (tight ? 40 : 52)
                                          : (tight ? 56 : 76),
                                      hideName: true)),
                          ])),
                  if (players.length == 1)
                    circle(
                        Icons.check,
                        (!canLock || allLocked)
                            ? null
                            : () => _update(() {
                                  if (_dieLocks.selected != firstLockable.id) {
                                    _tapDie(firstLockable.id);
                                  }
                                  _tapDie(firstLockable.id);
                                }),
                        const Key('colossus_keep'),
                        label: tr(ref, 'dice_kept_label'))
                  else
                    const SizedBox(width: 64),
                ])),
              if (rolled && heroBlow > 0 && !_rolling && !tight)
                Positioned(
                    bottom: 46,
                    child: Text('${tr(ref, 'colossus_strike')} $heroBlow',
                        style: ts(14))),
            ]));
  }
}

/// The picture of a colossus: Art's layers at x2, the giant breathing, its
/// hand coming down when it strikes, a short recoil when it is hurt.
class _ColossusScene extends StatefulWidget {
  const _ColossusScene(
      {super.key,
      required this.kind,
      required this.foeHealth,
      required this.striking});

  final _Colossus kind;
  final int foeHealth;
  final bool striking;

  @override
  State<_ColossusScene> createState() => _ColossusSceneState();
}

class _ColossusSceneState extends State<_ColossusScene>
    with TickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3400))
    ..repeat(reverse: true);
  late final AnimationController _loop =
      AnimationController(vsync: this, duration: const Duration(seconds: 8))
        ..repeat();
  late final AnimationController _hand = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));
  late final AnimationController _hurt = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 260));

  @override
  void didUpdateWidget(_ColossusScene old) {
    super.didUpdateWidget(old);
    if (widget.striking && !old.striking) _hand.forward(from: 0);
    if (widget.foeHealth < old.foeHealth) _hurt.forward(from: 0);
  }

  @override
  void dispose() {
    _breath.dispose();
    _loop.dispose();
    _hand.dispose();
    _hurt.dispose();
    super.dispose();
  }

  static const _dir = 'assets/visuals/colossus/';

  Widget _layer(String name, {Offset shift = Offset.zero, double alpha = 1}) =>
      Positioned(
          left: shift.dx * 2,
          top: shift.dy * 2,
          width: 360,
          height: 640,
          child: Opacity(
              opacity: alpha,
              child: Image.asset('$_dir$name.png',
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                  gaplessPlayback: true)));

  /// The statue's sand: irregular grains falling from the break at the skull
  /// to the ledge, a small pile where they land (drawn in code: Art's strip
  /// read as a dashed line).
  Widget _sand(double t, bool still) => Positioned(
      left: 0,
      top: 0,
      width: 360,
      height: 640,
      child: IgnorePointer(
          child: CustomPaint(painter: _SandPainter(still ? .37 : t * 6))));

  /// A strip of four 180 x 320 frames (Art's `_4f` files), frame [i] shown.
  Widget _strip(String name, int i) => Positioned(
      left: 0,
      top: 0,
      width: 360,
      height: 640,
      child: ClipRect(
          child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: 1440,
              maxWidth: 1440,
              minHeight: 640,
              maxHeight: 640,
              child: Transform.translate(
                  offset: Offset(-360.0 * i, 0),
                  child: Image.asset('$_dir$name.png',
                      width: 1440,
                      height: 640,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.none,
                      gaplessPlayback: true)))));

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final titan = widget.kind == _Colossus.titan;
    final kind = widget.kind;
    final top = switch (kind) {
      _Colossus.titan => const Color(0xFFAFC2AF),
      _Colossus.statue => const Color(0xFF131023),
      _Colossus.hollow => const Color(0xFF485A67),
    };
    // The plate is 360 x 640 dp, never stretched: sky above it, the dark
    // ground below, the rest of the screen's height shared between them.
    final skyH = _colossusSkyH(size.height);
    final reduced = MediaQuery.of(context).disableAnimations;
    return AnimatedBuilder(
        animation: Listenable.merge([_breath, _loop, _hand, _hurt]),
        builder: (context, _) {
          final b = reduced ? 0.0 : _breath.value;
          final hk = reduced ? 0.0 : sin(_hand.value * pi);
          final recoil = reduced ? 0.0 : sin(_hurt.value * pi);
          // Frames of a running strip: about 6 fps over the 8 s loop.
          final frame = reduced ? 0 : (_loop.value * 48).floor() % 4;
          final turn = reduced ? 0.0 : sin(_loop.value * 2 * pi);
          return ColoredBox(
              color: const Color(0xFF0F0B15),
              child: Stack(children: [
                Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: skyH + 2,
                    child: ColoredBox(color: top)),
                // The plate's own top row, carried up to the screen's edge
                // (one native row stretched, so the sky has no hard edge).
                if (skyH > 0 && kind != _Colossus.titan)
                  Positioned(
                      left: (size.width - 360) / 2,
                      top: 0,
                      width: 360,
                      height: skyH + 1,
                      child: ClipRect(
                          child: Transform(
                              alignment: Alignment.topCenter,
                              transform:
                                  Matrix4.diagonal3Values(1, (skyH + 1) / 2, 1),
                              child: ClipRect(
                                  child: Align(
                                      alignment: Alignment.topCenter,
                                      heightFactor: 2 / 640,
                                      child: Image.asset(
                                          '${_ColossusSceneState._dir}${switch (kind) {
                                            _Colossus.titan => 'titan_base',
                                            _Colossus.statue => 'crumb_base',
                                            _Colossus.hollow => 'hollow_base',
                                          }}.png',
                                          width: 360,
                                          height: 640,
                                          fit: BoxFit.fill,
                                          filterQuality:
                                              FilterQuality.none)))))),
                Positioned(
                    left: (size.width - 360) / 2,
                    top: skyH,
                    width: 360,
                    height: 640,
                    child: ColorFiltered(
                        colorFilter: ColorFilter.mode(
                            Colors.white.withValues(alpha: .22 * recoil),
                            BlendMode.srcATop),
                        child: Transform.translate(
                            offset: Offset(0, recoil * 2),
                            child:
                                Stack(clipBehavior: Clip.hardEdge, children: [
                              if (titan) ...[
                                _layer('titan_base'),
                                _layer('titan_head_shoulders',
                                    shift: Offset(0, -b)),
                                _layer('titan_cracks_gold'),
                                _layer('titan_cracks_gold_bright',
                                    alpha: .15 + .85 * b),
                                _layer('titan_hand',
                                    shift: Offset(-2 * hk, 3 * hk)),
                              ] else if (kind == _Colossus.statue) ...[
                                _layer('crumb_base'),
                                _sand(_loop.value, reduced),
                                _layer('crumb_eye_lit', alpha: .3 + .7 * b),
                                _layer('crumb_hand',
                                    shift: Offset(0, 1.5 * hk)),
                              ] else ...[
                                _layer('hollow_base'),
                                _layer('hollow_mask',
                                    shift: Offset(turn * .5, 0)),
                                _layer('hollow_stairs'),
                                _layer('hollow_stairs_glow',
                                    alpha: .5 + .5 * turn),
                                _strip('hollow_sand_column_4f', frame),
                                _layer('hollow_arm',
                                    shift: Offset(-4 * hk, 8 * hk)),
                              ],
                            ])))),
              ]));
        });
  }
}

/// Grains falling in the dark crack of the statue (native x 106-114, from the
/// break at y 94 to the ledge at y 272), and the pile they make there.
class _SandPainter extends CustomPainter {
  _SandPainter(this.phase);

  final double phase;

  static const _sand = Color(0xFFD9A878);
  static const _shade = Color(0xFFA9774F);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    const top = 94.0, ground = 272.0;
    for (var i = 0; i < 16; i++) {
      final seed = (i * 0.6180339) % 1.0;
      final t = (phase * (0.8 + 0.4 * ((i * 37) % 7) / 7) + seed) % 1.0;
      final y = top +
          (ground - top) * t * t.clamp(0.0, 1.0) * 0.35 +
          (ground - top) * t * 0.65;
      final x = 106 + 8 * ((i * 53) % 11) / 11 + 1.5 * sin(t * 9 + i);
      final big = i % 3 == 0 ? 2.0 : 1.0;
      paint.color = i % 2 == 0 ? _sand : _shade;
      canvas.drawRect(
          Rect.fromLTWH(
              x.floorToDouble() * 2, y.floorToDouble() * 2, big * 2, big * 2),
          paint);
    }
    // The pile: a small mound, wider than it is high.
    paint.color = _shade;
    canvas.drawRect(const Rect.fromLTWH(98 * 2, 270 * 2, 24 * 2, 3 * 2), paint);
    paint.color = _sand;
    canvas.drawRect(
        const Rect.fromLTWH(102 * 2, 268 * 2, 16 * 2, 2 * 2), paint);
    canvas.drawRect(const Rect.fromLTWH(106 * 2, 266 * 2, 8 * 2, 2 * 2), paint);
  }

  @override
  bool shouldRepaint(_SandPainter old) => old.phase != phase;
}
