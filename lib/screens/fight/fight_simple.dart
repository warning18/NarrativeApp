part of '../fight_screen.dart';

/// The simple fight page for every ordinary Tower and Descent fight (the
/// user's layout, 24 Dec 2026): a side-view duel on the fight's plate, the hero
/// and the allies on the left facing the foes on the right, everyone on their
/// idle loop, one thin line over each, and the dark strip under the ground for
/// the die. Look only: the rules, the numbers, the dice and the foes' turns are
/// the fight's own, this page calls the same handlers as today's page.
///
/// The one switch: false keeps today's page. The giants keep their own page
/// (fight_colossus.dart).
/// The colours of the fight pages' thin lines, tags and text (the simple page
/// and the giants' page share them).
const fxBlood = Color(0xFF461014);
const fxOutline = Color(0xFF08080C);
const fxRed = Color(0xFFCD2828);
const fxRedPale = Color(0xFFE79090);
const fxBacking = Color(0x99101014);
const fxPaper = Color(0xFFECE4D0);
const fxShadow = Color(0xFF0A0A0E);
const fxGuard = Color(0xFF468CEB);
const fxAffliction = Color(0xFFEE8C28);
const fxWindUp = Color(0xFFFFB36B);
const fxSkyText = Color(0xFFB6DCF2);

bool simpleFightPage = const bool.fromEnvironment('SIMPLE_FIGHT');

/// How big the scene's figures stand (1: hero about 4.5 px per image pixel on
/// a tall phone; less is a smaller, less crowded scene).
double simpleSceneScale =
    const int.fromEnvironment('SIMPLE_SCALE_PCT', defaultValue: 100) / 100;

/// Whether a fight uses the simple page: only the Tower's and the Descent's
/// (their modifiers), and never against a giant alone.
bool simpleFightPageOf({required bool tower, required bool giant}) =>
    simpleFightPage && tower && !giant;

/// Where the far floor of each fight plate is: its height as a fraction of the
/// plate's, and the left and right limits of where a foe may stand, as
/// fractions of its width (Art's fight-view-plates table, read by eye, plus
/// the three band plates by hand). A plate not listed gets [_farDefault].
typedef FarFloor = ({double y, double left, double right});
const FarFloor _farDefault = (y: .66, left: .25, right: .75);
const Map<String, FarFloor> _farFloor = {
  'plate_c6': (y: 203 / 320, left: 50 / 180, right: 130 / 180),
  'tower_band1': (y: .60, left: .3, right: .8),
  'tower_band2': (y: 192 / 320, left: 42 / 180, right: 138 / 180),
  'tower_band3': (y: 172 / 320, left: 52 / 180, right: 128 / 180),
  'tower_ward5': (y: 198 / 320, left: 25 / 180, right: 155 / 180),
  'plate_x3': (y: 208 / 320, left: 45 / 180, right: 135 / 180),
  'plate_r14': (y: 200 / 320, left: 60 / 180, right: 120 / 180),
  'tower_boss10': (y: 205 / 320, left: 48 / 180, right: 132 / 180),
  'plate_x1': (y: 190 / 320, left: 55 / 180, right: 125 / 180),
  'plate_x2': (y: 205 / 320, left: 45 / 180, right: 135 / 180),
  'plate_h3': (y: .72, left: .36, right: .64),
  'descent_hall': (y: .72, left: .38, right: .62),
  'descent_nave': (y: .75, left: .30, right: .70),
  'descent_ruins_green': (y: .70, left: .30, right: .70),
  'descent_woods_green': (y: .75, left: .30, right: .70),
};

/// The far floor of the plate at [asset] (its file name, no extension).
FarFloor farFloorOf(String asset) =>
    _farFloor[asset.split('/').last.replaceAll('.png', '')] ?? _farDefault;

