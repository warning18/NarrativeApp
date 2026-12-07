// The step "Place your new skill" (v2.10.175, Core's v2.10.169 rule, the
// picture the user approved): a skill card taken waits for a face of the die
// in play. The die's faces go round it; a tap picks one, the red strip says
// what that face loses (its skill, or its number, for the rest of the climb)
// before "Place it here". A special die's own face shows a padlock. A gold
// thumb marks the bot's pick ("Let the die decide"); "Keep my die as it is"
// declines and the new skill is lost too. Looks only: the rule is
// tower_skill_face.dart's.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/dice_faces.dart' show skillDisplayName;
import '../../data/tower/tower_hero.dart' show TowerData, towerHeroOf;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_skill_face.dart';
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../utils/pixel_icons/game_pixel_icons.dart';
import '../../widgets/die_skins.dart';
import '../../widgets/rolling_die.dart';
import '../skills/die_slot_ring.dart';
import 'ink/ink_kit.dart';
import 'ink/ink_palette.dart';
import 'tower_face_disc.dart';

class TowerPlaceSkill extends ConsumerStatefulWidget {
  const TowerPlaceSkill({
    super.key,
    required this.run,
    required this.data,
    required this.onPlace,
  });

  final TowerRun run;
  final TowerData data;

  /// The face chosen ([towerSkillKeptOff]: the die kept as it is).
  final void Function(int faceIndex) onPlace;

  @override
  ConsumerState<TowerPlaceSkill> createState() => _TowerPlaceSkillState();
}

class _TowerPlaceSkillState extends ConsumerState<TowerPlaceSkill> {
  int? _sel;

  @override
  Widget build(BuildContext context) {
    final run = widget.run, data = widget.data;
    final lang = ref.watch(appLanguageProvider);
    final hero = towerHeroOf(run, data);
    final skillId = towerPendingSkillOf(run, data, hero: hero);
    if (skillId == null) return const SizedBox.shrink();
    final offered = {
      for (final f in towerSkillFacesOf(run, data, hero: hero)) f.index: f,
    };
    final pick = towerBotSkillFace(hero, skillId, data);
    final sel = (_sel != null && offered[_sel]?.locked == false)
        ? _sel!
        : (pick >= 0
            ? pick
            : offered.values
                .firstWhere((f) => !f.locked,
                    orElse: () => offered.values.first)
                .index);
    final faces = hero.diceFaces;
    final name = skillDisplayName(skillId, language: lang);

    // One source per slot: a face that holds a learned skill is drawn as that
    // skill (its icon and name), the strip and the die say the same; ATK/DEF
    // only for a face that is really a basic one.
    // Read from the die itself, not from the offer: a slot the step does not
    // offer (a fixed or blank face of a special die) holds its skill too.
    String? heldSkill(int i) {
      final set = hero.diceSkillAssignments['$i'];
      if (set != null && set.isNotEmpty) return set;
      final o = offered[i];
      return o != null && o.kind == TowerSkillFaceKind.skill ? o.skillId : null;
    }

    Widget faceDisc(int i, double side) {
      final held = heldSkill(i);
      return TowerFaceDisc(
          face: faces[i],
          side: side,
          skillId: held,
          label: held == null ? null : skillDisplayName(held, language: lang));
    }

    Widget disc(int i, double side) {
      final o = offered[i];
      if (o == null) {
        return Opacity(opacity: 0.35, child: faceDisc(i, side));
      }
      if (o.locked) {
        return Tooltip(
          key: Key('tower_place_locked_$i'),
          message: tr(ref, 'tower_place_locked'),
          triggerMode: TooltipTriggerMode.tap,
          child: Stack(alignment: Alignment.center, children: [
            Opacity(opacity: 0.4, child: faceDisc(i, side)),
            Icon(Icons.lock, size: side * 0.42, color: inkPaper),
          ]),
        );
      }
      final chosen = i == sel;
      return GestureDetector(
        key: Key('tower_place_face_$i'),
        onTap: () => setState(() => _sel = i),
        child: Stack(clipBehavior: Clip.none, children: [
          chosen
              ? Container(
                  width: side,
                  height: side,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: inkDark,
                      border: Border.all(color: inkRed, width: 2.5)),
                  alignment: Alignment.center,
                  child: SkillPixelIcon(skillId, size: side * 0.6),
                )
              : faceDisc(i, side),
          if (o.recommended)
            Positioned(
              left: -2,
              bottom: -2,
              child: Container(
                key: Key('tower_place_pick_$i'),
                padding: const EdgeInsets.all(3),
                decoration:
                    const BoxDecoration(shape: BoxShape.circle, color: inkGold),
                child: const Icon(Icons.thumb_up,
                    size: IconSize.inline, color: inkBlack),
              ),
            ),
        ]),
      );
    }

