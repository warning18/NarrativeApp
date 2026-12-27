import 'dart:math' show max, min;

import '../data/tower/tower_mastery.dart' show towerMasteryDice;
import '../l10n/app_locale.dart';
import '../l10n/app_strings.dart';
import '../l10n/dice_names_fr.dart';
import '../l10n/skill_names_fr.dart';
import 'combat_engine.dart';

/// The basic actions a face can carry on its own: the plain numbered
/// faces. A skill set on one of them is channeled (see [channeledPower]).
const Set<String> _basicFaceTypes = {'Attack', 'Defend', 'Heal', 'Mana'};

/// Race and profession prefixes on skill ids, dropped from the name shown
/// to the player ("warrior_shield_bash" reads "Shield Bash").
const List<String> _skillIdPrefixes = [
  'human_',
  'elf_',
  'dwarf_',
  'orc_',
  'voidkin_',
  'warrior_',
  'mage_',
  'rogue_',
  'basic_',
  'cleric_',
  'ranger_',
];

/// Whether [skill] is one of the enemies' own moves (skills.json
/// `enemyOnly`): never listed, unlocked or set on a die by the party.
bool isEnemyOnlySkill(Map<String, dynamic>? skill) =>
    skill?['enemyOnly'] as bool? ?? false;

/// skills.json's own names (an optional `name`, and `name_fr`), read
/// before [skillNamesFr] and the id (v2.10.383, the Drawer's ink names:
/// Narrative renames a skill in its data, the id stays). Filled as the
/// skills table loads ([registerSkillNames]).
final Map<String, String> _skillNames = {};
final Map<String, String> _skillNamesFr = {};

/// A Tower copy's original (skills.json `towerOf`): the copy reads as its
/// original in every language (v2.10.452: "Tower Unbreakable Will" showed).
final Map<String, String> _towerOf = {};

/// The Tower's copies of a skill are named `tower_<original>` (the prefix
/// read before the table loads).
const String _towerCopyPrefix = 'tower_';

/// A foe's name for the skill (`enemyName`, `enemyName_fr`: v2.10.387, the
/// user's "foes keep their old spell names"): read by [foeSkillDisplayName].
final Map<String, String> _foeSkillNames = {};
final Map<String, String> _foeSkillNamesFr = {};

/// Reads [skills]' `name` and `name_fr` fields for [skillDisplayName].
void registerSkillNames(Map<String, dynamic> skills) {
  for (final MapEntry(:key, :value) in skills.entries) {
    if (value is! Map) continue;
    final original = value['towerOf'];
    if (original is String && original.isNotEmpty && original != key) {
      _towerOf[key] = original;
    } else {
      _towerOf.remove(key);
    }
    final name = value['name'];
    if (name is String && name.trim().isNotEmpty) {
      _skillNames[key] = name.trim();
    } else {
      _skillNames.remove(key);
    }
    final french = value['name_fr'];
    if (french is String && french.trim().isNotEmpty) {
      _skillNamesFr[key] = french.trim();
    } else {
      _skillNamesFr.remove(key);
    }
    final foe = value['enemyName'];
    if (foe is String && foe.trim().isNotEmpty) {
      _foeSkillNames[key] = foe.trim();
    } else {
      _foeSkillNames.remove(key);
    }
    final foeFr = value['enemyName_fr'];
    if (foeFr is String && foeFr.trim().isNotEmpty) {
      _foeSkillNamesFr[key] = foeFr.trim();
    } else {
      _foeSkillNamesFr.remove(key);
    }
  }
}