/// The plate version C fights on, where it is not today's: Art's best plate
/// per zone (art/handoff/fight-view-plates); null keeps today's.
String? simpleFightPlate({required int floor, required bool descent}) {
  if (!simpleFightPage) return null;
  if (descent) {
    // Descent depths: the hall, the nave, the woods, the ruins (Art's green
    // plates, with a real floor in them).
    return switch (floor) {
      >= 24 => null,
      >= 19 => 'assets/visuals/descent/descent_ruins_green.png',
      >= 13 => 'assets/visuals/descent/descent_woods_green.png',
      >= 9 => 'assets/visuals/descent/descent_nave.png',
      _ => 'assets/visuals/descent/descent_hall.png',
    };
  }
  return switch (floor) {
    15 => 'assets/visuals/tower_plates/plate_x3.png',
    25 => 'assets/visuals/tower_plates/plate_h3.png',
    _ when floor < 5 || (floor > 5 && floor < 10) =>
      'assets/visuals/tower_plates/plate_c6.png',
    _ => null,
  };
}

/// The figures' own colours, never the Tower ink's grey: loaded plain, with the
/// rectangle the figure fills.
final Map<String, Future<BossFrame>> _plainFrames = {};

Future<BossFrame> _plainFrameOf(String asset) =>
    _plainFrames.putIfAbsent(asset, () async {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final image = (await codec.getNextFrame()).image;
      final bytes = (await image.toByteData())!.buffer.asUint8List();
      var minX = image.width, minY = image.height, maxX = -1, maxY = -1;
      for (var y = 0; y < image.height; y++) {
        for (var x = 0; x < image.width; x++) {
          if (bytes[(y * image.width + x) * 4 + 3] > 8) {
            if (x < minX) minX = x;
            if (x > maxX) maxX = x;
            if (y < minY) minY = y;
            if (y > maxY) maxY = y;
          }
        }
      }
      final box = maxX < 0
          ? Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble())
          : Rect.fromLTRB(
              minX.toDouble(), minY.toDouble(), maxX + 1.0, maxY + 1.0);
      return BossFrame(image, box);
    });

extension _FightSimple on _FightScreenState {
  bool get _simple => simpleFightPageOf(
      tower: widget.modifiers.tower, giant: _colossus != null);

