part of '../fight_screen.dart';

/// The effects panel and glossary in their tall version (the user's choice,
/// 30 December 2026: "Tall panel"): the panel grows over the hero up to the
/// foes' plates when its rows need it, the glossary opens from there. The
/// foes and their plates stay in sight. Off: both keep under every fighter.
bool fightInfoTall = true;

/// The plates' effects panel and the effects glossary (562,
/// fight_glossary_view.dart): what acts on a fighter now, from the fight's
/// own state; the glossary scoped to the player's calling, sky and ground.
extension _FightEffectsRows on _FightScreenState {
  /// A fighter's statuses as panel rows: icon, name, its figure, the turns
  /// left (none for stacks, kept until used), its sentence now.
  List<FightEffectRow> _statusRows(List<StatusEffect> effects,
      {bool you = false}) {
    final plates = _plateStatuses(effects);
    return [
      for (final (i, s) in effects.indexed)
        FightEffectRow(
          icon: plates[i].icon,
          color: plates[i].color,
          name: plates[i].tip,
          figure: switch (s.type) {
            StatusEffectType.chill ||
            StatusEffectType.shock =>
              '${stacksOf(effects, s.type)}/${stacksToTrigger(s.type, sky: _sky)}',
            StatusEffectType.burn =>
              '${nextTickFor(effects, s.type, sky: _sky).amount}',
            StatusEffectType.stun || StatusEffectType.frozen => null,
            // A share of each hit: said as one ("−30%").
            StatusEffectType.weaken => '\u2212${s.magnitude}'
                '${ref.read(appLanguageProvider) == AppLanguage.fr ? '\u00a0%' : '%'}',
            _ => '${s.magnitude}',
          },
          turns: s.type == StatusEffectType.burn
              ? nextTickFor(effects, s.type, sky: _sky).turnsLeft
              : s.remainingTurns >= 1000
                  ? null
                  : s.remainingTurns,
          // The hero's own panel speaks to the player.
          line: tr(ref, 'glossary_${_glossaryIdOf(s)}_${you ? 'you' : 'line'}'),
          glossaryId: _glossaryIdOf(s),
        ),
    ];
  }

  String _glossaryIdOf(StatusEffect s) => switch (s.type) {
        StatusEffectType.poison => 'poison',
        StatusEffectType.burn => 'burn',
        StatusEffectType.chill => 'chill',
        StatusEffectType.shock => 'charge',
        StatusEffectType.frozen => 'frozen',
        StatusEffectType.stun =>
          stunChipOf(s) == FightEffect.shocked ? 'shocked' : 'stun',
        StatusEffectType.weaken => 'weaken',
      };

  /// What acts on the hero now: the calling's gauge, the block, the armour
  /// meter, then the statuses.
  List<FightEffectRow> _heroEffectRows(_PartyMember hero,
          [Map<String, dynamic>? items]) =>
      [
        if (_core.core == ProfessionCore.fury && _core.fury > 0)
          FightEffectRow(
              icon: Icons.local_fire_department,
              color: Palette.warnRed,
              name: tr(ref, 'fury_label'),
              figure: '${_core.fury}',
              line: tr(ref, 'glossary_fury_line'),
              glossaryId: 'fury'),
        if (_core.core == ProfessionCore.watchfire && _core.fire > 0)
          FightEffectRow(
              icon: Icons.fireplace,
              color: fxAffliction,
              name: tr(ref, 'watchfire_label'),
              figure: '${_core.fire}',
              line: tr(ref, 'glossary_watchfire_line'),
              glossaryId: 'watchfire'),
        if (_inker && _inkerEdge > 0)
          FightEffectRow(
              icon: Icons.content_cut,
              color: inkPaper,
              name: tr(ref, 'edge_label'),
              figure: '$_inkerEdge/$inkerEdgeTop',
              line: tr(ref, 'glossary_edge_line'),
              glossaryId: 'edge'),
        if (_tracker && _trackerAim > 0)
          FightEffectRow(
              icon: Icons.gps_fixed,
              color: inkGold,
              name: tr(ref, 'aim_label'),
              figure: '$_trackerAim/$trackerAimTop',
              line: tr(ref, 'glossary_aim_line'),
              glossaryId: 'aim'),
        if (_momentum > 0)
          FightEffectRow(
              icon: Icons.double_arrow,
              color: inkGold,
              name: tr(ref, 'glossary_momentum'),
              figure: '$_momentum/$_momentumNeeded',
              line: tr(ref, 'glossary_momentum_line'),
              glossaryId: 'momentum'),
        if (hero.block > 0)
          FightEffectRow(
              icon: Icons.shield,
              color: fxGuard,
              name: tr(ref, 'effect_block_label'),
              figure: '${hero.block}',
              line: tr(ref, 'glossary_block_line'),
              glossaryId: 'block'),
        if (_armourMeterOn && hero.armourMeter > 0)
          FightEffectRow(
              icon: Icons.security,
              color: fxGuard,
              name: tr(ref, 'glossary_armour_meter'),
              figure:
                  '${hero.armourMeter}/${max(hero.armourOpening, hero.armourMeter)}',
              line: tr(ref, 'glossary_armour_meter_line'),
              glossaryId: 'armour_meter'),
        ..._statusRows(hero.statusEffects, you: true),
        ..._heritageHeroRows(),
        // The poison or the burn the plate counts in its loss that the hero
        // does not carry yet: a foe's blow lays it (the plate's sign, said).
        if (items != null) ...?_comingTick(hero, items),
      ];

