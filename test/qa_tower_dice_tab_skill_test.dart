// QA guard for the user's bug of 6 December 2026 (v2.10.207, a mage): in a
// Tower climb, after a skill card was placed on a face of the die, the Tower's
// Dice tab still showed the OLD face on that face's disc. The tab drew each
// disc from the die's own record (hero.ownedDice[id][i]) and never read the
// skills set on the faces (hero.diceSkillAssignments), which the fight rolls.
// Fixed by UX in v2.10.215.
//
// What is real here: the climb is a seeded one on the live rules, played by
// the engine's own bot (playTowerRun) up to the first Level Up table that
// deals a skill card; from that table on everything is the real screen
// (TowerFloorScreen): the card is tapped and taken, "Place your new skill"
// opens, a face is tapped and "Place it here" confirms, and the Dice tab is
// opened from its bookmark. The save is the one the screen wrote.
//
// What "the disc shows the skill" means: the disc (key tower_die_face_<i>)
// holds the skill's own icon (SkillPixelIcon of that skill, or its asset),
// which is what the fight's die and the place-your-skill step draw for the
// same skill; the skill's name on the disc (a text, a tooltip or a label) or
// a key ending in the skill's id is taken too. A bare gold star is not
// enough: it does not say which skill.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/dice_faces.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_dice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/utils/pixel_icons/game_pixel_icons.dart';
import 'package:narrative_data_app/utils/pixel_icons/pixel_icon.dart';
import 'package:narrative_data_app/utils/pixel_icons/skill_icons.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_die_as_rolled.dart';

/// The kind a numbered face is drawn with on a disc today (tower_face_disc).
const _kindAbbr = {
  'Attack': 'ATK',
  'Defend': 'DEF',
  'Heal': 'HEAL',
  'Mana': 'MANA',
};

/// A climb stopped at a Level Up table that deals a skill card.
class _Table {
  _Table(this.run, this.card);
  final TowerRun run;
  final int card;
  String get skill => run.offer[card].id;
}

class _Stop implements Exception {}

/// One face as the fight rolls it: the skill it casts (null: its own action).
typedef _Rolled = ({String? skill, String type, String value});

/// What a disc of the Dice tab holds.
class _Disc {
  _Disc(this.skills, this.assets, this.texts, this.labels, this.keys);

  /// The skills whose icon is drawn (SkillPixelIcon's own skill).
  final Set<String> skills;

  /// The skill icons drawn, by asset (two skills may share one picture).
  final Set<String> assets;
  final List<String> texts;
  final List<String> labels;
  final List<String> keys;

  bool names(String skill) {
    final name = skillDisplayName(skill).toLowerCase();
    // The widget's own skill when it says it; else the picture.
    final drawn = skills.isNotEmpty
        ? skills.contains(skill)
        : assets.contains(SkillIcons.pathFor(skill));
    return drawn ||
        [...texts, ...labels].any((t) => t.toLowerCase().contains(name)) ||
        keys.any((k) => k == skill || k.endsWith('_$skill'));
  }

  /// The numbered face [type] [value] drawn as it is with no skill on it.
  bool drawsNumber(String type, String value) =>
      texts.contains(value) && texts.contains(_kindAbbr[type]);

  /// The skills drawn other than [skill] (by SkillPixelIcon, or by a
  /// picture that is not [skill]'s).
  Set<String> othersThan(String? skill) => {
    ...skills.where((id) => id != skill),
    if (skills.isEmpty)
      ...assets.where((a) => skill == null || a != SkillIcons.pathFor(skill)),
  };

  String get signature =>
      '${skills.toList()..sort()} ${assets.toList()..sort()} '
      '${texts.join('|')}';

  @override
  String toString() =>
      'texts $texts, skill icons ${{...skills, ...assets}.toList()}'
      '${labels.isEmpty ? '' : ', labels $labels'}';
}