  Widget _buildSimpleBattle(
    Map<String, dynamic> dice,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    PlayerSession session,
  ) {
    _vfx.powerScale = 3.0;
    final acting = _actingParty;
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
    final tight = box.height < 700;
    final dieZone = tight ? 86.0 : max(150.0, box.height * 0.22);
    final ground = box.height - pad.bottom - dieZone - (tight ? 12 : 34);
    final foes = _enemies;
    final crowd = foes.length >= 3 || _party.length >= 3;
    final figureH =
        min(crowd ? 120.0 : 168.0, max(90.0, ground - 120 - pad.top));
    final aimed = _towerAimedFigure();
    final hitAllies = _towerHitAllies(items);
    final foeActing = _foeActing;
    final foesTurn = _foePhase || _foeTurn || _foesBusy;

    TextStyle ts(double s, {Color c = fxPaper}) => _simpleText(s, c);

    final stage = Stack(clipBehavior: Clip.hardEdge, children: [
      Positioned.fill(child: _buildBackdrop(veil: 0)),
      // The sky tints the plate only, never the figures, lines or die.
      Positioned.fill(child: _buildAnomalyAtmosphere()),
      Positioned.fill(child: _buildWeatherOverlay()),
      ..._sceneFigures(box, pad, ground, aimed, items, ts),
      // One thin line over each figure, following it wherever it stands.
      for (final (i, m) in _party.indexed)
        _SimpleFollow(
            key: ValueKey('simple_line_ally_${m.id}'),
            figure: _figureKey(m.id),
            builder: (rect) => _simpleLabel(
                rect,
                _simpleLine(m.currentHealth, m.maxHealth,
                    w: m.isPlayer ? 64 : 48,
                    guard: m.block > 0 ? 1 : 0,
                    afflictions: m.statusEffects.length,
                    statusNames: _statusNames(m.statusEffects),
                    number: m.isPlayer || aimed?.index == i && !aimed!.foe,
                    ts: ts,
                    dim: m.isKnockedOut),
                gap: 6)),
      for (final (i, e) in foes.indexed)
        if (e.isAlive || _vfx.busy || _felledBosses.contains(e.key))
          _SimpleFollow(
              key: ValueKey('simple_line_foe_${e.key}'),
              figure: _figureKey(e.key),
              builder: (rect) => _simpleLabel(
                  rect,
                  GestureDetector(
                      key: Key('simple_foe_sheet_${e.key}'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _showEnemySheet(e),
                      child: Padding(
                          padding: const EdgeInsets.all(8),
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            _simpleLine(e.currentHealth, e.maxHealth,
                                w: 56,
                                afflictions: e.statusEffects.length,
                                statusNames: _statusNames(e.statusEffects),
                                number: foes.length == 1 ||
                                    (aimed != null &&
                                        aimed.foe &&
                                        aimed.index == i),
                                ts: ts,
                                pale: heroBlow > 0 &&
                                        _towerAimedFoeKey() == e.key &&
                                        e.maxHealth > 0
                                    ? min(heroBlow, e.currentHealth) /
                                        e.maxHealth
                                    : 0),
                            const SizedBox(height: 2),
                            _simpleNextBlow(e, ts),
                          ]))),
                  gap: 0)),
      for (final e in foes)
        _SimpleFollow(
            key: ValueKey('simple_top_${e.key}'),
            figure: _figureKey(e.key),
            builder: (rect) => Positioned(
                left: rect.center.dx - 60,
                width: 120,
                top: rect.top - 50,
                height: 20,
                child: IgnorePointer(
                    child: SizedBox.expand(key: _foeTopKey(e.key))))),
      // The foe the picked die is aimed at: a gold frame.
      if (aimed != null && aimed.foe && aimed.index < foes.length)
        _SimpleFollow(
            key: ValueKey('simple_aimed_${foes[aimed.index].key}'),
            figure: _figureKey(foes[aimed.index].key),
            builder: (rect) => Positioned.fromRect(
                rect: rect.inflate(2),
                child: const IgnorePointer(
                    child: CustomPaint(
                        key: Key('simple_aimed_mark'),
                        painter: _CornersPainter(fxWindUp))))),
      // Whose blow it is: gold corners round the foe that acts.
      if (foeActing != null)
        for (final e in foes.where((e) => e.key == foeActing))
          _SimpleFollow(
              key: ValueKey('simple_acting_${e.key}'),
              figure: _figureKey(e.key),
              builder: (rect) => Positioned.fromRect(
                  rect: rect.inflate(2),
                  child: IgnorePointer(
                      child: CustomPaint(
                          key: Key('foe_die_acting_${e.key}'),
                          painter: const _CornersPainter(Color(0xFFE0B84C)))))),
      // The sky and the anomaly: one line of tags at the top left.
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
                        key: const Key('simple_sky_tag'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => showImmersiveNotice(context,
                            icon: Icons.cloud_outlined,
                            message: _skyTip() ?? ''),
                        child: Text(tr(ref, 'weather_${_sky.kind.name}'),
                            style: ts(12, c: fxSkyText))),
                  if (_anomalyChip() case final chip?) chip,
                ]))),
      // Whose turn: the foes' turn is named, the die strip dims under it.
      Positioned(
          top: pad.top + 28,
          left: 0,
          right: 0,
          child: IgnorePointer(
              child: Center(
                  child: foesTurn
                      ? Text(tr(ref, 'foe_turn_banner'),
                          key: const Key('simple_foe_turn'),
                          style: ts(15, c: fxWindUp))
                      : (_awaitingDecision || !_started || _over)
                          ? Text(tr(ref, 'fight_your_turn'),
                              key: const Key('simple_your_turn'), style: ts(15))
                          : const SizedBox.shrink()))),
      // The dice zone: the dark strip under the ground.
      Positioned(
          left: 0,
          right: 0,
          bottom: pad.bottom,
          height: dieZone,
          child: ColoredBox(
              color: const Color(0xF20E0E14),
              child: _buildColossusDice(acting, dice, skills, items, canLock,
                  anyDie, rollsLeft, allLocked, preview, heroBlow, ts, tight))),
      // The calling's gauge and the spells, as small as they go.
      Positioned(
          left: 6,
          right: 6,
          bottom: pad.bottom + 2,
          height: tight ? 46 : 52,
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
      // Potions and the like: rings, 44 dp to tap.
      Positioned(
          left: 6,
          bottom: pad.bottom + dieZone - (tight ? 4 : 46),
          child: Row(children: [
            if (session.potionCount > 0)
              _simpleRing(
                  Icons.local_drink,
                  session.potionCount,
                  !_rolling && !_foesBusy,
                  _usePotion,
                  tr(ref, 'potion_button_prefix'),
                  const Key('simple_potion'),
                  ts),
            if (_party.first.statusEffects.isNotEmpty &&
                session.antidoteCount > 0) ...[
              const SizedBox(width: 4),
              _simpleRing(
                  Icons.healing,
                  session.antidoteCount,
                  !_rolling && !_foesBusy,
                  _useAntidote,
                  tr(ref, 'antidote_button_prefix'),
                  const Key('simple_antidote'),
                  ts),
            ],
          ])),
    ]);

    return PanelFxKeysScope(
        keys: _panelFxKeys,
        child: Stack(children: [
          Positioned.fill(child: stage),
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
          if (_over && !_won && _settled) ..._buildTowerDeathMoment(),
        ]));
  }

  /// Version C: the hero seen from behind, big, in the foreground at the
  /// bottom left; the foes facing us, smaller, up the scene in the distance;
  /// the allies small beside the hero.
  List<Widget> _sceneFigures(
      Size box,
      EdgeInsets pad,
      double ground,
      ({bool foe, int index})? aimed,
      Map<String, dynamic> items,
      TextStyle Function(double, {Color c}) ts) {
    final foes = _enemies;
    final hero = _party.firstWhere((m) => m.isPlayer, orElse: () => _party[0]);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    // Whole device pixels per image pixel (nearest neighbour stays crisp):
    // the hero 0.8 and the foes 0.6 of version C4's three.
    double snap(double v) => max(1, (v * dpr).round()) / dpr;
    final k = snap(2.4 * simpleSceneScale);
    final heroH = 44 * k;
    final crowd = foes.length >= 3;
    final kf = snap(1.8 * simpleSceneScale);
    final feet = box.height -
        pad.bottom -
        (box.height < 700 ? 86.0 : max(150.0, box.height * 0.22)) -
        14;
    final ids = heroIdsOf(context);
    final name = heroWalkName(ids.race, ids.calling);
    final heroAsset =
        heroNorthAsset(name) ?? 'assets/visuals/colossus/hero_back.png';
    final floorLine = farFloorOf(_plateHere());
    // No crowding: one foe in the middle of the plate's limits, two well
    // apart, three spread over the whole width in a shallow triangle (the
    // middle one a little further back).
    final span = floorLine.right - floorLine.left;
    final spread = switch (foes.length) {
      1 => const [.5],
      2 => const [.2, .8],
      _ => const [.1, .5, .9],
    };
    final xs = [for (final f in spread) (floorLine.left + span * f)];
    final far = box.height * floorLine.y;
    Widget at(double cx, double feetY, Widget child, {double w = 320}) =>
        Positioned(
            left: cx - w / 2,
            width: w,
            top: feetY - box.height,
            height: box.height,
            child: Align(alignment: Alignment.bottomCenter, child: child));
    return [
      for (final (i, e) in foes.indexed)
        at(
            xs[min(i, xs.length - 1)] * box.width,
            far + (foes.length >= 3 && i == 1 ? -14.0 : 0),
            AnimatedOpacity(
                duration: const Duration(milliseconds: 500),
                // A foe that falls stays until the blow's effect has played.
                opacity: (e.isAlive || _vfx.busy) ? 1 : 0,
                child: GestureDetector(
                    key: Key('simple_foe_${e.key}'),
                    behavior: HitTestBehavior.opaque,
                    onTap:
                        aimed == null ? null : () => _towerTapFigure(true, i),
                    child: FigureAnchorMark(
                        figure: _figureKey(e.key),
                        ally: false,
                        child: KeyedSubtree(
                            key: _enemyCardKey(e.key),
                            child: _HitFlash(
                                hp: e.currentHealth,
                                child: _SceneFigure(
                                    asset: bossSouthAsset(e.enemyId) ??
                                        enemyFightSprite(e.enemyId)
                                            ?.idleAsset ??
                                        heroAsset,
                                    k: kf))))))),
      // Allies stand small beside the hero.
      for (final (i, ally) in _party.where((m) => !m.isPlayer).indexed)
        at(
            box.width * .22 + heroH * .6 + 44.0 * i,
            feet,
            Opacity(
                opacity: ally.isKnockedOut ? .35 : 1,
                child: FigureAnchorMark(
                    figure: _figureKey(ally.id),
                    ally: true,
                    child: KeyedSubtree(
                        key: _memberCardKey(ally.id),
                        child: SizedBox(
                            width: 56,
                            height: heroH * .55,
                            child: FightFigures(
                                allies: [_headIdFor(ally)],
                                foes: const [],
                                height: heroH * .55))))),
            w: 80),
      at(
          box.width * .22,
          feet,
          GestureDetector(
              key: const Key('simple_hero'),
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
              child: FigureAnchorMark(
                  figure: _figureKey(hero.id),
                  ally: true,
                  child: KeyedSubtree(
                      key: _memberCardKey(hero.id),
                      child: _HitFlash(
                          hp: hero.currentHealth,
                          child: _SceneFigure(asset: heroAsset, k: k))))),
          w: heroH * 1.2),
    ];
  }

  /// A box over a foe's head (above its line), where a big word lands.
  GlobalKey _foeTopKey(String key) =>
      _cardKeys.putIfAbsent('top:$key', GlobalKey.new);

  /// The names of a fighter's statuses (Burn, Chill, Frozen...), for the line's
  /// screen-reader label.
  List<String> _statusNames(List<StatusEffect> effects) => [
        for (final s in effects) tr(ref, 'status_${s.type.name}_label'),
      ];

  /// The key of the foe the picked die is aimed at, or null.
  String? _towerAimedFoeKey() {
    final a = _towerAimedFigure();
    if (a == null || !a.foe || a.index >= _enemies.length) return null;
    return _enemies[a.index].key;
  }

  /// A foe's next blow, one mark and one number: what its die shows (read at
  /// the party's tier); a wind-up shows the orange hourglass and the damage it
  /// will release.
  Widget _simpleNextBlow(
      _EnemyMember foe, TextStyle Function(double, {Color c}) ts) {
    final mark = _foeIntentMark(foe);
    const outline = [
      Shadow(color: fxShadow, offset: Offset(1, 0)),
      Shadow(color: fxShadow, offset: Offset(-1, 0)),
      Shadow(color: fxShadow, offset: Offset(0, 1)),
      Shadow(color: fxShadow, offset: Offset(0, -1)),
    ];
    final c = mark.orange ? fxWindUp : fxPaper;
    return Semantics(
        label: mark.orange
            ? '${tr(ref, 'foe_windup_title')} ${foe.chargedBlow?.damage ?? ''}'
            : null,
        child: DecoratedBox(
            decoration: BoxDecoration(
                color: fxBacking, borderRadius: BorderRadius.circular(4)),
            child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(mark.icon,
                      size: 16,
                      shadows: outline,
                      color: mark.orange ? fxAffliction : c),
                  if (mark.text != null)
                    Text(' ${mark.text}', style: ts(14, c: c)),
                ]))));
  }
}

