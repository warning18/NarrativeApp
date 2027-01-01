// The peoples' names in the Tower (rules 39, the user's go of 31 December
// 2026; peoples-lore.md): on a climb begun with the peoples' skills
// (TowerRun.peopleSkills), the orcs, dwarves and elves are the Tower's
// Trolls, Goblins and Nagas; humans and voidkin keep theirs. races.json's
// `towerName` (and `towerName_fr`, laid over it in French like every `_fr`
// field) holds it; the ids stay orc, dwarf, elf. A climb begun before, and
// the story, say the people's raceName.

/// [race]'s (the record of people [id]) name on the Tower's screens of a
/// climb whose [peopleSkills] is set: its `towerName` when set, else its
/// `raceName`, else [id]. Without [peopleSkills], its `raceName`.
String towerPeopleName(Map<String, dynamic>? race, String id,
    {required bool peopleSkills}) {
  if (peopleSkills) {
    final tower = race?['towerName']?.toString().trim() ?? '';
    if (tower.isNotEmpty) return tower;
  }
  final name = race?['raceName']?.toString().trim() ?? '';
  return name.isEmpty ? id : name;
}

/// [towerPeopleName] of people [id] in the [races] table.
String towerPeopleNameIn(Map<String, dynamic> races, String id,
        {required bool peopleSkills}) =>
    towerPeopleName(races[id] as Map<String, dynamic>?, id,
        peopleSkills: peopleSkills);
