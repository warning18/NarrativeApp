part of '../fight_screen.dart';

/// The goblin's weapon on the simple fight page (UX, 2.10.567; the rule is
/// Core's, goblin_machine.dart): the bench beside the hero, Trigger, the
/// risk, the card a tap opens and the table a long press opens, and the two
/// shots drawn over the stage. Drawn only while the rule gives the hero a
/// machine (rules 40); the drawing is lib/widgets/goblin_bench_layer.dart.
extension _FightGoblinBench on _FightScreenState {
  /// The machine of the hero's fight, or null (not a goblin, an older
  /// climb, the story, a won fight).
  GoblinMachine? _goblinMachine() {
    if (!widget.modifiers.tower || _over || _winClears) return null;
    return peopleFightApi?.state.machine;
  }

  static String _goblinWeaponOf(String calling) => switch (calling) {
        'ranger' => 'auto_crossbow',
        'rogue' => 'stink_bomb',
        'cleric' => 'healing_machine',
        'mage' => 'ink_pump',
        _ => 'boom_hammer',
      };

  GoblinShotKind _goblinKindOf(GoblinFigure f) => switch (f) {
        GoblinFigure.damage => GoblinShotKind.damage,
        GoblinFigure.arrows => GoblinShotKind.arrows,
        GoblinFigure.poison => GoblinShotKind.poison,
        GoblinFigure.heal => GoblinShotKind.heal,
        GoblinFigure.ink => GoblinShotKind.ink,
        GoblinFigure.spell => GoblinShotKind.spell,
      };

  GoblinBenchData _goblinData(GoblinMachine m, bool canFire) {
    final now = m.shotOf(backfired: false);
    final (kind, figure) = now.headline;
    final last = m.lastShot;
    return GoblinBenchData(
        weaponId: _goblinWeaponOf(m.calling),
        parts: m.parts,
        maxParts: m.maxParts,
        riskNow: m.riskNow,
        canFire: canFire,
        kind: _goblinKindOf(kind),
        figure: figure,
        // The crossbow: how many arrows and how much each ("5 × 4").
        figureText: kind == GoblinFigure.arrows && now.arrows > 0
            ? '${now.arrows} × ${now.arrowDamage}'
            : kind == GoblinFigure.spell
                ? '+$figure'
                : null,
        spellBonus: kind == GoblinFigure.ink ? now.spellBonus : 0,
        // A weapon that does nothing yet says how many parts it lacks.
        needMoreText: m.parts > 0 && m.parts < m.minParts
            ? tr(
                    ref,
                    m.minParts - m.parts == 1
                        ? 'goblin_more_parts'
                        : 'goblin_more_parts_many')
                .replaceAll('{n}', '${m.minParts - m.parts}')
            : null,
        gainSerial: m.gainSerial,
        lastGain: max(1, m.lastGain),
        shotParts: last?.parts ?? 1,
        shotSerial: m.shotSerial,
        lastBackfired: last?.backfired ?? false);
  }

  /// The headline in words: "16 damage", "3 arrows × 4", "5 poison ...".
  String _goblinFigureText(GoblinShot s) {
    String t(String key, Map<String, Object> v) {
      var out = tr(ref, key);
      v.forEach((k, x) => out = out.replaceAll('{$k}', '$x'));
      return out;
    }

    final (kind, figure) = s.headline;
    // Nothing to give yet (a healer's first part): not "0 ink".
    if (figure == 0) return tr(ref, 'goblin_nothing_yet');
    return switch (kind) {
      GoblinFigure.damage => t(
          figure == 1 ? 'goblin_g_damage_one' : 'goblin_g_damage',
          {'n': figure}),
      GoblinFigure.arrows => t(
          s.arrows == 1 ? 'goblin_g_arrows_one' : 'goblin_g_arrows',
          {'n': s.arrows, 'd': s.arrowDamage}),
      GoblinFigure.poison => t(
          s.poisonTurns == 1 ? 'goblin_g_poison_one' : 'goblin_g_poison',
          {'n': figure, 't': s.poisonTurns}),
      GoblinFigure.heal => t('goblin_g_heal', {'n': figure}),
      GoblinFigure.ink => t('goblin_g_ink', {'n': figure}),
      GoblinFigure.spell => t('goblin_g_spell', {'n': figure}),
    };
  }

