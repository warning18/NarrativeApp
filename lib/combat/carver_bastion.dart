// The Carver's Bastion (docs/proposals/carver-skills.md §3, the user's
// pick of 17 December 2026: the first trial kit): block into damage.
//
// - Meter: the live armour meter. Payoff: Bastion Slam (the live skill,
//   damage from the meter) and the arts that spend the wall.
// - Risk: block past the meter's cap is lost; a heavy blow from a foe
//   empties the meter and the next Slam is weak.
// - The first build (★): Tower Face, Bastion Slam (faces), Shoulder In,
//   Brace, Ram (Fury arts), Overbuilt, Bedrock, Unbroken (passives). Until
//   the orientations are chosen at creation, a Bastion Carver holds the
//   kit by Tower floor ([bastionKitAt]), as Rime's trial did.
//
// Live since v2.10.362 ([carverBastionLive], with the core's own switch).
import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'armour_meter.dart' show armourMeterCap;
import 'carver_core.dart' show carverCoreFor;

/// Live since v2.10.362 (the user's go).
const bool carverBastionLive = true;

@visibleForTesting
bool? carverBastionOverride;

bool get carverBastionOn => carverBastionOverride ?? carverBastionLive;

/// Whether a hero of [professionId] plays Bastion (until the orientation is
/// chosen at creation, every Carver does when it is on).
bool carverBastionFor(String? professionId) =>
    carverBastionOn && carverCoreFor(professionId);

/// Bastion's first build.
enum BastionSkill {
  towerFace,
  bastionSlam,
  shoulderIn,
  brace,
  overbuilt,
  bedrock,
  ram,
  unbroken,
}

/// The Tower floor each skill of the trial kit comes on (the proposal's §5).
const Map<BastionSkill, int> bastionKitFloor = {
  BastionSkill.towerFace: 2,
  BastionSkill.shoulderIn: 2,
  BastionSkill.bastionSlam: 3,
  BastionSkill.brace: 5,
  BastionSkill.overbuilt: 8,
  BastionSkill.bedrock: 12,
  BastionSkill.ram: 16,
  BastionSkill.unbroken: 22,
};

/// The sweep's ablation: the whole kit from floor 1 ('kit=all'), or only
/// these skills.
@visibleForTesting
Set<BastionSkill>? bastionKitOverride;

/// The sweep's ablation: the kit by floor without these skills.
@visibleForTesting
Set<BastionSkill> bastionKitDrop = const {};

/// The kit on Tower floor [towerFloor] (0 outside the Tower: all of it).
Set<BastionSkill> bastionKitAt(int towerFloor) =>
    bastionKitOverride ??
    {
      for (final e in bastionKitFloor.entries)
        if ((towerFloor <= 0 || towerFloor >= e.value) &&
            !bastionKitDrop.contains(e.key))
          e.key,
    };

// --- The numbers (starting points; the sweep sets them) ----------------------

/// The live skill on Bastion Slam's face.
const String bastionSlamSkillId = 'warrior_bastion_slam';

/// Tower Face: the Guard worth 1 more (a Guard of 2). Until v2.10.439 it
/// was made Steady, which also kept it: landing on it ended the rerolls,
/// about one round in five, and cost the Carver about 6.5 points (QA's
/// play of 2.10.411; the sweep with the self-keep on: 10.4 to 3.9 at
/// Heat 0). Now it rolls away like any face. Sweep 1: a Guard of 2 was +4
/// points alone.
const int bastionTowerFaceValue = 2;

/// Brace: 2 Fury for +3 to the meter.
const int bastionBraceCost = 2;
const int bastionBraceMeter = 3;

/// Shoulder In: 2 Fury; the strike adds a quarter of the meter, at most 6.
const int bastionShoulderCost = 2;
const int bastionShoulderMax = 6;
int bastionShoulderBonus(int meter) =>
    min(bastionShoulderMax, max(0, meter) ~/ 4);

/// Ram: 4 Fury; the whole meter as damage, and the meter falls to half.
const int bastionRamCost = 4;

/// Overbuilt: block past the cap carves 1 Fury per 3 (once a round).
/// Sweep 1: giving back the core's "stopped whole" notch was +2.5 alone.
const int bastionOverbuiltPer = 3;

/// Bedrock: the meter's cap is this share of max health (not half).
const double bastionBedrockCapShare = .75;

/// The meter's cap for a Bastion Carver of [maxHealth] holding [bedrock].
int bastionMeterCap(int maxHealth, {required bool bedrock}) => bedrock
    ? (maxHealth * bastionBedrockCapShare).round()
    : armourMeterCap(maxHealth);

/// A Bastion Carver's die for a fight holding [kit]: Tower Face makes the
/// first Defend face a Guard of [bastionTowerFaceValue] (not Steady: it
/// doesn't keep itself), and Bastion Slam takes the face
/// [bastionSlamFace] picks. [faces] is not changed.
List<Map<String, dynamic>> bastionFaces(List<Map<String, dynamic>> faces,
    Map<String, String> assignments, Set<BastionSkill> kit) {
  final out = [for (final f in faces) Map<String, dynamic>.of(f)];
  if (kit.contains(BastionSkill.towerFace)) {
    final i = out.indexWhere((f) => f['type'] == 'Defend');
    if (i >= 0) {
      out[i] = {
        ...out[i],
        // Its name and line: 'tower_face_name', 'tower_face_desc'.
        'faceName': 'Carved Guard',
        'value': bastionTowerFaceValue,
      };
    }
  }
  if (kit.contains(BastionSkill.bastionSlam)) {
    final i = bastionSlamFace(out, assignments);
    if (i >= 0) {
      out[i] = {
        'faceName': 'Bastion Slam',
        'type': 'Skill',
        'value': 0,
        'linkedSkillID': bastionSlamSkillId,
        'weight': out[i]['weight'] ?? 1.0,
      };
    }
  }
  return out;
}

/// The face Bastion Slam takes on a die of [faces] with the skills
/// [assignments] set on it, -1 when none is free: Heavy Blow's face, else the
/// Empty Face (the one-blank dice), else the second plain Slash (the last of
/// two or more Attack faces with no skill set on them).
int bastionSlamFace(
    List<Map<String, dynamic>> faces, Map<String, String> assignments) {
  bool free(int i) => !assignments.containsKey('$i');
  for (final id in const ['heavy_attack', 'tower_blank']) {
    for (var i = 0; i < faces.length; i++) {
      if (faces[i]['linkedSkillID'] == id && free(i)) return i;
    }
  }
  final attacks = [
    for (var i = 0; i < faces.length; i++)
      if (faces[i]['type'] == 'Attack' && free(i)) i,
  ];
  return attacks.length >= 2 ? attacks.last : -1;
}

/// Overbuilt: the Fury [block] past the meter's [cap] carves, from a meter
/// of [meter] (0 under [bastionOverbuiltPer]).
int bastionOverbuiltFury(int meter, int block, int cap) =>
    block <= 0 ? 0 : max(0, meter + block - cap) ~/ bastionOverbuiltPer;
