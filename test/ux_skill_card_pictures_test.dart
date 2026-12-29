// The skill cards' pictures (v2.10.557): one table, skill -> the fight's frame
// with the symbol in its middle, or the symbol alone. Every skill has one or
// the other; the frame families are the ones the user chose.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/screens/tower/tower_book_dice.dart'
    show TowerBookSkillEmblem;
import 'package:narrative_data_app/screens/tower/tower_skill_picture.dart'
    show TowerSkillPicture;
import 'package:narrative_data_app/screens/tower/tower_skill_pictures.dart';
import 'package:narrative_data_app/utils/pixel_icons/skill_icons.dart';

void main() {
  final skills = <String>{};
  void walk(Object? x) {
    if (x is Map) {
      if (x['id'] is String && x.containsKey('cost')) {
        skills.add(x['id'] as String);
      }
      x.values.forEach(walk);
    } else if (x is List) {
      x.forEach(walk);
    }
  }

  setUpAll(() =>
      walk(jsonDecode(File('assets/gamedata/skills.json').readAsStringSync())));

  test('every skill has a frame or a symbol', () {
    expect(skills.length, greaterThan(100));
    final missing = [
      for (final id in skills)
        if (!towerSkillPictures.containsKey(id)) id
    ];
    expect(missing, isEmpty, reason: 'skills the table does not name');
    final stray = [
      for (final id in towerSkillPictures.keys)
        if (!skills.contains(id)) id
    ];
    expect(stray, isEmpty, reason: 'table entries of no skill');
  });

  test('a frame skill has its picture and its symbol; some skills have a frame',
      () {
    var frames = 0;
    for (final MapEntry(key: id, value: file) in towerSkillPictures.entries) {
      if (file == null) continue;
      frames++;
      expect(File('assets/visuals/tower_skill_pics/$file').existsSync(), isTrue,
          reason: '$id: $file');
      expect(SkillIcons.hasOwn(id), isTrue, reason: '$id has no symbol');
    }
    expect(frames, greaterThan(30));
  });

  test('the families that went back to the symbol have no frame', () {
    // The fight's effects pale on the card (a slash, a shout, the stone slabs,
    // the radiance pillars, the splash and the mana streaks) keep their symbol.
    for (final id in const ['basic_strike', 'basic_focus', 'cleric_purify']) {
      expect(towerSkillPictures[id], isNull, reason: id);
    }
    for (final id in const ['fireball', 'rogue_poison_blade', 'second_wind']) {
      expect(towerSkillPictures[id], isNotNull, reason: id);
    }
  });

  testWidgets(
      'a framed skill: its card draws the frame, its book row the symbol',
      (t) async {
    expect(towerSkillPictures['fireball'], isNotNull);
    bool hasFrame() => t.widgetList<Image>(find.byType(Image)).any(
        (i) => (i.image as AssetImage).assetName.contains('tower_skill_pics'));
    await t.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: TowerBookSkillEmblem(skillId: 'fireball', rarity: 1))));
    expect(hasFrame(), isFalse, reason: 'a row draws the symbol alone');
    await t.pumpWidget(const MaterialApp(
        home: Scaffold(body: TowerSkillPicture('fireball', element: 'fire'))));
    expect(hasFrame(), isTrue, reason: 'the card draws the frame');
  });
}
