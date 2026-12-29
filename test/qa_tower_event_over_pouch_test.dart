// QA guard for the user's bug of 5 December 2026 (screenshot
// docs/feedback/tower-event-over-pouch-cards.jpg, floor 4 of a Tower climb): a
// floor event opened over the pouch's cards. The fight was won, the Gear
// pouch opened ("Gear pouch opened"), and a Setback, "A test of strength",
// stood over the reward cards before one was picked. Fixed by UX in
// v2.10.205.
//
// Expected: the event shows only after the floor's final choice: the card
// picked and confirmed, and the gear question ("put this piece on?",
// tower_gear_replace_yes) answered when there is one.
//
// What happened (main at v2.10.190): no race. The engine keeps the event for
// after the last pick (towerAfterEvent holds the run on its floor,
// TowerRun.checkPending, and the floor screen opens the modal then), but the
// cards' own screen draws the floor's setback as a full TowerEventCard above
// the fan the moment a pouch is opened (lib/screens/tower/
// tower_offer_view.dart, "if (widget.event?.kind == TowerEventKind.test)" in
// _styledTable and in _table). The pouch step itself does not, so the card
// appears as the pouch opens: about 375 px of event between "Gear pouch
// opened" and the cards, which pushes the fan to the bottom edge and Take
// under the fold at 412x860. "Sometimes" is the floor: only one that holds a
// setback, which the seed draws on ordinary floors and which floor 4 (quiet
// on a door climb) holds only behind the Test door of the fork after floor 3.
// That is the screenshot's floor: a setback on floor 4 tests strength.
//
// The guard, on public widgets and the save only: from the pouch step until
// the save says the floor's choices are over, at every 100 ms step (idle
// seconds on the cards, a card in hand, the gear question, and the pumps
// after every tap) no event card is on screen (TowerEventCard, or the keys
// tower_event_modal, tower_event_test, tower_event_face) and, while the
// player is choosing, a touch reaches every card of the pouch. Then the event
// must show (so no case passes with no event due), and the save must hold the
// card that was picked.
//
// The cases are searched for with the engine (no widgets): setbacks of
// several abilities, each loot pouch kind, floor 4 behind the Test door
// through a real won fight, and two controls where the event is the next
// floor's (a shortcut and a parley, offered on arrival). The climbs play the
// rules of v2.10.200 as the game does: no event on the calm first floor, no
// shortcut or parley on the ambush floors 2 and 3.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_event_card.dart';
import 'package:narrative_data_app/screens/tower/tower_popins.dart'
    show towerEventHeaded, towerEventOneSheet;
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;

import 'support/fight_page_driver.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_worn.dart';

/// One case: a climb of [seed] on the live rules and events, standing on
/// [floor], which opens pouch [pouch] of its loot.
class _Case {
  const _Case(this.name, this.seed, this.floor, this.pouch,
      {this.door = false, this.fight = false, required this.event});

  final String name;
  final int seed;
  final int floor;
  final TowerPouchKind pouch;

  /// The floor is a fork's landing, entered by its Test door.
  final bool door;

  /// The floor's fight is played on the real screens (else the run is saved
  /// as the fight won, its pouches waiting: a climb resumed there).
  final bool fight;

  /// The event due once the floor's choices are over.
  final TowerEventKind event;

  @override
  String toString() => '$name (seed $seed, floor $floor, ${pouch.name} pouch)';
}

/// The cards a case takes without another screen of its own (a stat to
/// choose, a gamble's reveal, a skill's face).
const _plain = {
  TowerRewardKind.gear,
  TowerRewardKind.bundle,
  TowerRewardKind.purse,
};

