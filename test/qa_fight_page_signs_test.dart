// QA guard (the new fight page's release, 24 December 2026): eight things the
// old page of the Tower told and the new one did not, found by playing the old
// page's tests on it. On the page of an ordinary fight and on the giants':
// the splash on the other foes, KO on a blow that fells, a hero's sheet that
// speaks of this page, a Hex or a Silence that waits, the Tide, the log, the
// win button of the edit mode, and a first climb's lighter page.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/fight_length.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';

import 'support/any_sheet.dart';
import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

const _en = AppLanguage.en;
const _sturdy = {'maxHealth': 400, 'currentHealth': 400};

/// The two pages: an ordinary foe's, and a giant's.
const _pages = {'an ordinary fight': 'street_bandit', 'a giant': _giant};
const _giant = 'claimant_morrow';

/// Every foe's guile far over what a hero reads.
final _unread = jsonEncode({
  for (final MapEntry(:key, :value) in gameData('enemies').entries)
    key: {...value as Map<String, dynamic>, 'guile': 60},
});

Map<String, dynamic> _plain(
  String id, {
  int health = 900,
  String? move,
  Map<String, dynamic> also = const {},
}) =>
    foe(
      id,
      health: health,
      move: move,
      also: {
        'weakTo': <String>[],
        'resists': <String>[],
        'damage': 1,
        'phases': <dynamic>[],
        ...also,
      },
    );

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() => simpleFightPage = was);

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  Future<Scene> open(
    WidgetTester tester,
    String id, {
    List<Map<String, dynamic>>? faces,
    Map<String, dynamic>? record,
    String calling = 'warrior',
  }) =>
      openStill(
        tester,
        Still(
          'signs',
          (_) async {},
          calling: calling,
          faces: faces ?? [guard],
          floor: id == _giant ? 20 : 3,
          foes: [(id, record ?? _plain(id))],
          session: _sturdy,
        ),
        _en,
        '',
      );

  /// Something on the page says [key]'s words: a text, a tooltip, a label.
  bool says(Scene scene, String key) {
    final words = trFor(_en, key).split('{').first.trim();
    return scene.page.said().any((t) => t.contains(words));
  }

  testWidgets('a Cleave: every foe\'s plate says what it takes', (
    tester,
  ) async {
    final scene = await openStill(
      tester,
      Still(
        'splash',
        (_) async {},
        faces: [
          {
            ...attack('None', 9),
            'keywords': ['Cleave'],
          },
        ],
        foes: [
          for (final id in ['street_bandit', 'white_soldier', 'demon_imp'])
            (id, _plain(id)),
        ],
        session: _sturdy,
      ),
      _en,
      '',
    );
    await scene.roll();
    List<FightFoePlate> plates() => [
          for (var i = 0; i < 3; i++)
            tester.widget<FightFoePlate>(
              keyed((k) => k == 'enemy_slot_enemy_$i').first,
            ),
        ];
    final said = [for (final p in plates()) p.preview];
    final before = [for (final p in plates()) p.hp];
    await scene.confirm();
    await scene.until(() => scene.page.canRoll);
    final after = [for (final p in plates()) p.hp];
    expect([for (var i = 0; i < 3; i++) before[i] - after[i]], said);
    expect(said, everyElement(greaterThan(0)));
    await close(tester);
  });

  for (final MapEntry(key: page, value: id) in _pages.entries) {
    testWidgets('$page: KO on a blow that fells, and on no other', (
      tester,
    ) async {
      for (final (health, falls) in [(3, true), (900, false)]) {
        final scene = await open(
          tester,
          id,
          faces: [attack('None', 9)],
          record: _plain(id, health: health),
        );
        await scene.roll();
        final word =
            tester.widget<Text>(keyed((k) => k == 'simple_strike_word')).data!;
        final ko = trFor(_en, 'preview_lethal_label');
        expect(word.endsWith(' $ko'), falls, reason: '"$word", $health left');
        await scene.confirm();
        await scene.until(() => scene.won != null || scene.page.canRoll);
        expect(scene.won, falls ? isTrue : isNull);
        await close(tester);
      }
    });

    testWidgets('$page: KO on a full Fury\'s blow too', (tester) async {
      // Five Fury fill the bar: the blow after is HEAVY.
      final scene = await open(
        tester,
        id,
        faces: [attack('None', 2)],
        record: _plain(id, health: 60),
      );
      var heavy = '';
      for (var i = 0; i < 12 && scene.won == null; i++) {
        await scene.roll();
        final word =
            tester.widget<Text>(keyed((k) => k == 'simple_strike_word')).data!;
        final left = int.parse(
          scene.now['foes']!.split(' ').last.split('/').first,
        );
        final blow = int.parse(RegExp(r'\d+').firstMatch(word)![0]!);
        if (blow >= left) {
          expect(
            word,
            contains(trFor(_en, 'preview_lethal_label')),
            reason: '"$word" with $left left',
          );
          if (word.startsWith(trFor(_en, 'fury_heavy'))) heavy = word;
        }
        await scene.confirm();
        await scene.until(() => scene.won != null || scene.page.canRoll);
      }
      expect(scene.won, isTrue);
      expect(heavy, isNotEmpty, reason: 'the last blow was no HEAVY one');
      await close(tester);
    });

    testWidgets(
        '$page: the hero\'s sheet speaks of this page, and opens '
        'the log', (tester) async {
      final scene = await open(tester, id);
      await scene.round();
      await tester.tap(keyed((k) => k.startsWith('party_slot_')).first);
      await scene.tick(12);
      expect(anySheet, findsOneWidget);
      for (final old in [
        'momentum_tip',
        'mark_top_row',
        'mark_aim_brackets',
        'round_tip',
      ]) {
        expect(says(scene, old), isFalse, reason: 'today\'s page: $old');
      }
      final log = find.descendant(
        of: anySheet,
        matching: find.textContaining(trFor(_en, 'battle_log_title')),
      );
      expect(log, findsOneWidget, reason: 'no way to the log');
      await tester.ensureVisible(log);
      await scene.tick(4);
      await tester.tap(log);
      await scene.tick(16);
      final foe = _plain(id);
      final name = '${foe['towerName'] ?? foe['enemyName']}';
      expect(
        find.descendant(of: anySheet, matching: find.textContaining(name)),
        findsWidgets,
        reason: 'the log tells what $name did',
      );
      await close(tester);
    });

    for (final (what, move, sign) in [
      ('a Hex', 'hex_of_ill_luck', 'tamper_hex'),
      ('a Silence', 'edict_of_silence', 'tamper_silence'),
    ]) {
      testWidgets(
        '$page: $what waits for the next throw, and the page says so',
        (tester) async {
          final scene = await open(tester, id, record: _plain(id, move: move));
          expect(says(scene, sign), isFalse, reason: 'nothing is laid yet');
          await scene.round();
          expect(says(scene, sign), isTrue);
          await close(tester);
        },
      );
    }

    testWidgets('$page: the Tide is announced, then told', (tester) async {
      final scene = await open(tester, id);
      final seen = <int, String>{};
      for (var i = 0; i < tideStartRound + 1; i++) {
        final round = int.parse(scene.now['round']!);
        seen[round] = says(scene, 'tide_soon_mark')
            ? 'soon'
            : says(scene, 'tide_mark')
                ? 'up'
                : '';
        await scene.round();
      }
      for (final MapEntry(key: round, value: said) in seen.entries) {
        expect(
          said,
          round >= tideStartRound
              ? 'up'
              : tideStartRound - round <= 3
                  ? 'soon'
                  : '',
          reason: 'round $round of $seen',
        );
      }
      await close(tester);
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  testWidgets('no KO on a foe the splash may leave standing', (tester) async {
    // The second resists Light, which nobody knows yet.
    var doubts = 0;
    for (final health in [8, 11, 14, 17]) {
      final scene = await openStill(
        tester,
        Still(
          'splash',
          (_) async {},
          faces: [
            {
              ...attack('Light', 30),
              'keywords': ['Cleave'],
            },
          ],
          foes: [
            ('street_bandit', _plain('street_bandit')),
            (
              'white_soldier',
              _plain(
                'white_soldier',
                health: health,
                also: {
                  'resists': ['Light'],
                },
              ),
            ),
          ],
          session: _sturdy,
        ),
        _en,
        '',
      );
      await scene.roll();
      FightFoePlate plate() => tester.widget<FightFoePlate>(
            keyed((k) => k == 'enemy_slot_enemy_1').first,
          );
      final (ko, hp, said) = (plate().ko, plate().hp, plate().preview);
      await scene.confirm();
      await scene.until(() => scene.won != null || scene.page.canRoll);
      final falls = scene.now['foes']!.split(', ').last.contains(' 0/');
      if (ko) expect(falls, isTrue, reason: 'KO promised, and it stands');
      await close(tester);
      if (!falls) expect(said, lessThan(hp), reason: 'told as fallen');
      if (!falls) doubts++;
    }
    expect(doubts, greaterThan(0), reason: 'no case where it stood');
  });

  testWidgets('a foe that may resist the blow still strikes in the forecast', (
    tester,
  ) async {
    // The blow would fell it, or half of it would not: nobody knows yet that
    // it resists Light.
    final scene = await open(
      tester,
      'street_bandit',
      faces: [attack('Light', 9)],
      record: _plain(
        'street_bandit',
        health: 7,
        also: {
          'resists': ['Light'],
          'damage': 7,
        },
      ),
    );
    await scene.roll();
    expect(
      int.parse(scene.now['strike']!.split(' ').first),
      greaterThanOrEqualTo(
        tester.widget<FightFoePlate>(find.byType(FightFoePlate)).hp,
      ),
      reason: 'the blow would fell it',
    );
    int health() => int.parse(scene.now['hero']!.split('/').first);
    final before = health();
    final foretold =
        tester.widget<FightHeroPlate>(find.byType(FightHeroPlate)).incoming;
    await scene.confirm();
    await scene.until(() => scene.won != null || scene.page.canRoll);
    expect(scene.won, isNull, reason: 'it resisted: the case meant');
    expect(foretold, before - health(), reason: 'foretold, and lost');
    await close(tester);
  });

  testWidgets('a first climb: no weather before its time, no "?" on a foe', (
    tester,
  ) async {
    towerDiscoveryOn = true;
    addTearDown(() => towerDiscoveryOn = false);
    var signs = 0;
    for (final veteran in [false, true]) {
      final rig = Rig152(tester, '', _en);
      await rig.boot(
        {
          // A climb whose first floor is in fog: there only is a move hidden
          // (2.10.518: the Tower tells the others).
          ...runPrefs152(climb152(9, events: 0).copyWith(floor: 1)),
          'tower_discovery_v1': veteran
              ? '{"unlocked":["stats","gear","dice","gold","marks","weather",'
                  '"kept","fast","odds","flag"]}'
              : '{"unlocked":["stats","gear","dice","gold","flag"]}',
          'tower_inventory_hint_seen': true,
          'fight_face_tip_seen': true,
          // Nobody's eye pierces the fog.
          'gamedb_enemies': _unread,
        },
        size: const Size(384, 832),
        fightSeed: 3,
      );
      await rig.openTower();
      await rig.tapKey('tower_fight', rounds: 14);
      await rig.settle(80);
      final plates = find.byType(FightFoePlate);
      expect(plates, findsWidgets);
      final unread = find
          .descendant(of: plates, matching: find.byIcon(Icons.help_outline))
          .evaluate()
          .isNotEmpty;
      final who = veteran ? 'a veteran' : 'a first climb';
      expect(unread, veteran, reason: '$who: the foe\'s unread blow');
      expect(rig.has('simple_sky_tag'), veteran, reason: '$who: the weather');
      if (veteran) signs++;
      await close(tester);
    }
    expect(signs, 1);
  });
}