  /// What a shot adds to its figure, in words (the extras), without the
  /// headline; and what a backfire costs the hero.
  List<String> _goblinExtraList(GoblinShot s, {bool numbers = true}) {
    String t(String key, Object n) => tr(ref, key).replaceAll('{n}', '$n');
    String stat(String key, int n) => tr(ref, 'goblin_x_stat')
        .replaceAll('{s}', tr(ref, key))
        .replaceAll('{n}', '$n');
    return [
      if (numbers && s.sweep > 0) t('goblin_x_sweep', s.sweep),
      if (s.breaksGuard) tr(ref, 'goblin_x_breaks_guard'),
      if (s.stuns) tr(ref, 'goblin_x_stuns'),
      if (s.spills) tr(ref, 'goblin_x_spills'),
      if (s.pierces) tr(ref, 'goblin_x_pierces'),
      if (s.weaken > 0) t('goblin_x_weaken', s.weaken),
      if (s.cleanses) tr(ref, 'goblin_x_cleanses'),
      if (s.block > 0) t('goblin_x_block', s.block),
      if (numbers && s.spellBonus > 0) t('goblin_x_spell', s.spellBonus),
      if (s.strength > 0) stat('strength_label', s.strength),
      if (s.dexterity > 0) stat('dexterity_label', s.dexterity),
      if (s.wisdom > 0) stat('wisdom_label', s.wisdom),
    ];
  }

  /// The figures that grow with every part (the blow on the other foes, the
  /// next spell's bonus), as words.
  List<String> _goblinGrowing(GoblinShot s) {
    String t(String key, Object n) => tr(ref, key).replaceAll('{n}', '$n');
    return [
      if (s.sweep > 0) t('goblin_x_sweep', s.sweep),
      if (s.spellBonus > 0) t('goblin_x_spell', s.spellBonus),
    ];
  }

  /// What a table row adds: at 3, 5 and 7 parts the extras it has and the
  /// step before had not; on any row the growing figures that differ from the
  /// row before (first seen, or changed). The figure the column already shows
  /// (a pump's next spell when the ink is nothing yet) is not said twice.
  String _goblinGain(GoblinMachine m, int n) {
    final joins = <String>[];
    if (goblinExtraAt.contains(n)) {
      final before =
          _goblinExtraList(m.shotAt(n - 1, backfired: false), numbers: false)
              .toSet();
      joins.addAll(
          _goblinExtraList(m.shotAt(n, backfired: false), numbers: false)
              .where((w) => !before.contains(w)));
    }
    final prev = n > 1
        ? _goblinGrowing(m.shotAt(n - 1, backfired: false)).toSet()
        : <String>{};
    joins.addAll(_goblinGrowing(m.shotAt(n, backfired: false))
        .where((w) => !prev.contains(w)));
    return joins.join(', ');
  }

  List<String> _goblinCostList(GoblinShot s) {
    String t(String key, Object n) => tr(ref, key).replaceAll('{n}', '$n');
    return [
      if (s.hurt > 0) t('goblin_c_hurt', s.hurt),
      if (s.halvesGuard) tr(ref, 'goblin_c_halves_guard'),
      if (s.aimLost > 0) t('goblin_c_aim', s.aimLost),
      if (s.selfPoison > 0) t('goblin_c_self_poison', s.selfPoison),
      if (s.foesHealed > 0) t('goblin_c_foes_healed', s.foesHealed),
      if (s.inkLost >= 99)
        tr(ref, 'goblin_c_ink_all')
      else if (s.inkLost > 0)
        t('goblin_c_ink_lost', s.inkLost),
      if (s.strength < 0)
        tr(ref, 'goblin_c_stat')
            .replaceAll('{s}', tr(ref, 'strength_label'))
            .replaceAll('{n}', '${-s.strength}'),
    ];
  }

