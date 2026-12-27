// From chapter 3 the camp is the party's base: the story stands there
// between trips, the Story tab gives way to it, expeditions find the
// chapter's places, the party walks or sails to them and back, and the
// chapter's main quest opens at the camp once enough of it is done.
import 'dart:math';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/camp_state.dart';
import 'package:narrative_data_app/data/journey_rules.dart';
import 'package:narrative_data_app/data/settlements.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/models/story_node.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/providers/story_providers.dart';
import 'package:narrative_data_app/screens/full_map_screen.dart';
import 'package:narrative_data_app/screens/harbor_screen.dart';
import 'package:narrative_data_app/screens/land_crossing_screen.dart'
    show landCrossingRandomProvider;
import 'package:narrative_data_app/screens/story_player_screen.dart';
import 'package:narrative_data_app/screens/voyage_screen.dart';

import 'support/pump.dart';
import 'support/mocks.dart';

Map<String, dynamic> _data(String name) =>
    json.decode(File('assets/gamedata/$name.json').readAsStringSync())
        as Map<String, dynamic>;

/// The first settle of a test waits for the game data to load; the later
/// ones only let the screen catch up.
final _warmed = Expando<bool>();

Future<void> _settle(WidgetTester tester) async {
  final first = _warmed[tester] == null;
  _warmed[tester] = true;
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(Duration(milliseconds: first ? 100 : 30)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  // A reward card waits for its button (it does not go by itself).
  while (find.byKey(const Key('reward_button')).evaluate().isNotEmpty) {
    await tester.tap(find.byKey(const Key('reward_button')));
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
}

/// Lets a notice (a few seconds on screen, over everything) go.
Future<void> _waitOutNotices(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
  await _settle(tester);
  // A reward card waits for its button (it does not go by itself).
  while (find.byKey(const Key('reward_button')).evaluate().isNotEmpty) {
    await tester.tap(find.byKey(const Key('reward_button')));
    await _settle(tester);
  }
  // A clans' offer waiting opens on its own and must be taken (v1.556):
  // the first suitor that is not a risky card, as a player would.
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  for (var i = 0; i < 10; i++) {
    final offer = container.read(playerSessionProvider).clanOffer;
    final banners = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key as ValueKey<String>).value.startsWith('offer_suitor_'),
    );
    if (offer == null || banners.evaluate().isEmpty) break;
    final suitor = offer.suitors.firstWhere((s) => !s.risky);
    final banner = find.byKey(Key('offer_suitor_${suitor.factionId}'));
    await tester.ensureVisible(banner);
    await tester.tap(banner);
    await tester.pump();
    final take = find.byKey(const Key('offer_take_button'));
    await tester.ensureVisible(take);
    await tester.tap(take);
    await _settle(tester);
    await tester.tap(find.byKey(const Key('offer_confirm_accept')));
    await _settle(tester);
    while (find.byKey(const Key('reward_button')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('reward_button')));
      await _settle(tester);
    }
  }
}

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

StoryNode _node(Map<String, dynamic> settlement) => StoryNode.fromJson('n', {
  'id': 'n',
  'description': '',
  'choices': [],
  'settlement': settlement,
});