TextStyle _simpleText(double s, Color c) => TextStyle(
        fontFamily: 'PixelifySans',
        fontSize: s,
        color: c,
        fontWeight: FontWeight.w600,
        shadows: const [
          Shadow(color: fxShadow, offset: Offset(1, 0)),
          Shadow(color: fxShadow, offset: Offset(-1, 0)),
          Shadow(color: fxShadow, offset: Offset(0, 1)),
          Shadow(color: fxShadow, offset: Offset(0, -1)),
        ]);

/// [child] centred over [rect]'s top edge, [gap] above it.
Widget _simpleLabel(Rect rect, Widget child, {double gap = 4}) => Positioned(
    left: rect.center.dx - 60,
    width: 120,
    bottom: null,
    top: rect.top - gap,
    child: FractionalTranslation(
        translation: const Offset(0, -1), child: Center(child: child)));

/// One thin line: the health bar, blue dots for guard and orange for
/// afflictions under it, the number beside it when asked.
Widget _simpleLine(
  int hp,
  int maxHp, {
  required double w,
  int guard = 0,
  int afflictions = 0,
  bool number = false,
  double pale = 0,
  bool dim = false,
  List<String> statusNames = const [],
  required TextStyle Function(double, {Color c}) ts,
}) {
  final frac = maxHp <= 0 ? 0.0 : (hp / maxHp).clamp(0.0, 1.0);
  Widget dot(Color c) => Container(
      width: 7,
      height: 7,
      margin: const EdgeInsets.only(right: 3),
      decoration: BoxDecoration(
          color: c,
          shape: BoxShape.circle,
          border: Border.all(color: fxOutline, width: 1)));
  final bar = SizedBox(
      width: w,
      height: 7,
      child: DecoratedBox(
        decoration: BoxDecoration(
            color: fxBlood, border: Border.all(color: fxOutline, width: 1)),
        child: Stack(children: [
          Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                  widthFactor: frac,
                  heightFactor: 1,
                  child: const ColoredBox(color: fxRed))),
          if (pale > 0)
            Positioned(
                left: (frac - pale).clamp(0.0, 1.0) * (w - 2),
                width: min(pale, frac) * (w - 2),
                top: 0,
                bottom: 0,
                child: const ColoredBox(color: fxRedPale)),
        ]),
      ));
  return Opacity(
      opacity: dim ? .4 : 1,
      child: DecoratedBox(
          decoration: BoxDecoration(
              color: fxBacking, borderRadius: BorderRadius.circular(3)),
          child: Padding(
              padding: const EdgeInsets.all(3),
              child: Semantics(
                  label: '$hp / $maxHp',
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (number) ...[
                      Text('$hp', style: ts(14)),
                      const SizedBox(width: 3),
                    ],
                    Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          bar,
                          const SizedBox(height: 3),
                          Row(children: [
                            for (var i = 0; i < guard; i++) dot(fxGuard),
                            for (var i = 0; i < afflictions; i++)
                              dot(fxAffliction),
                          ]),
                        ]),
                  ])))));
}

