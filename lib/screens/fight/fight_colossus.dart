part of '../fight_screen.dart';

/// The colossus fights (the user's layout, 23-24 Dec 2026): a giant that fills
/// the whole screen, a small hero on its ledge, one thin line each, and the
/// dark strip under the ledge for the die. Look only: the rules, the numbers,
/// the dice and the foes' turns are the fight's own (this page calls the same
/// handlers as the bottom bar).
enum _Colossus { titan, statue, hollow, judge, lantern, shroud }

/// The sky above a colossus plate (360 x 640 dp, never stretched) on a screen
/// [height] dp tall: a third of the spare height, at most 100 dp. Under
/// 700 dp it is negative: the plate's top is cut so the die's buttons keep
/// their 48 dp and their words, but never into the giant's head (the
/// Root-Crowned's crown starts 4 dp from the plate's top, the Caged Flame's
/// cage 34).
double _colossusSkyH(double height, _Colossus kind) => height < 700
    ? -min(
        min(700 - height, 56.0),
        switch (kind) {
          _Colossus.titan => 18.0,
          _Colossus.lantern => 30.0,
          _Colossus.hollow => 34.0,
          _Colossus.shroud => 46.0,
          _Colossus.judge || _Colossus.statue => 56.0,
        })
    : min(max(0.0, height - 640) * .25, 100.0);

/// The Blank Judge standing (Art's hand-off giant-judge-standing, v2.10.558):
/// nine 180 x 320 frames (`judge_standing_9f.png`), a 24 s loop of 240 steps of
/// 100 ms: two slow breaths with 5 s of stillness after each. The step list as
/// (frame, steps) runs; frame 0 is the still (`judge_standing.png`).
const List<(int, int)> judgeStandingRuns = [
  (0, 15),
  (1, 2),
  (2, 5),
  (3, 1),
  (4, 25),
  (5, 6),
  (6, 2),
  (7, 2),
  (0, 6),
  (8, 8),
  (0, 63),
  (1, 2),
  (2, 5),
  (3, 1),
  (4, 25),
  (5, 6),
  (6, 2),
  (7, 2),
  (0, 6),
  (8, 8),
  (0, 48),
];

/// The loop's length in steps (240 of 100 ms).
int get judgeStandingSteps => judgeStandingRuns.fold(0, (a, r) => a + r.$2);

/// The frame of the Judge's standing loop at [step] (0 to 239, wrapping).
int judgeStandingFrameAt(int step) {
  var t = step % judgeStandingSteps;
  for (final (frame, n) in judgeStandingRuns) {
    if (t < n) return frame;
    t -= n;
  }
  return 0;
}

/// Art's standing loop of [kind] (v2.10.560: the lantern, Morrow, the hooded
/// giant and the Void Sovereign), null for the others (the Judge has his own
/// strip above, the Titan none yet).
GiantLoop? _loopOf(_Colossus kind) => switch (kind) {
      _Colossus.lantern => giantLoops['lantern'],
      _Colossus.statue => giantLoops['morrow'],
      _Colossus.shroud => giantLoops['shroud'],
      _Colossus.titan => giantLoops['titan'],
      _Colossus.hollow => giantLoops['void'],
      _ => null,
    };

/// The colossus of [enemyId] (Tower floors 20 and 30, Descent depth 18), or null.
_Colossus? _colossusOf(String enemyId, {int floor = 0}) => switch (enemyId) {
      'descent_waking_finger' => _Colossus.titan,
      'tower_lantern_giant' => _Colossus.lantern,
      'tower_banner_shroud' => _Colossus.shroud,
      // The Blank Judge: the legate on the Tower's floor 10 only.
      'inquisition_legate' when floor == 10 => _Colossus.judge,
      'claimant_morrow' => _Colossus.statue,
      'void_sovereign' => _Colossus.hollow,
      _ => null,
    };

/// Which colossus page a fight uses, by name ('titan', 'statue', 'hollow'), or
/// null: only a Tower or Descent fight ([tower]: the Tower's modifiers, the
/// Descent's too) against one of the three giants alone. The story has foes
/// of the same ids (claimant_morrow, void_sovereign) and keeps its page.
String? colossusPageOf(String enemyId,
    {required bool tower, required int foes, int floor = 0}) {
  if (!tower || foes != 1) return null;
  return _colossusOf(enemyId, floor: floor)?.name;
}

extension _FightColossus on _FightScreenState {
  _Colossus? get _colossus {
    final run = ref.read(towerProvider).value?.run;
    final name = colossusPageOf(_enemies.isEmpty ? '' : _enemies.first.enemyId,
        tower: widget.modifiers.tower,
        foes: _enemies.length,
        floor: run == null || run.isDescent ? 0 : run.floor);
    return name == null ? null : _Colossus.values.byName(name);
  }

  Widget _buildColossusBattle(
    Map<String, dynamic> dice,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    PlayerSession session,
  ) =>
      // Laid out in the room the page really has (the app's SafeArea takes the
      // status and navigation bars off the screen's), as the simple page is.
      LayoutBuilder(
          builder: (context, c) =>
              _buildColossusBattleIn(c.biggest, dice, skills, items, session));

