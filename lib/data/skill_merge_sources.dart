// A merged skill's two source skills (v2.10.449): for the merge's animation
// (UX draws the two skills becoming one when a merged skill is played).
// skill_merges.json gives each recipe's inputs; the Tower's own copy of a
// merged skill (skills.json's `towerOf`, tower_<id>) answers for its
// original. Pure.

/// The two skills [skillId] was merged from (skill_merges.json's
/// `inputSkillIDs` of the recipe that makes it), or null when it is no
/// merge's skill. A Tower copy ([skills]' row with `towerOf`) answers as
/// its original.
List<String>? mergeSourcesOf(
  String skillId,
  Map<String, dynamic> merges,
  Map<String, dynamic> skills,
) {
  final row = skills[skillId];
  final id = row is Map && row['towerOf'] is String && row['towerOf'] != ''
      ? row['towerOf'] as String
      : skillId;
  for (final MapEntry(:key, :value) in merges.entries) {
    if (value is! Map) continue;
    final result = value['resultSkillID']?.toString() ?? key;
    if (result != id) continue;
    final inputs = [
      for (final i in (value['inputSkillIDs'] as List?) ?? const []) '$i',
    ];
    if (inputs.length >= 2) return inputs;
  }
  return null;
}

/// Whether [skillId] is a merged skill (it has [mergeSourcesOf]): the flag
/// for the merge's animation when its face is played.
bool isMergedSkill(
  String skillId,
  Map<String, dynamic> merges,
  Map<String, dynamic> skills,
) =>
    mergeSourcesOf(skillId, merges, skills) != null;