Widget _simpleRing(IconData ic, int count, bool enabled, VoidCallback onTap,
        String label, Key key, TextStyle Function(double, {Color c}) ts) =>
    Semantics(
        button: true,
        enabled: enabled,
        label: '$label ($count)',
        excludeSemantics: true,
        child: Opacity(
            opacity: enabled ? 1 : .45,
            child: GestureDetector(
                key: key,
                behavior: HitTestBehavior.opaque,
                onTap: enabled ? onTap : null,
                child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                        child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                                color: inkBlack,
                                shape: BoxShape.circle,
                                border: Border.all(color: fxPaper, width: 2)),
                            child:
                                Stack(alignment: Alignment.center, children: [
                              Icon(ic, size: 20, color: fxPaper),
                              Positioned(
                                  right: 4,
                                  bottom: 2,
                                  child: Text('$count', style: ts(10))),
                            ])))))));

/// Builds [builder] over the sprite of [figure] (the box FigureAnchors reads),
/// in this widget's own coordinates, and follows it while it moves (a figure's
/// picture loads after the first frame, a fight's foes come and go). It looks
/// again for a few frames after each build and then rests, so a settled page
/// schedules nothing.
class _SimpleFollow extends StatefulWidget {
  const _SimpleFollow({super.key, required this.figure, required this.builder});

