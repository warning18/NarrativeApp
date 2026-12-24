part of '../fight_screen.dart';

// The framed fight (a variant to compare, the user's asks of 24 December 2026:
// "keep the frames but remove the top header, make the character smaller and
// interface smaller to make it less crowdy", then "keeping the Manga style
// frame but more discreet; the full player/enemy container should go up to the
// top of the screen"). Tower only, behind [towerFramedFight]: the same fight,
// its rules, state and taps, drawn as
//
// - one container, edge to edge, from the very top of the screen down to the
//   die strip: the foes' part (about 65%) and the hero's (35%) in one scene,
//   cut by one thin pale slanted gutter (the manga cut, quiet); only the
//   marks and the text keep off the status bar;
// - the figures in their own colours, about 80% of today's, each with its
//   plate (no box, a soft dark fade) right above it;
// - one plain dark strip for Reroll, the die and Confirm (or Roll), then the
//   potion, the gauge and the spells.
//
// Looks only: every tap calls today's handlers.

/// The framed fight is on (the Tower's fights only).
bool towerFramedFight = false;

/// Variant b of the frame: a hairline round the whole container too (a: the
/// slanted gutter only).
bool towerFramedHairline = false;

/// The die's size in the framed fight (today's Tower: 0.75 of the plain one).
const double _framedDieScale = 0.75;

/// The figures' height in the framed fight: about 80% of today's (84 plus a
/// tall phone's share, about 120); 96 is the sprites' 48 at twice their
/// pixels.
const double _framedFigureH = 96;

/// Art's plates for this view (claude/art, art/handoff/fight-view-plates/
/// best_per_zone.json): the picture, its far line (y in a 320-high plate)
/// where the foes' feet go, and the free stretch of it (x in a 180-wide one).
typedef _FramedPlate = ({String asset, double farY, double left, double right});
const Map<int, _FramedPlate> _framedPlates = {
  1: (
    asset: 'assets/visuals/tower_plates/plate_c6.png',
    // Art's 178, moved to the foot of the lit door (the floor starts there).
    farY: 203,
    left: 50,
    right: 130
  ),
  2: (
    asset: 'assets/visuals/tower_ink/tower_band2.png',
    // Art's corrected line (feet on the floor), as UX-2's C reads it.
    farY: 192,
    left: 42,
    right: 138
  ),
  3: (
    asset: 'assets/visuals/tower_ink/tower_band3.png',
    // Art's 160, moved down to the top step.
    farY: 172,
    left: 52,
    right: 128
  ),
};

/// Pictures only: the band whose plate the framed fight shows.
int? towerFramedBandOverride;

/// Where the foes' feet stand, as a share of the container's height (the
/// plate is placed so its far line lands there).
const double _framedFeetShare = 0.56;

/// The hero, seen from behind, at the container's foot.
const double _framedHeroH = 120;

/// The gutter's slant, in degrees.
const double _framedSlantDeg = 6;

/// The height of the row of Reroll, the die and Confirm.
const double _framedDiceRowH = 104;

/// The die strip and the bottom row together (fog and rain stop above).
const double _framedBottomH = _framedDiceRowH + 52;

/// The gutter: one thin pale slanted line across the container, and with
/// [hairline] a hairline round it.
class _FramedGutterPainter extends CustomPainter {
  const _FramedGutterPainter({required this.hairline, this.mid});
  final bool hairline;

  /// The gutter's middle height (under the foes' feet).
  final double? mid;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = inkPaper.withValues(alpha: 0.6)
      ..strokeWidth = 1.25
      ..style = PaintingStyle.stroke;
    final (l, r) = _framedGutterYs(size, mid: mid);
    canvas.drawLine(Offset(0, l), Offset(size.width, r), line);
    if (hairline) {
      canvas.drawRect((Offset.zero & size).deflate(0.6), line..strokeWidth = 1);
    }
  }

  @override
  bool shouldRepaint(_FramedGutterPainter old) =>
      old.hairline != hairline || old.mid != mid;
}

