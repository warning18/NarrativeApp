import 'package:narrative_data_app/combat/goblin_device.dart';

/// The Goblins' devices switched on for a study: their five skills put in
/// [skills], their numbers from [spec] ("risk=10/20;ram=2;rarity=rare", an
/// unnamed one keeps its first figure; "on" changes none).
void devicesFromSpec(Map<String, dynamic> skills, String spec) {
  final set = <String, String>{
    for (final part in spec.split(';'))
      if (part.contains('=')) part.split('=').first: part.split('=').last,
  };
  int n(String key, int was) => int.parse(set[key] ?? '$was');
  const was = GoblinDeviceNumbers();
  goblinDevicesOn = true;
  goblinDeviceNumbers = GoblinDeviceNumbers(
    risk: set['risk']?.split('/').map(int.parse).toList() ?? was.risk,
    ram: n('ram', was.ram),
    bolt: n('bolt', was.bolt),
    bite: n('bite', was.bite),
    venom: n('venom', was.venom),
    venomTurns: n('venomTurns', was.venomTurns),
    burst: n('burst', was.burst),
    mend: n('mend', was.mend),
    zap: n('zap', was.zap),
    facePart: n('facePart', was.facePart),
    cost: n('cost', was.cost),
    back: n('back', was.back),
    chance: n('chance', was.chance),
    fromFloor: n('from', was.fromFloor),
    worth: double.parse(set['worth'] ?? '${was.worth}'),
  );
  const names = {
    'warrior': 'Steam Ram',
    'ranger': 'Clockwork Turret',
    'rogue': 'Clockwork Rat',
    'cleric': 'Mending Arm',
    'mage': 'Lightning Coil',
  };
  for (final MapEntry(key: calling, value: name) in names.entries) {
    skills['${calling}_goblin_device'] = {
      'id': '${calling}_goblin_device',
      'name': name,
      'element': 'None',
      'cost': 2,
      'rarity': set['rarity'] ?? 'uncommon',
      'requiredSkillID': '',
      'isUnlocked': false,
      'healAmount': 0,
      'damageMod': n('mod', 0),
      'damageMultiplier': 1.0,
      'restrictedRaceID': 'dwarf',
      'restrictedProfessionID': calling,
      'alignment': '',
      'goblinDevice': calling,
    };
  }
}
