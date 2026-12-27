// The foes' own dice as rules (foe_real_dice.dart, the trial): every foe's
// die, the face table, and what each face type plays.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/settings_fold.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/combat_engine.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/foe_real_dice.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/screens/settings_screen.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  Map<String, dynamic> load(String path) =>
      jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
  final dice = load('assets/gamedata/dice.json');
  final enemies = load('assets/gamedata/enemies.json');
  final skills = load('assets/gamedata/skills.json');

  test('the face table is dice.json\'s, type and weight', () {
    expect(foeDieFaces.keys.toSet(), dice.keys.toSet());
    for (final MapEntry(key: id, value: die) in dice.entries) {
      final faces = (die as Map)['faces'] as List;
      expect(foeDieFaces[id]!.length, faces.length, reason: id);
      for (var i = 0; i < faces.length; i++) {
        final f = faces[i] as Map;
        expect(foeDieFaces[id]![i].$1, f['type'], reason: '$id $i');
        expect(
          foeDieFaces[id]![i].$2,
          ((f['weight'] as num?) ?? 1).toDouble(),
          reason: '$id $i',
        );
      }
    }
  });

  test('every foe has a die of the set; bosses a twelve-faced one', () {
    for (final MapEntry(:key, :value) in enemies.entries) {
      final die = foeDieOf(key, value as Map<String, dynamic>);
      expect(foeDieFaces, contains(die), reason: key);
      if (soloOnlyEnemyIds.contains(key) || towerBossEnemyIds.contains(key)) {
        expect(foeDieFaces[die]!.length, 12, reason: key);
      }
    }
    // Its own dieId wins.
    expect(foeDieOf('x', {'kind': 'beast', 'dieId': 'holy_die'}), 'holy_die');
    expect(foeDieOf('x', {'kind': 'beast', 'dieId': 'no_such'}), 'hound_die');
  });

  test('each face type plays its kind of move', () {
    final seen = <String>{};
    for (final MapEntry(:key, :value) in enemies.entries) {
      final enemy = value as Map<String, dynamic>;
      final random = Random(key.hashCode);
      for (var i = 0; i < 60; i++) {
        final roll = rollFoeDie(
          enemyId: key,
          enemy: enemy,
          skills: skills,
          enemyCurrentHealth: 10,
          enemyMaxHealth: 20,
          random: random,
        );
        seen.add(roll.faceType);
        expect(foeDieFaces[roll.dieId]![roll.face].$1, roll.faceType);
        // A face steers the turn to a move of its kind when the foe has
        // one open (no gate here); otherwise it plays its usual turn.
        final kinds = <EnemyIntent>{
          for (final m in (enemy['skillMoves'] as List? ?? const []))
            if (const {
                  'Always',
                  'Chance',
                }.contains((m as Map)['condition']?.toString() ?? 'Always') &&
                skills[m['skillID']] is Map<String, dynamic>)
              enemyIntentOf(skills[m['skillID']] as Map<String, dynamic>),
        };
        final intent = roll.move.intent;
        switch (roll.faceType) {
          case 'Defend' when kinds.contains(EnemyIntent.guard):
            expect(intent, EnemyIntent.guard, reason: '$key defend');
          case 'Heal' when kinds.contains(EnemyIntent.heal):
            // At 10 of 20 health (50%): hurt enough to heal.
            expect(intent, EnemyIntent.heal, reason: '$key heal');
          case 'Skill' || 'Mana'
              when kinds.any(
                (k) => k != EnemyIntent.guard && k != EnemyIntent.heal,
              ):
            expect(
              intent,
              isNot(anyOf(EnemyIntent.guard, EnemyIntent.heal)),
              reason: '$key skill',
            );
          default:
            break;
        }
      }
    }
    expect(seen, containsAll(['Attack', 'Defend', 'Skill', 'Heal']));
  });

  test('the face shown is the move played (v2.10.399), every foe', () {
    String kind(String t) => t == 'Mana' ? 'Skill' : t;
    final shown = <String>{};
    for (final MapEntry(:key, :value) in enemies.entries) {
      final enemy = value as Map<String, dynamic>;
      final random = Random(key.hashCode);
      // Unhurt (a heal or a guard face does not get its way) and hurt.
      for (final health in [20, 6]) {
        for (var i = 0; i < 80; i++) {
          final roll = rollFoeDie(
            enemyId: key,
            enemy: enemy,
            skills: skills,
            enemyCurrentHealth: health,
            enemyMaxHealth: 20,
            random: random,
          );
          expect(foeDieFaces[roll.dieId]![roll.face].$1, roll.faceType);
          expect(
            kind(roll.faceType),
            foeFaceTypeOfMove(roll.move),
            reason: '$key at $health: ${roll.faceType} face, '
                '${roll.move.skillId.isEmpty ? 'the blow' : roll.move.skillId}',
          );
          shown.add(kind(roll.faceType));
        }
      }
    }
    expect(shown, {'Attack', 'Defend', 'Skill', 'Heal'});
  });

  test('a face that did not get its way shows the move\'s face', () {
    const faces = [
      ('Attack', 1.0),
      ('Heal', 1.0),
      ('Mana', 1.0),
      ('Skill', 0.6),
      ('Skill', 0.8),
      ('Defend', 1.0),
    ];
    // Kept when it fits; a Mana face fits a Skill move.
    expect(foeShownFace(faces, 1, 'Heal'), 1);
    expect(foeShownFace(faces, 2, 'Skill'), 2);
    // A heart on an unhurt foe that winds up: the heaviest Skill face.
    expect(foeShownFace(faces, 1, 'Skill'), 4);
    // A Skill face whose specials held back: the blow's Attack face.
    expect(foeShownFace(faces, 3, 'Attack'), 0);
    expect(foeShownFace(faces, 0, 'Defend'), 5);
    // The move's type: the blow, a guard, a heal, a special.
    expect(
      foeFaceTypeOfMove(const EnemyMoveResult(damage: 4, message: '')),
      'Attack',
    );
    expect(
      foeFaceTypeOfMove(
        const EnemyMoveResult(
          damage: 10,
          message: '',
          skillId: 'heavy_windup',
          intent: EnemyIntent.charge,
        ),
      ),
      'Skill',
    );
    expect(
      foeFaceTypeOfMove(
        const EnemyMoveResult(
          damage: 0,
          message: '',
          skillId: 'brace',
          intent: EnemyIntent.guard,
        ),
      ),
      'Defend',
    );
  });

  test(
      'the person bosses throw the tempest die (v2.10.399: the tally die '
      'had no Skill face)', () {
    for (final MapEntry(:key, :value) in enemies.entries) {
      final enemy = value as Map<String, dynamic>;
      if (enemy['kind'] != 'person' ||
          !(soloOnlyEnemyIds.contains(key) ||
              towerBossEnemyIds.contains(key))) {
        continue;
      }
      expect(foeDieOf(key, enemy), 'tempest_die', reason: key);
    }
  });

  test('a roll is the same for the same seed', () {
    FoeDieRoll roll(int seed) => rollFoeDie(
          enemyId: 'plague_hound',
          enemy: enemies['plague_hound'] as Map<String, dynamic>,
          skills: skills,
          enemyCurrentHealth: 20,
          enemyMaxHealth: 20,
          random: Random(seed),
        );
    for (var s = 0; s < 20; s++) {
      expect(roll(s).face, roll(s).face);
      expect(roll(s).move.skillId, roll(s).move.skillId);
    }
  });

  test(
    'a climb takes it as it begins, saved only when on; the bot plays it',
    () {
      final data = towerDataFromAssets();
      addTearDown(() => foeRealDiceOverride = null);
      foeRealDiceOverride = false;
      final off = towerStart(
        seed: 3,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      );
      expect(off.foeRealDice, isFalse);
      expect(off.toJson().containsKey('foeRealDice'), isFalse);
      foeRealDiceOverride = true;
      final on = towerStart(
        seed: 3,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      );
      expect(on.foeRealDice, isTrue);
      expect(TowerRun.fromJson(on.toJson()).foeRealDice, isTrue);
      final played = playTowerRun(seed: 7, data: data);
      expect(played.foeRealDice, isTrue);
      expect(played.floorReached, greaterThanOrEqualTo(1));
    },
  );

  test('the words', () {
    for (final key in [
      'tower_foe_real_dice_setting_title',
      'tower_foe_real_dice_setting_desc',
    ]) {
      expect(hasStringKey(key), isTrue, reason: key);
    }
  });

  testWidgets('the Settings row turns the trial on', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 860));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pump();
    final row = find.byKey(const Key('tower_foe_real_dice_setting'));
    await openSettingsFoldFor(tester, row);
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // On by default since v2.10.393; the row turns it off, and back on.
    expect(container.read(towerFoeRealDiceProvider), isTrue);
    await tester.tap(row);
    await tester.pump();
    expect(container.read(towerFoeRealDiceProvider), isFalse);
    await tester.tap(row);
    await tester.pump();
    expect(container.read(towerFoeRealDiceProvider), isTrue);
  });

  test(
      'on for new climbs since v2.10.393 (the user: "enemy die like the '
      'player\'s")', () {
    expect(foeRealDiceLive, isTrue);
    expect(foeRealDiceOn, isTrue);
  });

  test("a foe die's blows, scaled by the hero's calling, the trial's own", () {
    // Each calling's scale is the one the sweep matched to its climb
    // without the dice (within a point at Heat 0 and 3).
    expect(foeDieDamageScaleByCalling.keys.toSet(), {
      'mage',
      'warrior',
      'rogue',
      'cleric',
      'ranger',
    });
    for (final scale in foeDieDamageScaleByCalling.values) {
      expect(scale, inInclusiveRange(1.0, 1.05));
    }
    expect(foeDieDamageScaleOf('nobody'), 1.0);
    // The same face, a mage's foe hits harder by its scale.
    FoeDieRoll roll(String calling) => rollFoeDie(
          enemyId: 'slum_thug',
          enemy: {
            ...(towerDataFromAssets().enemies['slum_thug'] as Map)
                .cast<String, dynamic>(),
            'damage': 100,
            'skillMoves': const <dynamic>[],
          },
          skills: const {},
          enemyCurrentHealth: 10,
          enemyMaxHealth: 10,
          random: Random(1),
          heroCalling: calling,
        );
    expect(roll('nobody').move.damage, 100);
    expect(
      roll('mage').move.damage,
      (100 * foeDieDamageScaleByCalling['mage']!).round(),
    );
  });

  test('only a Tower fight throws them: a story fight never', () {
    expect(EncounterModifiers.none.foeRealDice, isFalse);
  });
}