/// A skill's name for the player: its French name in French (see
/// [skillNamesFr]), otherwise built from its id.
String skillDisplayName(
  String skillId, {
  AppLanguage language = AppLanguage.en,
}) {
  // A Tower copy reads as its original (its numbers differ, not its name).
  final original =
      _towerOf[skillId] ??
      (skillId.startsWith(_towerCopyPrefix) && !_skillNames.containsKey(skillId)
          ? skillId.substring(_towerCopyPrefix.length)
          : null);
  if (original != null && original.isNotEmpty) {
    return skillDisplayName(original, language: language);
  }
  if (language == AppLanguage.fr) {
    final french = _skillNamesFr[skillId] ?? skillNamesFr[skillId];
    if (french != null) return french;
  }
  final named = _skillNames[skillId];
  if (named != null) return named;
  var id = skillId;
  for (final prefix in _skillIdPrefixes) {
    if (id.startsWith(prefix) && id.length > prefix.length) {
      id = id.substring(prefix.length);
      break;
    }
  }
  return id
      .split('_')
      .where((w) => w.isNotEmpty)
      .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

/// [skill]'s description (a skills.json record, raw or as the localized
/// table reads it) for a hero of [calling] ([labelCallingInView] when none is
/// given): its `description_<calling>` (and `_fr`) when Narrative wrote one,
/// a skill the callings share worded for one of them (v2.10.388: the
/// Drawer's basic_focus, in ink), else its own.
String skillDescriptionOf(
  Map<dynamic, dynamic>? skill, {
  AppLanguage language = AppLanguage.en,
  String? calling,
}) {
  if (skill == null) return '';
  calling ??= labelCallingInView;
  String? text(String key) {
    final v = skill[key];
    return v is String && v.trim().isNotEmpty ? v : null;
  }

  final own = calling == null || calling.isEmpty
      ? null
      : 'description_$calling';
  if (language == AppLanguage.fr) {
    final french =
        (own == null ? null : text('${own}_fr')) ?? text('description_fr');
    if (french != null) return french;
  }
  return (own == null ? null : text(own)) ?? text('description') ?? '';
}

/// The name of [skillId] when a foe uses it (its intent, its die, the
/// Tower's recap of the blow that killed): the skill's `enemyName` /
/// `enemyName_fr` in skills.json (the foes keep the spells' old names when the
/// Drawer's are inked, v2.10.387), else [skillDisplayName].
String foeSkillDisplayName(
  String skillId, {
  AppLanguage language = AppLanguage.en,
}) {
  if (language == AppLanguage.fr) {
    final french = _foeSkillNamesFr[skillId];
    if (french != null) return french;
  }
  return _foeSkillNames[skillId] ??
      skillDisplayName(skillId, language: language);
}

/// Whether the player may set a skill on [face] (docs/proposals/
/// dice-sizes.md §2): every face of a die is a slot, a Skill face (its
/// signature skill included, which the pick replaces) and every plain
/// numbered face (Attack, Defend, Heal, Mana). Only a blank face and a face
/// the die marks `fixed` stay as they are.
bool isAssignableFace(Map<String, dynamic> face) {
  if (face['fixed'] == true) return false;
  final type = face['type']?.toString() ?? '';
  return type == 'Skill' || _basicFaceTypes.contains(type);
}

/// Whether [face] is a Skill face with a signature skill of its own (not
/// empty, not the generic Heavy Attack): the die's identity, which a pick
/// may replace and which casts while nothing is set on it.
bool isSignatureFace(Map<String, dynamic> face) {
  if (face['type'] != 'Skill') return false;
  final linked = face['linkedSkillID']?.toString() ?? '';
  return linked.isNotEmpty &&
      linked != 'heavy_attack' &&
      linked != 'tower_blank';
}

/// Whether [face] is the Tower's Empty Face (rules 28, tower_tables.dart's
/// towerEmptyFace) with no skill set on it ([assigned], the die's skill
/// assignments, its index [index]): it fizzles if rolled. Once a skill is
/// set on it, it reads as that skill's face.
bool isTowerEmptyFace(
  Map<String, dynamic> face, {
  Map<String, String> assigned = const {},
  int? index,
}) =>
    face['linkedSkillID'] == 'tower_blank' &&
    (index == null || (assigned['$index'] ?? '').isEmpty);

/// The Tower's Empty Face (rules 28) in place of [face], its weight kept:
/// a Skill face of no skill ('tower_blank'), number 0.
Map<String, dynamic> emptyFaceOf(Map<String, dynamic> face) => {
  'faceName': 'Empty Face',
  'type': 'Skill',
  'linkedSkillID': 'tower_blank',
  'value': 0,
  'weight': face['weight'] ?? 1.0,
};

/// Whether [face] is an open Skill face: a Skill face with no skill of its
/// own (or the generic Heavy Attack), not fixed. Where the simulator's
/// players put their learned skills.
bool isOpenSkillFace(Map<String, dynamic> face) =>
    face['type'] == 'Skill' && face['fixed'] != true && !isSignatureFace(face);

/// The skill [face] casts while nothing is set on it and that counts
/// against the copy limits: its signature skill, or what a fixed Skill face
/// casts. Null for an open face left as it is.
String? _ownCountedSkill(Map<String, dynamic> face) {
  if (!isAssignableFace(face)) return faceSkillId(face, null);
  return isSignatureFace(face) ? face['linkedSkillID'].toString() : null;
}

/// How rare a skill is: the rarer, the fewer faces of one die it may take
/// (see [_skillRarityFaceLimits]), so a die can't be six of the same skill.
enum SkillRarity { common, uncommon, rare, epic, legendary }

/// Faces of one die a skill of each rarity may take.
const Map<SkillRarity, int> _skillRarityFaceLimits = {
  SkillRarity.common: 3,
  SkillRarity.uncommon: 2,
  SkillRarity.rare: 2,
  SkillRarity.epic: 1,
  SkillRarity.legendary: 1,
};

/// [skill]'s rarity (skills.json `rarity`); a skill without one is rated
/// by its strength, its `cost`: 0–1 common, 2 uncommon, 3 rare, 4–5 epic,
/// 6 and up legendary.
SkillRarity skillRarity(Map<String, dynamic>? skill) {
  final named = skill?['rarity']?.toString() ?? '';
  for (final rarity in SkillRarity.values) {
    if (rarity.name == named) return rarity;
  }
  final cost = (skill?['cost'] as num?)?.toInt() ?? 0;
  if (cost <= 1) return SkillRarity.common;
  if (cost == 2) return SkillRarity.uncommon;
  if (cost == 3) return SkillRarity.rare;
  if (cost <= 5) return SkillRarity.epic;
  return SkillRarity.legendary;
}

/// The copies of one skill a die of [faceCount] faces may hold: one per
/// four slots from the d8 up (a d8 two, a d12 three, a d20 five), two on a
/// d6 so today's dice stay varied, one on a d4. Keeps a die from being the
/// same skill on every face.
int maxCopiesOnDie(int faceCount) =>
    faceCount == 6 ? 2 : max(1, faceCount ~/ 4);

/// Faces of one die [skill] may take: its rarity's limit, and on a die of
/// [faceCount] faces no more than [maxCopiesOnDie].
int maxFacesForSkill(Map<String, dynamic>? skill, {int? faceCount}) {
  final byRarity = _skillRarityFaceLimits[skillRarity(skill)]!;
  return faceCount == null
      ? byRarity
      : min(byRarity, maxCopiesOnDie(faceCount));
}

/// The player's picks that hold on a die of [faces], face by face: a skill
/// already on as many faces as [maxFacesForSkill] allows (the die's own
/// signature and fixed faces left as they are counted first, then the picks
/// in face order) goes no further, and the faces past that do their own
/// action. An open face left as it is (Heavy Blow) doesn't count. Keeps a
/// save from before the limits to them.
Map<String, String> limitedFaceAssignments(
  List<Map<String, dynamic>> faces,
  Map<String, String> assignments,
  Map<String, dynamic> skills,
) {
  bool hasPick(int i) {
    final id = assignments[i.toString()];
    return id != null && id.isNotEmpty && isAssignableFace(faces[i]);
  }

  final counts = <String, int>{};
  for (var i = 0; i < faces.length; i++) {
    if (hasPick(i)) continue;
    final own = _ownCountedSkill(faces[i]);
    if (own != null) counts[own] = (counts[own] ?? 0) + 1;
  }
  final kept = <String, String>{};
  for (var i = 0; i < faces.length; i++) {
    if (!hasPick(i)) continue;
    final picked = assignments[i.toString()]!;
    final used = counts[picked] ?? 0;
    if (used >=
        maxFacesForSkill(
          skills[picked] as Map<String, dynamic>?,
          faceCount: faces.length,
        )) {
      continue;
    }
    counts[picked] = used + 1;
    kept[i.toString()] = picked;
  }
  return kept;
}

/// Faces of a die of [faces] that count against [skillId]'s limit with
/// [assignments]: its fixed and signature faces left as they are and the
/// picks that hold, leaving out face [exceptIndex] when given.
int facesCastingSkill(
  String skillId,
  List<Map<String, dynamic>> faces,
  Map<String, String> assignments,
  Map<String, dynamic> skills, {
  int? exceptIndex,
}) {
  final kept = limitedFaceAssignments(faces, assignments, skills);
  var count = 0;
  for (var i = 0; i < faces.length; i++) {
    if (i == exceptIndex) continue;
    final counted =
        kept[i.toString()] ??
        ((assignments[i.toString()]?.isNotEmpty ?? false) &&
                isAssignableFace(faces[i])
            ? null
            : _ownCountedSkill(faces[i]));
    if (counted == skillId) count++;
  }
  return count;
}

/// Whether [skillId] may go on face [faceIndex]: an open face, and the
/// skill on fewer of the die's other faces than [maxFacesForSkill] allows
/// (its rarity, and one copy per four faces, two on a d6).
bool canSetSkillOnFace(
  String skillId,
  int faceIndex,
  List<Map<String, dynamic>> faces,
  Map<String, String> assignments,
  Map<String, dynamic> skills,
) {
  if (faceIndex < 0 ||
      faceIndex >= faces.length ||
      !isAssignableFace(faces[faceIndex])) {
    return false;
  }
  return facesCastingSkill(
        skillId,
        faces,
        assignments,
        skills,
        exceptIndex: faceIndex,
      ) <
      maxFacesForSkill(
        skills[skillId] as Map<String, dynamic>?,
        faceCount: faces.length,
      );
}

/// Whether a skill on [face] works at [channeledPower].
bool isBasicFace(Map<String, dynamic> face) =>
    _basicFaceTypes.contains(face['type']?.toString() ?? '');

/// The skill [face] casts once the player's pick ([assignedSkillId]) is
/// applied, or null for a face that does a basic action.
String? faceSkillId(Map<String, dynamic> face, String? assignedSkillId) {
  if (assignedSkillId != null &&
      assignedSkillId.isNotEmpty &&
      isAssignableFace(face)) {
    return assignedSkillId;
  }
  if (face['type'] != 'Skill') return null;
  final linked = face['linkedSkillID']?.toString() ?? '';
  return linked.isEmpty ? 'heavy_attack' : linked;
}

/// The label key of a basic action.
String basicFaceLabelKey(String type) => switch (type) {
  'Attack' => 'face_attack_label',
  'Defend' => 'face_guard_label',
  'Heal' => 'face_heal_label',
  'Mana' => 'face_mana_label',
  _ => 'miss_label',
};

/// A face's name: the skill it casts, or its basic action ("Attack",
/// "Guard", "Heal", "Mana", "Miss"). The die's own flavor name is not
/// shown -- a face is whatever skill it carries.
String faceDisplayName(
  Map<String, dynamic> face, {
  String? assignedSkillId,
  required AppLanguage language,
}) {
  final skillId = faceSkillId(face, assignedSkillId);
  if (skillId != null) return skillDisplayName(skillId, language: language);
  return trFor(language, basicFaceLabelKey(face['type']?.toString() ?? ''));
}

/// The same name for a rolled face.
String rolledFaceName(DiceFaceResult face, AppLanguage language) {
  if (face.type == 'Skill') {
    return skillDisplayName(
      face.linkedSkillID.isEmpty ? 'heavy_attack' : face.linkedSkillID,
      language: language,
    );
  }
  return trFor(language, basicFaceLabelKey(face.type));
}

/// Applies the player's skill pick to a rolled [face]: a skill face takes
/// the picked skill, a basic face channels it (see [channeledPower]),
/// and a fixed face ignores it. [rawFace] is the die's face record, which
/// says whether the face is open. The result is named after what it does.
DiceFaceResult applyFaceAssignment(
  DiceFaceResult face,
  Map<String, dynamic>? rawFace,
  String? assignedSkillId, {
  AppLanguage language = AppLanguage.en,
}) {
  var result = face;
  final open = rawFace == null || isAssignableFace(rawFace);
  if (open && assignedSkillId != null && assignedSkillId.isNotEmpty) {
    if (face.type == 'Skill') {
      result = face.withLinkedSkillID(assignedSkillId);
    } else if (_basicFaceTypes.contains(face.type)) {
      result = face.channeling(assignedSkillId);
    }
  }
  return result.withFaceName(rolledFaceName(result, language));
}

List<String> _idList(Map<String, dynamic>? record, String key) =>
    (record?[key] as List?)
        ?.map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList() ??
    const [];

/// The professions [die] is made for (dice.json `professions`); empty
/// means anyone.
List<String> dieProfessionIds(Map<String, dynamic>? die) =>
    _idList(die, 'professions');

/// The races [die] is made for (dice.json `races`); empty means anyone.
List<String> dieRaceIds(Map<String, dynamic>? die) => _idList(die, 'races');

/// Whether a character of [professionId] and [raceId] may buy and roll
/// [die]: a Mage's apprentice die is no use to a Warrior, a dwarf's stone
/// die no use to an elf.
bool dieUsableBy(
  Map<String, dynamic>? die, {
  required String professionId,
  required String raceId,
}) {
  final professions = dieProfessionIds(die);
  final races = dieRaceIds(die);
  return (professions.isEmpty || professions.contains(professionId)) &&
      (races.isEmpty || races.contains(raceId));
}

/// "Mage, Cleric": who [die] is made for, named from the localized
/// professions and races tables; '' for a die anyone can use.
String dieMadeForLabel(
  Map<String, dynamic>? die,
  Map<String, dynamic> professions,
  Map<String, dynamic> races,
) {
  final names = [
    for (final id in dieProfessionIds(die))
      (professions[id] as Map<String, dynamic>?)?['professionName']
              ?.toString() ??
          id,
    for (final id in dieRaceIds(die))
      (races[id] as Map<String, dynamic>?)?['raceName']?.toString() ?? id,
  ];
  return names.join(', ');
}

/// The signature skills [die] carries on its fixed skill faces. Whoever
/// holds the die can cast them, unlocked or not -- a bought die's Meteor
/// face works for a warrior too, instead of fizzling.
List<String> dieSignatureSkillIds(Map<String, dynamic>? die) {
  final faces =
      (die?['faces'] as List?)?.cast<Map<String, dynamic>>() ??
      const <Map<String, dynamic>>[];
  return [
    for (final face in faces)
      if (face['type'] == 'Skill' &&
          (isSignatureFace(face) || !isAssignableFace(face)))
        face['linkedSkillID']?.toString() ?? '',
  ];
}

/// A die's name for the player: "iron_die" reads "Iron Die"; in French,
/// its name from [diceNamesFr].
/// Dice whose English name is not simply their id's words (see
/// [dieDisplayName]): the starting die is the old bone die from the blind
/// beggar's memory, the lucky charm the story's first fight reveals.
const Map<String, String> _diceNamesEn = {'starter_die': 'Lucky Die'};

String dieDisplayName(String diceId, {AppLanguage language = AppLanguage.en}) {
  // The Tower's calling mastery dice (not in dice.json): their own names.
  for (final die in towerMasteryDice.values) {
    if (die.id == diceId) {
      return trFor(language, die.nameKey);
    }
  }
  if (language == AppLanguage.fr) {
    final french = diceNamesFr[diceId];
    if (french != null) return french;
  }
  final english = _diceNamesEn[diceId];
  if (english != null) return english;
  return diceId
      .split('_')
      .where((w) => w.isNotEmpty)
      .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

/// Every face of [die] by name, with its number where it has one:
/// "Attack 6 · Guard 5 · Heavy Attack · ...".
String dieFacesSummary(Map<String, dynamic>? die, AppLanguage language) {
  final faces =
      (die?['faces'] as List?)?.cast<Map<String, dynamic>>() ??
      const <Map<String, dynamic>>[];
  return faces
      .map((face) {
        final name = faceDisplayName(face, language: language);
        final value = (face['value'] as num?)?.toInt() ?? 0;
        return face['type'] == 'Skill' || value == 0 ? name : '$name $value';
      })
      .join(' · ');
}
