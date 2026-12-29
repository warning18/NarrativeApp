// SCRATCH: the hero panel redo, round 2 on the print card family (2.10.552):
// B1 the codex, B2 the hand. Pictures only, never merged.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/combat_engine.dart' show skillPowerAt;
import '../../combat/dice_faces.dart' show faceSkillId, limitedFaceAssignments;
import '../../data/sim_combat.dart';
import '../../data/tower/tower_card_rarity.dart';
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_rewards.dart' show TowerReward;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_session.dart' show towerSessionOf;
import '../../data/tower/tower_skill_face.dart' show towerDieAssignmentsOf;
import '../../data/tower/tower_tables.dart' show TowerRewardKind;
import '../../gamedata/db_schema.dart';
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../models/ally_state.dart'
    show equipmentBonusFor, equipmentScalingBonusFor;
import '../../providers/game_db_providers.dart';
import '../../utils/pixel_icons/game_pixel_icons.dart' show ItemPixelIcon;
import '../../utils/pixel_icons/skill_icons.dart' show SkillIcons;
import '../../widgets/ability_radar.dart'
    show abilityAbbrevKey, abilityRadarOrder;
import '../../widgets/die_skins.dart';
import '../../widgets/die_tile.dart';
import '../../widgets/fight_sprites.dart' show heroWalkName;
import '../../widgets/item_stats.dart' show gearStatLines;
import '../../widgets/level_up_art.dart'
    show LevelUpStatsArea, levelUpHeroAsset;
import '../../data/tower/tower_levelup_loot.dart'
    show towerNudgeClimbCapOf, towerNudgeStatCapOf;
import 'tower_card_art.dart'
    show towerCardEmblem, towerCardVignette, towerSpellFamily;
import 'tower_inventory.dart' show towerSetAsideOf;
import '../../data/tower/tower_rules4.dart' show towerFlaskOf;
import '../../widgets/rolling_die.dart';
import 'ink/ink_palette.dart';
import 'tower_bastion_view.dart' show towerBastionKitOf, towerFacesAsRolled;
import 'tower_bookmarks.dart' show towerAbilitiesOf;
import 'tower_face_disc.dart' show towerDieGlyph;
import 'tower_ink_tabs.dart' show InkAlcove, towerInkTabFolder;
import 'tower_offer_view.dart'
    show towerCardText, towerDieName, towerStyledCardFor;
import 'tower_print_card.dart';
import 'tower_styled_card.dart'
    show towerStyledCardWidth, towerStyledCardHeight;

/// Which look.
enum ProtoLook { codex, hand }

/// Which page.
enum ProtoPage { stats, gear, dice, spells, skill }

const _vellum = towerPrintPaper;
const _ink = towerPrintInk;
const _rule = Color(0x332B2320);

TextStyle _sp(double size, Color color,
        {FontWeight weight = FontWeight.w500, double spacing = 0}) =>
    TextStyle(
        fontFamily: 'Spectral',
        fontSize: size,
        fontWeight: weight,
        letterSpacing: spacing,
        height: 1.1,
        color: color,
        decoration: TextDecoration.none);

class _Face {
  _Face(this.index, this.face, this.skillId);
  final int index;
  final Map<String, dynamic> face;
  final String? skillId;
  bool get skill => skillId != null && skillId!.isNotEmpty;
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

/// A skill's one number at [tier] and its kind.
(String, int)? _power(
    TowerRun run, TowerData data, SimCharacter hero, String id, int tier) {
  final skill = (data.skills[id] as Map?)?.cast<String, dynamic>();
  if (skill == null) return null;
  final p = skillPowerAt(skill, tier,
      baseDamage: hero.baseDamage,
      wardRanks: run.wardRanks,
      rankFloor: run.rankFloor);
  if (p == null) return null;
  return (p.kind.name, p.value);
}

/// The word of a number, the card's own ("Parade", "Dégâts").
String _word(WidgetRef ref, String kind, {bool mage = false}) =>
    tr(ref, 'tower_card_power_$kind${mage && kind == 'mana' ? '_mage' : ''}')
        .replaceAll('+{n}', '')
        .replaceAll('{n}', '')
        .trim()
        .toLowerCase();

/// The rarity's dots: their count is the rarity (as on the print card).
Widget _dots(int rarity, {double size = 6}) =>
    Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i <= rarity.clamp(0, 4); i++)
        Container(
          width: size,
          height: size,
          margin: const EdgeInsets.only(right: 3),
          decoration: BoxDecoration(
              shape: BoxShape.circle, color: towerPrintRarityColor(rarity)),
        ),
    ]);