/// The gutter's height at the container's left and right edges (it rises to
/// the right).
(double, double) _framedGutterYs(Size size, {double? mid}) {
  mid ??= size.height * _framedFeetShare + 16;
  final d = size.width / 2 * tan(_framedSlantDeg * pi / 180);
  return (mid + d, mid - d);
}

extension _FramedFight on _FightScreenState {
  bool get _framed => widget.modifiers.tower && towerFramedFight;

  // --- The frames ----------------------------------------------------------

  Widget _buildFramedPanels(
      Map<String, dynamic> items, Map<String, _FacePreview> previews) {
    final aimedFigure = _towerAimedFigure();
    final hitAllies = _towerHitAllies(items);
    for (final e in _enemies) {
      FigureAnchors.setCard(_figureKey(e.key), _enemyCardKey(e.key));
    }
    for (final m in _party) {
      FigureAnchors.setCard(_figureKey(m.id), _memberCardKey(m.id));
    }
    _bossSceneOn = false;

    // One fighter's figure, alone, so its plate can stand right above it.
    Widget foeFigure(int i) {
      final e = _enemies[i];
      return FightFigures(
        allies: const [],
        foes: [e.enemyId],
        height: _framedFigureH,
        foeKeys: [_figureKey(e.key)],
        aimedFoe:
            aimedFigure != null && aimedFigure.foe && aimedFigure.index == i
                ? 0
                : null,
        onTap: aimedFigure == null ? null : (foe, _) => _towerTapFigure(foe, i),
        dragging: _draggingDie != null,
        felled: _felledBosses.contains(e.key) ? const {0} : const {},
        canDrop: (foe, _) => _towerCanDrop(foe, i),
        onDrop: (foe, _, id) => _towerDrop(foe, i, id),
        plain: true,
      );
    }

    Widget heroFigure(int i) {
      final m = _party[i];
      return FightFigures(
        allies: [_headIdFor(m)],
        foes: const [],
        height: _framedFigureH,
        allyKeys: [_figureKey(m.id)],
        aimedAlly:
            aimedFigure != null && !aimedFigure.foe && aimedFigure.index == i
                ? 0
                : null,
        hitAllies: hitAllies.contains(i) ? const {0} : const {},
        onTap: aimedFigure == null ? null : (foe, _) => _towerTapFigure(foe, i),
        dragging: _draggingDie != null,
        canDrop: (foe, _) => _towerCanDrop(foe, i),
        onDrop: (foe, _, id) => _towerDrop(foe, i, id),
        plain: true,
      );
    }

    Widget foePlate(int i) => KeyedSubtree(
          key: _enemyCardKey(_enemies[i].key),
          child: TutorialTarget(
            id: i == 0 ? 'fight.foe' : 'fight.foe.more',
            child: VfxRecoil(
              controller: _vfx,
              anchor: _enemyCardKey(_enemies[i].key),
              flash: false,
              child: _framedFoePlate(_enemies[i], previews),
            ),
          ),
        );

    // FightFigures splits its width between the allies' side (empty here)
    // and the foes': it is drawn twice as wide and moved left by half, so
    // the foe stands centred where it is put.
    Widget foeStanding(int i) => SizedBox(
          width: _framedFigureH,
          height: _framedFigureH,
          child: OverflowBox(
            maxWidth: _framedFigureH * 2 + 8,
            child: Transform.translate(
              offset: const Offset(-(_framedFigureH + 8) / 2, 0),
              child: SizedBox(
                width: _framedFigureH * 2 + 8,
                child: IgnorePointer(
                    ignoring: aimedFigure == null, child: foeFigure(i)),
              ),
            ),
          ),
        );

    final n = _enemies.length;
    final top = MediaQuery.paddingOf(context).top;
    final snow = inkSnowFieldOf(context);
    final band = towerFramedBandOverride ??
        towerPlateBandOf(FightPlateOverride.maybeOf(context)?.floor ?? 1);
    final art = _framedPlates[band] ?? _framedPlates[1]!;
    final hero = _party.isEmpty
        ? null
        : _party.firstWhere((m) => m.isPlayer, orElse: () => _party[0]);
    final heroBack = heroNorthAsset(heroWalkOf(context));
    return LayoutBuilder(builder: (context, box) {
      final size = Size(box.maxWidth, box.maxHeight);
      // The plate covers the container; it is placed so its far line is
      // where the foes stand, as far as it can while still covering.
      final k = max(size.width / 180, size.height / 320);
      final imgW = 180 * k, imgH = 320 * k;
      final ox = (size.width - imgW) / 2;
      final oy = (size.height * _framedFeetShare - art.farY * k)
          .clamp(size.height - imgH, 0.0);
      final feetY = oy + art.farY * k;
      // The cut runs just under the foes' feet.
      final cut = feetY + 18;
      final freeL = (ox + art.left * k).clamp(4.0, size.width / 2);
      final freeR = (ox + art.right * k).clamp(size.width / 2, size.width - 4);
      final centres = [
        for (var i = 0; i < n; i++) freeL + (freeR - freeL) * (i + 0.5) / n,
      ];
      return SnowFlakesHandOff(
        child: Stack(fit: StackFit.expand, children: [
          KeyedSubtree(
            key: PanelFxKeys.of(context).foe,
            child: Stack(children: [
              Positioned(
                left: ox,
                top: oy,
                width: imgW,
                height: imgH,
                child: Image.asset(art.asset,
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.none,
                    errorBuilder: (c, e, s) =>
                        const ColoredBox(color: inkDeep)),
              ),
            ]),
          ),
          if (snow != null)
            Positioned.fill(child: SnowFlakesLayer(field: snow, salt: 1)),
          // The hero's part is a shade darker under the cut, so the two
          // read as two panels of one page.
          Positioned.fill(
            child: IgnorePointer(
              child: ClipPath(
                clipper: _FramedLowerClip(cut),
                child: ColoredBox(
                    key: PanelFxKeys.of(context).party,
                    color: inkBlack.withValues(alpha: 0.18)),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                  painter: _FramedGutterPainter(
                      hairline: towerFramedHairline, mid: cut)),
            ),
          ),
          // Each foe with its feet on the far line, a shadow under it.
          for (var i = 0; i < n; i++) ...[
            Positioned(
              left: centres[i] - 22,
              top: feetY - 5,
              width: 44,
              height: 10,
              child: const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.elliptical(22, 5)),
                    color: Color(0x66000000),
                  ),
                ),
              ),
            ),
            Positioned(
              left: centres[i] - _framedFigureH / 2,
              top: feetY - _framedFigureH + 4,
              child: PanelFxShake(foe: true, child: foeStanding(i)),
            ),
          ],
          // Their plates in a row just above the heads (the sprites' box
          // has air over the head): each over its own foe, as wide as the
          // row lets it be, never over its neighbour's.
          Positioned(
            left: 6,
            right: 6,
            bottom: size.height - (feetY - _framedFigureH + 26),
            child: PanelFxShake(
              foe: true,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                if (n == 1) ...[
                  Spacer(flex: max(1, (centres[0] - 6 - 90).round())),
                  SizedBox(width: 180, child: foePlate(0)),
                  Spacer(
                      flex: max(1, (size.width - 6 - centres[0] - 90).round())),
                ] else
                  for (var i = 0; i < n; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(child: foePlate(i)),
                  ],
              ]),
            ),
          ),
          // The hero from behind at the foot, facing the foes, the bar and
          // its marks beside the shoulder.
          if (hero != null)
            Positioned(
              left: 10,
              bottom: 0,
              child: PanelFxShake(
                foe: false,
                child: FigureAnchorMark(
                  figure: _figureKey(hero.id),
                  ally: true,
                  child: heroBack == null
                      ? SizedBox(
                          width: _framedFigureH * 2 + 8,
                          child: heroFigure(_party.indexOf(hero)))
                      : _FramedHeroBack(
                          key: const Key('framed_hero_back'),
                          asset: heroBack,
                          height: _framedHeroH),
                ),
              ),
            ),
          if (hero != null)
            Positioned(
              left: 92,
              width: 170,
              bottom: 18,
              child: KeyedSubtree(
                key: _memberCardKey(hero.id),
                child: VfxRecoil(
                  controller: _vfx,
                  anchor: _memberCardKey(hero.id),
                  child: _framedHeroPlate(hero, items),
                ),
              ),
            ),
          // The fight-wide marks, in the corner, off the status bar.
          Positioned(
              left: 6,
              top: top + 4,
              right: 44,
              height: 34,
              child: _framedMarks()),
          Positioned(top: top, right: 0, child: const FeedbackSlot()),
          // What the die will do, over the container's foot.
          Positioned(
            left: 8,
            right: 8,
            bottom: 60,
            child: IgnorePointer(
                child: Align(
                    alignment: Alignment.bottomRight,
                    child: _faceTipBox() ?? const SizedBox.shrink())),
          ),
        ]),
      );
    });
  }

  /// The marks of the fight (the place, the weather, the tide, the round,
  /// the log): today's tiles at three quarters of their size, their badges
  /// and words scaled up so they read at 11 dp or more.
  Widget _framedMarks() => DecoratedBox(
      // A dark backing, so the marks read on a pale sky.
      decoration: BoxDecoration(
          color: inkBlack.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(4)),
      child: _framedMarksRow());

  Widget _framedMarksRow() => LayoutBuilder(
        builder: (context, box) => OverflowBox(
          alignment: Alignment.topLeft,
          maxWidth: box.maxWidth / 0.75,
          maxHeight: 80,
          child: Transform.scale(
            scale: 0.75,
            alignment: Alignment.topLeft,
            child: MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.65)),
              child:
                  SizedBox(width: box.maxWidth / 0.75, child: _buildTopStrip()),
            ),
          ),
        ),
      );

  /// A thin health line (its number is on the name's row, never cut).
  Widget _framedHp(int current, int max,
      {String? holdId,
      int pending = 0,
      int absorbed = 0,
      List<StatusEffect> statuses = const [],
      bool executeLine = false}) {
    if (holdId != null) current = _shownHp(holdId, current);
    return InkHpBar(
      current: current,
      max: max,
      pending: pending,
      absorbed: absorbed,
      poisonTick: statuses
          .where((e) => e.type == StatusEffectType.poison)
          .fold<int>(0, (sum, e) => sum + e.magnitude),
      poisoned: statuses.any((e) => e.type == StatusEffectType.poison),
      stunned: statuses.any((e) => e.type == StatusEffectType.stun),
      weakened: statuses.any((e) => e.type == StatusEffectType.weaken),
      height: 5,
      showText: false,
      executeShare: executeLine ? executeShare : null,
    );
  }

  /// The name and the health's number on one row: the name gives way (an
  /// ellipsis), the number never does.
  Widget _framedNameRow(String name, int current, int max,
      {String? holdId, int pending = 0}) {
    if (holdId != null) current = _shownHp(holdId, current);
    return Row(children: [
      Expanded(
          child: Text(name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _framedName)),
      const SizedBox(width: 4),
      _framedHpNumber(current, max, pending: pending),
    ]);
  }

  /// The health's number, full strength (it must read through fog).
  Widget _framedHpNumber(int current, int max,
      {String? holdId, int pending = 0}) {
    if (holdId != null) current = _shownHp(holdId, current);
    final after = current - pending < 0 ? 0 : current - pending;
    return Text(pending > 0 ? '$after/$max' : '$current/$max',
        maxLines: 1,
        style: TextStyle(
            fontFamily: InkFonts.display,
            fontSize: 11,
            height: 1.1,
            color: inkPaper,
            fontWeight: pending > 0 ? FontWeight.w700 : FontWeight.w400,
            shadows: const [
              Shadow(color: inkBlack, blurRadius: 2),
              Shadow(color: inkBlack, blurRadius: 4),
            ]));
  }

  /// No box: a soft dark fade behind the plate's words; a gold rim only
  /// on the fighter a die is aimed at.
  BoxDecoration _framedPlateLook(Color? rim) => BoxDecoration(
      // Solid enough to read on a pale sky (60%), soft at its corners.
      color: inkBlack.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(4),
      border: rim == null ? null : Border.all(color: rim, width: 1.5));

  TextStyle get _framedName => const TextStyle(
      fontFamily: InkFonts.display,
      fontSize: 12,
      height: 1.1,
      color: inkPaper,
      shadows: [Shadow(color: inkBlack, blurRadius: 3)]);

  /// Small icons in a row of at most [h] high, scaled down to fit.
  Widget _framedIcons(List<Widget> icons, {double h = 22}) => icons.isEmpty
      ? const SizedBox.shrink()
      : SizedBox(
          height: h,
          child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                for (final w in icons)
                  Padding(padding: const EdgeInsets.only(right: 3), child: w),
              ])));

  /// A foe's small plate: its name, its health, its next blow and its marks.
  Widget _framedFoePlate(
      _EnemyMember enemy, Map<String, _FacePreview> previews) {
    var pending = 0;
    for (final preview in previews.values) {
      if (preview.target?.key == enemy.key) pending += preview.shown;
    }
    final boss = isBossEnemy(enemy.enemyId, enemy.data);
    final pickedId = _dieLocks.selected;
    final pickedActor = pickedId == null || _isDieLocked(pickedId)
        ? null
        : _memberById(pickedId);
    final canRetarget = pickedActor != null &&
        _enemies.length > 1 &&
        _awaitingDecision &&
        !_rolling &&
        enemy.isAlive &&
        _strikerIds().contains(pickedActor.id) &&
        (pickedActor.isPlayer || !_companionsAutoAim) &&
        _selectedTargets.containsKey(pickedActor.id);
    final aimed = canRetarget && _selectedTargets[pickedActor.id] == enemy.key;
    final who = enemy.displayName;
    final dieView = widget.modifiers.foeDice && enemy.isAlive
        ? _foeDiceViews
            .where((v) => v.enemyKey == enemy.key)
            .cast<FoeDieView?>()
            .firstOrNull
        : null;
    final unreadDie = dieView != null &&
        foeLandedFaceOf(dieView) == null &&
        !(_foesWindingUp[enemy.key] ?? false);
    final windUp = !(_foesWindingUp[enemy.key] ?? false)
        ? FoeWindUp.none
        : enemy.chargedBlow != null || (enemy.pendingMove?.release ?? false)
            ? FoeWindUp.now
            : FoeWindUp.next;
    final marks = <Widget>[
      ..._statusIcons(enemy.statusEffects, who, damage: enemy.damage),
      if (enemy.isAlive && enemy.guard > 0)
        _effectIcon(FightEffect.guard, tr(ref, 'effect_guard_label'),
            badge: '${enemy.guard}',
            who: who,
            body: tr(ref, 'enemy_guard_tooltip')),
      if (enemy.isAlive && enemy.chargedBlow != null)
        _effectIcon(FightEffect.windUp, tr(ref, 'effect_windup_label'),
            who: who, body: tr(ref, 'winding_up_tooltip')),
      if (enemy.isAlive && enemy.staggered)
        _effectIcon(FightEffect.staggered, tr(ref, 'staggered_label'),
            who: who, body: tr(ref, 'intent_staggered_label')),
      if (enemy.isAlive && enemy.rallyStacks > 0)
        _effectIcon(FightEffect.rally, tr(ref, 'rallied_label'),
            badge: '${enemy.rallyStacks}',
            who: who,
            body: tr(ref, 'rallied_label')),
    ];
    final next = <Widget>[
      if (dieView != null && !(unreadDie && _towerNewcomer))
        Opacity(
          opacity: _foePhase || _foeFlying ? 0 : 1,
          child: KeyedSubtree(
            key: _foeChipKeys.putIfAbsent(enemy.key, GlobalKey.new),
            child: FoeDieChip(
              view: dieView,
              acting: _foeActing == enemy.key,
              done: _foeActed.contains(enemy.key),
              windUp: windUp,
              compact: true,
              onTap: () => showFoeDieDetail(context, ref,
                  view: dieView,
                  foeName: enemy.displayName,
                  windUp: windUp,
                  targetName: (id) => _memberById(id)?.displayName),
            ),
          ),
        ),
    ];
    // A move not read (the die's "?") says nothing more: no "Unknown".
    final intent = enemy.isAlive &&
            enemy.pendingMove != null &&
            _effectiveTierFor(enemy) != TelegraphTier.none &&
            !unreadDie
        ? _buildIntentBox(enemy, compact: true)
        : null;
    final plate = GestureDetector(
      key: Key('enemy_slot_${enemy.key}'),
      behavior: HitTestBehavior.opaque,
      onTap: !enemy.isAlive
          ? null
          : canRetarget
              ? () => _update(() {
                    _selectedTargets[pickedActor.id] = enemy.key;
                    _selectedActorId = pickedActor.id;
                    _autoAssignTargets();
                  })
              : () => _showEnemySheet(enemy),
      onLongPress: () => _showEnemySheet(enemy),
      child: Opacity(
        opacity: enemy.isAlive ? 1 : 0.45,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.fromLTRB(6, 4, 6, 5),
          decoration: _framedPlateLook(aimed ? Palette.goldDark : null),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                _framedNameRow(
                    _enemies.length >= 2 && enemy.plateName.isNotEmpty
                        ? enemy.plateName
                        : enemy.displayName,
                    enemy.currentHealth,
                    enemy.maxHealth,
                    holdId: 'e:${enemy.key}',
                    pending: enemy.isAlive ? pending : 0),
                const SizedBox(height: 3),
                _framedHp(enemy.currentHealth, enemy.maxHealth,
                    holdId: 'e:${enemy.key}',
                    pending: enemy.isAlive ? pending : 0,
                    statuses: enemy.statusEffects,
                    executeLine: enemy.isAlive && !boss),
                // Three foes: the die chip, then the intent on a line of
                // its own, so neither is cut.
                if (_enemies.length >= 3) ...[
                  if (next.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Row(children: next),
                  ],
                  if (intent != null) ...[
                    const SizedBox(height: 3),
                    intent,
                  ],
                ] else if (next.isNotEmpty || intent != null) ...[
                  const SizedBox(height: 3),
                  Row(children: [
                    ...next,
                    if (next.isNotEmpty && intent != null)
                      const SizedBox(width: 4),
                    if (intent != null) Expanded(child: intent),
                  ]),
                ],
                if (marks.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  _framedIcons(marks, h: 20),
                ],
              ]),
        ),
      ),
    );
    return _withDamagePopup(
      plate,
      show: _lastDamagedEnemyKey == enemy.key &&
          _lastEnemyDamageTaken > 0 &&
          _payoffWord == null,
      amount: _lastEnemyDamageTaken,
    );
  }

  /// The hero's small plate: the name, the health with the blow on its way,
  /// the guard and the marks.
  Widget _framedHeroPlate(_PartyMember member, Map<String, dynamic> items) {
    final picked = _dieLocks.selected == member.id && !_isDieLocked(member.id);
    final healAim = _dieLocks.selected;
    final healer = healAim == null ? null : _memberById(healAim);
    final healed = healer != null &&
        healAim != member.id &&
        _healAimable(healAim) &&
        _healTargetFor(healer).id == member.id;
    final scaling = equipmentScalingBonusFor(
      member.equippedItemIds,
      items,
      strength: member.strength,
      dexterity: member.dexterity,
      constitution: member.constitution,
      intelligence: member.intelligence,
    );
    final armor = member.armor +
        equipmentBonusFor(member.equippedItemIds, items, 'armor') +
        scaling.armorBonus;
    final damage = member.baseDamage +
        equipmentBonusFor(member.equippedItemIds, items, 'attackDamage') +
        scaling.damageBonus;
    final icons = _partyEffectIcons(member);
    final breakdown = _incomingBreakdown(member, items);
    final marks = <Widget>[
      if (armor > 0 || _armourMeterOn)
        InkArmourChip(
            key: const Key('framed_armour'),
            value: armor,
            tip: tr(ref, 'armour_guard_tip')),
      ...icons,
    ];
    return GestureDetector(
      key: Key('party_slot_${member.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: () {
        final aim = _dieLocks.selected;
        if (aim != null && _healAimable(aim)) {
          _update(() => _setHealTarget(aim, member.id));
          return;
        }
        _showTowerHeroSheet(member, armor, damage, icons);
      },
      onLongPress: () => _showTowerHeroSheet(member, armor, damage, icons),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.fromLTRB(6, 4, 6, 5),
        decoration: _framedPlateLook(picked
            ? Palette.goldDark
            : healed
                ? const Color(0xFFD9457A)
                : null),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // No name: the hero is the one seen from behind.
              Align(
                alignment: Alignment.centerRight,
                child: _framedHpNumber(member.currentHealth, member.maxHealth,
                    holdId: 'p:${member.id}', pending: breakdown.net),
              ),
              const SizedBox(height: 3),
              _framedHp(member.currentHealth, member.maxHealth,
                  holdId: 'p:${member.id}',
                  pending: breakdown.net,
                  statuses: member.statusEffects),
              if (marks.isNotEmpty || _canParry(member)) ...[
                const SizedBox(height: 3),
                Row(children: [
                  Flexible(child: _framedIcons(marks, h: 22)),
                  if (_canParry(member))
                    SizedBox(
                        height: 30,
                        child: FittedBox(child: _buildParryChip(member))),
                ]),
              ],
            ]),
      ),
    );
  }

  // --- The dice row and the bottom row ------------------------------------

  /// Reroll, the dice board (the die thrown small) and Confirm, or Roll.
  Widget _framedDiceRow(
      Widget board,
      List<_PartyMember> acting,
      bool anyDieAvailable,
      Map<String, dynamic> dice,
      Map<String, dynamic> skills,
      Map<String, dynamic> items) {
    final rollsLeft = _rollCap - _rollCount;
    final allLocked = acting.isNotEmpty &&
        acting.every((a) => _lockedActorIds.contains(a.id));
    ButtonStyle tight(ButtonStyle? s) => (s ?? const ButtonStyle()).copyWith(
        minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
        padding:
            const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 6)));
    Widget side(Widget child) => SizedBox(
        width: 88, child: Center(child: SizedBox(height: 44, child: child)));
    final Widget left = _awaitingDecision
        ? side(OutlinedButton.icon(
            style: tight(OutlinedButtonTheme.of(context).style),
            icon: const Icon(Icons.refresh, size: IconSize.s16),
            onPressed: (_rolling ||
                    _foePhase ||
                    _foeTurn ||
                    rollsLeft <= 0 ||
                    allLocked)
                ? null
                : () {
                    if (_justHurried) return;
                    _rollDice(dice, skills, items);
                  },
            label: _oneLine('${tr(ref, 'reroll_button')} ($rollsLeft)')))
        : const SizedBox(width: 88);
    final Widget right = _awaitingDecision
        ? side(ElevatedButton.icon(
            style: tight(ElevatedButtonTheme.of(context).style),
            icon: const Icon(Icons.check, size: IconSize.s16),
            onPressed: (_rolling || _foesBusy || !_allTargetsPicked)
                ? null
                : () {
                    if (_justHurried) return;
                    _confirmRoll(skills, items);
                  },
            label: _oneLine(tr(ref, 'confirm_roll_button'))))
        : side(ElevatedButton.icon(
            style: tight(ElevatedButtonTheme.of(context).style),
            icon: const Icon(Icons.casino, size: IconSize.s16),
            onPressed: (!anyDieAvailable ||
                    _rolling ||
                    _settlingRound ||
                    _landing ||
                    _foePhase ||
                    _foeTurn)
                ? null
                : () {
                    if (_justHurried) return;
                    _rollDice(dice, skills, items);
                  },
            label: _oneLine(tr(ref, 'roll_dice_button'))));
    // One plain dark strip the whole width: the board under the die is the
    // same dark, so no square shows behind it.
    return Container(
      height: _framedDiceRowH,
      color: inkDeep,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        GestureDetector(
            key: const Key('fight_grey_row'),
            behavior: HitTestBehavior.translucent,
            onTap: _greyRowTap,
            child: left),
        Expanded(child: board),
        GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _greyRowTap,
            child: right),
      ]),
    );
  }

  /// The potion, the gauge and the spells on one row.
  Widget _framedBottomRow(PlayerSession session, Map<String, dynamic> skills,
      Map<String, dynamic> items) {
    if (_over) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        child: _buildReturnButton(),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 2, 8, 6),
      child: Row(children: [
        SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: _buildConsumableButton(
              icon: Icons.local_drink,
              count: session.potionCount,
              tooltip: tr(ref, 'potion_button_prefix'),
              enabled: session.potionCount > 0 && !_rolling && !_foesBusy,
              onTap: _usePotion,
            ),
          ),
        ),
        if (_party.first.statusEffects.isNotEmpty)
          SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: _buildConsumableButton(
                icon: Icons.healing,
                count: session.antidoteCount,
                tooltip: tr(ref, 'antidote_button_prefix'),
                enabled: session.antidoteCount > 0 && !_rolling && !_foesBusy,
                onTap: _useAntidote,
              ),
            ),
          ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ..._buildCoreBar(),
              _buildManaRow(session, skills, items),
            ],
          ),
        ),
      ]),
    );
  }
}