  Widget _buildColossusBattleIn(
    Size box,
    Map<String, dynamic> dice,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    PlayerSession session,
  ) {
    _pageBox = box;
    final kind = _colossus!;
    // A blow on a giant: the effects play at about three times their size.
    _vfx.powerScale = 3.0;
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
    final pad = MediaQuery.paddingOf(context);
    final sky = _colossusSkyH(box.height, kind);
    // The bar and the number read the same health: the one held while a
    // blow is on its way (_shownHp), never two different values.
    final foeShown = _shownHp('e:${foe.key}', foe.currentHealth);
    final foeFrac = foe.maxHealth <= 0 ? 0.0 : foeShown / foe.maxHealth;
    final unsureFoe = heroBlow > 0 && (preview?.unsureOn(foe) ?? false);
    final pale = foe.maxHealth <= 0
        ? 0.0
        : min(unsureFoe ? preview?.sureDamage ?? heroBlow : heroBlow,
                foeShown) /
            foe.maxHealth;
    final possible = foe.maxHealth <= 0 || !unsureFoe
        ? 0.0
        : (min(heroBlow, foeShown) -
                    min(preview?.sureDamage ?? heroBlow, foeShown))
                .clamp(0, foeShown) /
            foe.maxHealth;
    // What the foe will take from him, and what his own face costs him
    // (the voidkin's borrowing, a promise broken: 2.10.566).
    final incoming = _heroLossTold(hero, items) +
        (heroBlow > 0 ? preview?.selfCost ?? 0 : 0);
    // A healing face aimed at the hero: its heal, as the other page tells.
    final heroGain = _awaitingDecision &&
            !_rolling &&
            !_over &&
            !_strikerIds().contains(hero.id)
        ? (preview?.healing ?? 0)
        : 0;
    // The strip under the ledge: the plate ends at the ledge (554 dp down
    // the plate); a short screen shows less of the plate's top instead of
    // shrinking the buttons.
    final tight = box.height < 700;
    final feet = sky + 554;
    final dieZone = max(tight ? 100.0 : 150.0, box.height - feet - pad.bottom);

    Widget line(double w, double frac,
            {double pale = 0, double possible = 0, double debt = 0}) =>
        SizedBox(
            width: w,
            height: 5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                  color: fxBlood,
                  border: Border.all(color: fxOutline, width: 1)),
              child: Stack(children: [
                Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                        widthFactor: frac.clamp(0.0, 1.0),
                        heightFactor: 1,
                        child: const ColoredBox(color: fxRed))),
                if (possible > 0)
                  Positioned(
                      left: (frac - pale - possible).clamp(0.0, 1.0) * (w - 2),
                      width: min(possible, max(0.0, frac - pale)) * (w - 2),
                      top: 0,
                      bottom: 0,
                      child:
                          ColoredBox(color: fxRedPale.withValues(alpha: .42))),
                if (pale > 0)
                  Positioned(
                      left: (frac - pale).clamp(0.0, 1.0) * (w - 2),
                      width: min(pale, frac) * (w - 2),
                      top: 0,
                      bottom: 0,
                      child: const ColoredBox(color: fxRedPale)),
                // A voidkin's debt in the bar's empty part (2.10.566).
                if (debt > 0 && frac < 1)
                  Positioned(
                      key: const Key('heritage_debt'),
                      left: frac.clamp(0.0, 1.0) * (w - 2),
                      width: min(debt, 1 - frac.clamp(0.0, 1.0)) * (w - 2),
                      top: 0,
                      bottom: 0,
                      child: const FightDebtPiece()),
              ]),
            ));

    TextStyle ts(double s, {Color c = fxPaper}) => TextStyle(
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

    // The calling's gauge and its buttons, as the Tower's page draws them.
    final strip = _buildSimpleStrip(session, skills, items, ts);
    // The die strip, top to bottom: the gauge's line (tall screens), the
    // buttons and the die, the word under them on a full-width line, the
    // calling's chips. Where the dark strip is shorter it rises over the
    // ledge's front (the hero steps aside to the left).
    const wordH = 24.0;
    const rowH = 70.0;
    final dieBox = tight ? 80.0 : 84.0;
    // The Carver's arts stand at their own size: one row (50), or two where
    // four chips would not fit a narrow phone (66); other callings' buttons
    // keep their strip.
    final buttonsH = strip.buttons == null
        ? 0.0
        : _carver
            ? (_colossusArtRows ? 66.0 : 50.0)
            : (tight ? 42.0 : 50.0);
    final gaugeH = tight ? 0.0 : 46.0;
    final rowArea = tight ? rowH : max(rowH, dieBox + 4);
    final zoneH = max(dieZone, gaugeH + 4 + rowArea + wordH + buttonsH + 2);
    final heroLeft = zoneH > dieZone + 2 ? 14.0 : 52.0;
    // Above the die where it stands up over the ledge (short screens).
    final dieTop = pad.bottom + 2 + buttonsH + wordH + max(rowArea, dieBox);
    // The hero stands on the ledge; where the strip rises over it (short
    // screens) he stands on the strip's row, never behind Reroll.
    final heroFeet = min(feet, box.height - dieTop);
    final gaugeBottom = dieTop + 4;
    // On a short screen the giant's line stands over the potion rings, never
    // on them: the ring (48 dp) and its word, at the player's text size.
    final ringsTop = session.potionCount > 0
        ? pad.bottom +
            zoneH +
            4 +
            48 +
            MediaQuery.textScalerOf(context).scale(11) * 1.5 +
            6
        : 0.0;
    final plateBottom = max(gaugeBottom + (_carver ? 30 : 56), ringsTop);

    // A soft dark backing under small words over the picture (a sleeve, the
    // snow): they read on any giant.
    Widget backed(Widget child, {Key? key}) => Container(
        key: key,
        padding: const EdgeInsets.fromLTRB(6, 3, 6, 4),
        decoration: BoxDecoration(
            color: fightPlateBacking.withValues(alpha: .62),
            borderRadius: BorderRadius.circular(4)),
        child: child);

    // Statuses on one row: as many as fit, then "+N".
    Widget oneRow(List<Widget> marks, {int room = 4}) =>
        Row(mainAxisSize: MainAxisSize.min, children: [
          ...marks.take(room),
          if (marks.length > room)
            Text('+${marks.length - room}',
                key: const Key('colossus_more_marks'),
                style: fightPlateText(11)),
        ]);

    final foeNext = _plateNext(foe);
    final foeTag = _plateTag(foe);
    final foeName = foe.plateName.isNotEmpty ? foe.plateName : foe.displayName;
    final foeMarks = <Widget>[
      if (foe.guard > 0)
        FightStatusChip(FightPlateStatus(
            icon: Icons.shield,
            count: foe.guard,
            color: fxGuard,
            tip: tr(ref, 'effect_block_label'))),
      for (final s in _oathFoeMarks(_plateStatuses(foe.statusEffects)))
        FightStatusChip(s),
      for (final s in _heritageFoeMarks(foe)) FightStatusChip(s),
    ];
    final heroArmour = _armourMeterOn
        ? hero.armourMeter
        : hero.armor + equipmentBonusFor(hero.equippedItemIds, items, 'armor');
    final heroMarks = <Widget>[
      // The armour by the health, as on the Tower's page: the meter where
      // the fight plays one ("12/16", "12 → 8"), else the flat armour.
      if (heroArmour > 0 || (_armourMeterOn && hero.armourOpening > 0))
        FightArmourChip(
            key: const Key('colossus_hero_armour'),
            armour: heroArmour,
            max: _armourMeterOn ? max(hero.armourOpening, hero.armourMeter) : 0,
            after: _armourMeterOn
                ? _incomingBreakdown(hero, items).meterAfter
                : -1,
            tip: tr(ref, 'armor_label')),
      if (hero.block > 0)
        FightStatusChip(FightPlateStatus(
            icon: Icons.shield,
            count: hero.block,
            color: fxGuard,
            tip: tr(ref, 'effect_block_label'))),
      for (final s in _plateStatuses(hero.statusEffects)) FightStatusChip(s),
      // Oaths v2: the Riposte waiting, the Crows' Momentum.
      for (final s in _oathHeroMarks()) FightStatusChip(s),
      // The hero's people (2.10.565).
      for (final s in _heritageHeroMarks()) FightStatusChip(s),
    ];
    final elements = foe.isAlive ? _elementMarks(foe) : const <FightMark>[];
    final foesTurn = _foeTurn || _foePhase || _foeActing != null;
    // The giant's line: narrower on a short screen, where the plate's top is
    // cut and the head comes up beside it.
    final plateW = box.width * (tight ? .42 : .46);

    final battle = Stack(clipBehavior: Clip.hardEdge, children: [
      Positioned.fill(
          child: _ColossusScene(
              key: ValueKey('colossus_scene_$kind'),
              kind: kind,
              foeHealth: foe.currentHealth,
              heroHealth: hero.currentHealth,
              foeTurn: _foeTurn,
              striking: _foeActing == foe.key,
              hero: Offset(60 + 18, heroFeet),
              chest: Offset(box.width * .5, box.height * .41))),
      // Floors 1-10: the giant's own scene takes its zone's tone (the
      // brutalist floors around it, tower_brutal_plates.dart).
      if (_giantTone() case final tone?)
        Positioned.fill(child: IgnorePointer(child: ColoredBox(color: tone))),
      if (_heritageSkyTint() case final tint?)
        Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: pad.bottom + dieZone,
            child: tint),
      // Weather and dust lie over the giant and its picture, never over the
      // plates, the hero, the gauge or the buttons (drawn after it), nor the
      // dice strip: as on the ordinary page.
      Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: pad.bottom + dieZone,
          child: ClipRect(
              child: Stack(children: [
            Positioned.fill(child: _buildAnomalyAtmosphere()),
            Positioned.fill(child: _colossusWeather()),
            Positioned.fill(child: _towerStorm()),
          ]))),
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
                  child: GestureDetector(
                      key: const Key('colossus_foe_sheet'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _showEnemySheet(foe),
                      child: const SizedBox.expand())))),
      // The giant's line, small, top right over the sky (never over the
      // face): the rank and the name, its affixes on their own line, the thin
      // line with the aimed blow pale on it, "120 → 113", the next blow (and
      // "Heavy" with its turn), the weakness marks, then one row of statuses.
      Positioned(
          right: 8,
          // At the top right over the sky (the user's place); on a short
          // screen, where the head comes up there, low at the right over the
          // giant's body above the ledge and the potion.
          top: tight ? null : pad.top + 30,
          bottom: tight ? plateBottom : null,
          width: plateW,
          child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.15,
              child: GestureDetector(
                  key: Key('enemy_slot_${foe.key}'),
                  behavior: HitTestBehavior.opaque,
                  // A tap: what acts on it now (562); a long press: its
                  // whole sheet.
                  onTap: () => _openFoeEffects(foe),
                  onLongPress: () => _showEnemySheet(foe),
                  child: backed(Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text.rich(
                            TextSpan(children: [
                              if (foeTag != null)
                                TextSpan(
                                    text: '${foeTag.toUpperCase()} ',
                                    style: fightPlateText(11,
                                        color: inkGold,
                                        weight: FontWeight.w800)),
                              TextSpan(text: foeName),
                            ]),
                            key: const Key('colossus_foe_name'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: fightPlateText(12)),
                        if (foe.affixes.isNotEmpty)
                          Text(
                              foe.affixes
                                  .map((a) => tr(ref, affixLabelKey(a)))
                                  .join(', '),
                              key: const Key('colossus_foe_affixes'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              softWrap: false,
                              style: fightPlateText(11,
                                  color: fxPaper.withValues(alpha: .75),
                                  weight: FontWeight.w400)),
                        const SizedBox(height: 3),
                        Semantics(
                            label: '$foeName ${foe.currentHealth} / '
                                '${foe.maxHealth}',
                            child: line(plateW - 12, foeFrac,
                                pale: pale, possible: possible)),
                        const SizedBox(height: 3),
                        Wrap(
                            spacing: 4,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              FightHpText(
                                  hp: foeShown,
                                  maxHp: foe.maxHealth,
                                  preview: min(
                                      heroBlow > 0
                                          ? preview?.sureDamage ?? heroBlow
                                          : 0,
                                      foeShown),
                                  unsure: unsureFoe,
                                  previewMax:
                                      unsureFoe ? min(heroBlow, foeShown) : 0,
                                  ko: heroBlow > 0 &&
                                      (preview?.lethal ?? false)),
                              GestureDetector(
                                  key: const Key('colossus_foe_next'),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _nextBlowLine(foe),
                                  child: FightNextBlowTile(foeNext,
                                      stopped: foe.isAlive && _toldStopped(foe),
                                      eased: _heritageEased(foe),
                                      turns: foeNext.windUp
                                          ? (foe.chargedBlow != null ||
                                                  (foe.pendingMove?.release ??
                                                      false)
                                              ? 0
                                              : 1)
                                          : null)),
                              for (final m in elements)
                                Row(mainAxisSize: MainAxisSize.min, children: [
                                  Icon(m.icon,
                                      size: 12,
                                      color: m.weak
                                          ? inkGold
                                          : fxPaper.withValues(alpha: .8)),
                                  Text(m.text,
                                      maxLines: 1,
                                      softWrap: false,
                                      style: fightPlateText(11,
                                          color: m.weak
                                              ? inkGold
                                              : fxPaper.withValues(alpha: .8),
                                          weight: FontWeight.w800)),
                                ]),
                            ]),
                        if (foeMarks.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          oneRow(foeMarks, room: 5),
                        ],
                      ]))))),
      // The hero: small, on the ledge at the left; over him, on a soft
      // backing, "24/29" (with what the blow on its way takes, "−6"), the thin
      // line, then his guard and statuses on one row.
      Positioned(
          left: heroLeft,
          top: heroFeet - 150,
          height: 150,
          child: GestureDetector(
              key: const Key('colossus_hero'),
              behavior: HitTestBehavior.opaque,
              // A tap: what acts on him now (562); a long press: his sheet.
              onTap: () => _openHeroEffects(hero, items),
              onLongPress: () => _openHeroSheet(hero, items),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.15,
                        child: backed(
                            key: Key('party_slot_${hero.id}'),
                            Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // On a short screen the gauge starts at
                                  // 126: the line (its tick and heal too)
                                  // scales down whole before it, as the other
                                  // page's plate does (QA's bars guard).
                                  ConstrainedBox(
                                      constraints: BoxConstraints(
                                          maxWidth: tight
                                              ? max(40.0, 120 - heroLeft - 12)
                                              : double.infinity),
                                      child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: FightHpText(
                                              hp: _shownHp('m:${hero.id}',
                                                  hero.currentHealth),
                                              maxHp: hero.maxHealth,
                                              preview: incoming,
                                              showLoss: true,
                                              // As on the other floors' plate: the
                                              // heal of a healing face, the tick
                                              // before the coming loss (QA, 551).
                                              gain: heroGain,
                                              tick: _heroTickStatus(
                                                  hero, items)))),
                                  const SizedBox(height: 2),
                                  Semantics(
                                      label: '${hero.displayName} '
                                          '${hero.currentHealth} / '
                                          '${hero.maxHealth}',
                                      child: line(
                                          60,
                                          hero.maxHealth <= 0
                                              ? 0
                                              : hero.currentHealth /
                                                  hero.maxHealth,
                                          pale: hero.maxHealth <= 0
                                              ? 0
                                              : min(incoming,
                                                      hero.currentHealth) /
                                                  hero.maxHealth,
                                          debt: hero.maxHealth <= 0
                                              ? 0
                                              : _heritageDebt() /
                                                  hero.maxHealth)),
                                  if (heroMarks.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    oneRow(heroMarks, room: 3),
                                  ],
                                ]))),
                    const SizedBox(height: 4),
                    Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: FigureAnchorMark(
                            figure: _figureKey(hero.id),
                            ally: true,
                            child: KeyedSubtree(
                                key: _memberCardKey(hero.id),
                                child: _giantHero()))),
                  ]))),
      // The floor (or depth), the weather and the anomaly at the top left,
      // a tap explains each; whose turn it is under them.
      Positioned(
          // Beside the direct path's back arrow, as on the ordinary page.
          left: 8 + _backRoom,
          top: pad.top + 4,
          width: box.width * .46 - _backRoom,
          child: Material(
              type: MaterialType.transparency,
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_floorWord() case final f?)
                      FightCornerMarks(marks: [
                        Text(f,
                            key: const Key('colossus_floor_tag'),
                            style: ts(12, c: fxPaper)),
                      ]),
                    if (_sky.effectKey != null ||
                        _anomalyChip() != null ||
                        _ruleTags().isNotEmpty)
                      Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: FightCornerMarks(marks: [
                            if (_sky.effectKey != null)
                              GestureDetector(
                                  key: const Key('colossus_sky_tag'),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _fightNotice(context,
                                      icon: Icons.cloud_outlined,
                                      message: _skyTip() ?? ''),
                                  child: Text(
                                      tr(ref, 'weather_${_sky.kind.name}'),
                                      style: ts(12, c: fxSkyText))),
                            if (_anomalyChip() case final chip?) chip,
                            // A waiting Hex or Silence, the Tide.
                            for (final t in _ruleTags()) _ruleTagMark(t, ts),
                          ])),
                    const SizedBox(height: 6),
                    IgnorePointer(
                        child: MediaQuery.withClampedTextScaling(
                            maxScaleFactor: 1.0,
                            child: foesTurn
                                ? Text(tr(ref, 'simple_foe_turn'),
                                    key: const Key('colossus_foe_turn'),
                                    style: ts(14, c: fxWindUp))
                                : const SizedBox.shrink())),
                  ]))),
      if (_editWinButton(skills, items, pad) case final w?) w,
      // Allies stand beside the hero, each with its thin line.
      for (final (i, ally) in _party.where((m) => !m.isPlayer).indexed)
        Positioned(
            left: 60 + 52.0 * (i + 1) + 24,
            top: heroFeet - 84,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              line(
                  40,
                  ally.maxHealth <= 0
                      ? 0
                      : ally.currentHealth / ally.maxHealth),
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
      // Potions and the like: rings on the ledge at the right (48 dp); the
      // first tap says what it gives, the second drinks.
      Positioned(
          right: 6,
          bottom: pad.bottom + zoneH + 4,
          child: Row(children: [
            if (_potionArmed && session.potionCount > 0)
              Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: backed(Text(
                      '${tr(ref, 'potion_button_prefix')} '
                      '+${_potionHealAmount + _potionBonus} '
                      '${tr(ref, 'health_label').toLowerCase()} · '
                      '${tr(ref, 'simple_tap_again_drink')}',
                      key: const Key('colossus_potion_hint'),
                      style: ts(11)))),
            if (session.potionCount > 0)
              _simpleRing(
                  Icons.local_drink,
                  session.potionCount,
                  !_rolling && !_foesBusy,
                  _simplePotionTap,
                  tr(ref, 'potion_button_prefix'),
                  const Key('colossus_potion'),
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
                  const Key('colossus_antidote'),
                  ts),
            ],
          ])),
      // A win says so before the page leaves.
      if (_over && _won)
        Positioned(
            left: 0,
            right: 0,
            top: box.height * .3,
            child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 350),
                    builder: (context, t, child) =>
                        Opacity(opacity: t, child: child),
                    child: Center(
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                                color: fxBacking,
                                borderRadius: BorderRadius.circular(6)),
                            child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                child: Text(tr(ref, 'victory_prefix'),
                                    key: const Key('colossus_victory_word'),
                                    style: ts(28, c: fxPaper)))))))),
      // A change of phase, said across the scene for a moment as Victory is,
      // with what it mends: "White Out: +23".
      if (_phaseBanner case final b? when !_over)
        Positioned(
            key: ValueKey('colossus_phase_${b.seq}'),
            left: 0,
            right: 0,
            top: box.height * .3,
            child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 300),
                    builder: (context, t, child) =>
                        Opacity(opacity: t, child: child),
                    child: Center(
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                                color: fxBacking,
                                borderRadius: BorderRadius.circular(6)),
                            child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                child: Text.rich(
                                    TextSpan(children: [
                                      TextSpan(text: b.name),
                                      if (b.healed > 0)
                                        TextSpan(
                                            text: ': +${b.healed}',
                                            style: ts(26,
                                                c: Colors.lightGreenAccent)),
                                    ]),
                                    key: const Key('colossus_phase_word'),
                                    textAlign: TextAlign.center,
                                    style: ts(26, c: fxPaper)))))))),
      // What struck the party and what the ground did (the Tower page's own
      // block: "Caged Flame: 7, blocked 3", "Storm: -3", "Wellspring: Caged
      // Flame +5"), over the giant's robe (the strip's top row holds the gauge),
      // top row the dice's) it stands over the giant's robe above the ledge,
      // clear of the potion and its hint, never cut.
      if (_struckBlock(ts) case final block?)
        Positioned(
            left: tight ? 110 : 140,
            right: 8,
            bottom: tight ? plateBottom + 82 : pad.bottom + zoneH + 58,
            child: IgnorePointer(
                child: Align(
                    alignment: Alignment.bottomCenter,
                    child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.15, child: block)))),
      // The dice zone: the dark strip under the ledge, the calling's gauge
      // and the spells at its foot.
      Positioned(
          left: 0,
          right: 0,
          bottom: pad.bottom,
          height: zoneH,
          child: Material(
              key: _stripKey,
              type: MaterialType.transparency,
              child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.0,
                  child: Column(children: [
                    // The gauge on its own line at the top of the strip, as on
                    // the Tower's page (on a short screen it stands on the
                    // ledge instead, just above).
                    // On the same soft dark backing as on a short screen:
                    // the gauge reads on the snow and the stone.
                    if (!tight)
                      Padding(
                          // The Fury meter stands right of the hero (his legs are
                          // at the left, as on a short screen), never across
                          // him; the other callings' rows lie under his feet.
                          padding: EdgeInsets.only(
                              left: _carver || _oldCoreLine(ts) != null
                                  ? 136
                                  : _heroSlot(),
                              right: 12),
                          child: SizedBox(
                              height: 44,
                              child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: backed(ConstrainedBox(
                                      constraints:
                                          const BoxConstraints(maxHeight: 36),
                                      child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: _carver
                                              ? SizedBox(
                                                  width: 200,
                                                  child: _buildFuryRow(
                                                      part: 'meter'))
                                              : _oldCoreLine(ts) ??
                                                  SizedBox(
                                                      width: box.width -
                                                          _heroSlot() -
                                                          12,
                                                      height: 36,
                                                      child: strip.top))))))),
                    const Spacer(),
                    SizedBox(
                        height: rowArea,
                        child: _buildColossusDice(
                            acting,
                            dice,
                            skills,
                            items,
                            canLock,
                            anyDie,
                            rollsLeft,
                            allLocked,
                            preview,
                            heroBlow,
                            ts,
                            tight,
                            area: rowArea,
                            dieBox: dieBox)),
                    // What the die will do, on a line of its own the whole
                    // width: it scales down whole, its number never cut (the
                    // Tower page's own line); a tap gives the sum.
                    SizedBox(
                        height: wordH,
                        child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Center(
                                child:
                                    _wordLine(acting, preview, heroBlow, ts) ??
                                        const SizedBox.shrink()))),
                    if (strip.buttons != null && _carver)
                      Padding(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 2),
                          child: SizedBox(
                              height: buttonsH - 2,
                              child: _buildFuryRow(part: 'arts')))
                    else if (strip.buttons case final b?)
                      Padding(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 2),
                          child: SizedBox(
                              height: buttonsH - 2,
                              child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.center,
                                  child: SizedBox(
                                      width: box.width - 24,
                                      height: 48,
                                      child: Center(child: b)))))
                    else
                      const SizedBox(height: 2),
                  ])))),
      // On its soft backing, on one line, above the die (which stands on the
      // ledge there).
      if (tight)
        Positioned(
            // Right of the hero (his plate ends at 124) and left of the potion
            // rings: the mana and the other gauges never lie on a ring.
            left: _carver ? 136 : 126,
            right: max(
                60.0,
                12.0 +
                    (session.potionCount > 0 ? 48 : 0) +
                    (_party.first.statusEffects.isNotEmpty &&
                            session.antidoteCount > 0
                        ? 52
                        : 0)),
            bottom: gaugeBottom,
            // The Descent's older cores (Fury 0/5, Watchfire) and the mana
            // read at the other floors' size: the strip's own 44 dp line.
            height: _carver ? 28 : 54,
            child: Material(
                type: MaterialType.transparency,
                child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.0,
                    child: Align(
                        alignment: Alignment.bottomLeft,
                        child: backed(ConstrainedBox(
                            constraints:
                                BoxConstraints(maxHeight: _carver ? 22 : 48),
                            child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: _carver
                                    ? _compactFury(ts)
                                    : _oldCoreLine(ts, compact: true) ??
                                        _compactCore(ts,
                                            info: !(session.potionCount > 0 &&
                                                _party.first.statusEffects
                                                    .isNotEmpty &&
                                                session.antidoteCount >
                                                    0))))))))),
    ]);

    return PanelFxKeysScope(
        keys: _panelFxKeys,
        child: Stack(children: [
          Positioned.fill(child: battle),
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
                    onTap: _foeTrayTap)),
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
          ..._directMarks(box, MediaQuery.paddingOf(context)),
        ]));
  }

  /// The Descent's older cores on a short screen, at the other floors'
  /// size: "Fury 0/5" (or the Watchfire) on its line, the mana under it.
  /// Null for the callings with a gauge of their own.
  /// The Carver's Fury as one line of real letters (12 dp) on the short
  /// giants' page: "FUREUR 3/5", "3→1/5" while a spend is previewed; a tap
  /// says the rule.
  Widget _compactFury(TextStyle Function(double, {Color c}) ts) =>
      ValueListenableBuilder<int>(
          valueListenable: _carverTick,
          builder: (context, _, __) {
            final fury = _core.fury, spend = _furySpendPreview;
            final label = tr(ref, 'fury_label').toUpperCase();
            return GestureDetector(
                key: const Key('simple_fury_tap'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _fightNotice(context,
                    icon: Icons.local_fire_department,
                    message: tr(ref,
                        widget.modifiers.tower ? 'fury_tip_tower' : 'fury_tip'),
                    duration: const Duration(milliseconds: 4200)),
                // While a spend is previewed, what it would cost ("-2"): no
                // arrow, the pixel font has none.
                child: Row(
                    key: const Key('fury_meter'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                          '$label $fury/$furyMax'
                          '${spend > 0 ? ' \u2212$spend' : ''}',
                          key: const Key('compact_fury'),
                          maxLines: 1,
                          softWrap: false,
                          style: ts(12, c: fxWindUp)
                              .copyWith(shadows: gaugeOutline)),
                    ]));
          });

  /// The hero the player chose, seen from behind, at a whole scale of its
  /// own pixels (1.5 dp each: 66 dp for a 44 px figure, near the old 68);
  /// the old stand-in for a hero without a figure.
  /// How far from the left the gauge lines start: clear of the hero (the
  /// wide figures of the dwarves and the voidkin reach 62 dp).
  double _heroSlot() {
    final ids = heroIdsOf(context);
    return heroDollNorthAsset(ids.race, ids.calling) != null ||
            _nativeHero() != null
        ? 76
        : 64;
  }

  Widget _giantHero() {
    final ids = heroIdsOf(context);
    if (_nativeHero() case final native?) {
      return SizedBox(
          height: 68,
          child: Align(
              alignment: Alignment.bottomCenter,
              child: PixelSnap(
                  child: NativeHeroStand(
                      figure: native,
                      direction: 'north',
                      k: 1.5,
                      still: _SceneFigure(
                          asset: native.asset('north'),
                          k: 1.5 * native.scale)))));
    }
    final doll = heroDollNorthAsset(ids.race, ids.calling);
    if (doll != null) {
      return SizedBox(
          height: 68,
          child: Align(
              alignment: Alignment.bottomCenter,
              child: _SceneFigure(asset: doll, k: 1.5)));
    }
    return Image.asset('assets/visuals/colossus/hero_back.png',
        width: 36,
        height: 68,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.none);
  }

  Widget? _oldCoreLine(TextStyle Function(double, {Color c}) ts,
      {bool compact = false}) {
    final String? word = switch (_core.core) {
      ProfessionCore.fury => '${tr(ref, 'fury_label')} ${_core.fury}/$furyMax',
      // The Tower's cleric plays the Kindler: its fire bar (_compactCore),
      // as on the other pages, never the Descent's count (the user, 548).
      ProfessionCore.watchfire when !_kindler =>
        '${tr(ref, 'watchfire_label')} ${_core.fire}',
      _ => null,
    };
    if (word == null) return null;
    return Column(
        key: const Key('colossus_old_core'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(word,
              style: ts(compact ? 12 : 14, c: fxWindUp)
                  .copyWith(shadows: gaugeOutline)),
          ValueListenableBuilder<int>(
              valueListenable: _drawerTick,
              builder: (context, _, __) => compact
                  // The short giants' page: the mana as a number (gold when
                  // full), no dots, 12 dp.
                  ? Row(
                      key: _manaRowKey,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                          const Icon(manaIcon,
                              size: IconSize.s16, color: manaColor),
                          const SizedBox(width: 2),
                          Text('$_mana/$_maxMana',
                              key: const Key('compact_mana'),
                              style: ts(12,
                                  c: _mana >= _maxMana && _maxMana > 0
                                      ? inkGold
                                      : manaColor)),
                        ])
                  : _buildManaMeter()),
        ]);
  }

  /// The zone's tone over a giant of the Tower's floors 1-10; null elsewhere.
  Color? _giantTone() {
    final tower = FightPlateOverride.maybeOf(context);
    if (tower == null) return null;
    if (ref.read(towerProvider).value?.run?.isDescent ?? false) return null;
    return towerBrutalTone(tower.floor);
  }

  /// The weather over a giant: the fight's own layer, without the holes it
  /// cuts round the dice of the other pages (a hole stood at the top left
  /// here, a paler rectangle with a hard edge in the fog).
  Widget _colossusWeather() {
    final kind = _visualSky;
    if (kind == WeatherKind.clear) return const SizedBox.shrink();
    return IgnorePointer(
        child: FightBackdrop(
            key: const Key('fight_weather'),
            stage: FightPlateOverride.maybeOf(context) != null
                ? FightStage.fields
                : _stage,
            sky: kind,
            heavy: FightPlateOverride.maybeOf(context) != null,
            ground: false,
            events: false));
  }

  /// A foe's next blow as today's intent box reads it (pendingMove, at the
  /// party's tier): an hourglass and the damage for a wind-up, "?" when
  /// nothing can be read, the number after armour, resist and block for a
  /// blow read in full, else the move's category icon alone. Every number is
  /// what the hero loses to it, as his own plate says ([_toldLoss], #1920).
  ({IconData icon, String? text, bool orange}) _foeIntentMark(
      _EnemyMember foe) {
    final pending = foe.pendingMove;
    if (foe.staggered || isStunned(foe.statusEffects)) {
      return (icon: Icons.sync_problem, text: null, orange: false);
    }
    if (pending != null && pending.release && !foe.pendingSpent) {
      return (
        icon: Icons.hourglass_bottom,
        text: switch (_toldBlowRaw(foe)) { final n? => '$n', _ => null },
        orange: true
      );
    }
    // Just wound up: the blow comes in the next round.
    if (foe.chargedBlow != null &&
        pending != null &&
        categoryFor(pending.move) == MoveCategory.charge) {
      return (
        icon: Icons.hourglass_bottom,
        text: switch (_toldBlowRaw(foe)) { final n? => '$n', _ => null },
        orange: true
      );
    }
    if (pending == null || foe.pendingSpent) {
      return (icon: Icons.help_outline, text: '?', orange: false);
    }
    final tier = _shownTierFor(foe, read: widget.modifiers.foeDiceRead);
    if (tier == TelegraphTier.none) {
      return (icon: Icons.help_outline, text: '?', orange: false);
    }
    final icon = switch (categoryFor(pending.move)) {
      MoveCategory.attack => Icons.bolt,
      MoveCategory.healSelf => Icons.healing,
      MoveCategory.statusDebuff => Icons.sick,
      MoveCategory.guard => Icons.shield_outlined,
      MoveCategory.charge => Icons.hourglass_top,
      MoveCategory.rally => Icons.campaign,
      MoveCategory.tamper => Icons.auto_fix_off,
      MoveCategory.mirror => Icons.flip,
    };
    if (tier == TelegraphTier.full &&
        pending.move.intent == EnemyIntent.attack) {
      if (_toldBlowRaw(foe) case final n?) {
        return (icon: icon, text: '$n', orange: false);
      }
    }
    return (icon: icon, text: null, orange: false);
  }

  /// The die strip (the user's choice B, 24 Dec 2026): round buttons at the
  /// die's sides, 48 dp with their word under them ("Reroll 2", "Confirm");
  /// the tick throws at once, as Confirm does in every other fight. Under the
  /// die, what it will do ("Strike 5", "Heavy 20", "Heal 4").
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
    bool tight, {
    double area = 130,
    double dieBox = 80,
  }) {
    final rolled = _awaitingDecision || _rolling;
    final players = acting;
    // The die keeps its size (the thing the player reads): where the row is
    // shorter it stands up over the ledge in front of the giant; the
    // buttons keep their row. The word goes on its own line under the row.
    final cube = dieBox * .8;
    // Nobody left to roll: the round lost to a stun says so, a fight over
    // leaves an empty strip.
    if (players.isEmpty) return _roundLostLine(ts);
    final firstLockable = players.firstWhere(
        (a) => !_lockedActorIds.contains(a.id),
        orElse: () => players.first);
    final VoidCallback? rollNow = (!anyDie ||
            _rolling ||
            _settlingRound ||
            _landing ||
            _foePhase ||
            _foeTurn)
        ? null
        : () => _rollDice(dice, skills, items);
    final canConfirm =
        _awaitingDecision && !_rolling && !_foesBusy && _allTargetsPicked;
    void confirm() {
      if (players.length == 1 && !allLocked) {
        _update(() {
          if (_dieLocks.selected != firstLockable.id) {
            _tapDie(firstLockable.id);
          }
          _tapDie(firstLockable.id);
        });
      }
      _confirmRoll(skills, items);
    }

    return Semantics(
        customSemanticsActions: {
          if (canConfirm)
            CustomSemanticsAction(label: tr(ref, 'confirm_roll_button')):
                confirm,
        },
        container: false,
        child: KeyedSubtree(
            key: const Key('colossus_dice_zone'),
            child: Padding(
                padding: EdgeInsets.only(top: tight ? 2 : 6),
                child: Align(
                    alignment: Alignment.topCenter,
                    child: !rolled
                        // The same red Roll button as the ordinary page, right
                        // of the die (the die itself rolls on a tap too).
                        ? Opacity(
                            opacity:
                                (_foePhase || _foeTurn || _foesBusy) ? .45 : 1,
                            child: SizedBox(
                                height: dieBox + 16,
                                child: FightDieRow(
                                    die: _withSwapMark(
                                        GestureDetector(
                                            key: const Key('colossus_roll_die'),
                                            behavior: HitTestBehavior.opaque,
                                            onTap: rollNow,
                                            child: FittedBox(
                                                fit: BoxFit.contain,
                                                child: _buildDieTile(
                                                    players.first,
                                                    dice,
                                                    skills,
                                                    items,
                                                    false,
                                                    preview,
                                                    cube: cube,
                                                    hideName: true))),
                                        dieBox),
                                    dieSize: dieBox,
                                    deciding: false,
                                    rerollLabel: '',
                                    confirmLabel: '',
                                    rollLabel: tr(ref, 'roll_dice_button'),
                                    rollIcon: _heritageRollIcon(),
                                    onRoll: rollNow)))
                        // Reroll and Confirm: the ordinary page's own boxes,
                        // either side of the die.
                        : SizedBox(
                            height: dieBox + 16,
                            child: FightDieRow(
                                die: SizedBox(
                                    height: dieBox,
                                    child: FittedBox(
                                        fit: BoxFit.contain,
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              for (final a in players)
                                                Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 2),
                                                    child: _buildDieTile(
                                                        a,
                                                        dice,
                                                        skills,
                                                        items,
                                                        canLock,
                                                        _previewShown(
                                                            skills,
                                                            items,
                                                            ref.read(
                                                                appLanguageProvider))[a
                                                            .id],
                                                        cube: players.length > 1
                                                            ? cube * .7
                                                            : cube,
                                                        hideName: true)),
                                            ]))),
                                dieSize: dieBox,
                                deciding: true,
                                rerollLabel: '${tr(ref, 'reroll_button')} '
                                    '($rollsLeft)',
                                confirmLabel: tr(ref, 'confirm_roll_button'),
                                rollLabel: '',
                                onReroll: (_rolling ||
                                        _foePhase ||
                                        _foeTurn ||
                                        rollsLeft <= 0 ||
                                        allLocked)
                                    ? null
                                    : () => _rollDice(dice, skills, items),
                                onConfirm: canConfirm ? confirm : null))))));
  }
}