Map<String, dynamic> _story() =>
    json.decode(File('assets/Cleaned_Narrative_DAG.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final ports = _data('ports');
  final houses = _data('houses');
  final companions = _data('companions');

  group('where the party stands', () {
    const camp = {'kind': 'camp', 'name': 'The Cove Camp'};
    const town = {'kind': 'town', 'name': 'The Ashen Quarter'};

    test('at the camp is a camp scene, not a detour from it', () {
      expect(storyAtCamp(_node(camp), inExcursion: false), isTrue);
      expect(storyAtCamp(_node(camp), inExcursion: true), isFalse);
      expect(storyAtCamp(_node(town), inExcursion: false), isFalse);
      expect(storyAtCamp(null, inExcursion: false), isFalse);
    });

    test('the camp, the ship sailed out, the story away, or no camp yet', () {
      CampPresence presence(
        int chapter,
        bool atCamp,
        String port, {
        bool founded = true,
      }) => campPresenceFor(
        chapter: chapter,
        atCampScene: atCamp,
        campFounded: founded,
        ports: ports,
        savedPortId: port,
      );
      expect(presence(2, false, ''), CampPresence.notYet);
      // Landed on the shore of chapter 3, the camp is not set up yet.
      expect(presence(3, false, '', founded: false), CampPresence.notYet);
      expect(presence(3, false, ''), CampPresence.away);
      expect(presence(3, true, ''), CampPresence.atCamp);
      expect(presence(3, true, 'port_ashen_landing'), CampPresence.atCamp);
      expect(presence(3, true, 'port_smugglers_wharf'), CampPresence.sailedOut);
      expect(presence(4, false, 'port_drowned_stair'), CampPresence.away);
    });

    test('from a place once the camp stands, the party can go back to it', () {
      const place = {'kind': 'town', 'name': 'The Ashen Quarter', 'chapter': 3};
      const flags = ['camp_founded'];
      expect(
        canReturnToCampFrom(_node(place), inExcursion: false, flags: flags),
        isTrue,
      );
      expect(
        canReturnToCampFrom(_node(place), inExcursion: false, flags: const []),
        isFalse,
      );
      expect(
        canReturnToCampFrom(_node(place), inExcursion: true, flags: flags),
        isFalse,
      );
      expect(
        canReturnToCampFrom(_node(camp), inExcursion: false, flags: flags),
        isFalse,
      );
      // A town of the straight road (no chapter of its own) is the story's.
      expect(
        canReturnToCampFrom(_node(town), inExcursion: false, flags: flags),
        isFalse,
      );
      // The party is at the camp when the story is.
      expect(partyAtCamp(_node(camp), inExcursion: false), isTrue);
      expect(partyAtCamp(_node(place), inExcursion: false), isFalse);
    });

    test('a town is a walk from the camp, or a voyage to its landing', () {
      final story = _story();
      final nodes = (story['nodes'] ?? story) as Map<String, dynamic>;
      String? landing(String id) => landingPortIdFor(
        StoryNode.fromJson(id, nodes[id] as Map<String, dynamic>).settlement,
        ports,
      );
      expect(landing('3005'), isNull);
      expect(landing('5010'), 'port_drowned_stair');
      expect(landing('6010'), 'port_black_reliquary');
    });
  });

  group('the camp\'s works', () {
    test('Kelda\'s hall waits for Kelda; the rest are for everyone', () {
      final hall = houses['keldas_hall'] as Map<String, dynamic>;
      expect(hall['requiredAllyId'], 'kelda');
      expect(houseDiscovered(hall, const []), isFalse);
      expect(houseDiscovered(hall, const ['kelda']), isTrue);
      expect(
        houseDiscovered(
          houses['barracks_annex'] as Map<String, dynamic>,
          const [],
        ),
        isTrue,
      );
      // Every house tied to an ally names a real companion.
      for (final entry in houses.entries) {
        final allyId =
            (entry.value as Map<String, dynamic>)['requiredAllyId'] ?? '';
        if (allyId == '') continue;
        expect(companions.containsKey(allyId), isTrue, reason: entry.key);
      }
    });

    test('the harbor is a house of its own, in both languages', () {
      final harbor = houses[harborHouseId] as Map<String, dynamic>;
      // The story's grant pays for it: materials, no gold (harbour.dart).
      expect(harbor['buildCost'], 0);
      expect(harbor['materialCost'], isNotEmpty);
      expect(harbor['houseName_fr'], isNotEmpty);
      expect(harbor['description_fr'], isNotEmpty);
    });
  });

  testWidgets('the camp is the base: a place found, walked to and back, '
      'and the main quest once the chapter is explored', (tester) async {
    mockTts();
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(420, 1400));

    // The road's crossing (land_crossing.dart) goes the same way every run.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [landCrossingRandomProvider.overrideWithValue(Random(7))],
        child: const MyApp(),
      ),
    );
    await _settle(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    final notifier = container.read(playerSessionProvider.notifier);
    final play = container.read(storyPlayProvider.notifier);
    await tester.runAsync(
      () => notifier.loadSession(
        PlayerSession.fromJson({
          'characterName': 'Maren',
          'raceId': 'human',
          'professionId': 'warrior',
          'gold': 600,
          'enemyKillCounts': <String, dynamic>{},
          // The Eel is out at the wharf when the story comes home.
          'currentPortId': 'port_smugglers_wharf',
        }),
      ),
    );
    play.jumpTo('3001');
    await _settle(tester);
    await tester.tap(find.byKey(const Key('menu_continue')));
    await _settle(tester);
    expect(_tab('Journey'), findsOneWidget);

    // Landed on the shore, the camp is not set up yet: its tab says what
    // it will be, and there is no way "back" to it.
    await tester.tap(_tab('Camp'));
    await _settle(tester);
    expect(find.textContaining('Your camp is set up'), findsOneWidget);
    expect(find.byKey(const Key('camp_return')), findsNothing);
    expect(find.byKey(const Key('chapter_card')), findsNothing);
    await tester.tap(_tab('Journey'));
    await _settle(tester);
    await _waitOutNotices(tester);

    // Setting up camp opens it: the Story tab closes, the camp opens with
    // its scene and its chapter, and the Eel is back in the cove.
    // (Under the Story tab: the Journey tab shows the same way on.)
    // (The reader is no tab of the game, v1.201: the choice is taken the
    // way the Journey's step takes it.)
    final reader = tester.element(
      find.byType(StoryPlayerScreen, skipOffstage: false),
    );
    final setUp = container
        .read(storyDataProvider)
        .value!
        .nodeFor(container.read(storyPlayProvider).currentNodeId)!
        .choices
        .firstWhere((c) => c.text == 'Take stock of the shore');
    final settingUp = takeStoryChoice(reader, reader as WidgetRef, setUp);
    await _settle(tester);
    await tester.runAsync(() => settingUp);
    await _settle(tester);
    if (container.read(storyPlayProvider).isInExcursion) {
      play.jumpTo('3001_camp');
      await _settle(tester);
    }
    expect(container.read(storyPlayProvider).currentNodeId, '3001_camp');
    expect(
      container.read(playerSessionProvider).flags,
      contains(campFoundedFlag),
    );
    expect(_tab('Journey'), findsNothing);
    // Founding the camp gives the chapter's quest, taken on at once: a
    // main quest is never left for later (Wave 6).
    expect(find.text('Accept'), findsNothing);
    expect(
      container.read(playerSessionProvider).activeQuestIds,
      contains('q_ch3_the_high_wardens_fall'),
    );
    await _waitOutNotices(tester);
    expect(find.text('Back at the fire'), findsOneWidget);
    expect(find.byKey(const Key('chapter_card')), findsOneWidget);
    expect(find.text('Explored: 0 of 8'), findsOneWidget);
    // The main quest reads as a checklist: the place to visit is a line
    // that leads to the Road, with the steps left under the way in.
    expect(find.text('Visit The Ashen Quarter ›'), findsOneWidget);
    expect(find.byKey(const Key('main_quest_steps_left')), findsOneWidget);
    expect(find.textContaining('No place found yet'), findsOneWidget);
    FilledButton mainQuest() => tester.widget<FilledButton>(
      find.byKey(const Key('main_quest_3002'), skipOffstage: false),
    );
    expect(mainQuest().onPressed, isNull);
    expect(
      container.read(playerSessionProvider).currentPortId,
      'port_ashen_landing',
    );
    // Kelda's hall is not on offer before Kelda joins.
    expect(find.text("Kelda's Hall"), findsNothing);
    // The founding hands over the harbour's materials, and the harbour is
    // the camp's first work (harbour.dart).
    expect(
      container
          .read(playerSessionProvider)
          .inventoryItemIds
          .where((id) => id == 'material_timber'),
      hasLength(4),
    );
    expect(find.byKey(const Key('camp_harbour_first')), findsOneWidget);

    // The harbour sits in the Sea tab: what it would give until built,
    // then one tap away.
    await tester.ensureVisible(find.byKey(const Key('camp_tab_sea')));
    await tester.tap(find.byKey(const Key('camp_tab_sea')));
    await _settle(tester);
    // The camp's list builds lazily: scroll it to the card.
    final campList = find
        .ancestor(
          of: find.byKey(const Key('camp_tab_sea')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.byKey(const Key('camp_harbor_locked')),
      200,
      scrollable: campList,
    );
    expect(find.byKey(const Key('camp_harbor_locked')), findsOneWidget);
    await tester.runAsync(() => notifier.buildHouse(harborHouseId, 250));
    await _settle(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('camp_harbor')),
      200,
      scrollable: campList,
    );
    expect(find.byKey(const Key('camp_harbour_first')), findsNothing);
    await tester.tap(find.byKey(const Key('camp_harbor')));
    await _settle(tester);
    expect(find.byType(HarborScreen), findsOneWidget);
    // The shipwright's parts come below the yard (the list builds lazily).
    await tester.scrollUntilVisible(
      find.text('Shipwright'),
      300,
      scrollable: find.descendant(
        of: find.byType(HarborScreen),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Shipwright'), findsOneWidget);
    await tester.pageBack();
    await _settle(tester);
    await tester.ensureVisible(find.byKey(const Key('camp_tab_road')));
    await tester.tap(find.byKey(const Key('camp_tab_road')));
    await _settle(tester);

    // Sailed out to another port, the camp gives way to the ship until she
    // sails back; the story stays closed meanwhile.
    await tester.runAsync(() => notifier.arriveAtPort('port_smugglers_wharf'));
    await _settle(tester);
    expect(find.byKey(const Key('chapter_card')), findsNothing);
    expect(find.textContaining("Ashore at Smugglers’ Wharf"), findsOneWidget);
    expect(find.byKey(const Key('ship_sail_home')), findsOneWidget);
    expect(_tab('Ship'), findsOneWidget);
    expect(_tab('Journey'), findsNothing);
    await tester.runAsync(() => notifier.arriveAtPort('port_ashen_landing'));
    await _settle(tester);
    expect(find.byKey(const Key('chapter_card')), findsOneWidget);

    // An expedition has found the Ashen Quarter: it is on the camp's list,
    // a walk away.
    await tester.runAsync(
      () => notifier.loadSession(
        container
            .read(playerSessionProvider)
            .copyWith(
              flags: [
                ...container.read(playerSessionProvider).flags,
                placeFoundFlag('3005'),
              ],
            ),
      ),
    );
    await _settle(tester);
    expect(find.byKey(const Key('place_3005')), findsOneWidget);
    expect(find.textContaining('No place found yet'), findsNothing);
    // Grosh is in the Quarter: the camp says someone there might join.
    expect(find.byKey(const Key('companion_hint_3005')), findsOneWidget);
    expect(
      find.text(
        'Word at the fire: someone in The Ashen Quarter '
        'might join you.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('place_companion_3005')), findsOneWidget);

    // "On the map": the full map opens on the place with its offer up.
    await tester.ensureVisible(find.byKey(const Key('map_3005')));
    await tester.tap(find.byKey(const Key('map_3005')));
    await _settle(tester);
    expect(find.byType(FullMapScreen), findsOneWidget);
    expect(find.byKey(const Key('map_place_sheet')), findsOneWidget);
    await tester.tap(find.byKey(const Key('map_cancel')));
    await _settle(tester);
    await tester.pageBack();
    await _settle(tester);
    expect(find.byType(FullMapScreen), findsNothing);

    // Going there: the road may hold something first; the story plays it,
    // then arrives. A walk between places is two watches and a ration.
    int clock() {
      final session = container.read(playerSessionProvider);
      return session.day * 4 + session.watch;
    }

    int rations() => container.read(playerSessionProvider).provisions;
    var clockBefore = clock();
    var rationsBefore = rations();
    await tester.tap(find.byKey(const Key('go_3005')));
    await _settle(tester);
    expect(clock(), clockBefore + walkWatches);
    expect(rations(), rationsBefore - 1);
    if (container.read(storyPlayProvider).isInExcursion) {
      play.jumpTo('3005');
      await _settle(tester);
    }
    expect(container.read(storyPlayProvider).currentNodeId, '3005');
    expect(_tab('Journey'), findsOneWidget);
    await _waitOutNotices(tester);
    if (find.text('Go in', skipOffstage: false).evaluate().isNotEmpty) {
      await tester.tap(find.text('Go in', skipOffstage: false));
      await _settle(tester);
    }
    // The town's scene is read once, then the town opens behind Enter.
    if (find.byKey(const Key('hub_enter')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('hub_enter')));
      await _settle(tester);
    }
    // In the town, the camp is a walk back; no other place is known yet.
    expect(find.byKey(const Key('town_back_to_camp')), findsOneWidget);
    expect(find.byKey(const Key('place_travel_on')), findsNothing);
    expect(_tab('Ship'), findsNothing);
    await tester.tap(_tab('Camp'));
    await _settle(tester);
    expect(find.byKey(const Key('camp_return')), findsOneWidget);

    // Back to the camp: the story stands there again, and the Quarter has
    // been visited.
    await tester.tap(find.byKey(const Key('camp_return')));
    await _settle(tester);
    if (container.read(storyPlayProvider).isInExcursion) {
      play.jumpTo('3001_camp');
      await _settle(tester);
    }
    expect(container.read(storyPlayProvider).currentNodeId, '3001_camp');
    await _waitOutNotices(tester);
    expect(_tab('Journey'), findsNothing);
    expect(find.text('Visit The Ashen Quarter first.'), findsNothing);

    // A village is a place like the town: a walk back to the camp, and on
    // to the Quarter the party knows.
    await tester.runAsync(
      () => notifier.loadSession(
        container
            .read(playerSessionProvider)
            .copyWith(
              flags: [
                ...container.read(playerSessionProvider).flags,
                placeFoundFlag('3100'),
              ],
            ),
      ),
    );
    await _settle(tester);
    await tester.ensureVisible(find.byKey(const Key('go_3100')));
    await tester.tap(find.byKey(const Key('go_3100')));
    await _settle(tester);
    if (container.read(storyPlayProvider).isInExcursion) {
      play.jumpTo('3100');
      await _settle(tester);
    }
    expect(container.read(storyPlayProvider).currentNodeId, '3100');
    await _waitOutNotices(tester);
    // The village's first visit says what a place is, like the town's.
    expect(find.text('Go in', skipOffstage: false), findsOneWidget);
    await tester.tap(find.text('Go in', skipOffstage: false));
    await _settle(tester);
    if (find.byKey(const Key('hub_enter')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('hub_enter')));
      await _settle(tester);
    }
    expect(find.byKey(const Key('town_back_to_camp')), findsOneWidget);
    expect(find.byKey(const Key('place_travel_on')), findsOneWidget);
    await tester.tap(find.byKey(const Key('town_back_to_camp')));
    await _settle(tester);
    if (container.read(storyPlayProvider).isInExcursion) {
      play.jumpTo('3001_camp');
      await _settle(tester);
    }
    expect(container.read(storyPlayProvider).currentNodeId, '3001_camp');
    await _waitOutNotices(tester);

    // Explored enough (the shore's two expeditions, six things done in
    // the town), the main quest opens.
    await tester.runAsync(
      () => notifier.loadSession(
        container
            .read(playerSessionProvider)
            .copyWith(
              completedZoneIds: const ['z_cinder_row', 'z_scaffold_yards'],
              flags: [
                ...container.read(playerSessionProvider).flags,
                'hub_3005_oath',
                'hub_3005_wisp',
                'hub_3005_acolyte',
                'hub_3005_relic',
                'hub_3005_golem',
                'hub_3005_stalker',
              ],
            ),
      ),
    );
    await _settle(tester);
    expect(find.text('Explored: 8 of 8'), findsOneWidget);
    // Nobody in the Quarter shows a stranger the way to the Spire: the
    // party has to see some of the chapter's quests through first.
    expect(find.text('Quests completed: 0 of 2'), findsOneWidget);
    expect(mainQuest().onPressed, isNull);
    await tester.runAsync(
      () => notifier.loadSession(
        container
            .read(playerSessionProvider)
            .copyWith(
              completedQuestIds: const ['q_ch3_ashen_oath', 'q_ch3_void_relic'],
            ),
      ),
    );
    await _settle(tester);
    expect(find.text('Quests completed: 2 of 2'), findsOneWidget);
    expect(mainQuest().onPressed, isNotNull);
    await tester.ensureVisible(find.byKey(const Key('main_quest_3002')));
    // Setting out on foot is the same walk, taken once.
    clockBefore = clock();
    rationsBefore = rations();
    await tester.tap(find.byKey(const Key('main_quest_3002')));
    await _settle(tester);
    // The road to the Quarter is crossed first, a day an event, on its own
    // screen (land_crossing.dart); the crossing is the walk there.
    for (var day = 0; day < 10; day++) {
      final choice = find.byWidgetPredicate(
        (w) =>
            w is FilledButton &&
            w.key is ValueKey<String> &&
            (w.key as ValueKey<String>).value.startsWith('crossing_choice_') &&
            w.onPressed != null,
      );
      if (choice.evaluate().isEmpty) break;
      await tester.runAsync(() async {
        await tester.tap(choice.first);
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      // A check's die tumbles under the choices and lands before the
      // outcome (d20_roll.dart): its tumble, then the sum read.
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 1000));
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await _settle(tester);
      if (find.byKey(const Key('crossing_next')).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const Key('crossing_next')));
        await _settle(tester);
      }
    }
    await tester.tap(find.byKey(const Key('crossing_done')));
    await _settle(tester);
    expect(clock(), greaterThanOrEqualTo(clockBefore + 4));
    expect(rations(), rationsBefore);
    if (container.read(storyPlayProvider).isInExcursion) {
      play.jumpTo('3002');
      await _settle(tester);
    }
    expect(container.read(storyPlayProvider).currentNodeId, '3002');
    expect(_tab('Journey'), findsOneWidget);
    await _waitOutNotices(tester);

    // A chapter later, the Drowned Cloister is across the water: going
    // there is a voyage.
    await tester.runAsync(
      () => notifier.loadSession(
        container
            .read(playerSessionProvider)
            .copyWith(
              flags: [
                ...container.read(playerSessionProvider).flags,
                placeFoundFlag('5010'),
              ],
            ),
      ),
    );
    play.jumpTo('4999_camp');
    await _settle(tester);
    await _waitOutNotices(tester);
    expect(find.byKey(const Key('place_5010')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('go_5010')));
    await tester.tap(find.byKey(const Key('go_5010')));
    await _settle(tester);
    expect(find.byType(VoyageScreen), findsOneWidget);
    expect(
      container.read(playerSessionProvider).currentPortId,
      'port_ashen_landing',
    );
    await tester.pump(const Duration(seconds: 5));
  });
}