/// The hero's part of the container: under the slanted gutter.
class _FramedLowerClip extends CustomClipper<Path> {
  _FramedLowerClip(this.mid);
  final double mid;

  @override
  Path getClip(Size size) {
    final (l, r) = _framedGutterYs(size, mid: mid);
    return Path()
      ..moveTo(0, l)
      ..lineTo(size.width, r)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_FramedLowerClip old) => old.mid != mid;
}

/// The hero seen from behind in his own colours (the boss scene's frame goes
/// through the Tower's ink): [height] tall, standing on its box's foot.
class _FramedHeroBack extends StatelessWidget {
  const _FramedHeroBack({super.key, required this.asset, required this.height});

  final String asset;
  final double height;

  static final Map<String, Future<BossFrame>> _frames = {};

  static Future<BossFrame> _load(String asset) async {
    final bytes = await rootBundle.load(asset);
    final image = await decodeImageFromList(bytes.buffer.asUint8List());
    final data = (await image.toByteData())!.buffer.asUint8List();
    var minX = image.width, minY = image.height, maxX = -1, maxY = -1;
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        if (data[(y * image.width + x) * 4 + 3] > 8) {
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
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: FutureBuilder<BossFrame>(
          future: _frames.putIfAbsent(asset, () => _load(asset)),
          builder: (context, snap) {
            final f = snap.data;
            if (f == null) return SizedBox(height: height);
            return SizedBox(
              width: height * f.box.width / f.box.height,
              height: height,
              child: CustomPaint(painter: _FramedHeroPainter(f)),
            );
          },
        ),
      );
}

class _FramedHeroPainter extends CustomPainter {
  _FramedHeroPainter(this.frame);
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
  bool shouldRepaint(_FramedHeroPainter old) => old.frame != frame;
}
