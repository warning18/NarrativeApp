// #1920, #1827 (re-pinned with the plates' numbers, UX-2): a foe's plate tells its
// blow, the raw number, which never moves while the hero's die changes; the
// health the hero loses to it is told on the hero's own plate and is what
// lands. Rounds 1 to 14 (the Tide grows from the eighth), the five
// callings, an ordinary foe and a giant, under the Tower's weather, with the
// armour meter and dice that strike and guard:
// - "HEAVY next turn" tells the number the blow lands for a round later;
// - "HEAVY this turn" and an ordinary blow that is read tell what they take;
// - the hero's plate shows that same loss, on an unread foe too;
// - an unread ordinary blow stays "?", with nothing on the hero's plate.
// #1924: with two foes winding up, the second one's number a turn ahead counts
// the armour the first uses up; the hero's plate counts the poison and the
// burn that tick before the next roll.
// #1918: a strike whose element may still be resisted tells the sure loss, "?".
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/enemy_affix.dart';
import 'package:narrative_data_app/combat/fight_events.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show towerMovesAlwaysToldOverride;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart'
    show FightHeroPlate;
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

const _armour = {
  'equippedItemIds': ['armor_leather', 'shield_t6'],
  'ownedItemIds': ['armor_leather', 'shield_t6'],
};

List<String> _texts(Finder of) => [
      if (of.evaluate().isNotEmpty)
        for (final e in find
            .descendant(
              of: of.first,
              matching: find.byType(Text),
              matchRoot: true,
            )
            .evaluate())
          (e.widget as Text).data ??
              (e.widget as Text).textSpan?.toPlainText() ??
              '',
    ];

/// What foe [i]'s plate says of its next blow; null for no number. A heavy
/// blow wears a count (1 = next round) or, landing this round, a red box.
({int? n, bool now, bool next}) _told(int i) {
  final plate = keyed((k) => k == 'enemy_slot_enemy_$i');
  final tile = find.descendant(
    of: plate,
    matching: keyed((k) => k == 'fight_plate_next'),
  );
  return (
    n: int.tryParse(
      _texts(tile).firstWhere(
        (t) => RegExp(r'^\d+$').hasMatch(t.trim()),
        orElse: () => '',
      ),
    ),
    now: find
        .descendant(
          of: plate,
          matching: keyed((k) => k == 'fight_plate_heavy_now'),
        )
        .evaluate()
        .isNotEmpty,
    next: find
        .descendant(
          of: plate,
          matching: keyed((k) => k == 'fight_plate_heavy_turns'),
        )
        .evaluate()
        .isNotEmpty,
  );
}

