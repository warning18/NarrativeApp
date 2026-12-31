part of '../fight_screen.dart';

/// The peoples' signs (fight_heritage_view.dart), drawn where the page
/// already shows marks: the plates' status row, the Roll button's icon and
/// the hero's health bar. A tap on a plate explains them in its panel.
extension _FightHeritage on _FightScreenState {
  /// What the page shows of the hero's people, or null (the story, or Core's
  /// switch off). Core's half fills it from the fight's state.
  HeritageView? _heritageView() {
    if (!widget.modifiers.tower) return null;
    if (heritageViewForTests case final v?) return v;
    // Core's read-only handle (rules 39, people_core.dart): set only while a
    // Tower fight with a people skill is open (towerPeopleSkillsLive).
    final api = peopleFightApi;
    if (api == null) return null;
    final p = api.state;
    switch (p.rule) {
      case PeopleRule.troll:
        return HeritageView(
            trollNight: p.night,
            trollRollsNow: api.rollsNow(),
            trollRollsNext: api.rollsNext(),
            trollNightNext: p.nightNext,
            trollSkyBonus: p.night ? p.nightStrikeNow : p.dayGuardNow,
            trollTurnsLeft: p.skyTurnsLeft ?? 0,
            trollCovered: p.covered);
      case PeopleRule.goblin:
        return HeritageView(
            goblinNextVersion: p.goblinVersion,
            goblinNextValue: api.goblinNextFigure());
      case PeopleRule.naga:
        if (!p.wavePending) return null;
        final extra = api.waveExtra();
        return HeritageView(
            nagaTargetKey: api.waveTargetKey(),
            nagaTargetKeys: api.waveTargetKeys(),
            nagaNextValue: api.waveFigure(),
            nagaExtra: extra,
            nagaRainHeal:
                extra == PeopleWaveExtra.rainHeal ? peopleWaveRainHeal : 0);
      case PeopleRule.human:
        if (p.lastVow case final vow?) {
          return HeritageView(
              vow: vow.kept ? HeritageVow.kept : HeritageVow.broken,
              vowBonus: vow.kept ? vow.bonus : peopleVowBonus,
              vowPrice: vow.kept ? peopleVowBroken : vow.cost);
        }
        if (!p.vowPending && !p.vowArmed) return null;
        return const HeritageView(
            vow: HeritageVow.made,
            vowBonus: peopleVowBonus,
            vowPrice: peopleVowBroken);
      case PeopleRule.voidkin:
        return p.refundPending > 0
            ? HeritageView(voidkinLent: p.refundPending)
            : null;
    }
  }

  static const _sun = Color(0xFFF2C94C);

  /// The Roll button's icon: the sun by day, the moon by night (a troll);
  /// null keeps the die.
  Widget? _heritageRollIcon() => switch (_heritageView()?.trollNight) {
        final night? => HeritageSkyIcon(
            night: night, dayColour: _sun, nightColour: fxSkyText),
        null => null,
      };

  /// The troll's night over the scene's picture (night only; the view
  /// exists only under Core's people rules).
  Widget? _heritageSkyTint() => switch (_heritageView()?.trollNight) {
        final night? => HeritageSkyTint(night: night),
        null => null,
      };

  /// The hero's native drawing (native_figure.dart), or null: a Tower or
  /// Descent climb under the peoples' rules only.
  NativeHeroFigure? _nativeHero() {
    final ids = heroIdsOf(context);
    return nativeHeroFigureOf(ids.race, ids.calling,
        peoples: widget.modifiers.tower &&
            (ref.read(towerProvider).value?.run?.peopleSkills ?? false));
  }