  String _goblinPartsText(int n) =>
      tr(ref, n == 1 ? 'goblin_part_one' : 'goblin_part_many')
          .replaceAll('{n}', '$n');

  List<GoblinBenchRow> _goblinNowRows(GoblinMachine m) {
    final now = m.shotOf(backfired: false);
    final back = m.shotOf(backfired: true);
    // One line each, left-aligned with the figures.
    final spellLine =
        tr(ref, 'goblin_x_spell').replaceAll('{n}', '${now.spellBonus}');
    GoblinBenchRow line(String text) => (
          label: '',
          value: text,
          value2: '',
          note: '',
          lit: false,
          // The spell bonus wears its spray, ink the counter's own mark.
          mark: now.spellBonus > 0 && text == spellLine
              ? GoblinShotKind.spell
              : null
        );
    // A pump whose figure is the next spell's bonus says it once, as the
    // figure.
    final extras = [
      for (final e in _goblinExtraList(now))
        if (!(now.headline.$1 == GoblinFigure.spell && e == spellLine)) e,
    ];
    final costs = _goblinCostList(back);
    return [
      (
        label: tr(ref, 'goblin_parts'),
        value: tr(ref, 'goblin_parts_of')
            .replaceAll('{n}', '${m.parts}')
            .replaceAll('{m}', '${m.maxParts}'),
        value2: '',
        note: '',
        lit: false,
        mark: null
      ),
      (
        label: tr(ref, 'goblin_now'),
        value: _goblinFigureText(now),
        value2: '',
        note: '',
        lit: true,
        mark: switch (now.headline.$1) {
          GoblinFigure.ink => GoblinShotKind.ink,
          GoblinFigure.spell => GoblinShotKind.spell,
          _ => null,
        }
      ),
      for (final e in extras) line(e),
      (
        label: tr(ref, 'goblin_backfire_now'),
        value: '${m.riskNow} %',
        value2: '',
        note: '',
        lit: true,
        mark: null
      ),
      for (final c in costs) line(c),
    ];
  }

  /// The table's figure: the headline's number; with poison, its turns too
  /// (at 2 and 5 parts they are all that grows).
  String _goblinTableFigure(GoblinShot s, GoblinFigure kind) {
    final figure = switch (kind) {
      GoblinFigure.damage => s.damage,
      GoblinFigure.arrows => s.arrows * s.arrowDamage,
      GoblinFigure.poison => s.poison,
      GoblinFigure.heal => s.heal,
      GoblinFigure.ink => s.ink,
      GoblinFigure.spell => s.spellBonus,
    };
    // The column is the weapon's own figure: a row that gives none yet is a
    // dash (the next spell's bonus is in the "gains" note, not under Ink).
    if (figure == 0) return '–';
    return kind == GoblinFigure.poison
        ? '$figure · ${s.poisonTurns}'
        : '$figure';
  }

  /// The column's figure: what the weapon gives at its top (a healer's first
  /// part gives nothing yet, yet its column is Heal).
  GoblinFigure _goblinMainKind(GoblinMachine m) =>
      m.shotAt(m.maxParts, backfired: false).headline.$1;

  List<GoblinBenchRow> _goblinTableRows(GoblinMachine m) => [
        for (var i = 1; i <= m.maxParts; i++)
          (
            label: _goblinPartsText(i),
            value: _goblinTableFigure(
                m.shotAt(i, backfired: false), _goblinMainKind(m)),
            value2: '${m.riskAt(i)} %',
            note: _goblinGain(m, i),
            lit: i == m.parts,
            mark: null
          ),
      ];

  /// The table's column heads: parts, what the figure is, the risk.
  (String, String, String) _goblinTableHeads(GoblinMachine m) {
    final kind = _goblinMainKind(m);
    return (
      tr(ref, 'goblin_parts'),
      tr(ref, 'goblin_h_${kind.name}'),
      tr(ref, 'goblin_risk_word'),
    );
  }

