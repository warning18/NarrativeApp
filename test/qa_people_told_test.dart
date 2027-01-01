// QA: what the fight page says before Confirm is what a people's power does
// (rules 39): a guard's extra, a broken promise's price, a readied shot, a
// volley and the thrown blades; and a troll whose face a card covers still
// has its sky.
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

const _id = 'street_bandit';

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() => simpleFightPage = was);

  /// A fight on a die that holds [skill] on the faces said (the others are
  /// guards), its foes hitting for 40.
  Future<Scene> open(WidgetTester tester, String race, String skill,
      {required List<bool> faces, int foes = 1, String? move}) {
    final record = foe(_id, health: 400, move: move, also: {
      'weakTo': <String>[],
      'resists': <String>[],
      'damage': 40,
      'phases': <dynamic>[],
    });
    return openStill(
        tester,
        Still('people', (_) async {},
            calling: skill.split('_').first,
            seed: 11,
            faces: [
              for (final own in faces) own ? skillFace(skill) : guard
            ],
            foes: [
              for (var i = 0; i < foes; i++) (_id, record)
            ],
            session: {
              'raceId': race,
              'maxHealth': 900,
              'currentHealth': 900,
              'unlockedSkillIds': [skill],
              'diceSkillAssignments': {
                'qa_die': {
                  for (final (i, own) in faces.indexed)
                    if (own) '$i': skill,
                },
              },
            }),
        AppLanguage.en,
        '');
  }

  List<FightFoePlate> plates(WidgetTester tester) =>
      tester.widgetList<FightFoePlate>(find.byType(FightFoePlate)).toList();
  int health(Scene s) => int.parse(s.now['hero']!.split('/').first);

  /// One round: what each plate said and what each foe lost; the guard and
  /// the price told, and the health the hero lost beside the foes' blows.
  Future<({List<int> said, List<int> lost, int guard, int price, int paid})>
      round(WidgetTester tester, Scene scene) async {
    await scene.roll();
    final before = plates(tester);
    final hero = peopleFightApi!.heroPreview()!;
    final (hp, hits) = (health(scene), scene.hits.length);
    await scene.confirm();
    await scene.until(() => scene.page.canRoll || scene.won != null);
    final blows = [
      for (final h in scene.hits.skip(hits))
        if (!h.target.isFoe) h.amount
    ];
    return (
      said: [for (final p in before) max(p.preview, p.previewMax)],
      lost: [for (final (i, p) in plates(tester).indexed) before[i].hp - p.hp],
      guard: hero.guard,
      price: hero.selfCost,
      paid: hp - health(scene) - blows.fold<int>(0, (a, b) => a + b),
    );
  }

  /// The guard the page tells when a guard face waits, by whether [extra]
  /// holds as it does, over the first rounds.
  Future<Map<bool, int>> guards(
      WidgetTester tester, Scene scene, bool Function() extra) async {
    final told = <bool, int>{};
    for (var r = 0; r < 12 && told.length < 2; r++) {
      await scene.roll();
      final guard = peopleFightApi!.heroPreview()!.guard;
      if (guard > 0) told.putIfAbsent(extra(), () => guard);
      await scene.confirm();
      await scene.until(() => scene.page.canRoll || scene.won != null);
    }
    return told;
  }

  testWidgets('the troll by day: the guard says its 2 more', (tester) async {
    final scene = await open(tester, 'orc', 'warrior_troll_rite',
        faces: [false, false, false, true]);
    final told = await guards(tester, scene, () => peopleFightApi!.state.day);
    expect(told.length, 2, reason: 'a guard by day and one by night');
    expect(
        told[true], greaterThanOrEqualTo(told[false]! + peopleTrollDayGuard));
  });

  testWidgets('the cleric\'s kept promise: the guard says its bonus',
      (tester) async {
    final scene = await open(tester, 'human', 'cleric_human_protect',
        faces: [true, false, false]);
    final told =
        await guards(tester, scene, () => peopleFightApi!.state.promiseArmed);
    expect(told.length, 2, reason: 'a guard with a promise, one without');
    expect(told[true], told[false]! + peopleWordBonus.first);
  });

  testWidgets('the warrior\'s broken promise: a guard says its price',
      (tester) async {
    final scene =
        await open(tester, 'human', 'warrior_human_vow', faces: [true, false]);
    for (var r = 0; r < 12; r++) {
      final armed = peopleFightApi!.state.promiseArmed;
      final turn = await round(tester, scene);
      if (armed && turn.guard > 0) {
        expect(turn.paid, peopleVowBroken);
        expect(turn.price, turn.paid);
        return;
      }
    }
    fail('no promise met a guard');
  });

  testWidgets('the ranger troll: the volley is on every foe\'s plate',
      (tester) async {
    final scene = await open(tester, 'orc', 'ranger_troll_volley',
        faces: [true], foes: 2);
    final night = await round(tester, scene);
    expect(night.said, night.lost);
  });

  testWidgets('the ranger troll: the readied shot is told', (tester) async {
    final scene =
        await open(tester, 'orc', 'ranger_troll_volley', faces: [true]);
    await round(tester, scene); // Night.
    await round(tester, scene); // Day: the next shot readied.
    expect(peopleFightApi!.state.readied, isTrue);
    final shot = await round(tester, scene);
    expect(shot.said, shot.lost);
  });

  testWidgets('the ranger troll: the face that readies the shot meets guard',
      (tester) async {
    final scene = await open(tester, 'orc', 'ranger_troll_volley',
        faces: [true], move: 'brace');
    await round(tester, scene); // Night; the foe then raises its guard.
    expect(plates(tester).first.guard, greaterThan(0));
    final day = await round(tester, scene);
    expect(day.said, day.lost);
  });

  testWidgets('the rogue troll: the blades are told', (tester) async {
    final scene = await open(tester, 'orc', 'rogue_troll_faces', faces: [true]);
    final night = await round(tester, scene);
    expect(night.said, night.lost);
  });

  testWidgets('a troll whose face a card covers still has its sky',
      (tester) async {
    await open(tester, 'orc', 'warrior_troll_rite', faces: [false]);
    expect(peopleFightApi?.state.covered, isTrue);
  });
}