/// The red wax disc with a number.
Widget _seal(String n, {double size = 22}) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: inkRed,
          shape: BoxShape.circle,
          border: Border.all(color: inkRedDeep, width: 2)),
      child:
          Text(n, style: _sp(size * 0.55, inkPaper, weight: FontWeight.w700)),
    );

/// A print card of [reward] at its family size times [k].
Widget _card(WidgetRef ref, TowerRun run, TowerData data, TowerReward reward,
        {double k = 1}) =>
    SizedBox(
      width: towerStyledCardWidth * k,
      height: towerStyledCardHeight * k,
      child: FittedBox(
        child: SizedBox(
            width: towerStyledCardWidth,
            height: towerStyledCardHeight,
            child: towerStyledCardFor(ref, run, data, reward)),
      ),
    );

class ZzPanelProto extends ConsumerStatefulWidget {
  const ZzPanelProto(
      {super.key,
      required this.run,
      required this.data,
      required this.hero,
      required this.look,
      required this.page,
      this.skillId,
      this.selected = 2});
  final TowerRun run;
  final TowerData data;
  final SimCharacter hero;
  final ProtoLook look;
  final ProtoPage page;
  final String? skillId;
  final int selected;

  @override
  ConsumerState<ZzPanelProto> createState() => _ZzPanelProtoState();
}

class _ZzPanelProtoState extends ConsumerState<ZzPanelProto> {
  late int _sel = widget.selected;

