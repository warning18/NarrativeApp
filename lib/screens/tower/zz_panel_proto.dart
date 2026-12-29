// SCRATCH: the hero panel redo, three looks for the skills tabs (pictures
// only, never merged).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/combat_engine.dart' show skillPowerAt, SkillPowerKind;
import '../../combat/dice_faces.dart'
    show faceSkillId, limitedFaceAssignments, skillDisplayName;
import '../../data/sim_combat.dart';
import '../../data/tower/tower_card_rarity.dart';
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_rewards.dart' show TowerReward;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_skill_face.dart' show towerDieAssignmentsOf;
import '../../data/tower/tower_tables.dart' show TowerRewardKind;
import '../../l10n/app_locale.dart';
import '../../theme/stitched_ink.dart' show inkDisplay, inkProse;
import '../../widgets/die_tile.dart';
import 'ink/ink_palette.dart';
import 'tower_bastion_view.dart' show towerBastionKitOf, towerFacesAsRolled;
import 'tower_face_disc.dart' show towerDieGlyph;
import 'tower_halo.dart';
import 'tower_offer_view.dart' show towerDieName, towerStyledCardFor;
import 'tower_skill_picture.dart';
import 'tower_styled_card.dart'
    show towerStyledCardWidth, towerStyledCardHeight;

/// Which look.
enum ProtoLook { hand, codex, net }

/// Which page.
enum ProtoPage { dice, spells, skill }

const _vellum = Color(0xFFE9DFC6);
const _vellumDark = Color(0xFFD3C5A2);

class _Face {
  _Face(this.index, this.face, this.skillId);
  final int index;
  final Map<String, dynamic> face;
  final String? skillId;
}

List<_Face> _facesOf(
    TowerRun run, TowerData data, SimCharacter hero, String id) {
  final assignments = id == hero.diceId
      ? hero.diceSkillAssignments
      : towerDieAssignmentsOf(run, data, id);
  final faces = towerFacesAsRolled(
      hero.ownedDice[id] ?? const <Map<String, dynamic>>[],
      assignments,
      towerBastionKitOf(run, hero));
  final kept = limitedFaceAssignments(
      faces, assignments, data.skills.cast<String, dynamic>());
  return [
    for (var i = 0; i < faces.length; i++)
      _Face(i, faces[i], faceSkillId(faces[i], kept['$i'])),
  ];
}

String _element(TowerData data, String id) =>
    '${(data.skills[id] as Map?)?['element'] ?? ''}';

(String, int)? _power(
    TowerRun run, TowerData data, SimCharacter hero, String id) {
  final skill = (data.skills[id] as Map?)?.cast<String, dynamic>();
  if (skill == null) return null;
  final p = skillPowerAt(skill, hero.skillTiers[id] ?? 0,
      baseDamage: hero.baseDamage,
      wardRanks: run.wardRanks,
      rankFloor: run.rankFloor);
  if (p == null) return null;
  return (p.kind.name, p.value);
}

String _powerWord(String kind, AppLanguage lang) {
  final fr = lang == AppLanguage.fr;
  return switch (kind) {
    'damage' => fr ? 'dégâts' : 'damage',
    'heal' => fr ? 'soin' : 'heal',
    'mana' => fr ? 'mana' : 'mana',
    _ => fr ? 'garde' : 'block',
  };
}

IconData _powerSign(String kind) => switch (kind) {
      'damage' => Icons.flash_on,
      'heal' => Icons.favorite,
      'mana' => Icons.water_drop,
      _ => Icons.shield,
    };

/// The red wax disc with a face's number.
Widget _seal(int n, {double size = 22}) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: inkRed,
          shape: BoxShape.circle,
          border: Border.all(color: inkRedDeep, width: 2),
          boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 3)]),
      child: Text('$n', style: inkDisplay(size * 0.55, inkPaper)),
    );

class ZzPanelProto extends ConsumerStatefulWidget {
  const ZzPanelProto(
      {super.key,
      required this.run,
      required this.data,
      required this.hero,
      required this.look,
      required this.page,
      this.skillId});
  final TowerRun run;
  final TowerData data;
  final SimCharacter hero;
  final ProtoLook look;
  final ProtoPage page;
  final String? skillId;

  @override
  ConsumerState<ZzPanelProto> createState() => _ZzPanelProtoState();
}

