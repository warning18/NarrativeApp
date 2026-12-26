// The calling's name in the Tower (v2.10.401, the user's pick): the Tower
// names its callings for what they do there (the Carver, the Inker, the
// Kindler, the Tracker) while the story keeps the Warrior, the Rogue, the
// Cleric and the Ranger. professions.json's `towerName` (and
// `towerName_fr`, laid over it in French like every `_fr` field,
// frenchOverlay) holds it; empty, the Tower says the calling's
// professionName as the story does. `towerDescription` and
// `towerPlaystyle` likewise stand for the calling's description and its
// playstyle line.

/// [profession]'s (the record of calling [id]) name on the Tower's screens:
/// its `towerName` when set, else its `professionName`, else [id].
String towerCallingName(Map<String, dynamic>? profession, String id) {
  final tower = profession?['towerName']?.toString().trim() ?? '';
  if (tower.isNotEmpty) return tower;
  final name = profession?['professionName']?.toString().trim() ?? '';
  return name.isEmpty ? id : name;
}

/// [profession]'s description on the Tower's screens: its
/// `towerDescription` when set, else its `description` ('' without one).
String towerCallingDescription(Map<String, dynamic>? profession) {
  final tower = profession?['towerDescription']?.toString().trim() ?? '';
  if (tower.isNotEmpty) return tower;
  return profession?['description']?.toString() ?? '';
}

/// [profession]'s playstyle line on the Tower's screens (v2.10.402): its
/// `towerPlaystyle` when set, else its `playstyle` ('' without one).
String towerCallingPlaystyle(Map<String, dynamic>? profession) {
  final tower = profession?['towerPlaystyle']?.toString().trim() ?? '';
  if (tower.isNotEmpty) return tower;
  return profession?['playstyle']?.toString() ?? '';
}

/// [towerCallingName] of calling [id] in the [professions] table.
String towerCallingNameIn(Map<String, dynamic> professions, String id) =>
    towerCallingName(professions[id] as Map<String, dynamic>?, id);