  List<FightEffectRow>? _comingTick(
      _PartyMember hero, Map<String, dynamic> items) {
    final tick = _heroTickStatus(hero, items);
    final kind = _heroLossSplit(hero, items).tickKind;
    if (tick == null || kind == null) return null;
    if (hero.statusEffects.any((e) => e.type == kind)) return null;
    return [
      FightEffectRow(
          icon: tick.icon,
          color: tick.color,
          name: tick.tip,
          figure: '${tick.count}',
          line: tr(ref, 'glossary_coming'),
          glossaryId: kind == StatusEffectType.burn ? 'burn' : 'poison'),
    ];
  }

  /// What acts on a foe now: its wind-up, guard and rally, then its
  /// statuses.
  List<FightEffectRow> _foeEffectRows(_EnemyMember e) => [
        if (e.chargedBlow != null || (e.pendingMove?.release ?? false))
          FightEffectRow(
              icon: Icons.hourglass_top,
              color: fxWindUp,
              name: tr(ref, 'glossary_windup'),
              line: tr(ref, 'glossary_windup_line'),
              glossaryId: 'windup'),
        if (e.guard > 0)
          FightEffectRow(
              icon: Icons.shield,
              color: fxGuard,
              name: tr(ref, 'glossary_guard'),
              figure: '${e.guard}',
              line: tr(ref, 'glossary_guard_line'),
              glossaryId: 'guard'),
        if (e.rallyStacks > 0)
          FightEffectRow(
              icon: Icons.campaign,
              color: Palette.warnRed,
              name: tr(ref, 'glossary_rally'),
              figure: '×${e.rallyStacks}',
              line: tr(ref, 'glossary_rally_line'),
              glossaryId: 'rally'),
        ..._statusRows(e.statusEffects),
        ..._heritageFoeRows(e),
      ];

  /// The glossary as this player reads it: the calling's gauge, what is in
  /// play on the page (statuses, the sky, the ground), the live figures.
  GlossaryScope _glossaryScope() {
    final hero = _party.firstWhere((m) => m.isPlayer, orElse: () => _party[0]);
    final inPlay = <String>{
      for (final r in _heroEffectRows(hero))
        if (r.glossaryId != null) r.glossaryId!,
      for (final e in _enemies.where((e) => e.isAlive))
        for (final r in _foeEffectRows(e))
          if (r.glossaryId != null) r.glossaryId!,
    };
    // The sky, the storm and the ground of this fight, and the calling's
    // standing rules (the Drawer's pool, the armour meter).
    final kind = _sky.pair == null ? null : _sky.kind;
    final storm = _anomaly?.anomaly.id;
    inPlay.addAll([
      if (kind != null &&
          kind != WeatherKind.clear &&
          kind != WeatherKind.cloud)
        'sky_${kind.name}',
      if (storm == 'thunderstorm') 'storm_thunder',
      if (storm == 'sandstorm') 'storm_sand',
      ...switch (_condition) {
        BattlefieldCondition.ambush => ['ground_ambush'],
        BattlefieldCondition.dark => ['ground_dark'],
        BattlefieldCondition.cramped => ['ground_cramped'],
        BattlefieldCondition.highGround => ['ground_high'],
        BattlefieldCondition.shrine => ['ground_shrine'],
        _ => const <String>[],
      },
      if (_drawer) 'ink',
      if (_armourMeterOn) 'armour_meter',
    ]);
    return GlossaryScope(
      calling: heroIdsOf(context).calling,
      // The sworn oath's entry: only with an oath that has terms (rules 38),
      // which today's main does not carry yet.
      oath: _swornOathWithTerms(),
      descent: _runIsDescent(),
      inPlay: inPlay,
      figures: {
        if (_swornOathWithTerms() case final clan?)
          'oath_$clan': {
            'a':
                '${(_runIsDescent() ? descentOathGrowDepths : towerOathGrowFloors)[0]}',
            'b':
                '${(_runIsDescent() ? descentOathGrowDepths : towerOathGrowFloors)[1]}',
          },
        'chill': {'n': '${stacksToTrigger(StatusEffectType.chill, sky: _sky)}'},
        'charge': {
          'n': '${stacksToTrigger(StatusEffectType.shock, sky: _sky)}'
        },
      },
    );
  }

  /// The clan whose oath (with gain and cost) the hero swore, or null: on
  /// today's main no oath carries terms, so none is listed.
  bool _runIsDescent() =>
      ref.read(towerProvider).value?.run?.isDescent ?? false;

  String? _swornOathWithTerms() {
    final run = ref.read(towerProvider).value?.run;
    if (run == null || !run.oathTerms) return null;
    final clan = run.mainClanId;
    return towerOathOf(clan) == null ? null : clan;
  }