  TowerRun get run => widget.run;
  TowerData get data => widget.data;
  SimCharacter get hero => widget.hero;
  AppLanguage get lang => ref.watch(appLanguageProvider);
  bool get fr => lang == AppLanguage.fr;
  bool get _mage => run.professionId == 'mage';

  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    final body = switch (page) {
      ProtoPage.skill => _skillPage(),
      ProtoPage.spells => _spells(),
      ProtoPage.stats => _stats(),
      ProtoPage.gear => _gear(),
      ProtoPage.dice =>
        widget.look == ProtoLook.codex ? _codexDice() : _handDice(),
    };
    final open = page == ProtoPage.skill ? ProtoPage.dice : page;
    return Material(
      color: inkBlack,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 30, 6, 8),
          child: Column(children: [
            _tabs(open),
            Expanded(child: _page(body)),
          ]),
        ),
      ),
    );
  }

  // ------------------------------------------------------- the codex's tabs
  /// The codex's page: vellum under a black edge, browned toward the edges
  /// (a worn page), a thin ink line inside it, pixel-stepped lower corners.
  Widget _page(Widget body) {
    const brown = Color(0x337A5A2A);
    Widget edge(Alignment from, {double? w, double? h}) => IgnorePointer(
          child: Container(
            width: w,
            height: h,
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: from,
                    end: -from,
                    colors: const [brown, Color(0x007A5A2A)])),
          ),
        );
    return Stack(children: [
      Positioned.fill(
        child: Container(
          decoration: const BoxDecoration(
              color: _vellum,
              border: Border(
                  left: BorderSide(color: inkBlack, width: 3),
                  right: BorderSide(color: inkBlack, width: 3),
                  bottom: BorderSide(color: inkBlack, width: 3))),
        ),
      ),
      Positioned(
          left: 3, top: 0, bottom: 3, child: edge(Alignment.centerLeft, w: 16)),
      Positioned(
          right: 3,
          top: 0,
          bottom: 3,
          child: edge(Alignment.centerRight, w: 16)),
      Positioned(
          left: 3,
          right: 3,
          bottom: 3,
          child: edge(Alignment.bottomCenter, h: 16)),
      // The thin ink line inside the edge.
      Positioned(
        left: 8,
        right: 8,
        top: 6,
        bottom: 8,
        child: IgnorePointer(
          child: DecoratedBox(
              decoration: BoxDecoration(
                  border: Border.all(
                      color: _ink.withValues(alpha: 0.35), width: 1))),
        ),
      ),
      // Pixel steps at the lower corners.
      for (final left in [true, false])
        for (final (dx, dy) in [(0.0, 0.0), (3.0, 0.0), (0.0, 3.0)])
          Positioned(
            left: left ? dx : null,
            right: left ? null : dx,
            bottom: dy,
            child: Container(width: 3, height: 3, color: inkBlack),
          ),
      Positioned.fill(
        child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12), child: body),
      ),
    ]);
  }

  /// The codex's index tabs: vellum tongues with pixel-stepped corners and
  /// today's pixel signs; the open one runs into the page, the others sit
  /// lower and browner. The close is a wax seal at the end.
  Widget _tabs(ProtoPage open) {
    Widget tab(ProtoPage p, String sign, String key) {
      final on = p == open;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.only(right: 2),
          child: CustomPaint(
            painter: _PixelTab(
                fill: on ? _vellum : const Color(0xFFC2AF8C), open: on),
            child: SizedBox(
              height: on ? 50 : 42,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 2),
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Image.asset(sign,
                      width: 32, height: 32, filterQuality: FilterQuality.none),
                  const SizedBox(width: 2),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(tr(ref, key),
                          maxLines: 1,
                          style: _sp(
                              15, on ? _ink : _ink.withValues(alpha: 0.7),
                              weight: on ? FontWeight.w700 : FontWeight.w500)),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 50,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        tab(ProtoPage.stats, 'assets/visuals/ink/bm_stats.png',
            'tower_bm_stats'),
        tab(ProtoPage.gear, 'assets/visuals/ink/bm_gear.png', 'tower_bm_gear'),
        tab(ProtoPage.dice, 'assets/visuals/ink/bm_dice.png', 'tower_bm_dice'),
        tab(ProtoPage.spells, 'assets/visuals/ink/bm_spells.png',
            'tower_bm_spells'),
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: inkRed,
                shape: BoxShape.circle,
                border: Border.all(color: inkRedDeep, width: 3)),
            child: const Icon(Icons.close, color: inkPaper, size: 18),
          ),
        ),
      ]),
    );
  }

  // ------------------------------------------------------------ the die head
  /// The hero's real die, standing large in its alcove, the face lit the
  /// row tapped; its name and "In play" beside.
  Widget _dieStage(List<_Face> faces, {double height = 150}) {
    final id = hero.diceId;
    return SizedBox(
      height: height,
      child: Row(children: [
        SizedBox(
          width: height * 192 / 256,
          child: FittedBox(
            child: InkAlcove(
              die: RollingDie(
                faceCount: faces.length,
                face: _sel.clamp(0, faces.length - 1),
                size: 72,
                skin: dieSkinOf(id),
                dieId: id,
                glyphOf: (i) => towerDieGlyph(faces[i].face,
                    skillId: faces[i].skillId, lang: lang),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(towerDieName(ref, id),
                    style: _sp(22, _ink, weight: FontWeight.w700)),
                const SizedBox(height: 4),
                Row(children: [
                  _dots(towerCardRarityOf(
                      TowerReward(TowerRewardKind.die, id: id), data)),
                  const SizedBox(width: 6),
                  Text(fr ? 'En jeu' : 'In play', style: _sp(14, inkRed)),
                ]),
              ]),
        ),
      ]),
    );
  }

  /// The other dice: in the bag, their faces small, "Use" from the next
  /// fight (today's rule: a die chosen plays from the next fight).
  Widget _bag() {
    final others = [
      for (final d in hero.ownedDice.keys)
        if (d != hero.diceId) d
    ];
    if (others.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(fr ? 'DANS LE SAC' : 'IN THE BAG',
            style: _sp(12, _ink.withValues(alpha: 0.6), spacing: 2)),
      ),
      for (final d in others)
        Container(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
          decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: _rule, width: 2))),
          child: Column(children: [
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
                      style: _sp(17, _ink, weight: FontWeight.w700))),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                    color: inkRed,
                    border: Border.all(color: inkBlack, width: 2)),
                child: Text(fr ? 'Prendre' : 'Use',
                    style: _sp(15, inkPaper, weight: FontWeight.w700)),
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
                      child: f.skill
                          ? _emblemOnWave(f.skillId!, small: true)
                          : Center(
                              child: Text(_plainValue(f),
                                  style:
                                      _sp(18, _ink, weight: FontWeight.w700))),
                    ),
                  ),
                ),
            ]),
          ]),
        ),
    ]);
  }

  String _plainValue(_Face f) =>
      '${f.face['value'] ?? f.face['amount'] ?? f.face['power'] ?? ''}';

  String _faceWord(_Face f) {
    final type = '${f.face['type']}'.toLowerCase();
    final mk = tr(ref, 'face_kind_${type}_mage');
    if (_mage && mk != 'face_kind_${type}_mage') return mk;
    final k = tr(ref, 'face_kind_$type');
    return k == 'face_kind_$type' ? type : k;
  }

  int _rarity(String skillId) =>
      towerCardRarityOf(TowerReward(TowerRewardKind.skill, id: skillId), data);

  /// A skill's emblem (32 px, drawn at 2x) on its wave in the rarity's
  /// colours: the print card's own shape, at the card's half scale, cropped
  /// to the box, never stretched.
  Widget _emblemOnWave(String id, {bool small = false}) {
    final r = _rarity(id);
    return _onShape(
      TowerPrintShape.waveArc,
      r,
      SkillIcons.hasOwn(id)
          ? Image.asset(SkillIcons.pathFor(id),
              width: small ? 26 : 52,
              height: small ? 26 : 52,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.none)
          : const SizedBox.shrink(),
      scale: small ? 0.2 : 0.4,
    );
  }

  // ------------------------------------------------------- B1: the codex
  Widget _codexDice() {
    final faces = _facesOf(run, data, hero, hero.diceId);
    Widget row(_Face f) {
      final on = f.index == _sel;
      final p = f.skill
          ? _power(run, data, hero, f.skillId!, hero.skillTiers[f.skillId] ?? 0)
          : null;
      return GestureDetector(
        onTap: () => setState(() => _sel = f.index),
        child: Container(
          height: f.skill ? 72 : 46,
          decoration: BoxDecoration(
              color: on ? const Color(0x18C1121A) : null,
              border: Border(
                  left: BorderSide(
                      color: on ? inkRed : Colors.transparent, width: 3),
                  bottom: const BorderSide(color: _rule, width: 1.5))),
          child: Row(children: [
            SizedBox(
                width: 22,
                child: Center(
                    child: Text('${f.index + 1}',
                        style: _sp(15, _ink.withValues(alpha: 0.55))))),
            if (f.skill) ...[
              // The wave runs off the row's left edge, under the number.
              SizedBox(width: 84, height: 72, child: _emblemOnWave(f.skillId!)),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                          towerCardText(
                                  ref,
                                  TowerReward(TowerRewardKind.skill,
                                      id: f.skillId!))
                              .name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: _sp(18, _ink, weight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      _dots(_rarity(f.skillId!)),
                    ]),
              ),
              if (p != null)
                SizedBox(
                  width: 66,
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('${p.$2}',
                            style: _sp(30, _ink, weight: FontWeight.w700)),
                        Text(_word(ref, p.$1, mage: _mage),
                            maxLines: 1,
                            style: _sp(13, _ink.withValues(alpha: 0.7))),
                      ]),
                ),
            ] else ...[
              const SizedBox(width: 86),
              Expanded(
                child: Text('${_plainValue(f)} ${_faceWord(f)}'.trim(),
                    style: _sp(16, _ink.withValues(alpha: 0.6))),
              ),
            ],
          ]),
        ),
      );
    }

    return Column(children: [
      _dieStage(faces),
      const SizedBox(height: 6),
      Expanded(
        child: SingleChildScrollView(
            child: Column(children: [
          for (final f in faces) row(f),
          _bag(),
        ])),
      ),
    ]);
  }

  // -------------------------------------------------------- B2: the hand
  Widget _handDice() {
    final faces = _facesOf(run, data, hero, hero.diceId);
    return LayoutBuilder(builder: (context, c) {
      // Whole size of the 112 x 207 family: 3 across if they fit, else 2
      // across a step larger.
      final three = 3 * towerStyledCardWidth + 2 * 3 <= c.maxWidth;
      final k = three ? 1.0 : 1.25;
      Widget card(_Face f) => Stack(clipBehavior: Clip.none, children: [
            f.skill
                ? _card(ref, run, data,
                    TowerReward(TowerRewardKind.skill, id: f.skillId!),
                    k: k)
                : Container(
                    width: towerStyledCardWidth * k,
                    height: towerStyledCardHeight * k,
                    decoration: BoxDecoration(
                        color: _vellum,
                        borderRadius: BorderRadius.circular(8 * k),
                        border: Border.all(color: inkBlack, width: 1.5)),
                    alignment: Alignment.center,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(_plainValue(f),
                          style: _sp(54 * k, _ink, weight: FontWeight.w700)),
                      Text(_faceWord(f).toUpperCase(),
                          style: _sp(14 * k, _ink.withValues(alpha: 0.7),
                              spacing: 2)),
                    ]),
                  ),
            Positioned(left: -3, top: -3, child: _seal('${f.index + 1}')),
          ]);
      return Column(children: [
        _dieStage(faces, height: 110),
        const SizedBox(height: 8),
        Expanded(
          child: SingleChildScrollView(
            child: Column(children: [
              Wrap(
                  spacing: three ? 3 : 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [for (final f in faces) card(f)]),
              _bag(),
            ]),
          ),
        ),
      ]);
    });
  }

  // ------------------------------------------------------------- spells
  /// The calling's word for mana (a mage's is ink).
  String get _manaWord =>
      tr(ref, _mage ? 'face_mana_label_mage' : 'mana_label').toLowerCase();

  /// A spell's own picture: the damage scroll, or its scene in a medallion
  /// (Ink Ward), as the print card draws it.
  Widget _spellPicture(String id) {
    final family =
        towerSpellFamily('${(data.spells[id] as Map?)?['effect'] ?? ''}');
    final emblem = towerCardEmblem('spell', variant: family);
    return emblem != null && emblem.contains('emblem_spell')
        ? Image.asset('assets/visuals/tower_print/item_spell_damage.png',
            width: 82.5, height: 57, filterQuality: FilterQuality.none)
        : ClipOval(
            child: Image.asset(towerCardVignette('spell', variant: family),
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.none));
  }

  Widget _spells() {
    final spells = hero.knownSpells;
    if (widget.look == ProtoLook.hand) {
      return LayoutBuilder(builder: (context, c) {
        final three = 3 * towerStyledCardWidth + 2 * 3 <= c.maxWidth;
        return SingleChildScrollView(
          child: Wrap(
              spacing: three ? 3 : 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                for (final s in spells)
                  _card(ref, run, data,
                      TowerReward(TowerRewardKind.spell, id: s.id),
                      k: three ? 1 : 1.25),
              ]),
        );
      });
    }
    return SingleChildScrollView(
      child: Column(children: [
        for (final s in spells)
          Container(
            height: 72,
            decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: _rule, width: 1.5))),
            child: Row(children: [
              SizedBox(
                width: 100,
                height: 72,
                child: _onShape(
                    TowerPrintShape.waveSpray,
                    towerCardRarityOf(
                        TowerReward(TowerRewardKind.spell, id: s.id), data),
                    _spellPicture(s.id)),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(fr && s.nameFr.isNotEmpty ? s.nameFr : s.name,
                          maxLines: 2,
                          style: _sp(18, _ink, weight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      _dots(towerCardRarityOf(
                          TowerReward(TowerRewardKind.spell, id: s.id), data)),
                    ]),
              ),
              SizedBox(
                width: 66,
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${s.manaCost}',
                          style: _sp(30, _ink, weight: FontWeight.w700)),
                      Text(_manaWord,
                          style: _sp(13, _ink.withValues(alpha: 0.7))),
                    ]),
              ),
            ]),
          ),
      ]),
    );
  }

  // ------------------------------------------------------------- stats
  Widget _stats() {
    final s = towerSessionOf(run, data);
    final scaling = equipmentScalingBonusFor(s.equippedItemIds, data.items,
        strength: s.strength,
        dexterity: s.dexterity,
        constitution: s.constitution,
        intelligence: s.intelligence);
    final armour = s.baseArmor +
        equipmentBonusFor(s.equippedItemIds, data.items, 'armor') +
        scaling.armorBonus;
    final damage = s.baseDamage +
        equipmentBonusFor(s.equippedItemIds, data.items, 'attackDamage') +
        scaling.damageBonus;
    final ab = towerAbilitiesOf(hero);
    final nudge = run.rules >= 2 ? hero.pickedPoints : const <String, int>{};
    final cap = towerNudgeStatCapOf(run.rules);
    final total = nudge.values.fold<int>(0, (a, b) => a + b);
    Widget big(String v, String w, {bool red = false}) => Expanded(
          child: Column(children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(v,
                  style: _sp(30, red ? inkRed : _ink, weight: FontWeight.w700)),
            ),
            Text(w, maxLines: 1, style: _sp(13, _ink.withValues(alpha: 0.7))),
          ]),
        );
    return SingleChildScrollView(
      child: Column(children: [
        Row(children: [
          big('${hero.currentHealth}/${hero.maxHealth}',
              tr(ref, 'tower_bm_seal_hp'),
              red: true),
          big('${hero.level}', tr(ref, 'tower_bm_seal_level')),
          big('$armour', tr(ref, 'tower_bm_seal_armour')),
          big('$damage', tr(ref, 'tower_bm_seal_damage')),
        ]),
        const SizedBox(height: 6),
        // The radar in ink straight on the page; each ability's nudge
        // boxes under its corner.
        LayoutBuilder(builder: (context, box) {
          final side = math.min(box.maxWidth, 330.0);
          final r = side / 2 - 50;
          final centre = Offset(side / 2, side / 2 + 4);
          return SizedBox(
            width: side,
            height: side + 64,
            child: Stack(clipBehavior: Clip.none, children: [
              LevelUpStatsArea(
                  before: ab,
                  after: null,
                  label: (k) {
                    final n = nudge[k] ?? 0;
                    final name = tr(ref, abilityAbbrevKey(k));
                    return n > 0 ? '$name +$n' : name;
                  }),
              if (cap > 0)
                for (final (i, k) in abilityRadarOrder.indexed)
                  Builder(builder: (context) {
                    final a = -math.pi / 2 + i * 2 * math.pi / 8;
                    final p =
                        centre + Offset(math.cos(a), math.sin(a)) * (r + 30);
                    final n = nudge[k] ?? 0;
                    return Positioned(
                      left: p.dx - cap * 4.5,
                      top: p.dy +
                          1 +
                          MediaQuery.textScalerOf(context).scale(13) * 1.25 +
                          MediaQuery.textScalerOf(context).scale(10) +
                          9,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        for (var j = 0; j < cap; j++)
                          Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                                color: j < n ? inkGold : Colors.transparent,
                                border: Border.all(
                                    color: j < n
                                        ? inkGold
                                        : _ink.withValues(alpha: 0.4))),
                          ),
                      ]),
                    );
                  }),
            ]),
          );
        }),
        if (run.rules >= 2) ...[
          const SizedBox(height: 10),
          Text(
              tr(ref, 'tower_bm_nudges')
                  .replaceAll('{n}', '$total')
                  .replaceAll('{cap}', '${towerNudgeClimbCapOf(run.rules)}'),
              style: _sp(14, _ink.withValues(alpha: 0.75))),
        ],
      ]),
    );
  }

  // -------------------------------------------------------------- gear
  Widget _gear() {
    final items = ref.watch(localizedDbProvider(itemsSchema)).value ?? const {};
    Map<String, dynamic>? row(String? id) =>
        id == null ? null : (items[id] as Map?)?.cast<String, dynamic>();
    String slotWord(String slot) => switch (slot) {
          'Weapon' => fr ? 'Arme' : 'Weapon',
          'Head' => fr ? 'Tête' : 'Head',
          'Top' => fr ? 'Corps' : 'Body',
          'Bottom' => fr ? 'Jambes' : 'Legs',
          'Foot' => fr ? 'Pieds' : 'Feet',
          _ => fr ? 'Bannière' : 'Banner',
        };
    TowerPrintShape shapeOf(String slot, Map<String, dynamic> item) {
      final atk = (item['attackDamage'] as num?) ?? 0;
      final arm = (item['armor'] as num?) ?? 0;
      final type = slot == 'Weapon'
          ? (atk == 0 && arm > 0 ? 'shield' : 'weapon')
          : const {'Top', 'Head', 'Bottom', 'Foot'}.contains(slot)
              ? 'armour'
              : 'charm';
      return towerPrintShapes[type]!;
    }

    /// The piece's first number as the game words it ("Light Dmg 3").
    String? numberOf(Map<String, dynamic> item) {
      final lines = gearStatLines(item, null, lang);
      if (lines.isEmpty) return null;
      final l = lines.first;
      return '${l.label} ${l.value}';
    }

    Widget tile(String slot) {
      final id = hero.equippedBySlot[slot];
      final item = row(id);
      final r = id == null
          ? 0
          : towerCardRarityOf(TowerReward(TowerRewardKind.gear, id: id), data);
      final n = item == null ? null : numberOf(item);
      return SizedBox(
        width: 84,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
                color: _vellum,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                    color: id == null ? _ink.withValues(alpha: 0.3) : inkBlack,
                    width: id == null ? 1.5 : 2.5)),
            child: id == null || item == null
                ? Center(
                    child:
                        Text('—', style: _sp(20, _ink.withValues(alpha: 0.3))))
                : Stack(children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: _onShape(shapeOf(slot, item), r,
                            ItemPixelIcon(id, null, size: 48)),
                      ),
                    ),
                    Positioned(
                      left: 3,
                      top: 3,
                      right: 3,
                      bottom: 3,
                      child: IgnorePointer(
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                    color: towerPrintRarityColor(r),
                                    width: 1.2))),
                      ),
                    ),
                  ]),
          ),
          const SizedBox(height: 2),
          Text(slotWord(slot).toUpperCase(),
              style: _sp(10, _ink.withValues(alpha: 0.55), spacing: 1.5)),
          if (n != null)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(n,
                  maxLines: 1, style: _sp(13, _ink, weight: FontWeight.w700)),
            ),
        ]),
      );
    }

    final walk = heroWalkName(hero.raceId, hero.professionId);
    final aside = towerSetAsideOf(hero);
    Widget bagTile(Widget child, {String? count, int? rarity}) => Container(
          width: 52,
          height: 52,
          margin: const EdgeInsets.only(right: 6, bottom: 6),
          decoration: BoxDecoration(
              color: _vellum,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                  color:
                      rarity == null ? inkBlack : towerPrintRarityColor(rarity),
                  width: 2)),
          child: Stack(children: [
            Center(child: child),
            if (count != null)
              Positioned(
                  right: 3,
                  bottom: 1,
                  child: Text(count,
                      style: _sp(12, _ink, weight: FontWeight.w700))),
          ]),
        );
    final weapon = row(hero.equippedBySlot['Weapon']);
    return SingleChildScrollView(
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Column(children: [
            for (final sl in const ['Head', 'Weapon', 'Banner'])
              Padding(
                  padding: const EdgeInsets.only(bottom: 6), child: tile(sl)),
          ]),
          SizedBox(
            width: 150,
            height: 236,
            child: Stack(alignment: Alignment.center, children: [
              Positioned.fill(
                  child: Image.asset('${towerInkTabFolder}ink_alcove.png',
                      fit: BoxFit.fill, filterQuality: FilterQuality.none)),
              Positioned(
                  left: 0,
                  top: 52,
                  width: 150,
                  height: 150,
                  child: Image.asset(levelUpHeroAsset(walk),
                      height: 150,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.none)),
            ]),
          ),
          Column(children: [
            for (final sl in const ['Top', 'Bottom', 'Foot'])
              Padding(
                  padding: const EdgeInsets.only(bottom: 6), child: tile(sl)),
          ]),
        ]),
        if (weapon != null) ...[
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
                border: Border.all(color: inkBlack, width: 2),
                borderRadius: BorderRadius.circular(4)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text('${weapon['itemName']}',
                      style: _sp(18, _ink, weight: FontWeight.w700)),
                ),
                _dots(towerCardRarityOf(
                    TowerReward(TowerRewardKind.gear,
                        id: hero.equippedBySlot['Weapon']!),
                    data)),
              ]),
              const SizedBox(height: 2),
              Text(
                  [
                    for (final l in gearStatLines(weapon, null, lang))
                      '${l.label} ${l.value}'
                  ].join(' · '),
                  style: _sp(15, _ink)),
            ]),
          ),
        ],
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 6),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(fr ? 'DANS LE SAC' : 'IN THE BAG',
                style: _sp(12, _ink.withValues(alpha: 0.6), spacing: 2)),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Wrap(children: [
            bagTile(const Icon(Icons.local_drink_outlined, color: _ink),
                count:
                    '×${run.potions + towerFlaskOf(run.status == TowerStatus.choosing ? run.copyWith(floor: run.floor + 1) : run)}'),
            bagTile(const Icon(Icons.healing_outlined, color: _ink),
                count: '×${run.antidotes}'),
            for (final id in aside)
              bagTile(ItemPixelIcon(id, null, size: 32),
                  rarity: towerCardRarityOf(
                      TowerReward(TowerRewardKind.gear, id: id), data)),
          ]),
        ),
      ]),
    );
  }

  // ---------------------------------------------------------- skill page
  Widget _skillPage() {
    final id = widget.skillId!;
    final faces = _facesOf(run, data, hero, hero.diceId);
    final on = [
      for (final f in faces)
        if (f.skillId == id) f.index + 1
    ];
    final tier = hero.skillTiers[id] ?? 0;
    final now = _power(run, data, hero, id, tier);
    final next = _power(run, data, hero, id, math.min(tier + 1, 3));
    final reward = TowerReward(TowerRewardKind.skill, id: id);
    final sentence = towerCardText(ref, reward).text;
    Widget line(String label, Widget right) => Container(
          height: 44,
          decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: _rule, width: 1.5))),
          child: Row(children: [
            Text(label, style: _sp(16, _ink, weight: FontWeight.w700)),
            const Spacer(),
            right,
          ]),
        );
    return SingleChildScrollView(
      child: Column(children: [
        const SizedBox(height: 4),
        _card(ref, run, data, reward, k: 1.5),
        const SizedBox(height: 14),
        Text(sentence, textAlign: TextAlign.center, style: _sp(17, _ink)),
        const SizedBox(height: 12),
        Container(height: 1.5, color: _rule),
        line(
            fr ? 'Faces' : 'Faces',
            Row(children: [
              for (final n in on)
                Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: _seal('$n', size: 26)),
            ])),
        line(
            fr ? 'Rang' : 'Rank',
            Row(children: [
              for (var i = 0; i < 3; i++)
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(left: 4),
                  decoration: BoxDecoration(
                      color: i < tier ? inkGold : Colors.transparent,
                      border: Border.all(color: _ink, width: 2)),
                ),
            ])),
        if (now != null && next != null && next.$2 != now.$2)
          line(
              fr ? 'Rang suivant' : 'Next rank',
              Text('${now.$2} → ${next.$2} ${_word(ref, now.$1, mage: _mage)}',
                  style: _sp(18, _ink, weight: FontWeight.w700))),
      ]),
    );
  }
}

