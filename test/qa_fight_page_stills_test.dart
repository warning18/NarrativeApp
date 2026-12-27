// QA tool: pictures of the Tower's fight page in states a climb seldom shows
// (docs/qa/fight-page-stills/). Not played in CI.
//
//   QA_STILLS=<folder> flutter test test/qa_fight_page_stills_test.dart
//
// QA_STILLS_ONLY=<regex>  only the scenes whose name matches
// QA_STILLS_SIZE=360x640 QA_STILLS_LANG=fr
// QA_STILLS_TODAY=1      today's page, to compare
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/enemy_affix.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fonts.dart';
import 'support/tower_screens_152.dart' show data152;

import 'support/fight_stills.dart';

final _env = Platform.environment;

/// The runs whose next fight has each sky the Tower or the Descent can draw,
/// by name; and one to leave and take up again.
Map<String, TowerRun> _skies() {
  final out = <String, TowerRun>{};
  for (final descent in [false, true]) {
    for (var seed = 1; seed < 400; seed++) {
      final start = descent
          ? descentStart(
              seed: seed,
              raceId: 'human',
              professionId: 'warrior',
              data: data152,
            )
          : towerStart(
              seed: seed,
              raceId: 'human',
              professionId: 'warrior',
              data: data152,
              events: 0,
            );
      for (var floor = 1; floor < (descent ? 2 : 24); floor++) {
        var run = descent ? start : start.copyWith(floor: floor);
        if (descentNeedsRoute(run)) {
          run = descentStep(run, towerBotWayOf(run, data152).id);
        }
        if (descentStopPending(run)) continue;
        final plan = towerFloorOf(run, data152);
        if (plan.kind != TowerFloorKind.fight || plan.ambush) {
          continue;
        }
        final at = run;
        final sky = towerSkyOf(seed, floor, rules: run.rules);
        out.putIfAbsent(
          '8-${sky.kind.name}${sky.storm ? '-storm' : ''}'
          '${descent ? '-descent' : '-tower'}',
          () => at,
        );
      }
    }
  }
  return out;
}

/// The names of the statuses on the plates, by their long press.
bool _wears(Scene s, String slot, List<String> statuses) => statuses.every(
      (k) => find
          .descendant(
            of: keyed((key) => key.startsWith(slot)),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Tooltip &&
                  (w.message ?? '').toLowerCase().contains(
                        trFor(s.lang, 'status_${k}_label').toLowerCase(),
                      ),
            ),
          )
          .evaluate()
          .isNotEmpty,
    );

Future<void> _castSpell(Scene s, String id, {int target = 0}) async {
  await s.until(() => s.page.canRoll);
  await s.tick(12);
  await s.page.press(s.page.live(keyed((k) => k == 'spells_button')));
  await s.tick(12);
  await s.shot('list');
  await s.page.press(keyed((k) => k == 'spell_row_$id'));
  s.notes.add('$id: ${s.now['mana']}');
  await s.tick(10);
  final sheet = find.textContaining(trFor(s.lang, 'choose_target_title'));
  if (sheet.evaluate().isNotEmpty) {
    await s.shot('target');
    final rows = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(ListTile),
    );
    if (rows.evaluate().length > target) {
      await s.tester.tap(rows.at(target), warnIfMissed: false);
    }
  }
  for (var k = 0; k < 6; k++) {
    await s.tick(5);
    await s.shot('lands$k');
  }
}

final _thug = foe('slum_thug', health: 200);
final _three = [
  ('street_bandit', foe('street_bandit', health: 80)),
  ('demon_imp', foe('demon_imp', health: 80)),
  ('white_soldier', foe('white_soldier', health: 80)),
];

List<(String, Map<String, dynamic>)> _pack(int health) => [
      for (final id in ['street_bandit', 'demon_imp', 'white_soldier'])
        (id, foe(id, health: health)),
    ];