class _ZzPanelProtoState extends ConsumerState<ZzPanelProto> {
  int _sel = 1;

  TowerRun get run => widget.run;
  TowerData get data => widget.data;
  SimCharacter get hero => widget.hero;

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(appLanguageProvider);
    final fr = lang == AppLanguage.fr;
    Widget tab(String label, bool on, IconData sign) => Expanded(
          child: Container(
            height: 40,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
                color: on ? _vellum : inkDark,
                border: Border.all(color: on ? inkSand : inkSlate, width: 2),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(4))),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(sign, size: 16, color: on ? inkRed : inkGrey),
              const SizedBox(width: 4),
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    style: inkDisplay(14, on ? inkOnPaper : inkGrey)),
              ),
            ]),
          ),
        );
    final page = widget.page;
    final body = switch (page) {
      ProtoPage.skill => _skillPage(lang),
      ProtoPage.spells => _spells(lang),
      ProtoPage.dice => switch (widget.look) {
          ProtoLook.hand => _hand(lang),
          ProtoLook.codex => _codex(lang),
          ProtoLook.net => _net(lang),
        },
    };
    final onVellum = widget.look == ProtoLook.codex || page == ProtoPage.skill;
    return Material(
      color: inkBlack,
      child: SafeArea(
        child: Column(children: [
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(children: [
              tab(fr ? 'Carac.' : 'Stats', false, Icons.person),
              tab(fr ? 'Équip.' : 'Gear', false, Icons.shield_outlined),
              tab(fr ? 'Dés' : 'Dice', page != ProtoPage.spells, Icons.casino),
              tab(fr ? 'Sorts' : 'Spells', page == ProtoPage.spells,
                  Icons.auto_fix_high),
            ]),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              decoration: BoxDecoration(
                  color: onVellum ? _vellum : const Color(0xFF141B24),
                  border: Border.all(color: inkSand, width: 2)),
              child: body,
            ),
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  // ---------------------------------------------------------------- dice head
  Widget _dieHead(AppLanguage lang, {required bool dark}) {
    final ids = hero.ownedDice.keys.toList();
    final ink = dark ? inkPaper : inkOnPaper;
    return Row(children: [
      for (final d in ids)
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
                border: Border(
                    bottom: BorderSide(
                        color: d == hero.diceId ? inkRed : Colors.transparent,
                        width: 3))),
            child: DieTile(
                dieId: d,
                faces: hero.ownedDice[d]!.length,
                size: 40,
                cutPaper: true,
                glowing: d == hero.diceId),
          ),
        ),
      const SizedBox(width: 4),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(towerDieName(ref, hero.diceId),
                maxLines: 1, style: inkDisplay(18, ink)),
          ),
          Text(lang == AppLanguage.fr ? 'En jeu' : 'In play',
              style: inkProse(12, inkRed)),
        ]),
      ),
    ]);
  }

  /// A face that plays no skill: its number big, its kind under it, on vellum.
  Widget _plainFace(_Face f, AppLanguage lang,
          {double w = 100, double h = 164}) =>
      Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
            color: _vellumDark,
            border: Border.all(color: inkSlate, width: 2),
            borderRadius: BorderRadius.circular(6)),
        alignment: Alignment.center,
        child: SizedBox(
            width: w * 0.62,
            height: w * 0.62,
            child: FittedBox(
                child: towerDieGlyph(f.face, skillId: f.skillId, lang: lang))),
      );

  /// The hero's other dice under the one in play: the die, its name and its
  /// faces as small pictures (the skills it would play).
  Widget _otherDice(AppLanguage lang, {required bool dark}) {
    final others = [
      for (final d in hero.ownedDice.keys)
        if (d != hero.diceId) d
    ];
    if (others.isEmpty) return const SizedBox.shrink();
    final ink = dark ? inkPaper : inkOnPaper;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(lang == AppLanguage.fr ? 'Dans le sac' : 'In the bag',
            style: inkProse(12, dark ? inkGrey : inkSlate)),
      ),
      for (final d in others)
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              border: Border.all(color: dark ? inkSlate : _vellumDark)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              DieTile(
                  dieId: d,
                  faces: hero.ownedDice[d]!.length,
                  size: 30,
                  cutPaper: true),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(towerDieName(ref, d),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: inkDisplay(15, ink))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                color: inkRed,
                child: Text(lang == AppLanguage.fr ? 'Jouer' : 'Play',
                    style: inkDisplay(13, inkPaper)),
              ),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              for (final f in _facesOf(run, data, hero, d))
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        color: inkDark,
                        child: f.skillId != null && f.skillId!.isNotEmpty
                            ? TowerSkillPicture(f.skillId!,
                                element: _element(data, f.skillId!))
                            : Padding(
                                padding: const EdgeInsets.all(5),
                                child: FittedBox(
                                    child: towerDieGlyph(f.face,
                                        skillId: f.skillId, lang: lang))),
                      ),
                    ),
                  ),
                ),
            ]),
          ]),
        ),
    ]);
  }

  // ---------------------------------------------------------- A: hand of cards
  Widget _hand(AppLanguage lang) {
    final faces = _facesOf(run, data, hero, hero.diceId);
    return LayoutBuilder(builder: (context, c) {
      final w = (c.maxWidth - 2 * 8) / 3;
      final scale = w / towerStyledCardWidth;
      final h = towerStyledCardHeight * scale;
      Widget card(_Face f) {
        final skill = f.skillId != null && f.skillId!.isNotEmpty;
        final inner = skill
            ? TowerHalo(
                index: towerCardRarityOf(
                    TowerReward(TowerRewardKind.skill, id: f.skillId!), data),
                radius: 9,
                child: FittedBox(
                  child: SizedBox(
                      width: towerStyledCardWidth,
                      height: towerStyledCardHeight,
                      child: towerStyledCardFor(ref, run, data,
                          TowerReward(TowerRewardKind.skill, id: f.skillId!))),
                ),
              )
            : _plainFace(f, lang, w: w, h: h);
        return SizedBox(
          width: w,
          height: h + 6,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(top: 6, left: 0, right: 0, bottom: 0, child: inner),
            Positioned(top: 0, left: -4, child: _seal(f.index + 1)),
          ]),
        );
      }

      return Column(children: [
        _dieHead(lang, dark: true),
        const SizedBox(height: 10),
        Expanded(
          child: SingleChildScrollView(
            child: Column(children: [
              Wrap(spacing: 8, runSpacing: 10, children: [
                for (final f in faces) card(f),
              ]),
              _otherDice(lang, dark: true),
            ]),
          ),
        ),
      ]);
    });
  }

  // ------------------------------------------------------------- B: the codex
  Widget _codex(AppLanguage lang) {
    final faces = _facesOf(run, data, hero, hero.diceId);
    Widget row(_Face f) {
      final id = f.skillId;
      final skill = id != null && id.isNotEmpty;
      final element = skill ? _element(data, id) : '';
      final stroke = skill ? towerSkillColor(id, element) : inkSlate;
      final rarity = skill
          ? towerCardRarityOf(TowerReward(TowerRewardKind.skill, id: id), data)
          : 0;
      final p = skill ? _power(run, data, hero, id) : null;
      return Container(
        height: 68,
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
            color: const Color(0xFFF3ECD9),
            border: Border(
                left: BorderSide(color: stroke, width: 5),
                top: const BorderSide(color: _vellumDark),
                right: const BorderSide(color: _vellumDark),
                bottom: const BorderSide(color: _vellumDark, width: 2))),
        child: Row(children: [
          const SizedBox(width: 6),
          _seal(f.index + 1, size: 20),
          const SizedBox(width: 6),
          SizedBox(
            width: 56,
            height: 56,
            child: skill
                ? DecoratedBox(
                    decoration: BoxDecoration(
                        border: Border.all(color: stroke, width: 2)),
                    child: TowerSkillPicture(id, element: element))
                : Container(
                    color: inkDark,
                    padding: const EdgeInsets.all(8),
                    child: FittedBox(
                        child: towerDieGlyph(f.face,
                            skillId: f.skillId, lang: lang))),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                      skill
                          ? skillDisplayName(id, language: lang)
                          : '${f.face['type']}'.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: inkDisplay(17, inkOnPaper)),
                  const SizedBox(height: 3),
                  Row(children: [
                    for (var i = 0; i < 5; i++)
                      Container(
                        width: 7,
                        height: 7,
                        margin: const EdgeInsets.only(right: 3),
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i <= rarity && skill
                                ? (towerHaloTint(rarity) ?? inkSlate)
                                : Colors.transparent,
                            border: Border.all(
                                color: towerHaloTint(rarity) ?? inkSlate)),
                      ),
                  ]),
                ]),
          ),
          if (p != null)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(_powerSign(p.$1), size: 14, color: stroke),
                      Text('${p.$2}', style: inkDisplay(28, inkOnPaper)),
                    ]),
                    Text(_powerWord(p.$1, lang), style: inkProse(11, inkSlate)),
                  ]),
            ),
        ]),
      );
    }

    return Column(children: [
      _dieHead(lang, dark: false),
      const SizedBox(height: 8),
      Expanded(
        child: SingleChildScrollView(
            child: Column(children: [
          for (final f in faces) row(f),
          _otherDice(lang, dark: false),
        ])),
      ),
    ]);
  }

  // --------------------------------------------------------- C: the die's net
  Widget _net(AppLanguage lang) {
    final faces = _facesOf(run, data, hero, hero.diceId);
    // The six faces as the die unfolds: a cross.
    const at = [(1, 0), (0, 1), (1, 1), (2, 1), (1, 2), (1, 3)];
    final sel = faces[_sel.clamp(0, faces.length - 1)];
    return LayoutBuilder(builder: (context, c) {
      final t = ((c.maxWidth - 12) * 0.56 / 3).floorToDouble();
      Widget tile(_Face f) {
        final id = f.skillId;
        final skill = id != null && id.isNotEmpty;
        final on = f.index == sel.index;
        return GestureDetector(
          onTap: () => setState(() => _sel = f.index),
          child: Container(
            width: t,
            height: t,
            decoration: BoxDecoration(
                color: _vellum,
                border: Border.all(
                    color: on ? inkRed : inkSand, width: on ? 3 : 2)),
            child: Stack(children: [
              Positioned.fill(
                child: skill
                    ? TowerSkillPicture(id, element: _element(data, id))
                    : Padding(
                        padding: const EdgeInsets.all(6),
                        child: FittedBox(
                            child: towerDieGlyph(f.face,
                                skillId: f.skillId, lang: lang))),
              ),
              Positioned(left: 1, top: 1, child: _seal(f.index + 1, size: 16)),
            ]),
          ),
        );
      }

      final cardW = c.maxWidth - 3 * t - 16;
      final selSkill = sel.skillId != null && sel.skillId!.isNotEmpty;
      return Column(children: [
        _dieHead(lang, dark: true),
        const SizedBox(height: 12),
        Expanded(
          child: SingleChildScrollView(
              child: Column(children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: 3 * t,
                height: 4 * t,
                child: Stack(children: [
                  for (var i = 0; i < faces.length && i < at.length; i++)
                    Positioned(
                        left: at[i].$1 * t,
                        top: at[i].$2 * t,
                        child: tile(faces[i])),
                ]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: selSkill
                      ? TowerHalo(
                          index: towerCardRarityOf(
                              TowerReward(TowerRewardKind.skill,
                                  id: sel.skillId!),
                              data),
                          radius: 9,
                          child: SizedBox(
                            width: cardW,
                            height: cardW *
                                towerStyledCardHeight /
                                towerStyledCardWidth,
                            child: FittedBox(
                              child: SizedBox(
                                  width: towerStyledCardWidth,
                                  height: towerStyledCardHeight,
                                  child: towerStyledCardFor(
                                      ref,
                                      run,
                                      data,
                                      TowerReward(TowerRewardKind.skill,
                                          id: sel.skillId!))),
                            ),
                          ),
                        )
                      : _plainFace(sel, lang,
                          w: cardW,
                          h: cardW *
                              towerStyledCardHeight /
                              towerStyledCardWidth),
                ),
              ),
            ]),
            _otherDice(lang, dark: true),
          ])),
        ),
      ]);
    });
  }

  // ------------------------------------------------------------------ spells
  Widget _spells(AppLanguage lang) {
    final spells = hero.knownSpells;
    if (widget.look == ProtoLook.codex) {
      return SingleChildScrollView(
        child: Column(children: [
          for (final s in spells)
            Container(
              height: 68,
              margin: const EdgeInsets.only(bottom: 6),
              color: const Color(0xFFF3ECD9),
              child: Row(children: [
                const SizedBox(width: 6),
                SizedBox(
                  width: 56,
                  height: 56,
                  child: ClipRect(
                      child: OverflowBox(
                          minWidth: 0,
                          minHeight: 0,
                          maxWidth: 96,
                          maxHeight:
                              96 * towerStyledCardHeight / towerStyledCardWidth,
                          alignment: Alignment.topCenter,
                          child: Transform.translate(
                              offset: const Offset(0, -10),
                              child: FittedBox(
                                child: SizedBox(
                                    width: towerStyledCardWidth,
                                    height: towerStyledCardHeight,
                                    child: towerStyledCardFor(
                                        ref,
                                        run,
                                        data,
                                        TowerReward(TowerRewardKind.spell,
                                            id: s.id))),
                              )))),
                ),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(
                        lang == AppLanguage.fr && s.nameFr.isNotEmpty
                            ? s.nameFr
                            : s.name,
                        style: inkDisplay(17, inkOnPaper))),
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('${s.manaCost}',
                            style: inkDisplay(28, inkOnPaper)),
                        Text(lang == AppLanguage.fr ? 'encre' : 'ink',
                            style: inkProse(11, inkSlate)),
                      ]),
                ),
              ]),
            ),
        ]),
      );
    }
    final cols = widget.look == ProtoLook.net ? 2 : 3;
    return LayoutBuilder(builder: (context, c) {
      final w = (c.maxWidth - (cols - 1) * 8) / cols;
      final h = w * towerStyledCardHeight / towerStyledCardWidth;
      return SingleChildScrollView(
        child: Wrap(spacing: 8, runSpacing: 10, children: [
          for (final s in spells)
            TowerHalo(
              index: towerCardRarityOf(
                  TowerReward(TowerRewardKind.spell, id: s.id), data),
              radius: 9,
              child: SizedBox(
                width: w,
                height: h,
                child: FittedBox(
                  child: SizedBox(
                      width: towerStyledCardWidth,
                      height: towerStyledCardHeight,
                      child: towerStyledCardFor(ref, run, data,
                          TowerReward(TowerRewardKind.spell, id: s.id))),
                ),
              ),
            ),
        ]),
      );
    });
  }

  // ------------------------------------------------------------- skill page
  Widget _skillPage(AppLanguage lang) {
    final id = widget.skillId!;
    final fr = lang == AppLanguage.fr;
    final faces = _facesOf(run, data, hero, hero.diceId);
    final on = [
      for (final f in faces)
        if (f.skillId == id) f.index + 1
    ];
    final tier = hero.skillTiers[id] ?? 0;
    final p = _power(run, data, hero, id);
    return Column(children: [
      const SizedBox(height: 4),
      TowerHalo(
        index:
            towerCardRarityOf(TowerReward(TowerRewardKind.skill, id: id), data),
        radius: 9,
        child: SizedBox(
          width: towerStyledCardWidth * 1.75,
          height: towerStyledCardHeight * 1.75,
          child: FittedBox(
            child: SizedBox(
                width: towerStyledCardWidth,
                height: towerStyledCardHeight,
                child: towerStyledCardFor(ref, run, data,
                    TowerReward(TowerRewardKind.skill, id: id))),
          ),
        ),
      ),
      const SizedBox(height: 14),
      if (p != null)
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(_powerSign(p.$1), size: 22, color: inkRed),
          const SizedBox(width: 4),
          Text('${p.$2}', style: inkDisplay(40, inkOnPaper)),
          const SizedBox(width: 6),
          Text(_powerWord(p.$1, lang), style: inkProse(16, inkSlate)),
        ]),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(fr ? 'Faces' : 'Faces', style: inkDisplay(15, inkOnPaper)),
        const SizedBox(width: 8),
        for (final n in on)
          Padding(
              padding: const EdgeInsets.only(right: 4),
              child: _seal(n, size: 24)),
        const SizedBox(width: 14),
        Text(fr ? 'Rang' : 'Rank', style: inkDisplay(15, inkOnPaper)),
        const SizedBox(width: 6),
        for (var i = 0; i < 3; i++)
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.only(right: 3),
            decoration: BoxDecoration(
                color: i <= tier ? inkGold : Colors.transparent,
                border: Border.all(color: inkGold, width: 2)),
          ),
      ]),
    ]);
  }
}