  final GlobalKey figure;
  final Widget Function(Rect rect) builder;

  @override
  State<_SimpleFollow> createState() => _SimpleFollowState();
}

class _SimpleFollowState extends State<_SimpleFollow> {
  Rect? _rect;
  int _calm = 0;

  void _look() {
    if (!mounted) return;
    final global = FigureAnchors.boxOf(widget.figure);
    final me = context.findRenderObject();
    if (global != null && me is RenderBox && me.attached && me.hasSize) {
      final local = MatrixUtils.transformRect(
          Matrix4.tryInvert(me.getTransformTo(null)) ?? Matrix4.identity(),
          global);
      if (_rect == null ||
          (local.topLeft - _rect!.topLeft).distance > .5 ||
          (local.width - _rect!.width).abs() > .5) {
        _calm = 0;
        setState(() => _rect = local);
        return;
      }
    }
    if (++_calm < 12) _again();
  }

  void _again() => WidgetsBinding.instance
    ..scheduleFrame()
    ..addPostFrameCallback((_) => _look());

  @override
  Widget build(BuildContext context) {
    _calm = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) => _look());
    final r = _rect;
    return r == null
        ? const SizedBox.shrink()
        : Stack(clipBehavior: Clip.none, children: [widget.builder(r)]);
  }
}