  /// A plate's panel: only what acts on that fighter now; a row opens its
  /// glossary entry; [footer] reaches the foe's next move or the hero's
  /// sheet.
  void _openEffectsPanel(String name, List<FightEffectRow> rows,
      {Widget Function(VoidCallback close)? footer}) {
    Widget panel(void Function() close) => FightEffectsPanel(
          name: name,
          rows: rows,
          footer: footer?.call(close),
          onRow: (r) {
            close();
            _openGlossary(at: r.glossaryId);
          },
        );
    // As tall as its rows need, under every fighter and plate (the page's
    // rule); it scrolls past that.
    if (_simple || _colossus != null) {
      final plates = fightInfoTall ? _foePlatesBottom() : null;
      _openStripSheet<void>(
          grow: true,
          growTo: plates == null ? null : plates + 28,
          builder: (c, close) => panel(close));
      return;
    }
    _inkSheet<void>(
      context: context,
      builder: (sheetContext) =>
          SafeArea(child: panel(() => Navigator.of(sheetContext).maybePop())),
    );
  }

  /// The lowest foe plate's bottom on the overlay, or null.
  double? _foePlatesBottom() {
    double? low;
    void visit(Element e) {
      final k = e.widget.key;
      if (k is ValueKey<String> && k.value.startsWith('enemy_slot_')) {
        final box = e.renderObject;
        if (box is RenderBox && box.attached && box.hasSize) {
          final b = rectOnOverlay(context, box).bottom;
          low = low == null ? b : max(low!, b);
        }
      }
      e.visitChildren(visit);
    }

    context.visitChildElements(visit);
    return low;
  }

  void _openFoeEffects(_EnemyMember e) => _openEffectsPanel(
        e.displayName,
        _foeEffectRows(e),
        footer: (close) => _PanelLink(
            key: const Key('fight_effects_next_move'),
            icon: Icons.visibility_outlined,
            label: tr(ref, 'glossary_next_move'),
            onTap: () {
              close();
              _showEnemySheet(e);
            }),
      );

  void _openHeroEffects(_PartyMember hero, Map<String, dynamic> items) =>
      _openEffectsPanel(
        hero.displayName,
        _heroEffectRows(hero, items),
        footer: (close) => _PanelLink(
            key: const Key('fight_effects_hero_sheet'),
            icon: Icons.person_outline,
            label: tr(ref, 'glossary_hero_sheet'),
            onTap: () {
              close();
              _openHeroSheet(hero, items);
            }),
      );

  /// Every effect of a Tower or Descent fight, in play first.
  /// It takes the raised sheet's whole height (a long list), on the
  /// pages with the die strip; a plain sheet elsewhere.
  void _openGlossary({String? at}) {
    final scope = _glossaryScope();
    if (_simple || _colossus != null) {
      // The raised sheet keeps off every fighter and plate (the page's
      // rule); the list scrolls inside it.
      _openStripSheet<void>(
          raised: true,
          // On a giant's page from the top (its plate stands low there,
          // #2001), under the phone's bar and the close button.
          topAt: !fightInfoTall
              ? null
              : _colossus != null
                  ? MediaQuery.paddingOf(context).top + 48
                  : switch (_foePlatesBottom()) {
                      final b? => b + 28,
                      null => null,
                    },
          builder: (c, close) => FightGlossary(scope: scope, startAt: at));
      return;
    }
    _inkSheet<void>(
        context: context,
        builder: (sheetContext) =>
            SafeArea(child: FightGlossary(scope: scope, startAt: at)));
  }

  /// The round (i) beside the notes' button, top right: the glossary.
  /// Beside the notes button; on a tall giant's page left of its name plate
  /// (QA: there it lay on the giant's name, #2001).
  Widget _glossaryButton(EdgeInsets pad) => Positioned(
        // On a short screen a giant's plate stands low: its old place at the
        // right is free there, as on an ordinary fight (QA, 2.10.564).
        right: _colossus != null && overlaySizeOf(context).height >= 700
            ? 190
            : 46,
        top: pad.top + 2,
        child: Semantics(
          button: true,
          label: tr(ref, 'glossary_open'),
          child: InkResponse(
            key: const Key('fight_glossary_button'),
            radius: 24,
            onTap: _openGlossary,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: fxBacking,
                    shape: BoxShape.circle,
                    border: Border.all(color: fxPaper, width: 1.5),
                  ),
                  child: const Icon(Icons.info_outline,
                      size: IconSize.s16, color: fxPaper),
                ),
              ),
            ),
          ),
        ),
      );
}

/// The panel's way on: the foe's next move, the hero's sheet.
class _PanelLink extends StatelessWidget {
  const _PanelLink(
      {super.key,
      required this.icon,
      required this.label,
      required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(children: [
            Icon(icon, size: IconSize.s16, color: Palette.seamLight),
            const SizedBox(width: 10),
            Expanded(
                child:
                    Text(label, style: Theme.of(context).textTheme.titleSmall)),
            const Icon(Icons.chevron_right,
                size: IconSize.s16, color: Palette.seamLight),
          ]),
        ),
      );
}