  /// The bench and its shots, in the stage (after the plates): beside the
  /// hero, its foot a little above his plate.
  List<Widget> _goblinStage(Size box, EdgeInsets pad) {
    // Listens to the rule's ticks: the machine may come and its parts grow
    // between two page builds.
    final api = peopleFightApi;
    if (!widget.modifiers.tower || api == null) return const [];
    if (api.state.rule != PeopleRule.goblin) return const [];
    final sc = _sceneScales(box);
    final far = _farOf(box);
    final heroFeet =
        box.height - pad.bottom - _dieZoneOf(box) - _heroGapOf(box);
    final halfWidth = _nativeHero()?.halfWidth ??
        heroHalfWidthPx(heroIdsOf(context).race, heroIdsOf(context).calling);
    // The hero's plate (fight_simple.dart's): its left edge and its bottom.
    final plateLeft = box.width * .22 + halfWidth * sc.k + 4;
    final plateBottom = min(max(heroFeet - 18 * sc.k, far + 70), heroFeet);
    final compact = box.height < 700;
    // The squares stand in a row under the machine, ten dp, on every screen.
    const below = 10.0;
    // The machine's foot stands 57 dp over the plate's bottom edge (46 on a
    // short screen, where the squares go under it and Trigger stays clear of
    // the foes' feet); the picture's last three rows are under it.
    // The plate grows with the text size: the machine's foot stands as much
    // higher (a short screen; the taller screens have the room).
    final scaleUp = MediaQuery.textScalerOf(context).scale(10) / 10 - 1;
    final lift = compact
        ? 48.0 + 30 * scaleUp.clamp(0.0, 0.6)
        : 57.0 + 30 * scaleUp.clamp(0.0, 0.3);
    final bottom = box.height - (plateBottom - (lift - 4) + below);
    final foes = _enemies;
    final spots = _foeSpots(box);
    final hero = Offset(box.width * .22, heroFeet - 24);
    return [
      ValueListenableBuilder<int>(
          valueListenable: _peopleTick,
          builder: (context, _, __) {
            final m = _goblinMachine();
            if (m == null) return const SizedBox.shrink();
            return Positioned.fill(
                child: GoblinBenchLayer(
                    data: _goblinData(m, api.canFire()),
                    trigger: tr(ref, 'goblin_trigger'),
                    onTrigger: api.fire,
                    buyLabel: api.canBuyPart()
                        ? tr(ref, 'goblin_buy')
                            .replaceAll('{n}', '$goblinPartPrice')
                        : null,
                    onBuy: api.buyPart,
                    compact: compact,
                    left: plateLeft,
                    bottom: compact
                        ? bottom - GoblinBench.dropCompact
                        : bottom -
                            (GoblinBench.tallShift +
                                9 * GoblinBench.growOf(context)),
                    hero: hero,
                    foesAt: () => [
                          for (final (i, e) in foes.indexed)
                            if (e.isAlive && i < spots.length)
                              Offset(spots[i].cx, spots[i].feetY),
                        ],
                    foeAt: () {
                      final key = api.targetKey();
                      for (final (i, e) in foes.indexed) {
                        if (e.key == key && i < spots.length) {
                          return Offset(spots[i].cx, spots[i].feetY);
                        }
                      }
                      return foes.isEmpty || spots.isEmpty
                          ? null
                          : Offset(spots.first.cx, spots.first.feetY);
                    },
                    cardTitle: tr(ref,
                        'goblin_bench_weapon_${_goblinWeaponOf(m.calling)}'),
                    nowRows: () => _goblinNowRows(m),
                    tableTitle: tr(ref,
                        'goblin_bench_weapon_${_goblinWeaponOf(m.calling)}'),
                    tableHeads: _goblinTableHeads(m),
                    tableRows: () => _goblinTableRows(m)));
          }),
    ];
  }
}