/// Where each shape's ink lies on its 216 x 400 card (its alpha's box).
const Map<TowerPrintShape, (double, double, double, double)> _shapeBox = {
  TowerPrintShape.waveArc: (6, 56, 169, 222),
  TowerPrintShape.waveSpray: (54, 87, 210, 241),
  TowerPrintShape.inkCircle: (30, 60, 194, 222),
  TowerPrintShape.inkSweep: (20, 118, 188, 176),
  TowerPrintShape.waveMoon: (14, 52, 202, 238),
  TowerPrintShape.waveCurl: (30, 52, 198, 223),
  TowerPrintShape.inkDrop: (0, 0, 216, 400),
  TowerPrintShape.tongaPlanes: (0, 0, 216, 400),
  TowerPrintShape.tongaBand: (0, 0, 216, 400),
};

/// [child] centred on [shape] drawn in rarity [rarity]'s colours at [scale]
/// of its card (0.5: the 112 px card's own), its ink centred in the box and
/// cropped by it.
Widget _onShape(TowerPrintShape shape, int rarity, Widget child,
    {double scale = 0.5}) {
  final (l, t, r, b) = _shapeBox[shape]!;
  final cx = (l + r) / 2 * scale, cy = (t + b) / 2 * scale;
  return LayoutBuilder(builder: (context, c) {
    final w = c.maxWidth, h = c.maxHeight;
    return ClipRect(
      child: Stack(clipBehavior: Clip.hardEdge, children: [
        Positioned(
          left: (w / 2 - cx).roundToDouble(),
          top: (h / 2 - cy).roundToDouble(),
          width: 216 * scale,
          height: 400 * scale,
          child: Image.asset(shape.asset(rarity),
              fit: BoxFit.fill, filterQuality: FilterQuality.none),
        ),
        Center(child: child),
      ]),
    );
  });
}