/// The picture of a colossus: Art's layers at x2, the giant breathing, its
/// hand coming down when it strikes, a short recoil when it is hurt.
class _ColossusScene extends StatefulWidget {
  const _ColossusScene(
      {super.key,
      required this.kind,
      required this.foeHealth,
      required this.heroHealth,
      required this.foeTurn,
      required this.striking,
      required this.hero,
      required this.chest});

  final _Colossus kind;
  final int foeHealth;
  final int heroHealth;

  /// The foes' turn is on: the giant's hand comes down, whatever the pace.
  final bool foeTurn;
  final bool striking;

  /// The hero's feet and the giant's chest, in the scene's dp.
  final Offset hero;
  final Offset chest;

  @override
  State<_ColossusScene> createState() => _ColossusSceneState();
}

class _ColossusSceneState extends State<_ColossusScene>
    with TickerProviderStateMixin {
  // The giants' standing loops (Art's frames and timing: the Judge's 24 s,
  // the others' in giant_loops.dart); the blows keep their own clocks.
  late final AnimationController _standing = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _loopOf(widget.kind)?.loopMs ?? 24000))
    ..repeat();
  late final AnimationController _hand = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));
  late final AnimationController _hurt = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 260));
  // The hero's blow: a slash from him to the giant; the giant's: dust at his
  // feet and a shake.
  late final AnimationController _slash = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 520));
  late final AnimationController _dust = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));
  late final AnimationController _shake = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void didUpdateWidget(_ColossusScene old) {
    super.didUpdateWidget(old);
    if ((widget.striking && !old.striking) ||
        (widget.foeTurn && !old.foeTurn)) {
      _hand.forward(from: 0);
    }
    if (widget.foeHealth < old.foeHealth) {
      _hurt.forward(from: 0);
      _slash.forward(from: 0);
    }
    if (widget.heroHealth < old.heroHealth) {
      _dust.forward(from: 0);
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    if (widget.kind == _Colossus.judge || _loopOf(widget.kind) != null) {
      _standing.dispose();
    }
    _hand.dispose();
    _hurt.dispose();
    _slash.dispose();
    _dust.dispose();
    _shake.dispose();
    super.dispose();
  }

  static const _dir = 'assets/visuals/colossus/';

  Widget _layer(String name,
          {Offset shift = Offset.zero,
          double alpha = 1,
          double scale = 1,
          Alignment about = Alignment.center}) =>
      Positioned(
          left: shift.dx * 2,
          top: shift.dy * 2,
          width: 360,
          height: 640,
          child: Opacity(
              opacity: alpha,
              child: Transform.scale(
                  scale: scale,
                  alignment: about,
                  child: Image.asset('$_dir$name.png',
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.none,
                      gaplessPlayback: true))));

  /// Frame [i] of [loop]'s sheet over the still: the cell, 2x, at the box's
  /// place (outside the box the frames are the still's own pixels).
  Widget _cell(GiantLoop loop, int i) {
    final (x, y, w, h) = loop.box;
    final rows = (loop.frames + loop.cols - 1) ~/ loop.cols;
    return Positioned(
        key: Key('${loop.name}_frame_$i'),
        left: x * 2.0,
        top: y * 2.0,
        width: w * 2.0,
        height: h * 2.0,
        child: ClipRect(
            child: OverflowBox(
                alignment: Alignment.topLeft,
                minWidth: loop.cols * w * 2.0,
                maxWidth: loop.cols * w * 2.0,
                minHeight: rows * h * 2.0,
                maxHeight: rows * h * 2.0,
                child: Transform.translate(
                    offset: Offset(-(i % loop.cols) * w * 2.0,
                        -(i ~/ loop.cols) * h * 2.0),
                    child: Image.asset('$_dir${loop.sheet}.png',
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.none,
                        gaplessPlayback: true)))));
  }

  /// A strip of four 180 x 320 frames (Art's `_4f` files), frame [i] shown.
  Widget _strip(String name, int i, {int frames = 4, Key? key}) => Positioned(
      key: key,
      left: 0,
      top: 0,
      width: 360,
      height: 640,
      child: ClipRect(
          child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: 360.0 * frames,
              maxWidth: 360.0 * frames,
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

  /// The plate's layers; [veil] darkens the plate's top edge into the colour
  /// above it, so the vault goes on up instead of ending in a flat cut.
  Widget _plate(List<Widget> Function() layers, {Color? veil}) =>
      Stack(clipBehavior: Clip.hardEdge, children: [
        ...layers(),
        if (veil != null)
          Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 120,
              child: DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          // Solid over the plate's top rows (whatever they
                          // hold), then fading into the vault.
                          stops: const [0, .6, 1],
                          colors: [veil, veil, veil.withValues(alpha: 0)])))),
      ]);

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, c) => _buildIn(context, c.biggest));

  Widget _buildIn(BuildContext context, Size size) {
    final kind = widget.kind;
    final top = switch (kind) {
      _Colossus.titan => const Color(0xFFAFC2AF),
      _Colossus.statue => const Color(0xFF131023),
      _Colossus.hollow => const Color(0xFF485A67),
      _Colossus.judge => const Color(0xFF181321),
      _Colossus.lantern => const Color(0xFF0E040F),
      _Colossus.shroud => const Color(0xFF171423),
    };
    // The plate is 360 x 640 dp, never stretched: sky above it, the dark
    // ground below, the rest of the screen's height shared between them.
    final skyH = _colossusSkyH(size.height, kind);
    final reduced = MediaQuery.of(context).disableAnimations;
    return AnimatedBuilder(
        animation: Listenable.merge([
          if (kind == _Colossus.judge || _loopOf(kind) != null) _standing,
          _hand,
          _hurt,
          _slash,
          _dust,
          _shake
        ]),
        builder: (context, _) {
          final hk = reduced ? 0.0 : sin(_hand.value * pi);
          final shakeDx = reduced
              ? 0.0
              : sin(_shake.value * pi * 10) * 5 * (1 - _shake.value);
          final recoil = reduced ? 0.0 : sin(_hurt.value * pi);
          // The Judge standing breathes on Art's own 24 s loop; the still
          // (frame 0) with Reduce Motion or the idle setting off.
          final judgeMoves = kind == _Colossus.judge &&
              !reduced &&
              heroAnimOn &&
              ProviderScope.containerOf(context).read(heroIdleAnimProvider);
          final judgeFrame = judgeMoves
              ? judgeStandingFrameAt(
                  (_standing.value * judgeStandingSteps).floor())
              : 0;
          // The other giants on Art's loops (the same gates).
          final loop = _loopOf(kind);
          final loopFrame = loop != null &&
                  !reduced &&
                  heroAnimOn &&
                  ProviderScope.containerOf(context).read(heroIdleAnimProvider)
              ? loop.frameAt((_standing.value * loop.steps).floor())
              : 0;
          final margin = max(0.0, (size.width - 360) / 2);
          Widget composite() => ColorFiltered(
              colorFilter: ColorFilter.mode(
                  Colors.white.withValues(alpha: .22 * recoil),
                  BlendMode.srcATop),
              child: Transform.translate(
                  offset: Offset(shakeDx, recoil * 2),
                  child: _plate(
                      veil: kind == _Colossus.shroud ||
                              kind == _Colossus.lantern ||
                              kind == _Colossus.judge
                          ? top
                          : null,
                      () => [
                            if (kind == _Colossus.titan) ...[
                              // The standing Titan on Art's loop: his blow is
                              // the dust, the shake and the flash, as the
                              // other giants'.
                              _layer(loop!.still),
                              _cell(loop, loopFrame),
                            ] else if (kind == _Colossus.statue) ...[
                              _layer(loop!.still),
                              _cell(loop, loopFrame),
                              // The hand is the still's own at rest.
                              if (hk > 0)
                                _layer('crumb_hand',
                                    shift: Offset(0, 14 * hk),
                                    scale: 1 + .15 * hk,
                                    about: const Alignment(.2, .2)),
                            ] else if (kind == _Colossus.judge) ...[
                              _strip('judge_standing_9f', judgeFrame,
                                  frames: 9,
                                  key: Key('judge_standing_frame_$judgeFrame')),
                            ] else if (kind == _Colossus.lantern ||
                                kind == _Colossus.shroud) ...[
                              _layer(loop!.still),
                              _cell(loop, loopFrame),
                            ] else ...[
                              _layer(loop!.still),
                              _cell(loop, loopFrame),
                              // The arm's blow stays code; at rest it is the
                              // still's own.
                              if (hk > 0)
                                _layer('hollow_arm',
                                    shift: Offset(-10 * hk, 20 * hk),
                                    scale: 1 + .2 * hk,
                                    about: const Alignment(.2, .2)),
                            ],
                          ])));
          final below = max(0.0, size.height - skyH - 640);
          Widget plateBody() => OverflowBox(
              alignment: Alignment.topCenter,
              minHeight: 0,
              maxHeight: 640 + below,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                SizedBox(height: 640, child: composite()),
                // The plate's last row, carried down to the screen's foot.
                if (below > 0)
                  SizedBox(
                      height: below,
                      child: ClipRect(
                          child: OverflowBox(
                              alignment: Alignment.topCenter,
                              minWidth: 360,
                              maxWidth: 360,
                              minHeight: 2,
                              maxHeight: 2,
                              child: Transform(
                                  alignment: Alignment.topCenter,
                                  transform:
                                      Matrix4.diagonal3Values(1, below / 2, 1),
                                  child: ClipRect(
                                      child: OverflowBox(
                                          alignment: Alignment.topCenter,
                                          minHeight: 640,
                                          maxHeight: 640,
                                          // (10 dp up from the plate's edge row)
                                          child: Transform.translate(
                                              offset: const Offset(0, -628),
                                              child: SizedBox(
                                                  width: 360,
                                                  height: 640,
                                                  child: composite())))))))),
              ]));
          return ColoredBox(
              color: const Color(0xFF0F0B15),
              child: Stack(children: [
                Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: max(0.0, skyH + 2),
                    child: ColoredBox(color: top)),
                // The plate's own top row, carried up to the screen's edge
                // (one native row stretched, so the sky has no hard edge); the
                // vaults of the Judge, the Flame and the Hood are plain dark
                // above the plate instead.
                if (skyH > 0 &&
                    kind != _Colossus.titan &&
                    kind != _Colossus.judge &&
                    kind != _Colossus.lantern &&
                    kind != _Colossus.shroud)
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
                                            _Colossus.titan =>
                                              'giant_titan_still',
                                            _Colossus.statue =>
                                              'giant_morrow_still',
                                            _Colossus.hollow =>
                                              'giant_void_still',
                                            _Colossus.judge => 'judge_standing',
                                            _Colossus.lantern =>
                                              'giant_lantern_still',
                                            _Colossus.shroud =>
                                              'giant_shroud_still',
                                          }}.png',
                                          width: 360,
                                          height: 640,
                                          fit: BoxFit.fill,
                                          filterQuality:
                                              FilterQuality.none)))))),
                // The plate stands at its own 360 dp; where the screen is wider
                // its edges are mirrored on, and below it its last row runs on
                // to the screen's foot (under the die), so the scene goes edge
                // to edge with no slab and no hard line.
                for (final side in [-1, 0, 1])
                  if (side == 0 || margin > 0)
                    Positioned(
                        left: side == 0
                            ? margin
                            : side < 0
                                ? 0
                                : margin + 360,
                        width: side == 0 ? 360 : margin,
                        top: skyH,
                        bottom: 0,
                        child: ClipRect(
                            child: OverflowBox(
                                alignment: Alignment.topLeft,
                                minWidth: 360,
                                maxWidth: 360,
                                child: Transform.translate(
                                    offset: Offset(
                                        side < 0 ? -(360 - margin) : 0, 0),
                                    child: Transform.flip(
                                        flipX: side != 0,
                                        child: plateBody()))))),
                Positioned.fill(
                    child: IgnorePointer(
                        child: CustomPaint(
                            painter: _ColossusFxPainter(
                                slash: _slash.isAnimating ? _slash.value : -1,
                                dust: _dust.isAnimating ? _dust.value : -1,
                                hero: widget.hero + Offset(shakeDx, 0),
                                chest: widget.chest)))),
              ]));
        });
  }
}