/// The loss on the hero's plate ("−17"); 0 when it shows none.
int _heroLoss() => int.parse(
      (_texts(
                find.descendant(
                  of: keyed((k) => k == 'party_slot_player'),
                  matching: keyed((k) => k == 'fight_plate_loss'),
                ),
              ).firstOrNull ??
              '0')
          .replaceAll('\u2212', ''),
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

  /// Plays 14 rounds of [still] and says where a number told is not the
  /// number dealt; [exact] counts the blows that were told and landed so.
  Future<({List<String> wrong, int exact, int heavy, int raised, int ahead})>
      play(
    WidgetTester tester,
    Still still, {
    bool allWindUp = false,
    bool equal = false,
  }) async {
    final scene = await openStill(
      tester,
      still,
      AppLanguage.en,
      '',
      size: const Size(384, 832),
      bars: (41, 48),
    );
    Future<void> until(bool Function() done) async {
      for (var i = 0; i < 400 && !done() && scene.won == null; i++) {
        await scene.page.hurry();
        await tester.pump(const Duration(milliseconds: 200));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      expect(
        done() || scene.won != null,
        isTrue,
        reason: 'the fight went on: ${scene.now} ${scene.page.said()}',
      );
    }

    final wrong = <String>[];
    var exact = 0, heavy = 0, raised = 0, ahead = 0;
    final promised = <int, int>{};
    for (var round = 1; round <= 14; round++) {
      await until(() => scene.page.canRoll);
      // The button may stand there a frame before it takes a press.
      for (var i = 0; i < 20 && scene.page.canRoll; i++) {
        await scene.page.roll();
        await tester.pump(const Duration(milliseconds: 200));
      }
      await until(() => scene.page.canConfirm);
      await tester.pump(const Duration(milliseconds: 200));
      final foes = [for (var i = 0; i < still.foes.length; i++) _told(i)];
      final loss = _heroLoss();
      final guarded = (scene.now['dice'] ?? '').contains('Guard');
      // A foe the strike surely fells ("KO") will not strike: no loss.
      final felled = keyed((k) => k == 'fight_plate_ko').evaluate().isNotEmpty;
      scene.hits.clear();
      final said =
          '${scene.now} ${_texts(keyed((k) => k == 'party_slot_player'))}';
      await scene.page.confirm();
      await until(() => scene.page.canRoll);
      if (scene.won != null) break;
      // What the hero's plate told is what landed (a dodge is luck, a
      // warrior's Perception may block half: neither is counted).
      final blows =
          scene.hits.where((h) => h.kind == FightHitKind.foeMove).toList();
      final dodged = blows.any((h) => h.dodged);
      final landed = blows.fold<int>(0, (a, h) => a + h.amount);
      if (!felled && !dodged) {
        if (loss == landed) {
          if (blows.isNotEmpty) exact++;
          if (loss > 0) raised++;
        } else if (!(still.calling == 'warrior' && landed == loss ~/ 2)) {
          wrong.add(
            'round $round: the hero\'s plate said $loss, it took '
            '$landed $said ${scene.now}',
          );
        }
      }
      for (final (i, f) in foes.indexed) {
        final hit = scene.hits
            .where(
              (h) =>
                  h.kind == FightHitKind.foeMove && h.source?.id == 'enemy_$i',
            )
            .firstOrNull;
        if (f.now) {
          heavy++;
          // Told a turn ahead: the same number, unless the die on the table
          // now changes it (a guard raised, or a rogue's Edge: its Low Blow).
          final before = promised.remove(i);
          if (before != null) ahead++;
          if (before != null &&
              !guarded &&
              (foes.length == 1 || allWindUp) &&
              f.n != before &&
              !(still.calling == 'rogue' && f.n! < before)) {
            wrong.add(
              'round $round: told $before for the next turn, '
              'then ${f.n}',
            );
          }
        }
        if (f.next && f.n == null) wrong.add('round $round: no number told');
        if (f.next && f.n != null) promised[i] = f.n!;
        if (hit == null || f.next || (hit.dodged)) continue;
        if (f.n == null) {
          if (still.read > 0) wrong.add('round $round: a read blow untold');
          continue;
        }
        // The blow told is the raw one: what lands is never more.
        if (hit.amount > f.n! || (equal && !guarded && hit.amount != f.n!)) {
          wrong.add(
            'round $round: told ${f.n}, it took ${hit.amount} '
            '$said ${scene.now}',
          );
        }
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    return (
      wrong: wrong,
      exact: exact,
      heavy: heavy,
      raised: raised,
      ahead: ahead,
    );
  }

  const hero = {'maxHealth': 3000, 'currentHealth': 3000, ..._armour};
  final faces = [attack('None', 1), attack('None', 1), guard];
  const skies = [WeatherKind.dust, WeatherKind.fog, WeatherKind.snow];

  for (final (i, calling) in [
    'warrior',
    'mage',
    'rogue',
    'cleric',
    'ranger',
  ].indexed) {
    for (final giant in [false, true]) {
      testWidgets(
        '$calling, ${giant ? 'a giant' : 'an ordinary foe'}: told, dealt',
        (tester) async {
          final id = giant ? 'claimant_morrow' : 'street_bandit';
          final r = await play(
            tester,
            Still(
              'told',
              (_) async {},
              calling: calling,
              floor: giant ? 20 : 12,
              armourMeter: true,
              sky: skies[(i + (giant ? 1 : 0)) % 3],
              skyPairs: true,
              // Unread, or read: the wind-up is told a turn ahead on both.
              read: i.isEven == giant ? 20 : 0,
              faces: faces,
              foes: [
                (
                  id,
                  foe(
                    id,
                    health: 4000,
                    move: 'heavy_windup',
                    also: {if (!giant) 'damage': 7},
                  ),
                ),
              ],
              session: hero,
            ),
          );
          expect(r.wrong, isEmpty, reason: r.wrong.join('\n'));
          expect(r.heavy, greaterThan(5), reason: 'heavy blows told');
          expect(r.exact, greaterThan(3), reason: 'blows told and landed');
          expect(r.ahead, greaterThan(4), reason: 'told a turn ahead');
          expect(r.raised, greaterThan(1), reason: 'not all stopped by armour');
        },
        timeout: const Timeout(Duration(minutes: 3)),
      );
    }
  }

  testWidgets(
    'a hero with no armour: a plain blow told is the blow that lands',
    (tester) async {
      final r = await play(
        tester,
        Still(
          'bare',
          (_) async {},
          calling: 'mage',
          floor: 12,
          sky: WeatherKind.dust,
          skyPairs: true,
          read: 20,
          faces: faces,
          foes: [
            (
              'street_bandit',
              foe('street_bandit', health: 4000, also: const {'damage': 9}),
            ),
          ],
          session: const {'maxHealth': 3000, 'currentHealth': 3000},
        ),
        equal: true,
      );
      expect(r.wrong, isEmpty, reason: r.wrong.join('\n'));
      expect(r.exact, greaterThan(3), reason: 'blows told and landed');
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  testWidgets('two read foes, plain blows: their numbers add up to the loss', (
    tester,
  ) async {
    final r = await play(
      tester,
      Still(
        'pair',
        (_) async {},
        floor: 12,
        armourMeter: true,
        sky: WeatherKind.dust,
        skyPairs: true,
        faces: faces,
        affixes: const [EnemyAffix.packLeader],
        foes: [
          (
            'street_bandit',
            foe('street_bandit', health: 4000, also: const {'damage': 9}),
          ),
          (
            'claimant_morrow',
            foe(
              'street_bandit',
              health: 4000,
              move: 'heavy_windup',
              also: const {'damage': 7},
            ),
          ),
        ],
        session: hero,
      ),
    );
    expect(r.wrong, isEmpty, reason: r.wrong.join('\n'));
    expect(r.exact, greaterThan(8));
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('two foes winding up: the second one\'s number a turn ahead', (
    tester,
  ) async {
    final r = await play(
      tester,
      Still(
        'pair_windup',
        (_) async {},
        floor: 12,
        armourMeter: true,
        faces: faces,
        foes: [
          for (final (id, damage) in [
            ('street_bandit', 4),
            ('claimant_morrow', 6),
          ])
            (
              id,
              foe(
                'street_bandit',
                health: 4000,
                move: 'heavy_windup',
                also: {'damage': damage},
              ),
            ),
        ],
        session: hero,
      ),
      allWindUp: true,
    );
    expect(r.wrong, isEmpty, reason: r.wrong.join('\n'));
    expect(r.ahead, greaterThan(8));
  }, timeout: const Timeout(Duration(minutes: 3)));

  // The health the hero has at the next roll is the one his plate foretold.
  for (final (what, affixes, move) in [
    ('a Venomous foe', const [EnemyAffix.venomous], null),
    ('a foe whose blow burns', const <EnemyAffix>[], 'fireball'),
  ]) {
    testWidgets('$what: the hero\'s plate counts the tick', (tester) async {
      final scene = await openStill(
        tester,
        Still(
          'tick',
          (_) async {},
          calling: 'mage',
          floor: 12,
          faces: [attack('None', 1)],
          affixes: affixes,
          foes: [
            (
              'street_bandit',
              foe(
                'street_bandit',
                health: 4000,
                move: move,
                also: const {'damage': 9},
              ),
            ),
          ],
          session: hero,
        ),
        AppLanguage.en,
        '',
        size: const Size(384, 832),
      );
      FightHeroPlate plate() =>
          tester.widget<FightHeroPlate>(find.byType(FightHeroPlate));
      var ticked = 0;
      for (var round = 0; round < 8; round++) {
        await scene.roll();
        final hp = plate().hp, told = plate().incoming;
        final carries = plate().statuses.isNotEmpty;
        scene.hits.clear();
        await scene.confirm();
        await scene.until(() => scene.page.canRoll);
        await scene.tick(20);
        if (scene.hits.any((h) => h.kind == FightHitKind.foeMove && h.dodged)) {
          continue;
        }
        expect(hp - plate().hp, told, reason: 'round $round');
        if (told > 0 && carries) ticked++;
      }
      expect(ticked, greaterThan(3), reason: 'the tick was seen');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  testWidgets(
    'a Frenzied foe: the strike on the table that enrages it counts',
    (tester) async {
      final r = await play(
        tester,
        Still(
          'frenzy',
          (_) async {},
          floor: 12,
          armourMeter: true,
          sky: WeatherKind.snow,
          skyPairs: true,
          faces: [attack('None', 210)],
          affixes: const [EnemyAffix.frenzied],
          foes: [
            (
              'street_bandit',
              foe('street_bandit', health: 4000, also: const {'damage': 9}),
            ),
          ],
          session: hero,
        ),
      );
      expect(r.wrong, isEmpty, reason: r.wrong.join('\n'));
      expect(r.exact, greaterThan(6));
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  testWidgets(
    'a wind-up on a foe not read at all: "HEAVY next turn", its number',
    (tester) async {
      final still = Still(
        'unread_windup',
        (_) async {},
        floor: 34,
        read: 0,
        faces: faces,
        foes: [
          (
            'inquisition_warden',
            foe(
              'inquisition_warden',
              health: 4000,
              move: 'heavy_windup',
              also: const {'guile': 99},
            ),
          ),
        ],
        session: hero,
      );
      final scene = await openStill(
        tester,
        still,
        AppLanguage.en,
        '',
        size: const Size(384, 832),
      );
      await scene.roll();
      final told = _told(0);
      expect(told.next, isTrue);
      expect(told.n, greaterThan(0));
      expect(_heroLoss(), 0, reason: 'nothing lands this turn');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    },
  );

  // The user's floor-2 Street Bandit (26 December): a hero of Perception 2
  // with the early floors' read (+5) reads a guile-0 foe at the category
  // tier. In the Tower an attack read so tells how much, before the roll, on
  // the foe's plate and as the lost part of the hero's bar, armour and block
  // counted: one foe, then three.
  for (final count in [1, 3]) {
    testWidgets(
      'floor 2, read at the category tier: $count foe(s) tell how much',
      (tester) async {
        Still still() => Still(
              'category',
              (_) async {},
              floor: 2,
              read: 5,
              armourMeter: true,
              faces: faces,
              foes: [
                for (var i = 0; i < count; i++)
                  (
                    'street_bandit',
                    foe('street_bandit',
                        health: 4000, also: const {'damage': 9}),
                  ),
              ],
              session: const {...hero, 'perception': 2},
            );
        // Before the first roll: a number on every plate.
        final scene = await openStill(
          tester,
          still(),
          AppLanguage.en,
          '',
          size: const Size(384, 832),
          bars: (41, 48),
        );
        for (var i = 0; i < count; i++) {
          expect(_told(i).n, isNotNull, reason: 'foe $i before the roll');
        }
        expect(scene.page.canRoll, isTrue);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
        // Fourteen rounds: every number told is the health the blow takes.
        final r = await play(tester, still());
        expect(r.wrong, isEmpty, reason: r.wrong.join('\n'));
        expect(r.exact, greaterThan(3));
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );
  }

  testWidgets('the old read (by Perception): the target tier tells no number', (
    tester,
  ) async {
    towerMovesAlwaysToldOverride = false;
    addTearDown(() => towerMovesAlwaysToldOverride = null);
    final scene = await openStill(
      tester,
      Still(
        'target',
        (_) async {},
        floor: 12,
        read: 0,
        faces: faces,
        foes: [('street_bandit', foe('street_bandit', health: 4000))],
        session: const {...hero, 'perception': 2},
      ),
      AppLanguage.en,
      '',
      size: const Size(384, 832),
    );
    await scene.roll();
    expect(_told(0).n, isNull);
    expect(_heroLoss(), 0);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  // The user's rule (towerMovesAlwaysTold): every move told, its number too,
  // unless the screen says it is hidden (fog's pair).
  for (final fog in [false, true]) {
    testWidgets(
      'moves always told: ${fog ? 'fog hides the blow' : 'a blow no hero reads, told'}',
      (tester) async {
        towerMovesAlwaysToldOverride = true;
        addTearDown(() => towerMovesAlwaysToldOverride = null);
        final scene = await openStill(
          tester,
          Still(
            'always',
            (_) async {},
            floor: 12,
            read: 0,
            faces: faces,
            sky: fog ? WeatherKind.fog : null,
            skyPairs: fog,
            foes: [
              (
                'street_bandit',
                foe(
                  'street_bandit',
                  health: 4000,
                  also: const {'guile': 9, 'damage': 9},
                ),
              ),
            ],
            session: const {...hero, 'perception': 0},
          ),
          AppLanguage.en,
          '',
          size: const Size(384, 832),
        );
        await scene.roll();
        if (fog) {
          expect(_told(0).n, isNull);
          expect(_heroLoss(), 0);
        } else {
          expect(_told(0).n, greaterThan(0));
          // The raw blow is told; the hero's plate tells what he loses to it.
          expect(_heroLoss(), lessThanOrEqualTo(_told(0).n!));
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      },
    );
  }

  // A keen eye sees through (the user's go of 26 December 2026): the hero's
  // Perception less the foe's guile, 5 through fog, 8 on a Dark floor; an
  // ambush's opening stays blind. In the Tower and the Descent.
  for (final descent in [false, true]) {
    for (final (what, perception, seen) in [
      ('fog', 4, false),
      ('fog', 5, true),
      ('dark', 7, false),
      ('dark', 8, true),
    ]) {
      testWidgets(
        '${descent ? 'Descent' : 'Tower'}, $what, Perception $perception '
        'over guile 0: ${seen ? 'seen through' : 'hidden'}',
        (tester) async {
          final scene = await openStill(
            tester,
            Still(
              'keen',
              (_) async {},
              floor: 12,
              descent: descent,
              read: 0,
              faces: faces,
              sky: what == 'fog' ? WeatherKind.fog : null,
              skyPairs: what == 'fog',
              dark: what == 'dark',
              foes: [
                (
                  'street_bandit',
                  foe(
                    'street_bandit',
                    health: 4000,
                    also: const {'guile': 0, 'damage': 9},
                  ),
                ),
              ],
              session: {...hero, 'perception': perception},
            ),
            AppLanguage.en,
            '',
            size: const Size(384, 832),
          );
          await scene.roll();
          if (seen) {
            expect(_told(0).n, greaterThan(0));
          } else {
            expect(_told(0).n, isNull);
            expect(_heroLoss(), 0);
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 5));
        },
      );
    }
  }

  testWidgets('an ambush\'s opening stays blind, whatever the eye', (
    tester,
  ) async {
    await openStill(
      tester,
      Still(
        'ambush',
        (_) async {},
        floor: 12,
        read: 0,
        ambush: true,
        faces: faces,
        foes: [
          (
            'street_bandit',
            foe('street_bandit', health: 4000, also: const {'guile': 0}),
          ),
        ],
        session: const {...hero, 'perception': 30},
      ),
      AppLanguage.en,
      '',
      size: const Size(384, 832),
    );
    expect(_told(0).n, isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  // With the read by Perception (the story's; the Tower's before the
  // user's rule of 26 December 2026, towerMovesAlwaysTold).
  testWidgets('an unread plain blow stays "?": nothing on either plate', (
    tester,
  ) async {
    towerMovesAlwaysToldOverride = false;
    addTearDown(() => towerMovesAlwaysToldOverride = null);
    final scene = await openStill(
      tester,
      Still(
        'unread',
        (_) async {},
        floor: 12,
        read: 0,
        faces: faces,
        foes: [('street_bandit', foe('street_bandit', health: 4000))],
        session: hero,
      ),
      AppLanguage.en,
      '',
      size: const Size(384, 832),
    );
    await scene.roll();
    expect(_told(0).n, isNull);
    expect(_heroLoss(), 0);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  // The same words whether the foe resists or not: "?" gives nothing away.
  for (final resists in [true, false]) {
    testWidgets(
        'an element not tried yet: the sure loss and "?" '
        '(${resists ? 'resisted' : 'not resisted'})', (tester) async {
      final scene = await openStill(
        tester,
        Still(
          'sure',
          (_) async {},
          floor: 12,
          read: 0,
          faces: [attack('Fire', 20)],
          foes: [
            (
              'street_bandit',
              foe(
                'street_bandit',
                health: 4000,
                also: {
                  'weaknesses': const <String>[],
                  'weakTo': const <String>[],
                  'resists': resists ? ['Fire'] : const <String>[],
                },
              ),
            ),
          ],
          session: hero,
        ),
        AppLanguage.en,
        '',
        size: const Size(384, 832),
      );
      final unsure = keyed((k) => k == 'fight_plate_unsure');
      await scene.roll();
      expect(unsure, findsOneWidget);
      // The health, then "what may be left": a range, "lowest-surest".
      final said = _texts(keyed((k) => k == 'enemy_slot_enemy_0'));
      final range = _texts(unsure).first;
      final before = int.parse(said[said.indexOf(range) - 1]);
      final sure = before - int.parse(range.split('\u2013').last);
      scene.hits.clear();
      await scene.confirm();
      await scene.until(() => scene.page.canRoll);
      final dealt =
          scene.hits.firstWhere((h) => h.kind == FightHitKind.strike).amount;
      expect(dealt, greaterThanOrEqualTo(sure), reason: 'never less than told');
      if (resists) expect(dealt, sure);
      await scene.roll();
      expect(unsure, findsNothing, reason: 'once met, the exact number');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
