// Rules 28's Empty Face in the PLAYED fight (the manager's ask of 25
// December 2026, after the fight was found rolling the old Slash): for each
// calling, in the Tower and the Descent, the die the real fight builds
// (fight_setup.dart, read through debugFightPlayerDie) has the same faces as
// the simulator's fight (tower_bot.dart: the hero's faces with the Carver's
// Bastion kit) and as the hero's sheet (towerHeroOf), face by face: kind,
// number and the skill it casts. At a climb's first fight, once a skill is
// placed on the Empty Face, and once that climb is saved, read back and
// opened in a new app. The Bastion's Slam is checked by name: never on the
// Empty Face.
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/carver_bastion.dart';
import 'package:narrative_data_app/combat/dice_faces.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

typedef _Face = ({String type, int value, String? skill});

void main() {
  final data = towerDataFromAssets();
  final skills = data.skills.cast<String, dynamic>();
  const callings = ['warrior', 'mage', 'rogue', 'cleric', 'ranger'];

  List<_Face> read(
    List<Map<String, dynamic>> faces,
    Map<String, String> assigned,
  ) =>
      [
        for (var i = 0; i < faces.length; i++)
          (
            type: '${faces[i]['type']}',
            value: (faces[i]['value'] as num?)?.toInt() ?? 0,
            skill: faceSkillId(faces[i], assigned['$i']),
          ),
      ];

  // The die as the simulator's fight rolls it (tower_bot.dart), and as the
  // hero's sheet draws it, with the skills that hold.
  ({List<_Face> sim, List<_Face> sheet, List<_Face> plain}) truthOf(
    TowerRun run,
  ) {
    final hero = towerHeroOf(run, data);
    final faces = hero.ownedDice[hero.diceId]!;
    final kept = limitedFaceAssignments(
      faces,
      hero.diceSkillAssignments,
      skills,
    );
    final bastion = carverBastionFor(run.professionId) && towerCoresOf(run);
    final rolled = bastion
        ? bastionFaces(
            faces,
            hero.diceSkillAssignments,
            bastionKitAt(run.floor),
          )
        : faces;
    return (
      sim: read(rolled, kept),
      sheet: read(faces, kept),
      plain: read(faces, kept),
    );
  }

  int emptyIndex(TowerRun run) {
    final hero = towerHeroOf(run, data);
    return hero.ownedDice[hero.diceId]!.indexWhere(isTowerEmptyFace);
  }

  Future<void> settle(WidgetTester tester, [int n = 8]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> openApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
        child: const MyApp(),
      ),
    );
    await settle(tester, 10);
  }

  Future<bool> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key));
    for (var i = 0; i < 30 && f.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }
    for (var i = 0; i < 80 && f.evaluate().isEmpty; i++) {
      if (find.textContaining('Still gathering').evaluate().isEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump(const Duration(milliseconds: 250));
    }
    for (var i = 0; i < 30 && f.evaluate().isEmpty; i++) {
      final lists = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      );
      if (lists.evaluate().isEmpty) break;
      await tester.drag(lists.first, const Offset(0, -200));
      await tester.pump(const Duration(milliseconds: 100));
    }
    if (f.evaluate().isEmpty) {
      // ignore: avoid_print
      print(
        'no "$key" on: ${[
          for (final e in find.byType(Text).evaluate())
            if ((e.widget as Text).data case final String d when d.isNotEmpty) d
        ].take(30).join(' | ')}',
      );
      return false;
    }
    await tester.ensureVisible(f.first);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(f.first);
    await settle(tester);
    return true;
  }

  // The climb [run] opened from its save, its floor's fight entered: the
  // die the played fight built.
  Future<({List<_Face> faces, int empty})> playedDie(
    WidgetTester tester,
    TowerRun run,
  ) async {
    {
      final initial = <String, Object>{
        'tutorial_enabled': false,
        'combat_dice_speed': 'quad',
        towerRunPrefsKey: jsonEncode(run.toJson()),
      };
      SharedPreferences.setMockInitialValues(initial);
      await tester.runAsync(() async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        for (final e in initial.entries) {
          final v = e.value;
          if (v is bool) await prefs.setBool(e.key, v);
          if (v is String) await prefs.setString(e.key, v);
        }
      });
    }
    debugFightPlayerDie = null;
    await openApp(tester);
    await tester.ensureVisible(find.byKey(const Key('menu_tower')));
    expect(await tapKey(tester, 'menu_tower'), isTrue);
    {
      // The Tower's door: "Continue the climb", then the floor's fight.
      await tapKey(tester, 'tower_continue');
      expect(
        await tapKey(tester, 'tower_fight'),
        isTrue,
        reason: 'the floor holds its fight',
      );
    }
    final die = debugFightPlayerDie;
    expect(die, isNotNull, reason: 'the fight built no die');
    return (
      faces: read(die!.faces, die.assignments),
      empty: die.faces.indexWhere(isTowerEmptyFace),
    );
  }

  // The played die against the simulator's (every face) and the sheet's
  // (every face the Bastion kit leaves), and the Empty Face [wantEmpty]
  // (null: holding a skill now).
  void judge(
    String label,
    TowerRun run,
    List<_Face> played,
    int index, {
    required bool wantEmpty,
  }) {
    final truth = truthOf(run);
    expect(
      played,
      truth.sim,
      reason: '$label: the played fight and the '
          'simulator roll different faces',
    );
    for (var i = 0; i < played.length; i++) {
      if (truth.sim[i] != truth.plain[i]) continue; // the Bastion's face
      expect(
        played[i],
        truth.sheet[i],
        reason: '$label: face ${i + 1} differs from the hero\'s sheet',
      );
    }
    expect(index, greaterThanOrEqualTo(0), reason: '$label: no Empty Face');
    final face = played[index];
    if (wantEmpty) {
      expect(
          face,
          (
            type: 'Skill',
            value: 0,
            skill: towerBlankSkillId,
          ),
          reason: '$label: the Empty Face is not empty in the fight');
    } else {
      expect(
        face.skill,
        isNot(towerBlankSkillId),
        reason: '$label: the skill placed on the Empty Face is not rolled',
      );
    }
    expect(
      face.skill,
      isNot(bastionSlamSkillId),
      reason: '$label: Bastion Slam on the Empty Face',
    );
  }

  // A climb of [calling] at its first skill table with the card taken and
  // placed on the Empty Face, its tables then left: the next landing.
  TowerRun placedOnEmpty(String calling) {
    for (var seed = 1; seed <= 40; seed++) {
      TowerRun? found;
      try {
        playTowerRun(
          seed: seed,
          data: data,
          raceId: 'human',
          professionId: calling,
          onTable: (run, _) {
            if (run.table != TowerTableKind.levelUp) return;
            for (var i = 0; i < run.offer.length; i++) {
              if (run.offer[i].kind != TowerRewardKind.skill) continue;
              final taken = towerPick(run, data, i);
              if (towerPendingSkillOf(taken, data) != run.offer[i].id) {
                continue;
              }
              final at = emptyIndex(taken);
              if (at < 0) return;
              var next = towerPlaceSkill(taken, data, at);
              for (var n = 0; n < 6 && next.table != null; n++) {
                next = towerPick(next, data, null);
              }
              // Back on the first floor, whose fight opens at once (a
              // later landing may hold doors or a store first); the
              // hero keeps what the climb gave it.
              if (next.table == null) found = next.copyWith(floor: 1);
              throw StateError('found');
            }
          },
        );
      } on StateError {
        // The table is found: the rest of the climb is not played.
      }
      if (found != null) return found!;
    }
    fail('no $calling of seeds 1 to 40 placed a skill on its Empty Face');
  }

  setUp(() {
    mockTts();
    // A test after another finds the first one's loaded pictures.
    rootBundle.clear();
    InkSprites.reset();
  });

  for (final calling in callings) {
    testWidgets('$calling: the played fight rolls the Empty Face as shown', (
      tester,
    ) async {
      await tester.runAsync(loadAppFonts);
      usePhone(tester, const Size(412, 860));
      // The Carver's whole Bastion kit from the first floor (Bastion Slam
      // too), in the played fight and the simulator's alike.
      bastionKitOverride = BastionSkill.values.toSet();
      addTearDown(() => bastionKitOverride = null);
      final tower = towerStart(
        seed: 3,
        raceId: 'human',
        professionId: calling,
        data: data,
      );
      expect(tower.emptyFace, isTrue);
      final a = await playedDie(tester, tower);
      judge('$calling tower', tower, a.faces, a.empty, wantEmpty: true);
      if (calling == 'warrior') {
        expect(
          a.faces.where((f) => f.skill == bastionSlamSkillId),
          isNotEmpty,
          reason: 'the Carver\'s Slam is on its die',
        );
      }

      // The Descent's first depth.
      final descent = descentStart(
        seed: 3,
        raceId: 'human',
        professionId: calling,
        data: data,
      );
      final b = await playedDie(tester, descent);
      judge('$calling descent', descent, b.faces, b.empty, wantEmpty: true);

      // A skill placed on the Empty Face; then that climb written as the
      // app saves it, read back and opened in a new app.
      final placed = placedOnEmpty(calling);
      final at = emptyIndex(
        towerStart(seed: 3, raceId: 'human', professionId: calling, data: data),
      );
      final c = await playedDie(tester, placed);
      judge('$calling placed', placed, c.faces, at, wantEmpty: false);
      final saved = TowerRun.fromJson(
        jsonDecode(jsonEncode(placed.toJson())) as Map<String, dynamic>,
      );
      final d = await playedDie(tester, saved);
      expect(
        d.faces,
        c.faces,
        reason: '$calling: the reopened fight rolls another die',
      );
      judge('$calling reopened', placed, d.faces, at, wantEmpty: false);
    });
  }
}
