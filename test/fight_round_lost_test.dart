// A round lost to a stun is told (#1842): a lone hero stunned or frozen has
// no die to roll, and the foes strike again. The Tower's fight page and the
// giant's say why in the die's place, for the whole of that round, and never
// while the hero can play. A player saw the round go from 1 to 4 and their
// health fall "without a move of mine".
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'package:narrative_data_app/widgets/effect_word.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final line = find.byKey(const Key('fight_round_lost'));

  /// Plays floor [floor] against foes that know only [skill], until the
  /// hero's round is lost; the words shown then.
  Future<String> lostRound(WidgetTester tester,
      {required int floor,
      required String skill,
      String lang = 'en',
      int rules = 17,
      Future<void> Function()? then}) async {
    rootBundle.clear();
    InkSprites.reset();
    await tester.runAsync(loadAppFonts);
    mockTts();
    final foes =
        jsonDecode(File('assets/gamedata/enemies.json').readAsStringSync())
            as Map<String, dynamic>;
    final run = towerStart(
            seed: 9,
            raceId: 'human',
            professionId: 'warrior',
            data: towerDataFromAssets(),
            events: 0,
            rules: rules)
        // The foes play their move lists, not their own dice.
        .copyWith(floor: floor, foeRealDice: false);
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
      'tower_auto_first_roll': false,
      'app_language': lang,
      'gamedb_enemies': jsonEncode({
        for (final e in foes.entries)
          e.key: {
            ...(e.value as Map<String, dynamic>),
            'maxHealth': 400,
            'damage': 1,
            'skillMoves': [
              {
                'skillID': skill,
                'condition': 'Chance',
                'requiredElement': 'None',
                'chance': 100,
                'healthThreshold': 0,
                'priority': 1,
              },
            ],
          },
      }),
    });
    usePhone(tester, const Size(360, 640));
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await settleRounds(tester, rounds: 12, realMs: 40);
    Future<bool> tap(Finder f) async {
      if (f.evaluate().isEmpty) return false;
      await tester.ensureVisible(f.first);
      await tester.pump();
      await tester.tap(f.first, warnIfMissed: false);
      await settleRounds(tester, rounds: 4, realMs: 40);
      return true;
    }

    await tap(find.byKey(const Key('menu_tower')));
    await tap(find.byKey(const Key('tower_continue')));
    final fight = find.byWidgetPredicate((w) => switch (w.key) {
          ValueKey<String>(:final value) => value == 'tower_fight' ||
              (value.startsWith('tower_fight_') &&
                  !value.startsWith('tower_fight_faces_')),
          _ => false,
        });
    final zone = find.byKey(const Key('colossus_dice_zone'));
    for (var i = 0; i < 20 && zone.evaluate().isEmpty; i++) {
      await tap(fight);
      await tap(find.byKey(const Key('fight_enter_battle')));
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(zone, findsOneWidget, reason: 'the fight is open');
    for (var i = 0; i < 400 && line.evaluate().isEmpty; i++) {
      for (final k in ['colossus_roll', 'colossus_keep']) {
        final f = find.byKey(Key(k));
        if (f.evaluate().isNotEmpty) {
          await tester.tap(f.first, warnIfMissed: false);
        }
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(line, findsOneWidget, reason: 'the lost round is told');
    // Nothing to roll, and the words stay while the foes strike.
    expect(zone, findsNothing);
    // The line says it: no small word on the hero's chest besides.
    final said = tester.widget<EffectWords>(find.byType(EffectWords));
    expect(said.controller.active, 0);
    final words = tester.widget<Text>(line).data!;
    final box = tester.getRect(line);
    expect(box.left, greaterThanOrEqualTo(0));
    expect(box.right, lessThanOrEqualTo(360));
    await tester.pump(const Duration(milliseconds: 800));
    expect(line, findsOneWidget);
    await then?.call();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    return words;
  }

  testWidgets('a stunned hero alone: the round lost is told', (tester) async {
    expect(await lostRound(tester, floor: 4, skill: 'disorienting_pulse'),
        'Stunned! You lose this round.');
  });

  testWidgets('frozen, in French', (tester) async {
    expect(await lostRound(tester, floor: 4, skill: 'frigid_grip', lang: 'fr'),
        'Gel\u00a0! Vous perdez cette manche.');
  });

  testWidgets('on a giant\'s page too', (tester) async {
    expect(await lostRound(tester, floor: 15, skill: 'disorienting_pulse'),
        'Stunned! You lose this round.');
  });

  // Rules 34, the stun rule (tower_stun_rule.dart): foes that stun at every
  // turn never take two rounds in a row.
  for (final (rules, plays) in const [(34, true), (33, false)]) {
    testWidgets('rules $rules: the round after a lost one, played: $plays',
        (tester) async {
      final zone = find.byKey(const Key('colossus_dice_zone'));
      await lostRound(tester,
          floor: 4, skill: 'disorienting_pulse', rules: rules, then: () async {
        for (var i = 0; i < 60 && zone.evaluate().isEmpty; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(zone, plays ? findsOneWidget : findsNothing);
        expect(line, plays ? findsNothing : findsOneWidget);
        if (plays) {
          // The word over the hero says why.
          final words = tester.widget<EffectWords>(find.byType(EffectWords));
          expect(words.controller.active, 1);
        }
      });
    });
  }

  testWidgets('the health on the foe\'s plate is the raised one',
      (tester) async {
    final shown = <int, int>{};
    for (final rules in [33, 34]) {
      await lostRound(tester,
          floor: 7, skill: 'disorienting_pulse', rules: rules, then: () async {
        shown[rules] = tester
            .widgetList<Text>(find.textContaining(RegExp(r'^\d+/\d{3,}$')))
            .map((t) => int.parse(t.data!.split('/').last))
            .first;
      });
    }
    expect(shown[34], (shown[33]! * 1.02).round());
  });
}