/// An index tab with pixel-stepped top corners, black edge, open at the foot
/// when it is the page shown.
class _PixelTab extends CustomPainter {
  const _PixelTab({required this.fill, required this.open});
  final Color fill;
  final bool open;

  Path _shape(Size s, double inset) {
    const st = 3.0;
    final i = inset;
    return Path()
      ..moveTo(i, s.height)
      ..lineTo(i, 3 * st + i)
      ..lineTo(st + i, 3 * st + i)
      ..lineTo(st + i, 2 * st + i)
      ..lineTo(2 * st + i, 2 * st + i)
      ..lineTo(2 * st + i, st + i)
      ..lineTo(3 * st + i, st + i)
      ..lineTo(3 * st + i, i)
      ..lineTo(s.width - 3 * st - i, i)
      ..lineTo(s.width - 3 * st - i, st + i)
      ..lineTo(s.width - 2 * st - i, st + i)
      ..lineTo(s.width - 2 * st - i, 2 * st + i)
      ..lineTo(s.width - st - i, 2 * st + i)
      ..lineTo(s.width - st - i, 3 * st + i)
      ..lineTo(s.width - i, 3 * st + i)
      ..lineTo(s.width - i, s.height);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(_shape(size, 0)..close(), Paint()..color = fill);
    final edge = Paint()
      ..color = inkBlack
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.miter;
    canvas.drawPath(_shape(size, 1.5), edge);
    if (!open) {
      canvas.drawLine(Offset(0, size.height - 1.5),
          Offset(size.width, size.height - 1.5), edge);
    }
  }

  @override
  bool shouldRepaint(_PixelTab old) => old.fill != fill || old.open != open;
}
