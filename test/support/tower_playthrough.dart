// QA: a player's run through the Tower in the real app, shared by the picture
// driver (qa_tower_playthrough_test, QA_PLAY) and the guard of the ink screens
// (qa_tower_ink_screens_test). Door, creation, floors with REAL fights, the
// pouches and their cards, the gear step, the Level Up table, a new skill set
// on a face, leaving, the end, the marks. The fights
// are played the naive way (Roll Dice, Confirm, a potion when hurt). It never
// edits lib/.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/gamedata/db_schema.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/game_db_providers.dart';
import 'package:narrative_data_app/providers/theme_mode_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/level_up_screen.dart';

import 'fight_page_driver.dart';
import 'fonts.dart';
import '../support/mocks.dart';
import '../support/pump.dart';
import '../support/overflow.dart';
import 'tower_data.dart';
import 'tower_worn.dart';

/// What a run saw: the lines of its trace (STUCK and FINDING among them) and
/// the distinct "overflowed" errors.
class TowerPlay {
  TowerPlay(this.trace, this.overflows);
  final List<String> trace;
  final List<String> overflows;
  List<String> get stuck => [
        for (final l in trace)
          if (l.startsWith('STUCK')) l,
      ];
}

/// [play] went through the stages of a climb on the game's rules: each of
/// its [floors] fought and won, a pouch opened and a card of it shown after
/// each, a piece of gear put on, the end screen and the marks; with
/// [placeSkill], the Level Up's clan pouch and a new skill set on a face
/// (the rule of v2.10.200) too.
void expectTowerStages(
  TowerPlay play, {
  required int floors,
  required bool placeSkill,
}) {
  int count(String start) =>
      play.trace.where((l) => l.startsWith(start)).length;
  for (var f = 1; f <= floors; f++) {
    expect(count('FLOOR $f stand'), 1, reason: 'floor $f was not stood on');
    expect(count('FIGHT $f won'), 1, reason: 'floor $f was not won');
  }
  expect(
    count('POUCH STEP'),
    greaterThanOrEqualTo(floors),
    reason: 'a floor won deals its pouches',
  );
  expect(count('POUCH OPENED'), count('POUCH STEP'));
  expect(
    count('GEAR STEP'),
    greaterThanOrEqualTo(1),
    reason: 'no piece of gear was put on',
  );
  expect(
    count('PLACE SKILL TEXT'),
    placeSkill ? greaterThanOrEqualTo(1) : 0,
    reason: placeSkill
        ? 'no new skill was set on a face: the skill face is a rule'
        : 'a skill came before the third floor: play it, with placeSkill',
  );
  if (placeSkill) {
    expect(
      count('POUCH STEP'),
      greaterThan(floors),
      reason: 'no Level Up pouch after the third floor',
    );
  }
  expect(count('FINDING'), 0, reason: play.trace.join('\n'));
  expect(count('END '), 1, reason: 'the climb was not left by its end screen');
  expect(count('MARKS '), 1);
}

