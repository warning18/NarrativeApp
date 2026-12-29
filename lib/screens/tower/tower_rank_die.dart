// The die under a rank-up card (v2.10.204, the user's answer of 5 December
// 2026): the hero's die as it is in play, each face the real die tile of the
// fights (DieFaceTile, the die's own plate and the skill's pixel icon), the
// faces holding the skill a rank-up makes stronger lit in gold with a glow,
// the others dimmed. A skill on several faces lights all of them; a skill not
// on the die yet leaves every face dim. Looks only: which faces hold the
// skill is the hero's own (skill tiers and assignments), no number is
// computed here.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/combat_engine.dart'
    show SkillPowerKind, applySkillTier, maxSkillTier, skillPowerAt;
import '../../combat/dice_faces.dart' show faceSkillId, limitedFaceAssignments;
import '../../data/tower/tower_basic_skills.dart' show basicSkillsOf;
import '../../data/tower/tower_hero.dart' show TowerData, towerHeroOf;
import '../../data/tower/tower_run.dart';
import '../../gamedata/db_schema.dart';
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../providers/game_db_providers.dart';
import '../../theme/motion.dart';
import '../../utils/face_style.dart';
import '../../utils/pixel_icons/game_pixel_icons.dart' show SkillPixelIcon;
import '../../widgets/die_3d.dart';
import '../../widgets/die_skins.dart';
import 'ink/ink_palette.dart';
import 'tower_basic_marks.dart' show towerBasicUnitKey;
import 'tower_skill_info.dart';

/// The indexes of the faces of [faces] that hold [skillId]: any face the
/// skill is set on ([assigned], by index: a numbered face such as Guard
/// too), or else a Skill face linked to it.
List<int> towerRankDieLitFaces(
  List<Map<String, dynamic>> faces,
  Map<String, String> assigned,
  String skillId,
) {
  return [
    for (final (i, f) in faces.indexed)
      if (assigned.containsKey('$i')
          ? assigned['$i'] == skillId
          : f['type'] == 'Skill' && '${f['linkedSkillID'] ?? ''}' == skillId)
        i,
  ];
}

/// What a rank-up changes in [skill]: its damage, its healing or, for a skill
/// that changes neither, its multiplier, at [tier] and the next one (the story's
/// applySkillTier, no second formula). Each row is its label key and the two
/// values as written.
List<({String key, String from, String to})> towerRankDieNumbers(
  Map<String, dynamic> skill,
  int tier, {
  int? baseDamage,
  int? nextBaseDamage,
  bool wardRanks = false,
  bool rankFloor = false,
}) {
  final next = (tier + 1).clamp(0, maxSkillTier);
  // With the hero's base damage: the whole blow, as the fight resolves it
  // (#1856: the skill's own addition alone read "3 to 4" at every rank).
  if (baseDamage != null) {
    final a = skillPowerAt(
      skill,
      tier,
      baseDamage: baseDamage,
      wardRanks: wardRanks,
      rankFloor: rankFloor,
    );
    // [nextBaseDamage]: the hero's once the card's +1 stat is in (the
    // card's chip, towerNudgeOn).
    final b = skillPowerAt(
      skill,
      next,
      baseDamage: nextBaseDamage ?? baseDamage,
      wardRanks: wardRanks,
      rankFloor: rankFloor,
    );
    // Rules 33 (rankFloor): a mana skill's rank gives a mana (Channel,
    // Prayer), told as such.
    if (a != null &&
        b != null &&
        (a.kind == SkillPowerKind.damage ||
            a.kind == SkillPowerKind.heal ||
            (rankFloor && a.kind == SkillPowerKind.mana))) {
      return [
        (
          key: switch (a.kind) {
            SkillPowerKind.heal => 'tower_rank_die_heal',
            SkillPowerKind.mana => 'tower_rank_die_mana',
            _ => 'tower_rank_die_damage',
          },
          from: '${a.value}',
          to: '${b.value}',
        ),
      ];
    }
  }
  final a = applySkillTier(
        skill,
        tier,
        wardRanks: wardRanks,
        rankFloor: rankFloor,
        baseDamage: baseDamage ?? 0,
      ),
      b = applySkillTier(
        skill,
        next,
        wardRanks: wardRanks,
        rankFloor: rankFloor,
        baseDamage: baseDamage ?? 0,
      );
  int n(Map<String, dynamic> m, String k) => (m[k] as num?)?.toInt() ?? 0;
  final rows = <({String key, String from, String to})>[];
  if (n(b, 'damageMod') != n(a, 'damageMod')) {
    rows.add((
      key: 'tower_rank_die_damage',
      from: '${n(a, 'damageMod')}',
      to: '${n(b, 'damageMod')}',
    ));
  }
  if (n(b, 'healAmount') != n(a, 'healAmount')) {
    rows.add((
      key: 'tower_rank_die_heal',
      from: '${n(a, 'healAmount')}',
      to: '${n(b, 'healAmount')}',
    ));
  }
  if (n(b, 'blockAmount') != n(a, 'blockAmount')) {
    rows.add((
      key: 'tower_rank_die_block',
      from: '${n(a, 'blockAmount')}',
      to: '${n(b, 'blockAmount')}',
    ));
  }
  if (rows.isEmpty) {
    String x(Map<String, dynamic> m) =>
        ((m['damageMultiplier'] as num?)?.toDouble() ?? 1.0).toStringAsFixed(1);
    if (x(a) != x(b)) {
      rows.add((key: 'tower_rank_die_power', from: x(a), to: x(b)));
    }
  }
  return rows;
}