void main() {
  final data = towerDataFromAssets();
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  // A numbered face: one whose number the disc showed (the user's case, an
  // Attack). An Attack when the die has one free; from rules 28 a mage's
  // one Attack is its Empty Face, so its next numbered face (v2.10.487).
  bool isTarget(TowerSkillFace f) =>
      !f.locked &&
      f.kind == TowerSkillFaceKind.number &&
      _kindAbbr.containsKey(f.type);

  // The first Level Up table of the seeded climb (live rules, the bot's
  // play) that deals a skill card a face can take, and a plain Attack face to
  // put it on ([guard] picks its target so); [twoDice]: with a second die in
  // the bag. Null when the climb never reaches one.
  _Table? tableOfSeed(String calling, int seed, {required bool twoDice}) {
    _Table? found;
    try {
      playTowerRun(
        seed: seed,
        data: data,
        raceId: 'human',
        professionId: calling,
        onTable: (run, _) {
          if (run.table != TowerTableKind.levelUp) return;
          final hero = towerHeroOf(run, data);
          if (twoDice && hero.ownedDice.length < 2) return;
          for (var i = 0; i < run.offer.length; i++) {
            if (run.offer[i].kind != TowerRewardKind.skill) continue;
            final taken = towerPick(run, data, i);
            if (towerPendingSkillOf(taken, data) != run.offer[i].id) continue;
            if (!towerSkillFacesOf(taken, data).any(isTarget)) continue;
            found = _Table(run, i);
            throw _Stop();
          }
        },
      );
    } on _Stop {
      // The table is found: the rest of the climb is not played.
    }
    return found;
  }

  // The first such table over seeds 1 to 60: a change to the rules moves the
  // bot's climbs, so no seed is written here (it was changed by hand in
  // v2.10.382, 440 and 447).
  _Table tableOf(String calling, {bool twoDice = false}) {
    for (var seed = 1; seed <= 60; seed++) {
      final found = tableOfSeed(calling, seed, twoDice: twoDice);
      if (found != null) return found;
    }
    fail(
      'no $calling of seeds 1 to 60 drew a skill card it could place at a '
      'Level Up table',
    );
  }

  // The faces of the die in play as the fight builds them (fight_setup.dart:
  // limitedFaceAssignments over the session's diceSkillAssignments of the
  // die; a face with a pick casts it, dice_faces.dart's faceSkillId; then a
  // Bastion Carver's own faces: tower_die_as_rolled.dart).
  List<_Rolled> fightFaces(TowerRun run) {
    final (faces: shown, :kept) = dieAsRolled(run, data);
    return [
      for (var i = 0; i < shown.length; i++)
        (
          skill: faceSkillId(shown[i], kept['$i']),
          type: '${shown[i]['type']}',
          value: '${shown[i]['value']}',
        ),
    ];
  }

  Future<void> settle(WidgetTester tester, [int n = 10]) =>
      settleRounds(tester, rounds: n, realMs: 40);

  Future<void> pumpFloor(WidgetTester tester) async {
    // A fresh scope each time: the run is read again from the save.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        child: const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: TowerFloorScreen(),
        ),
      ),
    );
    await settle(tester, 30);
  }

  Future<TowerRun> savedRun(WidgetTester tester) async {
    final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
    final raw = prefs.getString(towerRunPrefsKey);
    expect(raw, isNotNull, reason: 'the climb is saved under its real key');
    return TowerRun.fromJson(jsonDecode(raw!) as Map<String, dynamic>);
  }

  Future<void> openDice(WidgetTester tester) async {
    if (find.byKey(const Key('tower_bookmark_panel_dice')).evaluate().isEmpty) {
      await tester.tap(find.byKey(const Key('tower_bookmark_dice')));
      await settle(tester);
    }
    expect(find.byKey(const Key('tower_bookmark_panel_dice')), findsOneWidget);
  }

  Future<void> closeTab(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('tower_bookmark_close')));
    await settle(tester);
    expect(find.byKey(const Key('tower_bookmark_panel_dice')), findsNothing);
  }

  // The disc of face [i] of the die the Dice tab is turned to.
  _Disc discOf(int i) {
    final disc = find.byKey(Key('tower_die_face_$i'));
    expect(disc, findsOneWidget, reason: 'the Dice tab draws a disc a face');
    Iterable<T> all<T extends Widget>() => find
        .descendant(of: disc, matching: find.byType(T), matchRoot: true)
        .evaluate()
        .map((e) => e.widget as T);
    return _Disc(
      {for (final w in all<SkillPixelIcon>()) w.skillId},
      {
        for (final w in all<PixelIcon>())
          if (w.assetPath.startsWith('assets/icons/skills/')) w.assetPath,
      },
      // The row's own face number (its first text, ${i + 1}) is not the
      // face's: a skill set on face 1 of a die whose old face was a 1 read
      // as still drawing its number (rules 28's warrior, v2.10.487).
      [
        for (final (n, w) in all<Text>().indexed)
          if (!(n == 0 && w.data == '${i + 1}'))
            w.data ?? w.textSpan?.toPlainText() ?? '',
      ],
      [
        for (final w in all<Tooltip>()) w.message ?? '',
        for (final w in all<Semantics>())
          if (w.properties.label case final label?) label,
      ],
      [
        for (final e
            in find
                .descendant(
                  of: disc,
                  matching: find.byWidgetPredicate((w) => w.key is ValueKey),
                  matchRoot: true,
                )
                .evaluate())
          '${(e.widget.key! as ValueKey).value}',
      ],
    );
  }

  // The Dice tab's discs against [rolled], face by face. [when]: where in
  // the test, for the message.
  void expectDiscs(String die, List<_Rolled> rolled, String when) {
    for (var i = 0; i < rolled.length; i++) {
      final want = rolled[i];
      final disc = discOf(i);
      final face = 'face ${i + 1} of $die ($when)';
      if (want.skill == towerBlankSkillId) {
        // Rules 28's Empty Face: nothing is cast there; the disc says so
        // and shows no skill (lib/widgets/empty_face.dart).
        expect(
          disc.texts,
          contains(trFor(AppLanguage.en, 'die_face_empty')),
          reason: '$face is the Empty Face; its disc: $disc',
        );
        expect(
          disc.othersThan(null),
          isEmpty,
          reason: '$face is the Empty Face and shows a skill: $disc',
        );
      } else if (want.skill case final skill?) {
        expect(
          disc.texts,
          isNot(contains(trFor(AppLanguage.en, 'die_face_empty'))),
          reason: '$face rolls $skill but its disc says empty: $disc',
        );
        expect(
          disc.names(skill),
          isTrue,
          reason:
              '$face: the fight rolls ${skillDisplayName(skill)} '
              '($skill) there, the Dice tab does not show it; its disc: '
              '$disc',
        );
        expect(
          disc.othersThan(skill),
          isEmpty,
          reason:
              '$face shows another skill than the one the fight '
              'rolls ($skill); its disc: $disc',
        );
      } else {
        expect(
          disc.texts,
          isNot(contains(trFor(AppLanguage.en, 'die_face_empty'))),
          reason:
              '$face is a plain ${want.type} but its disc says empty: '
              '$disc',
        );
        expect(
          disc.texts,
          contains(want.value),
          reason:
              '$face is a plain ${want.type} ${want.value} in the '
              'fight; its disc: $disc',
        );
        expect(
          disc.othersThan(null),
          isEmpty,
          reason:
              '$face is a plain ${want.type} ${want.value} in the '
              'fight, the Dice tab shows a skill on it; its disc: $disc',
        );
      }
    }
    expect(
      find.byKey(Key('tower_die_face_${rolled.length}')),
      findsNothing,
      reason: 'the Dice tab shows as many faces as the die of the fight',
    );
  }

  Future<void> guard(
    WidgetTester tester,
    String calling, {
    bool twoDice = false,
  }) async {
    final table = tableOf(calling, twoDice: twoDice);
    final skill = table.skill;

    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tutorial_enabled': false,
      towerRunPrefsKey: jsonEncode(table.run.toJson()),
    });
    usePhone(tester, const Size(412, 900));
    await pumpFloor(tester);
    // The skill's name as the climb's screens name it, once the app has
    // registered its calling's names (a mage's Meteor is Falling Ink).
    final name = skillDisplayName(skill);

    // The die before the card: its discs, to compare the other faces with.
    final start = towerHeroOf(table.run, data);
    final die = start.diceId;
    final before = fightFaces(table.run);
    await openDice(tester);
    final discsBefore = [for (var i = 0; i < before.length; i++) discOf(i)];
    await closeTab(tester);

    // The skill card taken at the real Level Up table.
    await tester.tap(find.byKey(Key('tower_card_${table.card}')));
    await settle(tester, 6);
    await tester.tap(find.byKey(const Key('tower_take')));
    await settle(tester, 8);
    await settle(tester, 30);
    expect(
      find.byKey(const Key('tower_place_title')),
      findsOneWidget,
      reason: 'the skill card taken waits for its face',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('tower_place_skill'))).data,
      name,
    );
    final waiting = await savedRun(tester);
    expect(towerPendingSkillOf(waiting, data), skill);

    // The last such face the step offers.
    final targets = towerSkillFacesOf(waiting, data).where(isTarget).toList();
    final target =
        (targets.where((f) => f.type == 'Attack').lastOrNull ?? targets.last)
            .index;
    final old = before[target];
    expect(old.skill, isNull);
    expect(
      discsBefore[target].drawsNumber(old.type, old.value),
      isTrue,
      reason:
          'before the card, face ${target + 1} is drawn as its '
          'number: ${discsBefore[target]}',
    );

    // Placed through the real step: the face tapped, then "Place it here".
    await tester.tap(find.byKey(Key('tower_place_face_$target')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('tower_place_confirm')));
    await settle(tester, 30);
    expect(find.byKey(const Key('tower_place_title')), findsNothing);
    final placed = await savedRun(tester);
    // The save is what the rule writes for that face (towerPlaceSkill).
    expect(
      placed.skillPlaced,
      towerPlaceSkill(waiting, data, target).skillPlaced,
    );
    expect(placed.skillPlaced.last, startsWith('$die|$target|$skill|'));
    final rolled = fightFaces(placed);
    expect(
      rolled[target].skill,
      skill,
      reason: 'the fight rolls $skill on face ${target + 1}',
    );
    expect(
      [
        for (var i = 0; i < rolled.length; i++)
          if (rolled[i].skill == skill) i,
      ],
      [target],
      reason: 'the fight rolls $skill on that face only',
    );

    // The Dice tab: the disc of that face shows the skill, the old number
    // is gone, and no other disc took it.
    Future<void> expectTab(String when) async {
      await openDice(tester);
      final disc = discOf(target);
      expect(
        disc.names(skill),
        isTrue,
        reason:
            'the $calling placed $name ($skill) on face ${target + 1} '
            'of $die ($when): its disc in the Dice tab does not show it '
            '(the face was ${old.type} ${old.value}); the disc: $disc',
      );
      expect(
        disc.drawsNumber(old.type, old.value),
        isFalse,
        reason:
            'face ${target + 1} of $die carries $name ($when), its '
            'disc still draws the old ${old.type} ${old.value}: $disc',
      );
      expect(
        [
          for (var i = 0; i < rolled.length; i++)
            if (discOf(i).names(skill)) i,
        ],
        [target],
        reason: '$name is on face ${target + 1} only ($when)',
      );
      // Every face as the fight rolls it.
      expectDiscs(die, rolled, when);
      // The faces the placement left alone are drawn as before it.
      for (var i = 0; i < rolled.length; i++) {
        if (i == target || rolled[i] != before[i]) continue;
        expect(
          discOf(i).signature,
          discsBefore[i].signature,
          reason: 'face ${i + 1} of $die did not change ($when)',
        );
      }
    }

    await expectTab('after the placement');

    // Saved and read again through the real key: a new screen, the same die.
    expect(TowerRun.fromJson(placed.toJson()).toJson(), placed.toJson());
    await pumpFloor(tester);
    expect((await savedRun(tester)).skillPlaced, placed.skillPlaced);
    expect(find.byKey(const Key('tower_place_title')), findsNothing);
    await expectTab('after the save is read again');

    if (!twoDice) return;
    // A second die in the bag: the Tower keeps the placements by die
    // (TowerSkillPlacement.die) and sets a die's skills when it is the one in
    // play (towerRollDie, towerApplySkillPlacements). In the bag, its discs
    // show its own faces, never the skills set on the die in play.
    final other = start.ownedDice.keys.firstWhere((id) => id != die);
    final raw = start.ownedDice[other]!;
    final played = towerChooseDie(placed, data, other);
    final rolledOther = fightFaces(played);
    await tester.tap(find.byKey(Key('tower_die_$other')));
    await settle(tester, 4);
    for (var i = 0; i < raw.length; i++) {
      final own = {faceSkillId(raw[i], null), rolledOther[i].skill}
        ..remove(null);
      expect(
        discOf(i).skills.difference(own),
        isEmpty,
        reason:
            'face ${i + 1} of $other (in the bag) shows a skill of '
            'the die in play: ${discOf(i)}',
      );
    }
    expect(find.byKey(Key('tower_die_face_${raw.length}')), findsNothing);
    // Played ("Play this die"): its discs are what the fight rolls with it.
    await tester.tap(find.byKey(const Key('tower_die_play')));
    await settle(tester, 10);
    final saved = await savedRun(tester);
    expect(saved.dieChoice, other);
    expect(towerHeroOf(saved, data).diceId, other);
    await openDice(tester);
    expectDiscs(other, fightFaces(saved), 'played from the Dice tab');
    // And back on the first die: the placed skill is on its face again.
    await tester.tap(find.byKey(Key('tower_die_$die')));
    await settle(tester, 4);
    await tester.tap(find.byKey(const Key('tower_die_play')));
    await settle(tester, 10);
    final back = await savedRun(tester);
    expect(fightFaces(back)[target].skill, skill);
    await openDice(tester);
    expectDiscs(die, fightFaces(back), 'the first die played again');
  }

  testWidgets(
    'a mage (a second die in the bag) places a skill on a numbered face: '
    'the Dice tab shows it, as the fight rolls it, after a reload too',
    (tester) => guard(tester, 'mage', twoDice: true),
  );

  testWidgets(
    'a warrior places a skill on a numbered face: the Dice tab shows it, '
    'as the fight rolls it, after a reload too',
    (tester) => guard(tester, 'warrior'),
  );
}