List<Still> _stills() => [
      // 0. The sheet shown to the user (QA_STILLS_ONLY=0-).
      Still(
        '0-one',
        (s) async {
          await s.roll();
          await s.shot('rolled');
        },
        faces: [skillFace('heavy_attack')],
        foes: [('slum_thug', foe('slum_thug', health: 24))],
      ),
      Still(
        '0-two',
        (s) async {
          await s.roll();
          await s.shot('rolled');
        },
        faces: [attack()],
        foes: _pack(24).take(2).toList(),
      ),
      for (final (floor, id) in [
        (15, 'tower_lantern_giant'),
        (25, 'tower_banner_shroud'),
      ])
        Still(
          'h-$floor-phase',
          (s) async {
            for (var round = 0; round < 5; round++) {
              await s.roll();
              await s.confirm();
              for (var k = 0; k < 12; k++) {
                await s.tick(6);
                await s.shot('r$round-$k');
              }
              await s.until(() => s.page.canRoll || s.won != null);
              if (s.won != null) return;
              await s.tick(4);
              await s.shot('r$round-next');
            }
          },
          faces: [attack('None', 6)],
          floor: floor,
          foes: [(id, foe(id, health: 20))],
        ),
      // The ground's anomaly sign, forced (QA_STILLS_ONLY=0-anomaly).
      for (final id in ['fog_bank', 'sea_storm'])
        Still(
          '0-anomaly-$id',
          (s) async {
            for (var round = 0; round < 3; round++) {
              await s.roll();
              await s.shot('r$round-rolled');
              await s.confirm();
              await s.until(() => s.page.canRoll || s.won != null);
              await s.tick(6);
              await s.shot('r$round-after');
            }
          },
          faces: [attack()],
          anomaly: id,
          floor: 23,
          foes: _pack(60),
        ),
      Still(
        '0-three',
        (s) async {
          await s.roll();
          await s.shot('rolled');
          await s.page.press(
            find.descendant(
              of: keyed((k) => k == 'enemy_slot_enemy_2'),
              matching: keyed((k) => k == 'fight_plate_next_tap'),
            ),
          );
          await s.tick(8);
          await s.shot('aimed');
          await s.confirm();
          await s.until(() => s.page.canRoll);
          await s.tick(10);
          await s.shot('next-round');
        },
        faces: [attack()],
        foes: _pack(24),
      ),
      Still(
        '0-guard',
        (s) async {
          await s.roll();
          await s.shot('rolled');
          await s.confirm();
          await s.tick(20);
          await s.shot('held');
          await s.until(() => s.page.canRoll);
          await s.tick(10);
          await s.shot('next-round');
        },
        faces: [guard],
        foes: [('slum_thug', foe('slum_thug', health: 24))],
      ),
      Still(
        '0-potion',
        (s) async {
          await s.until(() => s.page.canRoll);
          await s.tick(6);
          await s.page.press(keyed((k) => k == 'simple_potion'));
          await s.tick(6);
          await s.shot('first-tap');
        },
        faces: [attack()],
        foes: [('white_soldier', foe('white_soldier', health: 24))],
        session: {'maxHealth': 30, 'currentHealth': 11},
      ),
      Still(
        '0-victory',
        (s) async {
          await s.roll();
          await s.confirm();
          for (var k = 0; k < 8; k++) {
            await s.tick(8);
            await s.shot('$k');
          }
        },
        faces: [attack('None', 6)],
        foes: [('demon_imp', foe('demon_imp', health: 5))],
      ),
      Still(
        '0-descent',
        (s) async {
          await s.roll();
          await s.shot('rolled');
        },
        faces: [attack()],
        floor: 5,
        descent: true,
        foes: [
          ('descent_jaguar', foe('descent_jaguar', health: 24)),
          ('descent_moss_warden', foe('descent_moss_warden', health: 24)),
        ],
      ),
      Still(
        '0-spells',
        (s) async {
          await s.until(() => s.page.canRoll);
          await s.tick(12);
          await s.page.press(s.page.live(keyed((k) => k == 'spells_button')));
          await s.tick(12);
          await s.shot('list');
        },
        calling: 'mage',
        faces: [attack()],
        foes: [('slum_thug', foe('slum_thug', health: 24))],
        session: const {
          'knownSpellIds': [
            'spell_arcane_bolt',
            'spell_frost_bind',
            'spell_mana_ward',
          ],
        },
      ),
      // The third pass's states (QA_STILLS_ONLY=^p-).
      Still(
        'p-price',
        (s) async {
          for (final id in ['spell_arcane_bolt', 'spell_arcane_bolt']) {
            await s.until(() => s.page.canRoll);
            await s.tick(12);
            await s.page.press(s.page.live(keyed((k) => k == 'spells_button')));
            await s.tick(12);
            await s.page.press(keyed((k) => k == 'spell_row_$id'));
            await s.tick(40);
          }
          await s.page.press(s.page.live(keyed((k) => k == 'spells_button')));
          await s.tick(12);
          s.notes.add('mana ${s.now['mana']}');
          await s.shot('list');
        },
        calling: 'mage',
        floor: 16,
        faces: [attack()],
        foes: [('slum_thug', foe('slum_thug', health: 200))],
        session: const {
          'knownSpellIds': ['spell_arcane_bolt', 'spell_frost_bind'],
        },
      ),
      Still(
        'p-sum',
        (s) async {
          await s.roll();
          await s.page.press(keyed((k) => k == 'simple_strike_word'));
          await s.tick(8);
          await s.shot('word-tapped');
        },
        faces: [attack()],
        foes: [('slum_thug', foe('slum_thug', health: 40))],
      ),
      Still(
        'p-nib',
        (s) async {
          // Ink spent first: a full well has nothing to gain.
          await s.until(() => s.page.canRoll);
          await s.tick(12);
          await s.page.press(s.page.live(keyed((k) => k == 'spells_button')));
          await s.tick(12);
          await s.page.press(keyed((k) => k == 'spell_row_spell_arcane_bolt'));
          await s.tick(40);
          s.notes.add('before ${s.now['mana']}');
          await s.roll();
          await s.shot('rolled');
          await s.page.press(keyed((k) => k == 'simple_strike_word'));
          await s.tick(8);
          await s.shot('word-tapped');
          await s.tick(100);
          await s.confirm();
          await s.until(() => s.page.canRoll);
          s.notes.add('after ${s.now['mana']}');
        },
        calling: 'mage',
        faces: [skillFace('mage_channel')],
        foes: [('slum_thug', foe('slum_thug', health: 200))],
        session: const {
          'knownSpellIds': ['spell_arcane_bolt'],
        },
      ),
      Still(
        'p-heal',
        (s) async {
          await s.roll();
          await s.shot('rolled');
        },
        calling: 'cleric',
        faces: [
          const {'faceName': 'Heal', 'type': 'Heal', 'value': 4},
        ],
        foes: [('slum_thug', foe('slum_thug', health: 40))],
        session: {'maxHealth': 60, 'currentHealth': 30},
      ),
      Still(
        'p-heavy',
        (s) async {
          await s.round();
          await s.shot('announced');
          await s.round();
          await s.shot('landed');
        },
        faces: [attack()],
        foes: [
          ('slum_thug', foe('slum_thug', health: 200, move: 'heavy_windup'))
        ],
      ),
      Still(
        'p-guards',
        (s) async {
          await s.round();
          await s.shot('next-round');
        },
        faces: [attack()],
        foes: [('slum_thug', foe('slum_thug', health: 200, move: 'brace'))],
      ),
      Still(
        'p-broken',
        (s) async {
          await s.rollFor((d) => !d.contains('Bash'));
          await s.confirm();
          await s.until(() => s.page.canRoll);
          await s.tick(6);
          s.notes.add('${s.now['dice']}');
          await s.shot('charged');
          await s.rollFor((d) => d.contains('Bash'));
          s.notes.add('${s.now['dice']}');
          await s.shot('rolled');
          await s.confirm();
          await s.tick(20);
          await s.shot('struck');
          await s.until(() => s.page.canRoll);
          await s.tick(6);
          await s.shot('next-round');
        },
        faces: [attack(), skillFace('warrior_shield_bash')],
        foes: [
          ('slum_thug', foe('slum_thug', health: 200, move: 'heavy_windup'))
        ],
      ),
      Still(
        'p-burn',
        (s) async {
          await s.round();
          await s.shot('round1');
          await s.round();
          await s.shot('round2');
        },
        faces: [attack('Fire')],
        foes: [('slum_thug', foe('slum_thug', health: 200, move: 'fireball'))],
      ),
      // The giants (QA_STILLS_ONLY=^g-).
      for (final (floor, descent, id) in [
        (15, false, 'tower_lantern_giant'),
        (20, false, 'claimant_morrow'),
        (25, false, 'tower_banner_shroud'),
        (30, false, 'void_sovereign'),
        (18, true, 'descent_waking_finger'),
      ])
        Still(
          'g-$floor-$id',
          (s) async {
            await s.shot('waiting');
            await s.roll();
            await s.shot('rolled');
          },
          faces: [attack()],
          floor: floor,
          descent: descent,
          foes: [(id, foe(id, health: 90, move: 'heavy_windup'))],
        ),
      // 1. Statuses on a foe and on the hero.
      Still(
        '1-statuses',
        (s) async {
          for (var i = 0; i < 14 && s.won == null; i++) {
            // Ice puts a Burn out: two at once is the most that is common.
            if ([
                  'burn',
                  'chill',
                  'poison',
                ].where((k) => _wears(s, 'enemy_slot_', [k])).length >
                1) {
              break;
            }
            await s.round();
          }
          await s.shot('foe');
          await s.rollFor((d) => d.contains('Guard'));
          await s.shot('guard-rolled');
          await s.confirm();
          await s.tick(20);
          await s.shot('guard-up');
          await s.until(() => s.page.canRoll);
          await s.tick(6);
          s.notes.add('snapshot ${s.now}');
          await s.shot('next-round');
        },
        faces: [
          attack('Fire'),
          attack('Ice'),
          skillFace('rogue_poison_blade'),
          guard,
        ],
        foes: [
          ('slum_thug', foe('slum_thug', health: 900, move: 'plague_bite')),
          (
            'street_bandit',
            foe('street_bandit', health: 900, move: 'void_drain')
          ),
        ],
        session: {'maxHealth': 990, 'currentHealth': 990},
      ),
      // 2. A wind-up, then its blow.
      Still(
        '2-windup',
        (s) async {
          await s.shot('announced');
          await s.round();
          await s.shot('ready');
          await s.roll();
          await s.shot('rolled');
          await s.confirm();
          await s.until(() => s.page.foesTurn);
          await s.until(() => s.hits.any((h) => !h.target.isFoe), 120);
          await s.tick(4);
          await s.shot('lands');
        },
        faces: [attack()],
        foes: [
          ('slum_thug', foe('slum_thug', health: 120, move: 'heavy_windup'))
        ],
      ),
      // 3. An Elite and its affixes.
      Still(
        '3-elite',
        (s) async {
          await s.shot('waiting');
          await s.roll();
          await s.shot('rolled');
        },
        faces: [attack()],
        foes: [('slum_thug', foe('slum_thug', health: 40))],
        elite: true,
        affixes: [EnemyAffix.venomous, EnemyAffix.armored, EnemyAffix.frenzied],
      ),
      // 4. Spells.
      Still(
        '4-mage',
        (s) => _castSpell(s, 'spell_arcane_bolt'),
        calling: 'mage',
        faces: [attack()],
        foes: [('slum_thug', _thug)],
        session: const {
          'knownSpellIds': [
            'spell_arcane_bolt',
            'spell_frost_bind',
            'spell_mana_ward',
          ],
        },
      ),
      Still(
        '4-mage-all',
        (s) => _castSpell(s, 'spell_ember_wave'),
        calling: 'mage',
        faces: [attack()],
        foes: _three,
        session: const {
          'intelligence': 8,
          'knownSpellIds': ['spell_ember_wave'],
        },
      ),
      Still(
        '4-cleric',
        (s) async {
          await s.round();
          await _castSpell(s, 'spell_mending_light');
        },
        calling: 'cleric',
        faces: [attack()],
        foes: [('slum_thug', _thug)],
        session: const {
          'knownSpellIds': ['spell_mending_light', 'spell_smite_the_wicked'],
          'currentHealth': 40,
        },
      ),
      // 5. A target chosen among three foes.
      Still(
        '5-target',
        (s) => _castSpell(s, 'spell_arcane_bolt', target: 2),
        calling: 'mage',
        faces: [attack()],
        foes: _three,
        session: const {
          'knownSpellIds': ['spell_arcane_bolt'],
        },
      ),
      Still(
        '5-aim',
        (s) async {
          await s.roll();
          await s.shot('rolled');
          await s.page.press(keyed((k) => k == 'die_tile_player'));
          await s.tick(8);
          await s.shot('picked');
          await s.tester.tap(
            keyed((k) => k.startsWith('enemy_slot_')).at(2),
            warnIfMissed: false,
          );
          await s.tick(8);
          await s.shot('aimed-third');
        },
        faces: [attack()],
        foes: _three,
      ),
      // 7. A foe that flees, and Back.
      Still(
        '7-flee',
        (s) async {
          for (var i = 0; i < 6 && s.won == null; i++) {
            await s.roll();
            await s.confirm();
            for (var k = 0; k < 90 && s.won == null && !s.page.canRoll; k++) {
              if (k == 40) await s.shot('round${i + 1}');
              await s.tick();
            }
          }
          await s.tick(6);
          await s.shot('end');
        },
        faces: [attack('None', 4)],
        foes: [('street_bandit', foe('street_bandit', health: 40))],
        affixes: [EnemyAffix.skittish],
      ),
      Still(
        '7-back',
        (s) async {
          await s.roll();
          await s.tester.binding.handlePopRoute();
          await s.tick(8);
          await s.shot('refused');
        },
        faces: [attack()],
        foes: [('slum_thug', _thug)],
      ),
      // 9. A critical hit, a KO promised, a blow resisted, one that bites.
      Still(
        '9-crit',
        (s) async {
          for (var i = 0; i < 14; i++) {
            await s.roll();
            final before = s.hits.length;
            await s.confirm();
            await s.until(
                () => s.hits.skip(before).any((h) => h.target.isFoe), 60);
            final crit = s.hits.skip(before).any((h) => h.crit);
            for (var k = 0; crit && k < 4; k++) {
              await s.tick(3);
              await s.shot('hit$k');
            }
            if (crit) return;
            await s.until(() => s.page.canRoll);
          }
          s.notes.add('no critical hit in 14 rounds');
        },
        faces: [attack()],
        foes: [('slum_thug', foe('slum_thug', health: 900))],
        session: {'dexterity': 14, 'maxHealth': 900, 'currentHealth': 900},
      ),
      Still(
        '9-ko',
        (s) async {
          await s.roll();
          await s.shot('promised');
          await s.confirm();
          for (var k = 0; k < 4; k++) {
            await s.tick(5);
            await s.shot('falls$k');
          }
        },
        faces: [attack('None', 3)],
        foes: [('demon_imp', foe('demon_imp', health: 6))],
      ),
      for (final (name, key) in [('resisted', 'resists'), ('weak', 'weakTo')])
        Still(
          '9-$name',
          (s) async {
            await s.roll();
            await s.shot('rolled');
            await s.confirm();
            for (var k = 0; k < 4; k++) {
              await s.tick(6);
              await s.shot('lands$k');
            }
          },
          faces: [attack('Fire', 4)],
          foes: [
            (
              'slum_thug',
              foe(
                'slum_thug',
                health: 90,
                also: {
                  'resists': <String>[],
                  'weakTo': <String>[],
                  key: ['Fire'],
                },
              ),
            ),
          ],
          read: 0,
        ),
      // The feet on the floor, plate by plate (UX-2).
      for (final (floor, descent) in [
        (1, true),
        (9, true),
        (13, true),
        (19, true),
        (23, true),
        (24, true),
        (2, false),
        (5, false),
        (10, false),
        (11, false),
        (15, false),
        (16, false),
        (21, false),
        (25, false),
      ])
        for (final n in [1, 3])
          Still(
            'plate-${descent ? 'descent' : 'tower'}$floor-$n',
            (s) async {
              await s.roll();
              await s.shot('rolled');
            },
            faces: [attack()],
            floor: floor,
            descent: descent,
            foes: descent
                ? [
                    (
                      'descent_thorn_liana',
                      foe('descent_thorn_liana', health: 80)
                    ),
                    ('descent_jaguar', foe('descent_jaguar', health: 80)),
                    (
                      'descent_moss_warden',
                      foe('descent_moss_warden', health: 80)
                    ),
                  ].take(n).toList()
                : _three.take(n).toList(),
          ),
    ];

