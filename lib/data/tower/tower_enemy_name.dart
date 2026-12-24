// A foe's name in the Tower and the Green Descent (the user's names of
// 24 December 2026 for the three giants): enemies.json's optional
// `towerName` (and `towerName_fr`, laid over it in French like every `_fr`
// field) in place of its `enemyName` there; the story's fights keep the
// story's name.

/// [enemy]'s name in a Tower or Descent fight or text: its `towerName`
/// when set, else its `enemyName`, else [id].
String towerEnemyName(Object? enemy, String id) {
  if (enemy is Map) {
    final tower = enemy['towerName']?.toString().trim() ?? '';
    if (tower.isNotEmpty) return tower;
    final name = enemy['enemyName']?.toString().trim() ?? '';
    if (name.isNotEmpty) return name;
  }
  return id;
}

/// [enemy] as a Tower or Descent fight reads it: its `enemyName` its
/// `towerName` when set; [enemy] itself otherwise.
Map<String, dynamic> towerEnemyData(Map<String, dynamic> enemy) {
  final tower = enemy['towerName']?.toString().trim() ?? '';
  return tower.isEmpty ? enemy : {...enemy, 'enemyName': tower};
}
