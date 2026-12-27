// The Tower's floor win and the guardian's plate (the user's yes of 26
// December): a win clears the die strip, the potions and the skills and shows
// the word in gold, the packet that opens next and the coins; a guardian (a
// warden that is not a giant) wears a gold word and an iron edge.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });

  Future<Scene> open(WidgetTester tester, Still still) async {
    await tester.runAsync(loadAppFonts);
    return openStill(
      tester,
      still,
      AppLanguage.en,
      '',
      size: const Size(384, 832),
      bars: (24.0, 48.0),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets(
    'a Tower win: the word, the packet and the coins; nothing to roll',
    (tester) async {
      final s = await open(
        tester,
        Still(
          'win',
          (_) async {},
          floor: 3,
          faces: [attack('None', 9)],
          foes: [('slum_thug', foe('slum_thug', health: 4))],
          winLoot: (
            packets: [
              'assets/visuals/tower_packets/packet_gear_closed.png',
              'assets/visuals/tower_packets/packet_supplies_closed.png',
              'assets/visuals/tower_packets/packet_purse_closed.png',
            ],
            coins: 7,
          ),
        ),
      );
      expect(find.byKey(const Key('simple_strip')), findsOneWidget);
      for (var i = 0; i < 8 && s.won == null; i++) {
        await s.round();
      }
      for (var i = 0; i < 6; i++) {
        await s.tick();
      }
      expect(find.byKey(const Key('simple_victory_word')), findsOneWidget);
      // As many sealed packets as the next page offers, side by side.
      for (final i in [0, 1, 2]) {
        expect(find.byKey(Key('simple_win_packet_$i')), findsOneWidget);
      }
      expect(find.byKey(const Key('simple_win_packet_3')), findsNothing);
      expect(find.byKey(const Key('simple_win_coins')), findsOneWidget);
      expect(find.text('+7'), findsOneWidget);
      expect(
        find.byKey(const Key('simple_strip')),
        findsNothing,
        reason: 'no die, no Roll button, no skills on a win',
      );
      expect(find.byKey(const Key('simple_potion')), findsNothing);
      expect(
        find.byKey(const Key('simple_hero')),
        findsOneWidget,
        reason: 'the hero stays',
      );
      // It stays about 1.2 s at the Normal speed, then the page leaves by
      // itself (a tap leaves at once).
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.byKey(const Key('simple_victory_word')),
        findsOneWidget,
        reason: 'still there well inside the 1.2 s',
      );
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(
        find.byKey(const Key('simple_victory_word')),
        findsNothing,
        reason: 'gone after its time',
      );
      await close(tester);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  testWidgets('a win outside the Tower keeps its word alone', (tester) async {
    final s = await open(
      tester,
      Still(
        'win',
        (_) async {},
        floor: 3,
        faces: [attack('None', 9)],
        foes: [('slum_thug', foe('slum_thug', health: 4))],
      ),
    );
    for (var i = 0; i < 8 && s.won == null; i++) {
      await s.round();
    }
    for (var i = 0; i < 6; i++) {
      await s.tick();
    }
    expect(find.byKey(const Key('simple_victory_word')), findsOneWidget);
    expect(find.byKey(const Key('simple_win_packet_0')), findsNothing);
    expect(find.byKey(const Key('simple_strip')), findsOneWidget);
    await close(tester);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('a guardian felled: no foe and no plate stand behind the win', (
    tester,
  ) async {
    final s = await open(
      tester,
      Still(
        'guardian-win',
        (_) async {},
        floor: 5,
        faces: [attack('None', 9)],
        foes: [('brine_jack', foe('brine_jack', health: 4))],
        winLoot: (
          packets: ['assets/visuals/tower_packets/packet_gear_closed.png'],
          coins: 4,
        ),
      ),
    );
    for (var i = 0; i < 8 && s.won == null; i++) {
      await s.round();
    }
    for (var i = 0; i < 8; i++) {
      await s.tick();
    }
    expect(find.byKey(const Key('simple_victory_word')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == 'FightFoePlate',
      ),
      findsNothing,
      reason: 'the felled guardian\'s plate is gone',
    );
    // The foe's figure fades out: nothing of it shows.
    final figure = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('simple_foe_'),
    );
    for (final e in figure.evaluate()) {
      final fade = find.ancestor(
        of: find.byWidget(e.widget),
        matching: find.byType(AnimatedOpacity),
      );
      expect(
        tester.widget<AnimatedOpacity>(fade.first).opacity,
        0,
        reason: 'the foe is gone behind the word',
      );
    }
    // Word, packet and coins on one axis (the page's middle).
    final middle = tester
        .getCenter(find.byKey(const Key('simple_victory_word')))
        .dx;
    expect(
      tester.getCenter(find.byKey(const Key('simple_win_packet_0'))).dx,
      closeTo(middle, 1),
    );
    expect(
      tester.getCenter(find.byKey(const Key('simple_win_coins'))).dx,
      closeTo(middle, 1),
    );
    await close(tester);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('a guardian with a companion: one gold word, plates apart', (
    tester,
  ) async {
    await open(
      tester,
      Still(
        'guardian-pair',
        (_) async {},
        floor: 5,
        faces: [attack('None', 2)],
        foes: [
          ('brine_jack', foe('brine_jack', health: 96)),
          ('slum_thug', foe('slum_thug', health: 30)),
        ],
      ),
    );
    final plates = find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == 'FightFoePlate',
    );
    expect(plates, findsNWidgets(2));
    final words = find.byWidgetPredicate(
      (w) => w is RichText && w.text.toPlainText().contains('GUARDIAN'),
    );
    expect(words, findsOneWidget, reason: 'only the guardian wears the word');
    final a = tester.getRect(plates.at(0)), b = tester.getRect(plates.at(1));
    expect(a.overlaps(b), isFalse, reason: 'the plates do not touch: $a $b');
    await close(tester);
  }, timeout: const Timeout(Duration(minutes: 2)));

  for (final (floor, guardian) in [(5, true), (4, false)]) {
    testWidgets(
      'floor $floor: ${guardian ? 'a guardian' : 'an ordinary foe'}\'s plate',
      (tester) async {
        await open(
          tester,
          Still(
            'plate',
            (_) async {},
            floor: floor,
            faces: [attack('None', 2)],
            foes: [('brine_jack', foe('brine_jack', health: 96))],
          ),
        );
        final plate = find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == 'FightFoePlate',
        );
        expect(plate, findsOneWidget);
        final word = find.descendant(
          of: plate,
          matching: find.byWidgetPredicate(
            (w) => w is RichText && w.text.toPlainText().contains('GUARDIAN'),
          ),
        );
        expect(word, guardian ? findsOneWidget : findsNothing);
        await close(tester);
      },
      timeout: const Timeout(Duration(minutes: 2)),
    );
  }
}
