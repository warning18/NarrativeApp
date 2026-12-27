// The step "Place your new skill" (v2.10.175, Core's v2.10.169 rule, the
// picture the user approved): a skill card taken waits for a face of the die
// in play. The die's faces go round it; a tap picks one, the red strip says
// what that face loses (its skill, or its number, for the rest of the climb)
// before "Place it here". A special die's own face shows a padlock. A gold
// thumb marks the face offered first; "Keep my die as it is"
// declines and the new skill is lost too. Looks only: the rule is
// tower_skill_face.dart's.
import 'dart:math' as math;

import 'descent_words.dart';

import 'package:flutter/material.dart';

import '../../combat/carver_bastion.dart'
    show BastionSkill, bastionSlamFace, bastionSlamSkillId;
import 'tower_bastion_view.dart';

import '../../combat/combat_engine.dart' show channeledPower;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_rewards.dart' show TowerReward;
import '../../data/tower/tower_tables.dart' show TowerRewardKind;
import '../../combat/dice_faces.dart' show skillDisplayName;
import '../../data/tower/tower_hero.dart' show TowerData, towerHeroOf;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_skill_face.dart';
import '../../gamedata/db_schema.dart';
import '../../l10n/app_locale.dart';
import '../../providers/game_db_providers.dart';
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../utils/pixel_icons/game_pixel_icons.dart';
import '../../widgets/die_3d.dart';
import '../../widgets/die_skins.dart';
import '../../widgets/rolling_die.dart';
import 'ink/ink_kit.dart';
import 'ink/ink_palette.dart';
import 'ink/ink_weather.dart' show InkSeasonBehind;
import 'tower_skill_info.dart';
import 'tower_face_disc.dart';
import 'tower_place_ring.dart';
import '../../widgets/empty_face.dart';
import 'tower_offer_view.dart' show towerCardPowerLine;
import 'tower_pinned_actions.dart';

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

  /// The title and the skill's box, measured after a frame: the ring of
  /// faces takes the room left under them (every face in reach without
  /// scrolling on a short phone).
  final GlobalKey _top = GlobalKey();
  double? _topH;

  void _measureTop(Duration _) {
    if (!mounted) return;
    final box = _top.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final h = box.size.height;
    if (_topH == null || (h - _topH!).abs() > 0.5) setState(() => _topH = h);
  }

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
    final pick = towerOfferedSkillFace(hero, skillId, data);
    final sel = (_sel != null && offered[_sel]?.locked == false)
        ? _sel!
        : (pick >= 0
            ? pick
            : offered.values
                .firstWhere(
                  (f) => !f.locked,
                  orElse: () => offered.values.first,
                )
                .index);
    // A Bastion Carver's die as the fight rolls it (#1902): its Carved Guard
    // at its real value. The Slam is found apart (slamNow, slamTo) and drawn
    // on its face as a held skill.
    final kit = towerBastionKitOf(run, hero);
    final faces = towerFacesAsRolled(
      hero.diceFaces,
      hero.diceSkillAssignments,
      kit.difference({BastionSkill.bastionSlam}),
    );
    final name = skillDisplayName(skillId, language: lang);

    // One source per slot: a face that holds a learned skill is drawn as that
    // skill (its icon and name), the strip and the die say the same; ATK/DEF
    // only for a face that is really a basic one.
    // Read from the die itself, not from the offer: a slot the step does not
    // offer (a fixed or blank face of a special die) holds its skill too.
    // A Bastion Carver's Slam, on the face the fight puts it (#1902).
    final slamNow = kit.contains(BastionSkill.bastionSlam)
        ? bastionSlamFace(faces, hero.diceSkillAssignments)
        : -1;
    String? heldSkill(int i) {
      final set = hero.diceSkillAssignments['$i'];
      if (set != null && set.isNotEmpty) return set;
      if (i == slamNow) return bastionSlamSkillId;
      final o = offered[i];
      return o != null && o.kind == TowerSkillFaceKind.skill ? o.skillId : null;
    }

    final skin = dieSkinOf(hero.diceId);

    // A face as a plate of the die's own material, its name under it (the
    // stitched-ink Tower look: the die's plate and frame, never a flat disc).
    // [t] is the plate's side; a small plate (a d12's, a d20's) carries a
    // short name and a NEW tag on the chosen face instead of a second line.
    Widget plate(int i, double t) {
      final o = offered[i];
      final f = faces[i];
      final held = heldSkill(i);
      final chosen = i == sel;
      final locked = o != null && o.locked;
      final small = t < 56;
      // The new dice's empty face (rules 28), while nothing is set on it.
      final empty = !chosen && towerFaceShowsEmpty(f, setSkill: held);
      Widget glyph;
      if (chosen) {
        glyph = SkillPixelIcon(skillId, size: t * 0.62);
      } else if (empty) {
        glyph = EmptyFaceMark(size: t * 0.62);
      } else if (held != null) {
        glyph = SkillPixelIcon(held, size: t * 0.62);
      } else {
        // The die's own glyph: its value and its kind (ATK, DEF...).
        // Under 50 dp the kind (ATK, DEF) would touch the edge: the name
        // under the plate says it.
        glyph = towerDieGlyph(f, lang: lang, kind: t >= 50);
      }
      final String label;
      if (chosen) {
        label = name;
      } else if (empty) {
        label = towerFaceLine(f, lang, ownName: true);
      } else if (held != null) {
        label = skillDisplayName(held, language: lang);
      } else {
        label = towerFaceLine(f, lang, ownName: true);
      }
      final Widget tile = DieFaceTile(
        face: DieCubeFace(glyph: glyph, color: inkGrey),
        size: t,
        skin: skin,
        skinned: true,
        placement: CubeFacePlacement.of(0, Matrix4.identity(), t / 2),
        ring: chosen ? inkGold : null,
      );
      final Widget lit = chosen
          ? DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(t * 0.1),
                boxShadow: [
                  BoxShadow(
                    color: inkGold.withValues(alpha: 0.75),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: tile,
            )
          : tile;
      final Widget body = Column(
        key: Key('tower_place_slot_$i'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              lit,
              if (locked)
                Positioned.fill(
                  child: ColoredBox(color: inkBlack.withValues(alpha: 0.55)),
                ),
              if (locked)
                Positioned.fill(
                  child: Icon(Icons.lock, size: t * 0.42, color: inkPaper),
                ),
              // The ribbon of the new skill's face, the same at every size.
              if (chosen)
                Positioned(
                  top: -6,
                  right: -6,
                  child: Container(
                    key: const Key('tower_place_new_tag'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: const BoxDecoration(color: inkRed),
                    child: Text(
                      tr(ref, 'tower_place_new'),
                      style: const TextStyle(
                        fontFamily: InkFonts.prose,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                        color: inkPaper,
                      ),
                    ),
                  ),
                ),
              if (o != null && o.recommended)
                Positioned(
                  left: -4,
                  bottom: -4,
                  child: Container(
                    key: Key('tower_place_pick_$i'),
                    padding: const EdgeInsets.all(2.5),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: inkGold,
                    ),
                    child: const Icon(
                      Icons.thumb_up,
                      size: IconSize.inline,
                      color: inkBlack,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          SizedBox(
            width: t + 14,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: InkFonts.prose,
                fontSize: small ? 8.5 : 10.5,
                height: 1.1,
                fontWeight: FontWeight.w700,
                color: locked ? inkGrey : inkPaper,
                shadows: const [Shadow(blurRadius: 3, color: inkBlack)],
              ),
            ),
          ),
        ],
      );
      // What the face is and does, on a long press (a tap picks it).
      final tip = towerFaceTip(
        f,
        lang,
        assigned: held,
        skills: ref.read(localizedDbProvider(skillsSchema)).value,
      );
      if (o == null) {
        return Tooltip(
          message: tip,
          triggerMode: TooltipTriggerMode.longPress,
          child: Opacity(opacity: 0.4, child: body),
        );
      }
      if (locked) {
        return Tooltip(
          key: Key('tower_place_locked_$i'),
          message: tr(ref, 'tower_place_locked'),
          triggerMode: TooltipTriggerMode.tap,
          child: body,
        );
      }
      return Tooltip(
        message: tip,
        triggerMode: TooltipTriggerMode.longPress,
        child: GestureDetector(
          key: Key('tower_place_face_$i'),
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _sel = i),
          child: body,
        ),
      );
    }

    // What the chosen face holds now, and what is said of it: one line under
    // the ring, in red when something is lost (the strip is folded into the
    // chosen plate, whose red ring and name say which face is replaced).
    final cur = offered[sel];
    final face = faces[sel];
    String line;
    var losing = true;
    if (towerFaceShowsEmpty(face, setSkill: heldSkill(sel))) {
      // The new dice's empty face (rules 28): nothing is lost there.
      losing = false;
      line = tr(ref, 'tower_place_empty');
    } else if (cur == null || cur.kind == TowerSkillFaceKind.open) {
      losing = false;
      line = tr(ref, 'tower_place_open').replaceAll('{n}', '${sel + 1}');
    } else if (cur.kind == TowerSkillFaceKind.skill && cur.skillId != null) {
      final tier = cur.tier > 0 ? ' ${cur.tier}' : '';
      line = tr(ref, towerKeyFor('tower_place_lost', descent: run.isDescent))
          .replaceAll(
        '{what}',
        '${skillDisplayName(cur.skillId!, language: lang)}$tier',
      );
    } else {
      line = tr(
        ref,
        towerKeyFor('tower_place_lost', descent: run.isDescent),
      ).replaceAll('{what}', towerFaceLine(face, lang, ownName: true));
      // On a Guard or Mana face the skill plays at 70% with no floor (an
      // Attack or Heal face keeps at least its own number): said here, where
      // the face is picked (the December review).
      final type = '${face['type'] ?? ''}';
      if (type != 'Attack' && type != 'Heal' && type != 'Skill') {
        line =
            '$line ${tr(ref, 'tower_place_channeled').replaceAll('{n}', '${(channeledPower * 100).round()}')}';
      }
    }

    // A climb begun before TowerRun.dieKeeps: another skill the choice would
    // push off the die is said too (#1795).
    final pushed = towerPushedOffBy(run, data, sel, hero: hero);
    if (pushed.isNotEmpty) {
      losing = true;
      line =
          '$line ${tr(ref, 'tower_place_pushed').replaceAll('{what}', pushed.map((id) => skillDisplayName(id, language: lang)).join(', '))}';
    }

    // The Slam on the chosen face: where it goes, or that it goes with it.
    final slamTo = towerSlamAfterPlacing(
      faces,
      hero.diceSkillAssignments,
      kit,
      sel,
      skillId: skillId,
    );
    if (slamTo != null) {
      final slam = skillDisplayName(bastionSlamSkillId, language: lang);
      losing = true;
      line = slamTo < 0
          // No face left for it: the Slam is what is lost.
          ? tr(
              ref,
              towerKeyFor('tower_place_lost', descent: run.isDescent),
            ).replaceAll('{what}', slam)
          // It moves: the face's own line, then where the Slam goes.
          : '$line ${tr(ref, 'tower_place_slam_moves').replaceAll('{skill}', slam).replaceAll('{n}', '${slamTo + 1}')}';
    }

    // What the chosen face holds now, small, before the arrow.
    final Widget before;
    if (sel == slamNow) {
      // The Slam the fight puts on this face (#1902).
      before = const SkillPixelIcon(bastionSlamSkillId, size: IconSize.s24);
    } else if (cur != null &&
        cur.kind == TowerSkillFaceKind.skill &&
        cur.skillId != null) {
      before = SkillPixelIcon(cur.skillId!, size: IconSize.s24);
    } else {
      before = SizedBox(
        width: 34,
        height: 34,
        child: FittedBox(child: towerDieGlyph(face, lang: lang)),
      );
    }

    // On a small phone with large text the step scrolls instead of
    // overflowing (issue #1470: 320 px, French, 1.3x text).
    WidgetsBinding.instance.addPostFrameCallback(_measureTop);
    final short = MediaQuery.sizeOf(context).height < 600;
    return LayoutBuilder(
      builder: (context, box) {
        final width = math.min(box.maxWidth - 8, 372.0);
        // What the choice keeps or loses, Place it here, and the two other ways.
        final stripPart = <Widget>[
          // What the choice keeps or loses, read with the buttons.
          InkSeasonBehind(
            child: Padding(
              key: const Key('tower_place_strip'),
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  before,
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      Icons.arrow_forward,
                      size: IconSize.inline,
                      color: inkGold,
                    ),
                  ),
                  SkillPixelIcon(skillId, size: IconSize.s24),
                  const SizedBox(width: 8),
                  Flexible(
                    // On a short phone two lines at most, a size down (the faces
                    // need the room); never cut below a readable size.
                    child: Text(
                      line,
                      key: const Key('tower_place_line'),
                      maxLines: short ? 2 : null,
                      overflow: short ? TextOverflow.ellipsis : null,
                      style: TextStyle(
                        fontFamily: InkFonts.prose,
                        fontSize: short ? 12 : 13.5,
                        height: short ? 1.2 : 1.25,
                        fontWeight: FontWeight.w600,
                        color: losing ? const Color(0xFFFF8A80) : inkPaper,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ];
        final confirmPart = <Widget>[
          Padding(
            padding: EdgeInsets.fromLTRB(16, short ? 6 : 12, 16, 0),
            child: InkButton(
              buttonKey: const Key('tower_place_confirm'),
              primary: true,
              height: short ? 44 : 48,
              minWidth: box.maxWidth - 32,
              label: tr(ref, 'tower_place_confirm'),
              onPressed: () => widget.onPlace(sel),
            ),
          ),
        ];
        final otherParts = <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: InkButton(
                    buttonKey: const Key('tower_place_decide'),
                    maxLines: short ? 1 : 2,
                    label: tr(ref, 'tower_place_decide'),
                    minWidth: (box.maxWidth - 42) / 2,
                    onPressed: () => widget.onPlace(pick),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkButton(
                    buttonKey: const Key('tower_place_keep'),
                    maxLines: short ? 1 : 2,
                    label: tr(ref, 'tower_place_keep'),
                    minWidth: (box.maxWidth - 42) / 2,
                    onPressed: () => widget.onPlace(towerSkillKeptOff),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, short ? 4 : 6, 16, short ? 8 : 14),
            child: Text(
              tr(ref, 'tower_place_keep_note'),
              textAlign: TextAlign.center,
              maxLines: short ? 1 : null,
              overflow: short ? TextOverflow.ellipsis : null,
              style: const TextStyle(
                fontFamily: InkFonts.prose,
                fontSize: 11,
                color: inkGrey,
              ),
            ),
          ),
        ];
        Widget scroll(double room) => SingleChildScrollView(
              key: const Key('tower_place_scroll'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    key: _top,
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        // On one line, a size down if it must: the skill's
                        // effect line under its name takes that room (D), and
                        // the buttons stay clear of the phone's bar.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            tr(ref, 'tower_place_title'),
                            key: const Key('tower_place_title'),
                            maxLines: 1,
                            style: const TextStyle(
                              fontFamily: InkFonts.display,
                              fontSize: 26,
                              height: 1.1,
                              color: inkPaper,
                            ),
                          ),
                        ),
                      ),
                      InkSeasonBehind(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: inkDark.withValues(alpha: 0.92),
                            border: Border.all(color: inkGold, width: 2),
                          ),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onDoubleTap: () =>
                                showTowerSkillInfo(context, ref, skillId),
                            child: Row(
                              children: [
                                SkillPixelIcon(skillId, size: IconSize.s32),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        key: const Key('tower_place_skill'),
                                        style: const TextStyle(
                                          fontFamily: InkFonts.display,
                                          fontSize: 17,
                                          color: inkPaper,
                                        ),
                                      ),
                                      // What it does, the card's own words
                                      // (D: the same line everywhere).
                                      if (towerCardPowerLine(
                                        ref,
                                        run,
                                        data,
                                        TowerReward(
                                          TowerRewardKind.skill,
                                          id: skillId,
                                        ),
                                      )
                                          case final power?)
                                        Text(
                                          power,
                                          key: const Key('tower_place_power'),
                                          style: const TextStyle(
                                            fontFamily: InkFonts.prose,
                                            fontSize: 13,
                                            height: 1.2,
                                            fontWeight: FontWeight.w700,
                                            color: inkGold,
                                          ),
                                        ),
                                      Text(
                                        tr(ref, 'tower_place_hint'),
                                        style: const TextStyle(
                                          fontFamily: InkFonts.prose,
                                          fontSize: 12.5,
                                          height: 1.25,
                                          color: inkGrey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: InkSeasonBehind(
                      child: PlaceRingStage(
                        count: faces.length,
                        width: width,
                        // The room under the title and the box, less a little
                        // air above the pinned foot.
                        maxHeight: math.max(
                          0,
                          room - (_topH ?? 150) - 12 - (short ? 36 : 0),
                        ),
                        die: (side) => RollingDie(
                          faceCount: faces.length,
                          face: sel,
                          size: side,
                          skin: skin,
                          dieId: hero.diceId,
                          glyphOf: (i) => i == sel
                              ? SkillPixelIcon(skillId, size: side * 0.3)
                              : towerDieGlyph(
                                  faces[i],
                                  skillId: heldSkill(i),
                                  lang: lang,
                                ),
                        ),
                        plate: plate,
                      ),
                    ),
                  ),
                  // A short phone pins Place it here alone: the line and the
                  // two other ways come under the faces (every face in reach
                  // without scrolling, the line just under them).
                  if (short) ...stripPart,
                  if (short) ...otherParts,
                ],
              ),
            );
        // Place it here, Let the die decide and Keep my die stay fixed at the
        // foot, always in reach (360 x 640 with the phone's bars put them
        // below the screen); the die and its faces scroll above them.
        return TowerPinnedActions(
          padding: EdgeInsets.zero,
          body: LayoutBuilder(builder: (context, b) => scroll(b.maxHeight)),
          actions: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!short) ...stripPart,
              ...confirmPart,
              if (!short) ...otherParts,
            ],
          ),
        );
      },
    );
  }
}