void main() {
  final folder = _env['QA_STILLS'];
  if (folder == null) {
    test('pictures are taken only with QA_STILLS', () {});
    return;
  }
  // One test: the page's pictures are kept from one fight to the next, and
  // never come in another test.
  testWidgets('the stills', (tester) async {
    final lang =
        _env['QA_STILLS_LANG'] == 'fr' ? AppLanguage.fr : AppLanguage.en;
    Directory(folder).createSync(recursive: true);
    await tester.runAsync(loadAppFonts);
    await tester.runAsync(loadPhoneSerif);
    rootBundle.clear();
    InkSprites.reset();
    WidgetsApp.debugAllowBannerOverride = false;
    addTearDown(() => WidgetsApp.debugAllowBannerOverride = true);
    simpleFightPage = _env['QA_STILLS_TODAY'] != '1';
    final onError = FlutterError.onError;
    var on = '';
    final errors = <String>{};
    FlutterError.onError =
        (d) => errors.add('$on: ${d.exceptionAsString().split('\n').first}');
    final log = StringBuffer();
    for (final still in _stills()) {
      if (!RegExp(_env['QA_STILLS_ONLY'] ?? '').hasMatch(still.name)) {
        continue;
      }
      on = still.name;
      final scene = await openStill(tester, still, lang, folder);
      if (!scene.page.canRoll) scene.notes.add('Roll never came');
      await still.play(scene);
      log.writeln('${still.name}: ${scene.shots} pictures ${scene.notes}');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }
    // Floor 10's giant is one in a climb only (fight_colossus.dart).
    final judge = towerStart(
      seed: 9,
      raceId: 'human',
      professionId: 'warrior',
      data: data152,
      events: 0,
    ).copyWith(floor: 10);
    for (final MapEntry(key: name, value: run) in {
      'g-10-inquisition_legate': judge.copyWith(
        health: towerHeroOf(judge, data152).maxHealth,
      ),
      ..._skies(),
    }.entries) {
      if (!RegExp(_env['QA_STILLS_ONLY'] ?? '').hasMatch(name)) continue;
      on = name;
      final scene = await openStillRun(tester, name, run, lang, folder);
      await scene.roll();
      await scene.shot('rolled');
      if (name == '8-clear-tower') {
        // 6. The app closed in the middle of the fight, opened again.
        await scene.shot('before-closing');
        await tester.pumpWidget(const SizedBox());
        await reopenStill(scene);
        await scene.shot('resumed');
        await scene.roll();
        await scene.shot('resumed-rolled');
      }
      log.writeln('$name: floor ${run.floor}, ${scene.shots} pictures');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }
    FlutterError.onError = onError;
    errors.forEach(log.writeln);
    File('$folder/log.txt').writeAsStringSync('$log');
  }, timeout: const Timeout(Duration(minutes: 30)));
}