/// One figure of the scene, drawn from its own ink box at [k] screen pixels
/// per image pixel, standing on the bottom edge of its box, centred (the same
/// scale for every figure of the scene, so a far figure is a smaller [k]).
class _SceneFigure extends StatelessWidget {
  const _SceneFigure({required this.asset, required this.k});

  final String asset;
  final double k;

  @override
  Widget build(BuildContext context) => FutureBuilder<BossFrame>(
      future: _plainFrameOf(asset),
      builder: (context, snap) {
        final f = snap.data;
        // Before the picture loads, a box of about its size, so the effects
        // and numbers aimed at it already land on the figure's place.
        if (f == null) return SizedBox(width: 24 * k, height: 44 * k);
        final w = f.box.width * k, h = f.box.height * k;
        return SizedBox(
            width: w,
            height: h,
            child: Stack(clipBehavior: Clip.none, children: [
              // A soft shadow under the feet.
              Positioned(
                  left: w * .1,
                  width: w * .8,
                  bottom: -3 * k / 2,
                  height: 3 * k,
                  child: const DecoratedBox(
                      decoration: BoxDecoration(
                          color: Color(0x55000000),
                          borderRadius:
                              BorderRadius.all(Radius.elliptical(60, 20))))),
              Positioned.fill(
                  child: CustomPaint(painter: _SceneFigurePainter(f))),
            ]));
      });
}

class _SceneFigurePainter extends CustomPainter {
  _SceneFigurePainter(this.frame);

  final BossFrame frame;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawImageRect(
      frame.image,
      frame.box,
      Offset.zero & size,
      Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false);

  @override
  bool shouldRepaint(_SceneFigurePainter old) => old.frame != frame;
}

/// Four gold corners, tight round a figure: the one it is aimed at, the one that
/// acts.
class _CornersPainter extends CustomPainter {
  const _CornersPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..isAntiAlias = false;
    final l = min(12.0, min(size.width, size.height) / 3);
    for (final (x, y, dx, dy) in [
      (0.0, 0.0, 1.0, 1.0),
      (size.width, 0.0, -1.0, 1.0),
      (0.0, size.height, 1.0, -1.0),
      (size.width, size.height, -1.0, -1.0),
    ]) {
      canvas.drawLine(Offset(x, y), Offset(x + dx * l, y), p);
      canvas.drawLine(Offset(x, y), Offset(x, y + dy * l), p);
    }
  }

  @override
  bool shouldRepaint(_CornersPainter old) => old.color != color;
}

/// A white flash over the figure whenever its health drops: the blow landed.
class _HitFlash extends StatefulWidget {
  const _HitFlash({required this.hp, required this.child});

  final int hp;
  final Widget child;

  @override
  State<_HitFlash> createState() => _HitFlashState();
}

class _HitFlashState extends State<_HitFlash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 260));

  @override
  void didUpdateWidget(_HitFlash old) {
    super.didUpdateWidget(old);
    if (widget.hp < old.hp &&
        !(MediaQuery.maybeOf(context)?.disableAnimations ?? false)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) => ColorFiltered(
          colorFilter: ColorFilter.mode(
              Colors.white
                  .withValues(alpha: _c.isAnimating ? .75 * (1 - _c.value) : 0),
              BlendMode.srcATop),
          child: child));
}