    // What the chosen face holds now, drawn small, and what is said of it.
    final held = offered[sel];
    final face = faces[sel];
    Widget before;
    String line;
    var losing = true;
    if (held == null || held.kind == TowerSkillFaceKind.open) {
      losing = false;
      before = TowerFaceDisc(face: face, side: 44);
      line = tr(ref, 'tower_place_open').replaceAll('{n}', '${sel + 1}');
    } else if (held.kind == TowerSkillFaceKind.skill && held.skillId != null) {
      before = Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: inkDark,
              border: Border.all(color: inkGold, width: 1.5)),
          alignment: Alignment.center,
          child: SkillPixelIcon(held.skillId!, size: IconSize.s24));
      final tier = held.tier > 0 ? ' ${held.tier}' : '';
      line = tr(ref, 'tower_place_lost').replaceAll(
          '{what}', '${skillDisplayName(held.skillId!, language: lang)}$tier');
    } else {
      before = TowerFaceDisc(face: face, side: 44);
      line = tr(ref, 'tower_place_lost').replaceAll(
          '{what}', '${face['faceName'] ?? face['type']} ${face['value']}');
    }

    // The die takes what the rest leaves, never less than a ring that reads;
    // on a small phone with large text the step scrolls instead of
    // overflowing (issue #1470: 320 px, French, 1.3x text).
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return LayoutBuilder(builder: (context, box) {
      final ringHeight = (box.maxHeight - 340 * scale).clamp(230.0, 640.0);
      return SingleChildScrollView(
          key: const Key('tower_place_scroll'),
          child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Text(tr(ref, 'tower_place_title'),
                          key: const Key('tower_place_title'),
                          style: const TextStyle(
                              fontFamily: InkFonts.display,
                              fontSize: 26,
                              height: 1.1,
                              color: inkPaper)),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: inkDark.withValues(alpha: 0.92),
                          border: Border.all(color: inkGold, width: 2)),
                      child: Row(children: [
                        SkillPixelIcon(skillId, size: IconSize.s32),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(name,
                                  key: const Key('tower_place_skill'),
                                  style: const TextStyle(
                                      fontFamily: InkFonts.display,
                                      fontSize: 17,
                                      color: inkPaper)),
                              Text(tr(ref, 'tower_place_hint'),
                                  style: const TextStyle(
                                      fontFamily: InkFonts.prose,
                                      fontSize: 12.5,
                                      height: 1.25,
                                      color: inkGrey)),
                            ])),
                      ]),
                    ),
                    SizedBox(
                      height: ringHeight,
                      child: DieSlotRing(
                        count: faces.length,
                        slot: (i, side, compact) => disc(i, side),
                        center: RollingDie(
                            faceCount: faces.length,
                            face: sel,
                            size: 104,
                            skin: dieSkinOf(hero.diceId),
                            dieId: hero.diceId,
                            glyphOf: (i) => i == sel
                                ? SkillPixelIcon(skillId, size: IconSize.s32)
                                : towerDieGlyph(faces[i],
                                    skillId: heldSkill(i))),
                      ),
                    ),
                    Container(
                      key: const Key('tower_place_strip'),
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: (losing ? inkRed : inkDark)
                              .withValues(alpha: 0.35),
                          border:
                              Border.all(color: losing ? inkRed : inkSlate)),
                      child: Row(children: [
                        before,
                        const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: Icon(Icons.arrow_forward,
                                size: IconSize.s24, color: inkGold)),
                        Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: inkDark,
                                border: Border.all(color: inkGold, width: 1.5)),
                            alignment: Alignment.center,
                            child: SkillPixelIcon(skillId, size: IconSize.s24)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              if (losing)
                                Text(
                                    tr(ref, 'tower_place_replaced')
                                        .replaceAll('{n}', '${sel + 1}')
                                        .toUpperCase(),
                                    style: const TextStyle(
                                        fontFamily: InkFonts.prose,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.6,
                                        color: inkRed)),
                              Text(line,
                                  key: const Key('tower_place_line'),
                                  style: const TextStyle(
                                      fontFamily: InkFonts.prose,
                                      fontSize: 14,
                                      height: 1.25,
                                      color: inkPaper)),
                            ])),
                      ]),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: InkButton(
                        buttonKey: const Key('tower_place_confirm'),
                        primary: true,
                        height: 46,
                        label: tr(ref, 'tower_place_confirm'),
                        onPressed: () => widget.onPlace(sel),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: InkButton(
                                buttonKey: const Key('tower_place_decide'),
                                label: tr(ref, 'tower_place_decide'),
                                onPressed: () => widget.onPlace(pick),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(children: [
                                TextButton(
                                  key: const Key('tower_place_keep'),
                                  onPressed: () =>
                                      widget.onPlace(towerSkillKeptOff),
                                  child: Text(tr(ref, 'tower_place_keep'),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          fontFamily: InkFonts.prose,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: inkPaper)),
                                ),
                                Text(tr(ref, 'tower_place_keep_note'),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontFamily: InkFonts.prose,
                                        fontSize: 11,
                                        color: inkGrey)),
                              ]),
                            ),
                          ]),
                    ),
                  ])));
    });
  }
}
