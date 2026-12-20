// The calling's name in the Tower (v2.10.401): `towerName` when set, else
// the story's `professionName`, in English and in French.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/factions.dart' show ClanData;
import 'package:narrative_data_app/data/tower/tower_calling_name.dart';
import 'package:narrative_data_app/providers/game_db_providers.dart'
    show frenchOverlay;
import 'package:narrative_data_app/widgets/race_profession_cards.dart'
    show ChoiceBook;

void main() {
  test('falls back to professionName, then the id', () {
    expect(
        towerCallingName({'professionName': 'Warrior'}, 'warrior'), 'Warrior');
    expect(
        towerCallingName(
            {'professionName': 'Warrior', 'towerName': ''}, 'warrior'),
        'Warrior');
    expect(
        towerCallingName(
            {'professionName': 'Warrior', 'towerName': '  '}, 'warrior'),
        'Warrior');
    expect(towerCallingName(null, 'warrior'), 'warrior');
    expect(towerCallingName(const {}, 'warrior'), 'warrior');
  });

  test('returns towerName when it is set', () {
    expect(
        towerCallingName(
            {'professionName': 'Warrior', 'towerName': 'Carver'}, 'warrior'),
        'Carver');
    expect(
        towerCallingNameIn({
          'rogue': {'professionName': 'Rogue', 'towerName': 'Inker'},
        }, 'rogue'),
        'Inker');
    expect(towerCallingNameIn(const {}, 'rogue'), 'rogue');
  });

  test('in French: towerName_fr, else the French professionName', () {
    final table = frenchOverlay({
      'warrior': {
        'professionName': 'Warrior',
        'professionName_fr': 'Guerrier',
        'towerName': 'Carver',
        'towerName_fr': 'Graveur',
      },
      'cleric': {
        'professionName': 'Cleric',
        'professionName_fr': 'Clerc',
        'towerName': '',
        'towerName_fr': '',
      },
    });
    expect(towerCallingNameIn(table, 'warrior'), 'Graveur');
    expect(towerCallingNameIn(table, 'cleric'), 'Clerc');
  });

  test('every calling has the fields; empty, the Tower says the story name',
      () {
    final professions =
        jsonDecode(File('assets/gamedata/professions.json').readAsStringSync())
            as Map<String, dynamic>;
    for (final MapEntry(:key, :value) in professions.entries) {
      final p = value as Map<String, dynamic>;
      expect(p, contains('towerName'), reason: key);
      expect(p, contains('towerName_fr'), reason: key);
      expect(p, contains('towerDescription'), reason: key);
      expect(p, contains('towerDescription_fr'), reason: key);
      final tower = '${p['towerName']}'.trim();
      expect(
          towerCallingName(p, key), tower.isEmpty ? p['professionName'] : tower,
          reason: key);
    }
  });

  test(
      "the Tower's calling picker names by the Tower name; the story's "
      'keeps professionName', () {
    final story = ChoiceBook(
      races: const {},
      professions: {
        'warrior': {'professionName': 'Warrior', 'towerName': 'Carver'},
        'mage': {'professionName': 'Drawer', 'towerName': ''},
      },
      trees: const {},
      data: ClanData.empty,
    );
    final tower = story.forTower();
    const p = ChoiceBook.folderProfessions;
    expect(story.nameOfChoice(p, 'warrior'), 'Warrior');
    expect(tower.nameOfChoice(p, 'warrior'), 'Carver');
    expect(tower.nameOfChoice(p, 'mage'), 'Drawer');
    expect(tower.recordOf(p, 'warrior')['professionName'], 'Carver');
  });

  test('the Tower description: towerDescription, else the description', () {
    expect(towerCallingDescription({'description': 'Front-line fighters.'}),
        'Front-line fighters.');
    expect(
        towerCallingDescription(
            {'description': 'Front-line fighters.', 'towerDescription': ' '}),
        'Front-line fighters.');
    expect(
        towerCallingDescription({
          'description': 'Front-line fighters.',
          'towerDescription': 'They cut their strength into steel.',
        }),
        'They cut their strength into steel.');
    expect(towerCallingDescription(null), '');
    final book = ChoiceBook(
      races: const {},
      professions: {
        'warrior': {
          'professionName': 'Warrior',
          'description': 'Front-line fighters.',
          'towerDescription': 'They cut their strength into steel.',
        },
      },
      trees: const {},
      data: ClanData.empty,
    );
    const p = ChoiceBook.folderProfessions;
    expect(book.recordOf(p, 'warrior')['description'], 'Front-line fighters.');
    expect(book.forTower().recordOf(p, 'warrior')['description'],
        'They cut their strength into steel.');
  });
}