void main() {
  // The notices close by themselves here, as before 2.10.551 (QA's choice B).
  setUp(() => noticesWaitForTap = false);
  tearDown(() => noticesWaitForTap = true);
  // Each case starts the app again: without these the second one never gets
  // its sprites, nor a Fight button.
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  final data = towerDataFromAssets();
  const test_ = TowerEventKind.test;

  /// The climb of [c] standing on its floor before the fight (its Test door
  /// taken), on rules 16 (a pouch after every floor: rules 17 deal the loot
  /// every third floor only, and the setbacks and oaths seldom meet it) and
  /// the live events.
  TowerRun before(_Case c) {
    var run = towerStart(
      seed: c.seed,
      raceId: 'human',
      professionId: 'warrior',
      rules: 16,
      data: data,
      clanPool: towerAllUnlocked.clans,
    ).copyWith(floor: c.floor);
    // Every slot worn: a piece for an empty one asks nothing (#1944).
    run = towerAllWorn(run, data);
    if (c.door) {
      run = towerDealDoors(run, data: data);
      final at = run.doorOffer?.indexOf('test') ?? -1;
      if (at >= 0) run = towerTakeDoor(run, data, at);
    }
    return run;
  }

  /// The fight of [run]'s floor won at full health: its pouches wait.
  TowerRun won(TowerRun run) =>
      towerAfterFight(run, data, won: true, healthLeft: run.health);

  /// The pouch a case opens on [run]'s pouch step (-1: not among them) and
  /// the card it takes off [run]'s table (-1: none it can).
  int pouchOf(TowerRun run, TowerPouchKind kind) =>
      run.table == TowerTableKind.loot
          ? towerPouchesOf(run, data).indexWhere((p) => p.kind == kind)
          : -1;
  int cardOf(TowerRun run) => run.table == TowerTableKind.loot
      ? run.offer.indexWhere((c) => _plain.contains(c.kind))
      : -1;

  /// The engine's own answer for [run] (a floor won, its loot's pouches up)
  /// played as the case plays it: the pouch opened, the first plain card
  /// taken, the gear put on. Null when the floor asks for more than that (a
  /// Level Up table, an oath) or the pouch is not dealt.
  TowerRun? played(TowerRun run, TowerPouchKind kind) {
    for (var i = 0; i < 8; i++) {
      if (run.status != TowerStatus.choosing || run.checkPending) return run;
      if (run.pendingGear != null) {
        run = towerEquip(run, data);
      } else if (run.atPouchStep) {
        final at = pouchOf(run, kind);
        if (at < 0) return null;
        run = towerOpenPouch(run, data, at);
      } else {
        final at = cardOf(run);
        if (at < 0) return null;
        run = towerPick(run, data, at);
      }
    }
    return null;
  }

  /// The event due after [c]'s choices, as the engine plays them: a setback's
  /// check waiting on the floor, or the choice offered on the next floor's
  /// arrival. Null when [c] does not play out as a case needs.
  TowerEventKind? dueOf(_Case c) {
    final start = before(c);
    if (c.door && towerDoorEventOn(start) != TowerEventKind.test) return null;
    final table = won(start);
    if (!table.atPouchStep) return null;
    final end = played(table, c.pouch);
    if (end == null) return null;
    if (end.checkPending) {
      return end.floor == c.floor ? TowerEventKind.test : null;
    }
    if (end.status != TowerStatus.climbing || end.floor != c.floor + 1) {
      return null;
    }
    if (towerDoorPending(end) || end.store != null) return null;
    final view = towerEventOf(end, data);
    // (A setback is its own floor's, held above: the next floor's is no case.)
    return view != null && view.accepted == null && view.kind != test_
        ? view.kind
        : null;
  }

  /// The first seed whose climb plays [floor] as wanted.
  _Case seedFor(
      String name, int floor, TowerPouchKind pouch, TowerEventKind event,
      {bool door = false, bool fight = false, int from = 1}) {
    for (var seed = from; seed < from + 400; seed++) {
      final c = _Case(name, seed, floor, pouch,
          door: door, fight: fight, event: event);
      if (dueOf(c) == event) return c;
    }
    throw StateError('no seed in $from..${from + 399} plays "$name": floor '
        '$floor, the ${pouch.name} pouch, then the ${event.name} event');
  }

  final cases = [
    // The screenshot: floor 4 behind the Test door, a test of strength, the
    // Gear pouch, after a fight won on the real screens.
    seedFor(
        'floor 4 by the Test door, a real fight', 4, TowerPouchKind.gear, test_,
        door: true, fight: true),
    // The seed's own setbacks, resumed on the pouches: dexterity (floor 2),
    // wisdom (floors 6 and 9), one loot pouch kind each. (Floor 1 held the
    // Gear pouch's case until v2.10.201: the climb's first fight is a calm
    // one since, with no event, tower_calm_first.dart; floor 9 took it.)
    seedFor('a setback on floor 9', 9, TowerPouchKind.gear, test_),
    seedFor('a setback on floor 2', 2, TowerPouchKind.supplies, test_),
    seedFor('a setback on floor 6', 6, TowerPouchKind.purse, test_),
    // The next floor's event, offered on arrival: never before the pick.
    // From floor 5: floors 2 and 3 are ambushes taken straight into their
    // fight, which hold no shortcut and no parley (tower_calm_first.dart),
    // and floor 4 is a fork's landing.
    seedFor('a shortcut on the next floor', 5, TowerPouchKind.gear,
        TowerEventKind.shortcut),
    seedFor('a parley on the next floor', 5, TowerPouchKind.supplies,
        TowerEventKind.parley),
  ];

  test('the engine deals the cases: an event due right after a pouch', () {
    for (final c in cases) {
      expect(dueOf(c), c.event, reason: '$c');
    }
    expect({for (final c in cases) c.event}.length, greaterThanOrEqualTo(3));
    expect({for (final c in cases) c.pouch}.length, 3);
    expect(
        {
          for (final c in cases)
            if (c.event == test_) towerSetbackAbilityOf(c.floor)
        }.length,
        greaterThanOrEqualTo(2),
        reason: 'the setbacks check more than one ability');
    // The rules of v2.10.201 as the game plays them (tower_calm_first.dart):
    // the first floor holds no setback, and no climb is offered a shortcut
    // or a parley on arriving at floors 2 and 3, whatever the pouch.
    for (var seed = 1; seed <= 400; seed++) {
      for (final pouch in const [
        TowerPouchKind.gear,
        TowerPouchKind.supplies,
        TowerPouchKind.purse,
      ]) {
        for (var floor = 1; floor <= 2; floor++) {
          final due = dueOf(_Case('calm', seed, floor, pouch, event: test_));
          expect(
              due,
              isNot(anyOf(TowerEventKind.shortcut, TowerEventKind.parley,
                  floor == 1 ? test_ : TowerEventKind.shortcut)),
              reason: 'seed $seed, floor $floor, the ${pouch.name} pouch');
        }
      }
    }
  });

  for (final c in cases) {
    testWidgets('no floor event over the pouch\'s cards: $c', (tester) async {
      mockTts();
      final start = before(c);
      final foes =
          jsonDecode(File('assets/gamedata/enemies.json').readAsStringSync())
              as Map<String, dynamic>;
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode((c.fight ? start : won(start)).toJson()),
        'tutorial_enabled': false,
        'combat_dice_speed': 'quad',
        // Every foe falls to one blow: the fight is not what is guarded.
        'gamedb_enemies': jsonEncode({
          for (final e in foes.entries)
            e.key: {...(e.value as Map<String, dynamic>), 'maxHealth': 1},
        }),
      });
      usePhone(tester, const Size(412, 860));
      await tester.pumpWidget(ProviderScope(overrides: [
        fightRandomProvider.overrideWithValue(() => Random(7)),
      ], child: const MyApp()));
      late final SharedPreferences prefs;
      await tester
          .runAsync(() async => prefs = await SharedPreferences.getInstance());

      Future<void> settle([int n = 6]) =>
          settleRounds(tester, rounds: n, realMs: 40);
      Finder byKey(String key) => find.byKey(Key(key));
      bool has(String key) => byKey(key).evaluate().isNotEmpty;
      List<String> keys() => [
            for (final e
                in find.byWidgetPredicate((w) => w.key != null).evaluate())
              if (e.widget.key case ValueKey<String>(:final value)
                  when value.startsWith('tower_') &&
                      !value.startsWith('tower_ladder'))
                value
          ];

      /// The climb as it is saved now.
      TowerRun saved() =>
          TowerRun.fromJson(jsonDecode(prefs.getString(towerRunPrefsKey)!)
              as Map<String, dynamic>);

      /// The floor's choices are not over: a table, its pouches or the gear
      /// question still waits on the player.
      bool choosing(TowerRun run) =>
          run.status == TowerStatus.choosing &&
          !run.checkPending &&
          (run.hasTable || run.pendingGear != null);

      /// The event cards on screen, by widget and by key.
      List<String> events() => [
            for (final e in find.byType(TowerEventCard).evaluate())
              'TowerEventCard(${(e.widget as TowerEventCard).view.kind?.name})',
            for (final k in const [
              'tower_event_modal',
              'tower_event_test',
              'tower_event_face',
              // The pop-ins of v2.10.230: the sudden-event card and the
              // ambush banner wait for the final choice too.
              'tower_event_intro',
              'tower_event_head',
              'tower_ambush_banner',
            ])
              if (has(k)) k,
          ];

      var steps = 0;
      var cardsSeen = false;

      /// One 100 ms step; while the floor's choices are not over, no event
      /// may be on screen.
      Future<void> step(String doing) async {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 4)));
        await tester.pump(const Duration(milliseconds: 100));
        final run = saved();
        if (!choosing(run)) return;
        steps++;
        cardsSeen = cardsSeen || has('tower_card_0');
        final up = events();
        if (up.isEmpty) return;
        final what = run.atPouchStep
            ? 'the pouches of floor ${run.floor}'
            : run.pendingGear != null
                ? 'the gear question of floor ${run.floor}'
                : 'the ${run.pouch} pouch\'s cards of floor ${run.floor} '
                    '(${run.offer.length} on the table, '
                    '${run.loot[run.floor] == null ? 'none picked' : 'one picked'})';
        fail('$c: a floor event is on screen over $what while $doing, '
            'before the floor\'s final choice: ${up.join(', ')}. '
            'On screen: ${keys().join(' ')}');
      }

      Future<void> wait(int n, String doing) async {
        for (var i = 0; i < n; i++) {
          await step(doing);
        }
      }

      /// A touch reaches the widget of [key]: some point of it, inside the
      /// window, hits it (a fan's cards are tilted and overlap, the one in
      /// hand lies over its neighbours: not every point does).
      bool reached(String key) {
        final box = tester.renderObject<RenderBox>(byKey(key).first);
        final window = Offset.zero & tester.view.physicalSize;
        for (var fx = .04; fx < 1; fx += .046) {
          for (var fy = .06; fy < 1; fy += .11) {
            final at = box.localToGlobal(
                Offset(box.size.width * fx, box.size.height * fy));
            if (!window.contains(at)) continue;
            for (final entry in tester.hitTestOnBinding(at).path) {
              Object? node = entry.target;
              while (node is RenderObject) {
                if (identical(node, box)) return true;
                node = node.parent;
              }
            }
          }
        }
        return false;
      }

      void expectCardsReached(String doing) {
        final n = saved().offer.length;
        expect(n, greaterThan(0), reason: '$c: no card on the table $doing');
        for (var i = 0; i < n; i++) {
          expect(has('tower_card_$i') && reached('tower_card_$i'), isTrue,
              reason: '$c: no touch reaches card $i of the pouch $doing. '
                  'On screen: ${keys().join(' ')}');
        }
      }

      Future<void> tapKey(String key, String doing) async {
        expect(byKey(key), findsWidgets,
            reason: '$c: no "$key" $doing. On screen: ${keys().join(' ')}');
        await tester.ensureVisible(byKey(key).first);
        await step(doing);
        await tester.tap(byKey(key).first);
        await wait(3, doing);
      }

      await settle(10);
      await tester.ensureVisible(byKey('menu_tower'));
      await tester.tap(byKey('menu_tower'));
      await settle();
      await tester.tap(byKey('tower_continue'));
      await settle(10);

      if (c.fight) {
        // The floor's fight, as a player plays it (qa_tower_boss_win_test).
        if (has('tower_arrival_ok')) {
          await tester.tap(byKey('tower_arrival_ok'));
          await settle();
        }
        // The weather's pop-in stays until a tap (v2.10.269).
        if (has('tower_arrival_tap')) {
          await tester.tap(byKey('tower_arrival'));
          await settle();
        }
        final fight = find.byWidgetPredicate((w) => switch (w.key) {
              ValueKey<String>(:final value) => value == 'tower_fight' ||
                  (value.startsWith('tower_fight_') &&
                      !value.startsWith('tower_fight_faces_')),
              _ => false,
            });
        expect(fight, findsWidgets,
            reason: '$c: no Fight button. On screen: ${keys().join(' ')}');
        await tester.ensureVisible(fight.first);
        await tester.pump();
        await tester.tap(fight.first);
        await settle(10);
        final end = FightEnd(tester);
        for (var i = 0; i < 300 && end.won == null; i++) {
          await FightPageDriver.of(tester).playOn();
          await tester.pump(const Duration(milliseconds: 400));
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 40)));
        }
        expect(end.won, isTrue, reason: '$c: the fight was not won');
        expect(
            await end.leave(meanwhile: () async {
              if (!has('mercy_finish')) return;
              await tester.tap(byKey('mercy_finish'));
              await settle(8);
            }),
            isTrue,
            reason: '$c: the won fight cannot be left');
        // Back from the fight: every step is watched from here on.
        for (var i = 0; i < 80 && !has('tower_pouch_step'); i++) {
          await step('coming back from the fight');
        }
      }

      // The pouch step of the floor's loot.
      expect(has('tower_pouch_step'), isTrue,
          reason: '$c: no pouches on screen. On screen: ${keys().join(' ')}');
      var run = saved();
      expect(run.atPouchStep && run.floor == c.floor, isTrue,
          reason: '$c: the save is not on the pouches of floor ${c.floor}');
      await wait(10, 'waiting on the pouches');
      final pouch = pouchOf(run, c.pouch);
      await tapKey('tower_pouch_$pouch', 'opening the ${c.pouch.name} pouch');

      // Its cards: idle for some seconds first (anything late would open).
      for (var i = 0; i < 40 && !has('tower_card_0'); i++) {
        await step('the ${c.pouch.name} pouch opening');
      }
      expect(has('tower_card_0') && has('tower_pouch_opened'), isTrue,
          reason: '$c: the pouch\'s cards never came. '
              'On screen: ${keys().join(' ')}');
      await wait(40, 'waiting on the cards, none touched');
      expectCardsReached('after four seconds on them');
      run = saved();
      expect(run.pouch, c.pouch.name);
      final at = cardOf(run);
      final card = run.offer[at];

      // A card in hand, not yet taken.
      await tapKey('tower_card_$at', 'holding card $at');
      await wait(15, 'holding card $at, not taken');
      expectCardsReached('with card $at in hand');
      expect(saved().loot[c.floor], isNull,
          reason: '$c: the card is taken before Take');

      // Take, then its last question: the gear's, or Confirm.
      await tapKey('tower_take', 'taking card $at');
      for (var i = 0;
          i < 30 && !has('tower_gear_replace_yes') && !has('tower_confirm');
          i++) {
        await step('taking card $at');
      }
      final gear = card.kind == TowerRewardKind.gear;
      expect(has(gear ? 'tower_gear_replace_yes' : 'tower_confirm'), isTrue,
          reason: '$c: no ${gear ? 'gear question' : 'Confirm'} after Take. '
              'On screen: ${keys().join(' ')}');
      await wait(20, 'waiting on ${gear ? 'the gear question' : 'Confirm'}');
      expect(choosing(saved()), isTrue,
          reason: '$c: the floor moved on before the final choice');
      await tester.ensureVisible(
          byKey(gear ? 'tower_gear_replace_yes' : 'tower_confirm'));
      await step('answering the last question');
      await tester
          .tap(byKey(gear ? 'tower_gear_replace_yes' : 'tower_confirm'));

      // The final choice is made: now the event must show.
      String? shown;
      var intro = false;
      for (var i = 0; i < 80 && shown == null; i++) {
        await step('the last answer being saved');
        if (choosing(saved())) continue;
        if (has('tower_arrival_ok')) {
          await tester.tap(byKey('tower_arrival_ok'));
          continue;
        }
        if (has('tower_event_intro')) {
          // The sudden-event card comes first (v2.10.230), alone: the
          // event's own card waits behind it until the tap.
          expect(find.byType(TowerEventCard), findsNothing,
              reason: '$c: the event shows under its pop-in card');
          intro = true;
          await tester.tap(byKey('tower_event_intro'));
          continue;
        }
        for (final e in find.byType(TowerEventCard).evaluate()) {
          final view = (e.widget as TowerEventCard).view;
          if (view.kind == c.event) shown = view.kind!.name;
        }
      }
      expect(cardsSeen && steps >= 80, isTrue,
          reason: '$c: the cards were watched for $steps steps only');
      run = saved();
      expect(choosing(run), isFalse,
          reason: '$c: the floor\'s choices are still open. '
              'On screen: ${keys().join(' ')}');
      expect(shown, c.event.name,
          reason: '$c: the ${c.event.name} event never showed after the '
              'final choice. On screen: ${keys().join(' ')}');
      // A sudden event opens at once in one sheet, headed by its picture and
      // title (the user's « less is more », round 2: towerEventOneSheet), or
      // flips its pop-in card in first (v2.10.230); the one behind a door the
      // player chose is no surprise and opens at once.
      final oneSheet = towerEventOneSheet.contains(c.event);
      expect(intro, !c.door && !oneSheet,
          reason: '$c: the ${c.event.name} event and its pop-in card');
      if (!c.door && towerEventHeaded.contains(c.event)) {
        expect(has('tower_event_head'), isTrue,
            reason: '$c: the ${c.event.name} sheet has no head. '
                'On screen: ${keys().join(' ')}');
      }
      // The tougher fight behind a shortcut is said before the choice.
      if (c.event == TowerEventKind.shortcut) {
        final view = tester
            .widgetList<TowerEventCard>(find.byType(TowerEventCard))
            .first
            .view;
        final elite = view.elite ?? false, pack = view.elitePack ?? false;
        expect(elite || pack, isTrue, reason: '$c: no Elite on the stair');
        expect(
            find.text(trFor(
                AppLanguage.en,
                elite
                    ? 'tower_event_shortcut_elite'
                    : 'tower_event_shortcut_pack')),
            findsOneWidget,
            reason: '$c: the stair\'s Elite is not told');
      }

      // The pick was applied, and the climb stands where the engine says.
      final end = played(won(start), c.pouch)!;
      expect(run.loot[c.floor], card, reason: '$c: the card picked');
      expect(run.loot[c.floor], end.loot[c.floor]);
      expect(run.gearKept[c.floor], gear ? true : null);
      expect(run.floor, end.floor);
      expect(run.status, end.status);
      expect(run.checkPending, end.checkPending);
      expect(run.checkPending, c.event == test_);
      expect(tester.takeException(), isNull);
    }, timeout: const Timeout(Duration(minutes: 2)));
  }
}