  /// The marks on the hero's plate: the goblin's next version, the human's
  /// vow.
  List<FightPlateStatus> _heritageHeroMarks() {
    final v = _heritageView();
    if (v == null) return const [];
    return [
      if (v.goblinNextVersion case final n?)
        n >= 3
            ? FightPlateStatus(
                icon: Icons.local_fire_department,
                count: n,
                color: Palette.warnRed,
                tip: tr(ref, 'heritage_goblin_version').replaceAll('{n}', '$n'))
            : FightPlateStatus(
                icon: Icons.build,
                count: n,
                color: inkGold,
                tip:
                    tr(ref, 'heritage_goblin_version').replaceAll('{n}', '$n')),
      if (v.vow case final vow?)
        FightPlateStatus(
          icon: Icons.flag,
          count: 0,
          color: switch (vow) {
            HeritageVow.made => inkGold,
            HeritageVow.kept => Colors.lightGreenAccent,
            HeritageVow.broken => Palette.warnRed,
          },
          tip: tr(ref, 'heritage_vow_${vow.name}'),
          custom: switch (vow) {
            HeritageVow.made => null,
            HeritageVow.kept => _flagMark(
                Colors.lightGreenAccent, '+${v.vowBonus}', Icons.check,
                key: const Key('heritage_vow_kept')),
            HeritageVow.broken => _flagMark(
                Palette.warnRed, '\u2212${v.vowPrice}', Icons.close,
                key: const Key('heritage_vow_broken')),
          },
        ),
    ];
  }