/// The dust the giant's
/// blow kicks up at his feet: whole-pixel squares, no soft shapes.
class _ColossusFxPainter extends CustomPainter {
  _ColossusFxPainter(
      {required this.slash,
      required this.dust,
      required this.hero,
      required this.chest});

  final double slash;
  final double dust;
  final Offset hero;
  final Offset chest;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    if (dust >= 0) {
      final fade = (1 - dust).clamp(0.0, 1.0);
      for (var i = 0; i < 14; i++) {
        final a = (i / 14) * pi + pi; // up and out, both sides
        final r = 8 + 46 * Curves.easeOut.transform(dust);
        final x = hero.dx + cos(a) * r * (1 + (i % 3) * .25);
        final y = hero.dy - 2 + sin(a) * r * .45 * (1 + (i % 2) * .6);
        final sz = (i % 3 == 0 ? 6.0 : 4.0);
        paint.color = const Color(0xFFD8CDB4).withValues(alpha: fade * .85);
        canvas.drawRect(
            Rect.fromLTWH((x / 2).floorToDouble() * 2,
                (y / 2).floorToDouble() * 2, sz, sz),
            paint);
      }
    }
  }

  @override
  bool shouldRepaint(_ColossusFxPainter old) =>
      old.slash != slash || old.dust != dust || old.hero != hero;
}
