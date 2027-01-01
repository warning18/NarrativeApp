// Rules 39's peoples' skills are the Tower's sixth face (the starting die's,
// for a people and a calling): the story never offers one. No tree holds
// one, no story list counts one as learnable (skillFitsCharacter: the
// clans' offers, their accords), and no shop or quest gives one (the
// manager's ask on #2002, 1 January 2027).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/data/skill_access.dart';
import 'package:narrative_data_app/data/skill_tree.dart';

Map<String, dynamic> _data(String name) =>
    json.decode(File('assets/gamedata/$name.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final skills = _data('skills');
  final trees = _data('skill_trees');
  final people = {
    for (final MapEntry(:key, :value) in skills.entries)
      if ((value as Map)['peopleSkill'] != null) key: value,
  };

  test('the 25 and their sides and versions are marked', () {
    for (final byRace in peopleSkillIds.values) {
      for (final id in byRace.values) {
        expect(people, contains(id));
      }
    }
    expect(people.length, greaterThanOrEqualTo(25));
  });

  test('no people skill is learnable in the story, even its own', () {
    for (final MapEntry(:key, :value) in people.entries) {
      final skill = value as Map<String, dynamic>;
      expect(
          skillFitsCharacter(skill,
              raceId: skill['restrictedRaceID'] as String,
              professionId: skill['restrictedProfessionID'] as String),
          isFalse,
          reason: key);
    }
  });

  test('no tree holds one', () {
    for (final race in ['human', 'orc', 'dwarf', 'elf', 'voidkin']) {
      for (final calling in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
        final onTree = [
          for (final b
              in skillBranchesFor(trees, raceId: race, professionId: calling))
            ...b.skillIds,
        ];
        expect(onTree.where(people.containsKey), isEmpty,
            reason: '$race $calling');
      }
    }
  });

  test('no shop or quest gives one', () {
    for (final name in ['shops', 'quests']) {
      final text = File('assets/gamedata/$name.json').readAsStringSync();
      for (final id in people.keys) {
        expect(text.contains('"$id"'), isFalse, reason: '$name: $id');
      }
    }
  });
}