  Widget _flagMark(Color c, String figure, IconData after, {Key? key}) =>
      Row(key: key, mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.flag, size: IconSize.inline, color: c),
        Text(figure, style: fightPlateText(11, color: c)),
        const SizedBox(width: 2),
        Icon(after, size: IconSize.inline, color: c),
      ]);

  /// The naga's wave on the foe it hits next turn (each foe when it hits
  /// them all): its figure, and the rain's drop when the rain heals as it
  /// lands.
  List<FightPlateStatus> _heritageFoeMarks(_EnemyMember e) {
    final v = _heritageView();
    if (v == null || !v.naga || !e.isAlive) return const [];
    if (!v.nagaHits(e.key)) return const [];
    return [
      FightPlateStatus(
        icon: Icons.waves,
        count: v.nagaNextValue,
        color: fxSkyText,
        tip: tr(ref, 'heritage_naga'),
        custom: Row(
            key: const Key('heritage_naga_mark'),
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.waves, size: IconSize.inline, color: fxSkyText),
              Text('${v.nagaNextValue}', style: fightPlateText(11)),
              if (_waveExtraIcon(v.nagaExtra) case final icon?) ...[
                const SizedBox(width: 2),
                Icon(icon, size: IconSize.inline, color: fxSkyText),
              ],
            ]),
      ),
    ];
  }

  /// The hero's calling, when its vow has words of its own.
  String? _vowCalling() {
    final c = heroIdsOf(context).calling;
    return const {'warrior', 'mage', 'rogue', 'cleric', 'ranger'}.contains(c)
        ? c
        : null;
  }

  /// The sky's own sign on the wave (its extra), or null.
  IconData? _waveExtraIcon(PeopleWaveExtra extra) => switch (extra) {
        PeopleWaveExtra.rainHeal => Icons.water_drop,
        PeopleWaveExtra.fogWeaken => Icons.cloud,
        PeopleWaveExtra.dustStrip => Icons.blur_on,
        PeopleWaveExtra.ashBurn => Icons.local_fire_department,
        PeopleWaveExtra.snowChill => Icons.ac_unit,
        PeopleWaveExtra.none => null,
      };

  /// The voidkin's lent health, drawn on the hero's bar.
  int _heritageLent() => _heritageView()?.voidkinLent ?? 0;

  /// The hero's panel rows for the people.
  List<FightEffectRow> _heritageHeroRows() {
    final v = _heritageView();
    if (v == null) return const [];
    String rolls(int n) => tr(ref, 'heritage_rolls').replaceAll('{n}', '$n');
    return [
      if (v.trollNight case final night?)
        FightEffectRow(
          icon: night ? Icons.dark_mode : Icons.wb_sunny,
          color: night ? fxSkyText : _sun,
          name: tr(ref, night ? 'heritage_night' : 'heritage_day'),
          // The turn's rolls are fixed when it opens: a sky that turned in
          // the middle of it changes them from the next turn only.
          figure: v.trollSkyBonus > 0 && v.trollRollsNext != v.trollRollsNow
              ? null
              : rolls(v.trollRollsNow),
          line: [
            if (v.trollSkyBonus > 0) ...[
              tr(ref, night ? 'heritage_night_now' : 'heritage_day_now')
                  .replaceAll('{b}', '${v.trollSkyBonus}'),
              if (v.trollRollsNext != v.trollRollsNow)
                tr(ref, 'heritage_rolls_from_next')
                    .replaceAll('{n}', '${v.trollRollsNext}'),
            ] else
              tr(
                      ref,
                      (v.trollNightNext ?? !night)
                          ? 'heritage_day_line'
                          : 'heritage_night_line')
                  .replaceAll('{n}', '${v.trollRollsNext}'),
            if (v.trollCovered)
              tr(ref, 'heritage_sky_covered')
            else if (v.trollTurnsLeft > 0)
              tr(
                      ref,
                      v.trollTurnsLeft == 1
                          ? 'heritage_sky_left_one'
                          : 'heritage_sky_left')
                  .replaceAll('{t}', '${v.trollTurnsLeft}'),
          ].join(' '),
        ),
      if (v.goblinNextVersion case final n?)
        FightEffectRow(
          icon: n >= 3 ? Icons.local_fire_department : Icons.build,
          color: n >= 3 ? Palette.warnRed : inkGold,
          name: tr(ref, 'heritage_goblin_version').replaceAll('{n}', '$n'),
          figure: v.goblinNextValue > 0 ? '${v.goblinNextValue}' : null,
          line:
              tr(ref, n >= 3 ? 'heritage_goblin_line3' : 'heritage_goblin_line')
                  .replaceAll('{n}', '$peopleGoblinExplosion')
                  .replaceAll(
                      '{c}', '${(1 / peopleGoblinExplodeChance).round()}'),
        ),
      if (v.vow case final vow?)
        FightEffectRow(
          icon: Icons.flag,
          color: switch (vow) {
            HeritageVow.made => inkGold,
            HeritageVow.kept => Colors.lightGreenAccent,
            HeritageVow.broken => Palette.warnRed,
          },
          // The vow made says what was vowed, in the calling's words: its
          // name, its act, its price (the manager, 31 December).
          name: vow == HeritageVow.made && _vowCalling() != null
              ? tr(ref, 'heritage_vow_name_${_vowCalling()}')
              : tr(ref, 'heritage_vow_${vow.name}'),
          figure: switch (vow) {
            HeritageVow.made => null,
            HeritageVow.kept => '+${v.vowBonus}',
            HeritageVow.broken => '\u2212${v.vowPrice}',
          },
          line: (vow == HeritageVow.made && _vowCalling() != null
                  ? '${tr(ref, 'heritage_vow_act_${_vowCalling()}')} '
                      '${tr(ref, 'heritage_vow_price')}'
                  : tr(ref, 'heritage_vow_${vow.name}_line'))
              .replaceAll('{b}', '${v.vowBonus}')
              .replaceAll('{p}', '${v.vowPrice}'),
        ),
      if (v.voidkinLent > 0)
        FightEffectRow(
          icon: Icons.favorite_border,
          color: heritageLentColour,
          name: tr(ref, 'heritage_lent'),
          figure: '${v.voidkinLent}',
          line: tr(ref, 'heritage_lent_line'),
        ),
    ];
  }

  /// A foe's panel row: the naga's wave on its way to it.
  List<FightEffectRow> _heritageFoeRows(_EnemyMember e) {
    final v = _heritageView();
    if (v == null || !v.naga) return const [];
    if (!v.nagaHits(e.key)) return const [];
    return [
      FightEffectRow(
        icon: Icons.waves,
        color: fxSkyText,
        name: tr(ref, 'heritage_naga'),
        figure: '${v.nagaNextValue}',
        line: [
          tr(ref, 'heritage_naga_line'),
          if (v.nagaExtra != PeopleWaveExtra.none)
            tr(ref, 'heritage_naga_${v.nagaExtra.name}')
                .replaceAll('{n}', '${v.nagaRainHeal}'),
        ].join(' '),
      ),
    ];
  }
}