class TowerRankDie extends ConsumerWidget {
  const TowerRankDie({
    super.key,
    required this.run,
    required this.data,
    required this.skillId,
    this.tile = 46,
    this.tier = 0,
    this.nudge,
    this.showNumbers = true,
  });

  final TowerRun run;
  final TowerData data;
  final String skillId;

  /// The skill's tier now (the card's step is tier + 1 to tier + 2).
  final int tier;

  /// A face's side.
  final double tile;

  /// The stat the card's "+1" chip raises (towerNudgeOn): the step's
  /// number is the hero's with it.
  final String? nudge;

  /// The boxed numbers ("Damage 7 to 9"); a print card already says them.
  final bool showNumbers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hero = towerHeroOf(run, data);
    final faces = hero.diceFaces;
    if (faces.isEmpty) return const SizedBox.shrink();
    final skills =
        ref.watch(localizedDbProvider(skillsSchema)).value ?? const {};
    // A basic skill lights every numbered face of its kind (v2.10.280).
    final basicType = basicSkillsOf(data.skills.cast<String, dynamic>())
        .entries
        .where((e) => e.value == skillId)
        .map((e) => e.key)
        .firstOrNull;
    final lit = basicType != null
        ? {
            for (final (i, f) in faces.indexed)
              if (f['type'] == basicType) i,
          }
        : towerRankDieLitFaces(
            faces,
            hero.diceSkillAssignments,
            skillId,
          ).toSet();
    final skillRow = (data.skills[skillId] as Map?)?.cast<String, dynamic>();
    // A basic skill adds one to every face of its kind: one line, "+1 damage".
    final numbers = basicType != null
        ? [
            (
              key: 'tower_basic_rank_gain',
              from: '',
              to: trFor(
                ref.watch(appLanguageProvider),
                towerBasicUnitKey(basicType),
                calling: run.professionId,
              ),
            ),
          ]
        : skillRow == null
            ? const <({String key, String from, String to})>[]
            : towerRankDieNumbers(
                skillRow,
                tier,
                baseDamage: hero.baseDamage,
                nextBaseDamage: nudge == null
                    ? null
                    : (hero.copy()..addAbilities({nudge!: 1})).baseDamage,
                wardRanks: run.wardRanks,
                rankFloor: run.rankFloor,
              );
    final skin = dieSkinOf(hero.diceId);
    final plated = skin.plate != null;
    final placement = CubeFacePlacement.of(0, Matrix4.identity(), tile / 2);

    // The skill each face casts, as the fight rolls it: a pick that holds on
    // a numbered face too, else a skill face's own.
    final kept = limitedFaceAssignments(
      faces,
      hero.diceSkillAssignments,
      data.skills.cast<String, dynamic>(),
    );
    Widget face(int i) {
      final f = faces[i];
      final cast = faceSkillId(f, kept['$i']);
      final isSkill = cast != null;
      final id = cast ?? '';
      final skillRow = isSkill ? (skills[id] as Map?) : null;
      final kind = faceKind(
        '${f['type']}',
        skill: skillRow?.cast<String, dynamic>(),
      );
      final on = lit.contains(i);
      final value = (f['value'] as num?)?.toInt() ?? 0;
      final glyph = isSkill
          ? SkillPixelIcon(id, size: tile * 0.7)
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  kind.icon,
                  size: value > 0 ? tile * 0.42 : tile * 0.6,
                  color: plated ? diePlateGlyphColor : kind.color,
                  shadows: plated ? diePlateGlyphShadows : null,
                ),
                if (value > 0)
                  Text(
                    '$value',
                    style: TextStyle(
                      fontSize: tile * 0.3,
                      fontWeight: FontWeight.bold,
                      height: 1,
                      color: plated ? diePlateGlyphColor : kind.color,
                      shadows: plated ? diePlateGlyphShadows : null,
                    ),
                  ),
              ],
            );
      final tint = kind == FaceKind.attack ? inkRed : inkGrey;
      final tile0 = AnimatedOpacity(
        key: Key('tower_rank_die_face_$i'),
        duration: Motion.fast,
        opacity: on || lit.isEmpty ? 1 : 0.5,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(tile * 0.1),
            boxShadow: on
                ? [
                    BoxShadow(
                      color: inkGold.withValues(alpha: 0.7),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ]
                : const [],
          ),
          child: DieFaceTile(
            face: DieCubeFace(glyph: glyph, color: tint),
            size: tile,
            skin: skin,
            skinned: true,
            placement: placement,
            ring: on ? inkGold : null,
          ),
        ),
      );
      // A double tap on a skill face reads the skill (v2.10.333).
      return isSkill
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              onDoubleTap: () => showTowerSkillInfo(context, ref, id),
              child: tile0,
            )
          : tile0;
    }

    return Column(
      key: const Key('tower_rank_die'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(ref, lit.isEmpty ? 'tower_rank_die_none' : 'tower_rank_die_lit'),
          key: const Key('tower_rank_die_title'),
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [for (var i = 0; i < faces.length; i++) face(i)],
        ),
        for (final r in (showNumbers ? numbers : const <dynamic>[]))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: inkGold, width: 1.5),
                color: inkDark.withValues(alpha: 0.5),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                child: Text(
                  tr(
                    ref,
                    r.key,
                  ).replaceAll('{from}', r.from).replaceAll('{to}', r.to),
                  key: Key('${r.key}_line'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