Future<TowerPlay> playTower(
  WidgetTester tester, {
  String? out,
  Size size = const Size(412, 860),
  AppLanguage lang = AppLanguage.en,
  double textScale = 1.0,
  String race = 'human',
  String calling = 'warrior',
  int maxFloors = 8,
  int? seed,
  int? fightSeed,
  int rules = towerRulesLive,
}) async {
  String t(String key) => trFor(lang, key);
  mockTts();
  await tester.runAsync(loadAppFonts);
  final initial = <String, Object>{
    'tutorial_enabled': false,
    'combat_dice_speed': 'quad',
    // A run begun in advance (seed 5): the same floors, foes and events on
    // every pass; the creation is skipped. It is the climb the game starts
    // (the live rules and floor events, the rules of v2.10.200 on): a climb
    // on rules 1 is closed as it loads (towerRetireOldRules).
    if (seed != null)
      // Every slot worn: a piece for an empty one is put on without the
      // question (#1944), and these screens show the question.
      towerRunPrefsKey: jsonEncode(
        towerAllWorn(
          towerStart(
            seed: seed,
            raceId: race,
            professionId: calling,
            rules: rules,
            data: towerDataFromAssets(),
          ),
          towerDataFromAssets(),
        ).toJson(),
      ),
  };
  SharedPreferences.setMockInitialValues(initial);
  // A second run in the same test finds the first one's saves: wipe them and
  // put the initial values back.
  await tester.runAsync(() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    for (final e in initial.entries) {
      final v = e.value;
      if (v is bool) await prefs.setBool(e.key, v);
      if (v is String) await prefs.setString(e.key, v);
    }
  });
  usePhone(tester, size);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  if (out != null) Directory(out).createSync(recursive: true);
  final trace = <String>[];
  void note(String text) {
    trace.add(text);
    debugPrint('PLAY $text');
  }

  final overflows = captureOverflows();

  final boundary = GlobalKey();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (fightSeed != null)
          fightRandomProvider.overrideWithValue(() => Random(fightSeed)),
      ],
      child: RepaintBoundary(key: boundary, child: const MyApp()),
    ),
  );
  Future<void> settle([int n = 6]) =>
      settleRounds(tester, rounds: n, realMs: 40);

  var shots = 0;
  Future<void> shot(String name) async {
    if (out == null) return;
    await tester.pump(const Duration(milliseconds: 300));
    final bytes = await tester.runAsync(() async {
      final object =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await object.toImage();
      return image.toByteData(format: ui.ImageByteFormat.png);
    });
    shots++;
    File('$out/${shots.toString().padLeft(2, '0')}-$name.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
  }

  List<String> texts([int n = 30]) => [
        for (final e in find.byType(Text).evaluate())
          if ((e.widget as Text).data case final String t when t.isNotEmpty) t,
      ].take(n).toList();
  List<String> buttons() => [
        for (final e in find.byType(ButtonStyleButton).evaluate())
          if ((e.widget as ButtonStyleButton).enabled)
            find
                .descendant(
                  of: find.byWidget(e.widget),
                  matching: find.byType(Text),
                )
                .evaluate()
                .map((t) => (t.widget as Text).data)
                .join('/'),
      ];
  String seen() => 'TEXT ${texts().join(' | ')} || BUTTONS ${buttons()}';

  Future<void> tapKey(String k) async {
    final f = find.byKey(Key(k));
    for (var i = 0; i < 30 && f.evaluate().isEmpty; i++) {
      final vertical = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      );
      if (vertical.evaluate().isEmpty) break;
      await tester.drag(vertical.first, const Offset(0, -200));
      await tester.pump(const Duration(milliseconds: 100));
    }
    if (f.evaluate().isEmpty) {
      note('STUCK: no "$k" on the screen. ${seen()}');
      throw StateError('no $k');
    }
    await tester.ensureVisible(f.first);
    final y = tester.getCenter(f.first).dy;
    if (y < size.height * 0.25 || y > size.height * 0.8) {
      final vertical = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      );
      if (vertical.evaluate().isNotEmpty) {
        final dy = size.height * 0.35 - y;
        await tester.drag(vertical.first, Offset(0, dy));
        await tester.pump(const Duration(milliseconds: 200));
        if (f.evaluate().isEmpty) {
          // A small phone built the list around the new place: go back.
          await tester.drag(vertical.first, Offset(0, -dy));
          await tester.pump(const Duration(milliseconds: 200));
          await tester.ensureVisible(f.first);
        }
      }
    }
    await tester.tap(f.first);
    await settle();
  }

  bool has(String key) => find.byKey(Key(key)).evaluate().isNotEmpty;

  await settle(10);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  await tester.runAsync(
    () => container.read(appLanguageProvider.notifier).setLanguage(lang),
  );
  await tester.runAsync(
    () =>
        container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark),
  );
  await settle(10);

  // Turns the figure to the people [id] (the button names the one shown).
  Future<void> turnToPeople(String id) async {
    final rows =
        container.read(localizedDbProvider(racesSchema)).value ?? const {};
    final name = '${(rows[id] as Map?)?['raceName'] ?? id}';
    bool shown() => find
        .descendant(
          of: find.byKey(const Key('rp_doll_choose')),
          matching: find.textContaining(name),
        )
        .evaluate()
        .isNotEmpty;
    for (var i = 0; i < 20 && !shown(); i++) {
      await tapKey('rp_doll_next');
    }
    if (!shown()) {
      note('STUCK: "$name" is not among the figures. ${seen()}');
      throw StateError('no $id');
    }
  }

  // --- the door and the creation ---
  await tester.ensureVisible(find.byKey(const Key('menu_tower')));
  await shot('main-menu');
  note('MENU ${seen()}');
  await tapKey('menu_tower');
  await shot('start-screen');
  note('START ${seen()}');
  if (seed != null) {
    await tapKey('tower_continue');
  } else {
    await tapKey('tower_climb');
    await shot('creation-race');
    note('CREATION race ${seen()}');
    await turnToPeople(race);
    await tapKey('rp_doll_choose');
    await shot('creation-calling');
    note('CREATION calling ${seen()}');
    // The five callings stand in a row, by the Tower's own names.
    await tapKey('rp_calling_tile_$calling');
    await tapKey('rp_doll_choose');
    await shot('creation-ready');
    await tapKey('rp_start');
    // The lesson offered before a first climb.
    if (has('practice_offer_no')) {
      await shot('practice-offer');
      await tapKey('practice_offer_no');
    }
  }
  await settle(10);

  // --- the floors ---
  bool inFight() => find.byType(FightScreen).evaluate().isNotEmpty;
  var floorsPlayed = 0;
  var swappedDie = false;
  var platesChecked = false;
  var patient = 0;
  for (var step = 0; step < 400; step++) {
    if (has('tower_end_floor')) break;
    // A fork of doors (rules 12) once the floors asked for are played: the
    // run stops here, as at the next floor's stand.
    if (has('tower_door_step') && floorsPlayed >= maxFloors) break;
    // What stands over the floor and takes its taps comes first.
    final over = const [
      'tower_vica_ok',
      'tower_event_intro',
      'tower_event_face',
      'tower_check_tap',
      'tower_ambush_banner',
    ].where(has).firstOrNull;
    if (over != null && !inFight()) {
      await shot('event-${over.replaceFirst('tower_', '')}');
      note('EVENT $over ${seen()}');
      await tapKey(over);
      await settle(10);
      continue;
    }
    // The floor's stand, or its fight opened straight from the fire's flag.
    if (has('tower_fight') || inFight()) {
      // The floors asked for are played: stop at the next floor's stand, so
      // the Level Up, the spoils and the offer of the last one are done first.
      // An ambush that opened its fight by itself is played: it has no way out.
      if (floorsPlayed >= maxFloors && !inFight()) {
        // A test just failed can still open one.
        await settle(40);
        if (!inFight()) break;
      }
      floorsPlayed++;
      final label = texts(8).join(' | ');
      note('FLOOR $floorsPlayed stand: $label');
      await shot('floor-$floorsPlayed-stand');
      // The "Your dice" panel: a die not looked at yet is opened and put in
      // play (once a run), and any dead end of the panel is a finding.
      final newDots = find.byWidgetPredicate(
        (w) =>
            w.key is Key &&
            (w.key as Key).toString().contains('tower_die_new_'),
      );
      if (newDots.evaluate().isNotEmpty && !swappedDie) {
        final dotKey = '${newDots.evaluate().first.widget.key}';
        final id =
            RegExp('tower_die_new_([a-z_]+)').firstMatch(dotKey)?.group(1);
        note('PANEL new die "$id" on floor $floorsPlayed');
        if (id != null) {
          await tapKey('tower_die_$id');
          await shot('floor-$floorsPlayed-die-open');
          final roll = find.byKey(const Key('tower_die_roll'));
          if (roll.evaluate().isEmpty) {
            note('FINDING dice panel: no "Roll this die" after opening $id');
          } else if ((tester.widget(roll) as FilledButton).onPressed == null) {
            note('PANEL $id is already in play');
          } else {
            await tapKey('tower_die_roll');
            await shot('floor-$floorsPlayed-die-in-play');
            note('PANEL put $id in play');
            swappedDie = true;
          }
        }
      }
      // The Fight button waits while the last floor is still being put
      // away: give it real time, and say how long it took.
      // The weather's pop-in stays until a tap (v2.10.269).
      for (final k in const ['tower_arrival_tap', 'tower_arrival_ok']) {
        if (find.byKey(Key(k)).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(Key(k)));
          await settle(6);
        }
      }
      var waited = 0;
      while (waited < 40 &&
          !inFight() &&
          !(tester.widget(
            find.byKey(const Key('tower_fight')).first,
          ) as ButtonStyleButton)
              .enabled) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 250)),
        );
        await tester.pump(const Duration(milliseconds: 250));
        waited++;
      }
      if (waited > 0) {
        note(
          waited >= 40
              ? 'FINDING Fight button stayed disabled for 10 s on floor $floorsPlayed'
              : 'Fight button waited ${waited * 250} ms on floor $floorsPlayed',
        );
      }
      if (!inFight()) await tapKey('tower_fight');
      await settle(10);
      if (floorsPlayed >= 6 && floorsPlayed <= 8) {
        note(
          'AFTER FIGHT TAP (floor $floorsPlayed): ${seen()} barriers=${find.byType(ModalBarrier).evaluate().length}',
        );
      }
      // the fight
      var shotRolled = false;
      var rounds = 0;
      final ended = FightEnd(tester);
      for (var i = 0; i < 800; i++) {
        // The new page has no button to leave a won fight by: it says
        // "Victory" and goes, or a tap hurries it.
        if (find.byType(FightScreen).evaluate().isEmpty) {
          if (ended.won == null) {
            note('STUCK: the fight of floor $floorsPlayed went with no end');
          } else {
            note(
              'FIGHT $floorsPlayed ${ended.won! ? 'won' : 'lost'} in '
              '$rounds rounds; the page left by itself. ${seen()}',
            );
          }
          await settle(6);
          break;
        }
        final back = find.text(t('victory_return_button'));
        if (back.evaluate().isNotEmpty) {
          // The Return button can wait (the chest, a clan's offer after a
          // boss): count how long the player must wait before it works.
          bool ready() {
            final b = find.ancestor(
              of: find.text(t('victory_return_button')),
              matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
            );
            return b.evaluate().isNotEmpty &&
                (b.evaluate().first.widget as ButtonStyleButton).enabled;
          }

          var waited = 0;
          for (; waited < 120 && !ready(); waited++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 250)),
            );
            await tester.pump(const Duration(milliseconds: 250));
          }
          await shot('floor-$floorsPlayed-won');
          note(
            'FIGHT $floorsPlayed won in $rounds rounds; Return ready after '
            '${waited * 0.5} s (${ready() ? 'enabled' : 'NEVER ENABLED'}). ${seen()}',
          );
          if (find.text(t('offer_take_button')).evaluate().isNotEmpty) {
            note(
              'FINDING a clans\' story offer shows after a Tower boss: ${seen()}',
            );
            await shot('floor-$floorsPlayed-clan-offer');
          }
          if (ready()) {
            await tester.tap(back.first);
            var left = 0;
            for (;
                left < 160 &&
                    find.text(t('victory_return_button')).evaluate().isNotEmpty;
                left++) {
              await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 250)),
              );
              await tester.pump(const Duration(milliseconds: 250));
              if (left == 8) await shot('floor-$floorsPlayed-after-return');
            }
            note(
              'FIGHT $floorsPlayed: the screen left after ${left * 0.5} s '
              '(${find.text(t('victory_return_button')).evaluate().isEmpty ? 'left' : 'STILL ON THE FIGHT'}). ${seen()}',
            );
            await settle(6);
          }
          break;
        }
        final faced = find.text(t('defeat_continue_button'));
        if (faced.evaluate().isNotEmpty) {
          await shot('floor-$floorsPlayed-lost');
          note('FIGHT $floorsPlayed lost in $rounds rounds. ${seen()}');
          // The screen can move on by itself while the picture is taken.
          final again = find.text(t('defeat_continue_button'));
          if (again.evaluate().isNotEmpty) {
            await tester.tap(again.first);
          } else {
            note('FIGHT $floorsPlayed: the loss screen moved on by itself');
          }
          await settle(10);
          // The death page may swallow the first press as it settles.
          for (var i = 0; i < 40 && inFight(); i++) {
            final on = find.text(t('defeat_continue_button'));
            if (on.evaluate().isNotEmpty) {
              await tester.tap(on.first, warnIfMissed: false);
            }
            await settle(6);
          }
          break;
        }
        final confirm = find.text(t('confirm_roll_button'));
        final roll = find.textContaining(t('roll_dice_button'));
        // The new page's Confirm stands there greyed while the die tumbles.
        if (confirm.evaluate().isNotEmpty &&
            (fightPageOffers('Confirm') ?? true)) {
          if (!shotRolled) {
            await shot('floor-$floorsPlayed-rolled');
            shotRolled = true;
            if (!platesChecked) {
              platesChecked = true;
              // The plates' bars carry their numbers (v2.10.43); one tap on
              // the hero's still opens the sheet.
              final page = FightPageDriver.of(tester, lang);
              note('PAGE ${page.runtimeType}');
              if (page.healthLines().isEmpty) {
                note('FINDING plates: no health numbers on the bars');
              }
              final plate = find.byWidgetPredicate(
                (w) =>
                    w.key is ValueKey<String> &&
                    (w.key! as ValueKey<String>).value.startsWith(
                          'party_slot_',
                        ),
              );
              if (plate.evaluate().length != 1) {
                note('FINDING plates: ${plate.evaluate().length} hero plates');
              } else {
                await tester.tap(plate);
                await settle(6);
                if (!has('tower_hero_sheet_hp')) {
                  note('FINDING plates: one tap on the hero shows no health');
                } else {
                  await shot('floor-$floorsPlayed-hero-sheet');
                  await tester.tapAt(const Offset(4, 4));
                  await settle(6);
                  if (has('tower_hero_sheet_hp')) {
                    note('FINDING plates: the hero sheet does not close');
                  }
                }
              }
            }
          }
          await tester.tap(confirm.first);
          rounds++;
        } else if (roll.evaluate().isNotEmpty) {
          // A potion when the hero's health shows under half: read on the
          // hero's plate, where the armour ("4/10") is not the health.
          final hp = RegExp(r'^(\d+) ?/ ?(\d{2,})$');
          final health = find.descendant(
            of: find.descendant(
              of: find.byWidgetPredicate(
                (w) =>
                    w.key is ValueKey<String> &&
                    (w.key! as ValueKey<String>).value.startsWith(
                          'party_slot_',
                        ),
              ),
              matching: find.byKey(const Key('fight_plate_hp')),
            ),
            matching: find.byType(Text),
            matchRoot: true,
          );
          for (final e in health.evaluate()) {
            final m = hp.firstMatch((e.widget as Text).data ?? '');
            if (m != null &&
                int.parse(m.group(1)!) * 2 < int.parse(m.group(2)!)) {
              await FightPageDriver.of(tester, lang).potion();
              await tester.pump(const Duration(milliseconds: 200));
              break;
            }
          }
          final again = find.textContaining(t('roll_dice_button'));
          if (again.evaluate().isNotEmpty) await tester.tap(again.first);
        }
        await tester.pump(const Duration(milliseconds: 400));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
      }
      continue;
    }
    if (find.byType(LevelUpScreen).evaluate().isNotEmpty) {
      await shot('level-up');
      note('LEVELUP ${seen()}');
      final take = find.text(t('stat_pick_take'));
      if (take.evaluate().isNotEmpty) {
        final card = find.byKey(const Key('stat_pick_offer_0'));
        if (card.evaluate().isNotEmpty) {
          await tester.tap(card.first);
          await settle();
        }
        await tester.ensureVisible(take);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(take);
        await settle(10);
        await shot('level-up-picked');
        note('LEVELUP picked: ${seen()}');
      }
      if (find.byType(LevelUpScreen).evaluate().isNotEmpty) {
        final cont = find.textContaining(RegExp('Continue|Continuer'));
        if (cont.evaluate().isEmpty) {
          note('FINDING level-up has no Continue button: only the back arrow');
        }
        await tester.tap(find.byIcon(Icons.arrow_back).first);
        await settle(10);
      }
      continue;
    }
    if (find.text(t('loot_sheet_changes')).evaluate().isNotEmpty) {
      await shot('spoils');
      note('SPOILS ${seen()}');
      await tester.tap(find.text(t('chest_take_button')));
      await settle(10);
      continue;
    }
    // The gear step (v2.10.46): a piece taken asks one question: put on (or
    // replace), keep what is worn, or change the pick.
    if (has('tower_gear_replace_yes')) {
      await shot('gear-step');
      note('GEAR STEP ${seen()}');
      await tapKey('tower_gear_replace_yes');
      await settle(10);
      continue;
    }
    // A new skill waits for its face (a rule since v2.10.200,
    // tower_skill_face.dart): the face the screen has in hand ("Place it
    // here": an open face first, nothing lost) is confirmed.
    if (has('tower_place_confirm')) {
      await shot('place-skill');
      note('PLACE SKILL ${seen()}');
      // Its three ways out must be within reach: on the screen, or brought
      // onto it by the step's own scroll (v2.10.219, a small phone with big
      // text).
      for (final k in const [
        'tower_place_keep',
        'tower_place_decide',
        'tower_place_confirm',
      ]) {
        final f = find.byKey(Key(k));
        if (f.evaluate().isEmpty) continue;
        await tester.ensureVisible(f.first);
        await tester.pump(const Duration(milliseconds: 200));
        final rect = tester.getRect(f.first);
        if (rect.bottom > size.height || rect.top < 0) {
          note(
            'FINDING place skill: "$k" is off the screen '
            '(${rect.top.round()} to ${rect.bottom.round()} of '
            '${size.height.round()})',
          );
        }
      }
      // A clan's standing toast can lie over the button for a moment (a
      // small phone, big text): the player waits for it, and so does this.
      final place = find.byKey(const Key('tower_place_confirm'));
      var covered = 0;
      for (;
          covered < 40 && place.hitTestable().evaluate().isEmpty;
          covered++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
      if (covered > 0) {
        note(
          'PLACE SKILL: "Place it here" could not be tapped for '
          '${covered * 250} ms (covered: toast '
          '${has('tower_standing_toast') ? 'still up' : 'gone'})',
        );
      }
      await tapKey('tower_place_confirm');
      await settle(10);
      if (has('tower_place_confirm')) {
        note('STUCK: the skill is still waiting for its face. ${seen()}');
        break;
      }
      continue;
    }
    // The pouch step (v2.10.59): three pouches face down; open the first.
    if (has('tower_pouch_0')) {
      await shot('pouch-step');
      note('POUCH STEP ${seen()}');
      await tapKey('tower_pouch_0');
      await settle(10);
      // The pantheon (clans) zooms and asks: Open.
      if (has('tower_pantheon_open')) {
        await shot('pantheon-zoom');
        await tapKey('tower_pantheon_open');
        await settle(10);
      }
      await shot('pouch-opened');
      note('POUCH OPENED ${seen()}');
      continue;
    }
    if (has('tower_take') || has('tower_refuse')) {
      await shot('offer');
      final first = find.byKey(const Key('tower_card_0'));
      if (first.evaluate().isNotEmpty) {
        final size = tester.getSize(first.first);
        note('OFFER card ${size.width.round()}x${size.height.round()}');
      }
      note('OFFER ${seen()}');
      // None is in hand until a card is tapped.
      if (has('tower_take') && has('tower_card_0')) {
        await tapKey('tower_card_0');
      }
      // (On a narrow phone a tapped card goes straight to its Confirm.)
      if (has('tower_take')) {
        await tapKey('tower_take');
      } else if (has('tower_refuse')) {
        await tapKey('tower_refuse');
      }
      // The pick counts at Confirm.
      if (has('tower_confirm')) await tapKey('tower_confirm');
      await settle(10);
      continue;
    }
    // A pick waiting for its Confirm (the supplies pouch's one card).
    if (has('tower_confirm')) {
      await shot('confirm');
      note('CONFIRM ${seen()}');
      await tapKey('tower_confirm');
      await settle(10);
      continue;
    }
    // A fork of doors: the first door is taken.
    if (has('tower_door_step') && has('tower_door_0')) {
      await shot('doors');
      note('DOORS ${seen()}');
      await tapKey('tower_door_0');
      if (has('tower_door_take')) await tapKey('tower_door_take');
      await settle(10);
      continue;
    }
    // The events of a floor: talk to the warden, say no to a bargain, a
    // shortcut or a merchant, so each card is drawn once and the run goes on.
    var eventKey = '';
    for (final k in const [
      'tower_arrival_ok',
      'tower_arrival_tap',
      'tower_check_tap',
      'tower_pedlar_no',
      'tower_parley_talk',
      'tower_bargain_refuse',
      'tower_shortcut_decline',
      'tower_merchant_leave',
      'tower_continue',
      'tower_market_leave',
      'tower_foe_banner',
    ]) {
      if (has(k)) {
        eventKey = k;
        break;
      }
    }
    if (eventKey.isNotEmpty) {
      // The flag by the fire opens the next floor, or its fight.
      if (eventKey == 'tower_foe_banner' && floorsPlayed >= maxFloors) break;
      await shot('event-${eventKey.replaceFirst('tower_', '')}');
      note('EVENT $eventKey ${seen()}');
      await tapKey(eventKey);
      await settle(10);
      continue;
    }
    // A long floor (a small phone, big text): the Fight button is below what
    // the list has built, so scroll to it before calling the screen stuck.
    final vertical = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    if (vertical.evaluate().isNotEmpty) {
      var found = false;
      for (var i = 0; i < 12 && !found; i++) {
        if (vertical.evaluate().isEmpty) break;
        await tester.drag(vertical.first, Offset(0, -size.height * 0.4));
        await tester.pump(const Duration(milliseconds: 150));
        found = has('tower_fight') ||
            has('tower_end_floor') ||
            has('tower_confirm') ||
            has('tower_place_confirm') ||
            has('tower_door_step');
      }
      if (found) continue;
    }
    // A screen still moving in (a card flipping, a step sliding): wait for
    // it a few seconds before calling it stuck.
    if (patient < 3) {
      patient++;
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
      continue;
    }
    note(
      'STUCK at step $step: no known screen. ${seen()} || KEYS ${[
        for (final e in find.byWidgetPredicate((w) => w.key != null).evaluate())
          '${e.widget.key}'
      ].where((k) => k.contains('tower_')).join(' ')}',
    );
    await shot('stuck');
    break;
  }

  // --- leaving, the end, the marks ---
  if (has('tower_leave')) {
    await tapKey('tower_leave');
    await tester.pump(const Duration(milliseconds: 400));
    await shot('leave-dialog');
    await tapKey('tower_leave_yes');
    await settle(10);
  }
  if (has('tower_end_floor')) {
    await shot('end-screen');
    note('END ${seen()}');
    await tapKey('tower_end_marks');
    await settle(10);
    await shot('marks');
    note('MARKS ${seen()}');
  } else {
    note('STUCK: no end screen. ${seen()}');
  }
  if (out != null) {
    File('$out/_trace.txt').writeAsStringSync('${trace.join('\n')}\n');
    File('$out/_overflow.txt').writeAsStringSync(
      overflows.isEmpty ? 'none\n' : '${overflows.toSet().join('\n')}\n',
    );
  }
  return TowerPlay(trace, overflows.toSet().toList());
}
