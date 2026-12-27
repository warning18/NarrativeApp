// Fewer presses of "Continue" (v1.176): a scene whose only way on just
// moves the story on is read on the way to the next one, and a line an
// earlier choice earned says which choice it was (an echo).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/echoes.dart';
import 'package:narrative_data_app/data/geography.dart';
import 'package:narrative_data_app/data/journey_rules.dart';
import 'package:narrative_data_app/data/scene_flow.dart';
import 'package:narrative_data_app/data/story_repository.dart';
import 'package:narrative_data_app/models/story_node.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/story_player_screen.dart'
    show composeNarration, composeNarrationParts;

StoryData _story() {
  final raw = jsonDecode(
    File('assets/Cleaned_Narrative_DAG.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  return StoryData({
    for (final entry in raw.entries)
      entry.key: StoryNode.fromJson(
        entry.key,
        entry.value as Map<String, dynamic>,
      ),
  });
}

StoryNode _node(
  String id,
  List<Map<String, dynamic>> choices, [
  Map<String, dynamic> extra = const {},
]) =>
    StoryNode.fromJson(id, {
      'description': 'Scene $id.',
      'choices': choices,
      ...extra,
    });

void main() {
  group('where a way really lands (v1.224)', () {
    StoryNode plain(String id, String to) => _node(id, [
          {'text': 'On', 'next_id': to},
        ]);
    final story = StoryData({
      'a': plain('a', 'b'),
      'b': plain('b', 'c'),
      'c': plain('c', 'd'),
      'd': _node('d', [
        {'text': 'Left', 'next_id': 'e'},
        {'text': 'Right', 'next_id': 'f'},
      ]),
    });

    test('the plain scenes passed on the way are walked through', () {
      // a and b are read through (at most two), c is where the story stands.
      expect(readThroughEnd('a', nodeFor: story.nodeFor, flags: const []), 'c');
      expect(readThroughEnd('b', nodeFor: story.nodeFor, flags: const []), 'd');
      // A real stop is where the party lands.
      expect(readThroughEnd('d', nodeFor: story.nodeFor, flags: const []), 'd');
    });

    test('the flags a passed scene sets count for the next one', () {
      // a notes "met" on its way on; b's only way on shows only to those
      // who met, so with the flag carried the story reads on through b.
      final flagged = StoryData({
        'a': _node('a', [
          {
            'text': 'On',
            'next_id': 'b',
            'flagsToAdd': ['met'],
          },
        ]),
        'b': _node('b', [
          {
            'text': 'On',
            'next_id': 'c',
            'showIfFlags': ['met'],
          },
        ]),
        'c': _node('c', [
          {'text': 'Left', 'next_id': 'd'},
          {'text': 'Right', 'next_id': 'e'},
        ]),
      });
      expect(
        readThroughEnd(
          'a',
          nodeFor: flagged.nodeFor,
          flags: const [],
          hidden: (c, held) => c.isHiddenFor(held),
        ),
        'c',
      );
      // Without carrying the flag b would have no way on and be a stop.
      expect(
        readThroughEnd(
          'b',
          nodeFor: flagged.nodeFor,
          flags: const [],
          hidden: (c, held) => c.isHiddenFor(held),
        ),
        'b',
      );
    });

    test('a road, a way not yet takeable and an unknown scene stop it', () {
      expect(
        readThroughEnd(
          'a',
          nodeFor: story.nodeFor,
          flags: const [],
          travels: (from, to) => to == 'c',
        ),
        'b',
      );
      expect(
        readThroughEnd(
          'a',
          nodeFor: story.nodeFor,
          flags: const [],
          blocked: (way, held) => way.nextId == 'b',
        ),
        'a',
      );
      expect(
        readThroughEnd('zz', nodeFor: story.nodeFor, flags: const []),
        'zz',
      );
    });
  });

  group('a plain way on', () {
    test('moves on and may leave a mark, nothing more', () {
      StoryChoice c(Map<String, dynamic> json) =>
          StoryChoice.fromJson({'text': 'Go', 'next_id': 'b', ...json});
      expect(isPlainGoOn(c({})), isTrue);
      expect(
        isPlainGoOn(
          c({
            'flagsToAdd': ['seen'],
          }),
        ),
        isTrue,
      );
      for (final mechanic in <Map<String, dynamic>>[
        {'goldMod': 5},
        {'healAmount': -5},
        {'alignmentMod': 1},
        {'triggerEnemyId': 'harbor_rat'},
        {'checkAbility': 'wisdom'},
        {'unlockShopId': 's'},
        {'mainQuest': true},
        {'travelPlaceId': '3100'},
        {'shipBattleId': 'raider_skiff'},
        {'next_id': 'END'},
      ]) {
        expect(isPlainGoOn(c(mechanic)), isFalse, reason: '$mechanic');
      }
    });

    test('a place, a timed scene or a real choice is a stop', () {
      final plain = _node('a', [
        {
          'text': 'On',
          'next_id': 'b',
          'flagsToAdd': ['x'],
        },
      ]);
      expect(passThroughChoiceOf(plain, const [])?.nextId, 'b');
      // A page of a scene told in two pages is a stop: the player turns it.
      final page = _node(
        'a',
        [
          {'text': 'Continue', 'next_id': 'b'},
        ],
        {'page_turn': true},
      );
      expect(page.pageTurn, isTrue);
      expect(passThroughChoiceOf(page, const []), isNull);
      expect(StoryNode.fromJson('a', page.toJson()).pageTurn, isTrue);
      expect(
        passThroughChoiceOf(
          _node(
            'a',
            [
              {'text': 'On', 'next_id': 'b'},
            ],
            {
              'settlement': {'kind': 'town', 'name': 'Alster'},
            },
          ),
          const [],
        ),
        isNull,
      );
      expect(
        passThroughChoiceOf(
          _node(
            'a',
            [
              {'text': 'On', 'next_id': 'b'},
            ],
            {'time_limit': 10},
          ),
          const [],
        ),
        isNull,
      );
      expect(
        passThroughChoiceOf(
          _node('a', [
            {'text': 'Left', 'next_id': 'b'},
            {'text': 'Right', 'next_id': 'c'},
          ]),
          const [],
        ),
        isNull,
      );
    });

    test('a choice hidden from the party does not count as a way on', () {
      final node = _node('a', [
        {'text': 'On', 'next_id': 'b'},
        {
          'text': 'Later',
          'next_id': 'c',
          'showIfFlags': ['met'],
        },
      ]);
      expect(passThroughChoiceOf(node, const [])?.nextId, 'b');
      expect(passThroughChoiceOf(node, const ['met']), isNull);
    });

    test('a way on that takes the road to another place is a stop', () {
      // A way from the White Wells (1200) on to Saltmouth (2001) is a step
      // on the road: a ration, a watch and what the road holds, never a
      // page turned.
      final leaving = _node('1200', [
        {'text': 'On to the coast', 'next_id': '2001'},
      ]);
      expect(isPlainGoOn(leaving.choices.single), isTrue);
      expect(isRoadStep('1200', '2001'), isTrue);
      expect(passThroughChoiceOf(leaving, const []), isNull);
      // Saltmouth is one place since v1.536: the wharf's way to the Eel's
      // berth is a walk in its streets, read through.
      final story = _story();
      final paid = story.nodeFor('2040_paid')!;
      expect(paid.choices.single.nextId, '2900');
      expect(passThroughChoiceOf(paid, const [])?.nextId, '2900');
      for (final node in story.nodes.values) {
        final way = passThroughChoiceOf(node, const []);
        if (way == null) continue;
        expect(isRoadStep(node.id, way.nextId), isFalse, reason: node.id);
      }
    });

    test(
        'with the world known, a way to another district of the same city '
        'reads through; one that leaves the city is a stop (v1.209)', () {
      // A gate scene filed under the White Wells' landmark (1200) and
      // Saltmouth's wharf (2015_dockside): two landmarks, which the
      // world's places below may put in one city or two.
      final gate = _node(
        '1200',
        [
          {'text': 'Down to the wharf', 'next_id': '2015_dockside'},
        ],
        {'location': 'gate'},
      );
      expect(isPlainGoOn(gate.choices.single), isTrue);
      // By landmark alone, a change of landmark is the road: a stop.
      expect(isRoadStep('1200', '2015_dockside'), isTrue);
      expect(passThroughChoiceOf(gate, const []), isNull);
      // With the world's places, the wharf is a district of the same
      // city: a walk through its streets, read through.
      final story = StoryData({
        gate.id: gate,
        '2015_dockside': _node('2015_dockside', const [], {
          'location': 'wharf',
        }),
      });
      final oneCity = Geography.parse(
        geography: {
          'old': {'level': 'continent', 'parent': '', 'name': 'Old'},
          'coast': {'level': 'country', 'parent': 'old', 'name': 'Coast'},
          'head': {
            'level': 'zone',
            'parent': 'coast',
            'biome': 'arid_coast',
            'name': 'Headland',
          },
          'saltmouth': {
            'level': 'location',
            'parent': 'head',
            'kind': 'city',
            'name': 'Saltmouth',
          },
          'gate': {'level': 'district', 'parent': 'saltmouth', 'name': 'Gate'},
          'wharf': {
            'level': 'district',
            'parent': 'saltmouth',
            'name': 'Wharf',
          },
        },
        biomes: const {},
      );
      expect(
        passThroughChoiceOf(
          gate,
          const [],
          travels: (a, b) => oneCity.travelsBetween(story, a, b),
        )?.nextId,
        '2015_dockside',
      );
      // Two locations: the road, a stop.
      final twoTowns = Geography.parse(
        geography: {
          'old': {'level': 'continent', 'parent': '', 'name': 'Old'},
          'coast': {'level': 'country', 'parent': 'old', 'name': 'Coast'},
          'head': {
            'level': 'zone',
            'parent': 'coast',
            'biome': 'arid_coast',
            'name': 'Headland',
          },
          'gate': {
            'level': 'location',
            'parent': 'head',
            'kind': 'town',
            'name': 'Gate',
          },
          'wharf': {
            'level': 'location',
            'parent': 'head',
            'kind': 'village',
            'name': 'Wharf',
          },
        },
        biomes: const {},
      );
      expect(
        passThroughChoiceOf(
          gate,
          const [],
          travels: (a, b) => twoTowns.travelsBetween(story, a, b),
        ),
        isNull,
      );
      // No world at all: back to the landmarks.
      expect(
        passThroughChoiceOf(
          gate,
          const [],
          travels: (a, b) => Geography.empty.travelsBetween(story, a, b),
        ),
        isNull,
      );
    });

    test('the story has scenes to read straight through, none a stop', () {
      final story = _story();
      final through = [
        for (final node in story.nodes.values)
          if (passThroughChoiceOf(node, const []) != null) node,
      ];
      expect(through.length, greaterThan(40));
      for (final node in through) {
        expect(node.settlement, isNull, reason: node.id);
        expect(isStoryEnding(node), isFalse, reason: node.id);
        expect(
          story.nodeFor(passThroughChoiceOf(node, const [])!.nextId),
          isNotNull,
          reason: node.id,
        );
      }
    });
  });

  group('echoes', () {
    final story = _story();
    PlayerSession session(List<String> flags) =>
        PlayerSession.fromJson({'flags': flags});

    test(
        'a flag set on the way through a plain scene is credited to the '
        'choice the player pressed', () {
      // 5003's "Confront them" leads into 5004, read straight through,
      // whose own way on sets court_fled.
      final cause = echoCause(story, 'court_fled');
      expect(cause, isNotNull);
      expect(cause!.text, 'Confront them');
      // A flag set by a real choice keeps that choice.
      expect(echoCause(story, 'toll_refused')!.text, 'Refuse and fight');
      expect(echoCause(story, 'no_such_flag'), isNull);
    });

    test(
        'the same scene, session and story read again give the same parts; '
        'a new session reads afresh', () {
      final altar = story.nodeFor('5004_altar')!;
      final fled = session(['court_fled']);
      final first = composeNarrationParts(altar, fled, story, french: false);
      expect(
        identical(
          composeNarrationParts(altar, fled, story, french: false),
          first,
        ),
        isTrue,
      );
      // Another language, another session: composed again, and right.
      final fr = composeNarrationParts(altar, fled, story, french: true);
      expect(identical(fr, first), isFalse);
      expect(fr.echoes.single.cause, 'Les affronter');
      final none = composeNarrationParts(
        altar,
        session(const []),
        story,
        french: false,
      );
      expect(none.echoes, isEmpty);
      // The kept parts can't be changed by a caller.
      expect(() => first.pages.add('x'), throwsUnsupportedError);
    });

    test('a scene sets its earned lines apart, with their choice', () {
      final altar = story.nodeFor('5004_altar')!;
      final whole = composeNarration(
        altar,
        session(['court_fled']),
        french: false,
      );
      final parts = composeNarrationParts(
        altar,
        session(['court_fled']),
        story,
        french: false,
      );
      expect(parts.echoes, hasLength(1));
      final echo = parts.echoes.single;
      expect(echo.nodeId, '5004_altar');
      expect(echo.flag, 'court_fled');
      expect(echo.cause, 'Confront them');
      expect(whole, contains(echo.line));
      expect(parts.text, isNot(contains(echo.line)));
      // In French too.
      final fr = composeNarrationParts(
        altar,
        session(['court_fled']),
        story,
        french: true,
      );
      expect(fr.echoes.single.cause, 'Les affronter');
      // Without the flag there is nothing to echo.
      expect(
        composeNarrationParts(
          altar,
          session(const []),
          story,
          french: false,
        ).echoes,
        isEmpty,
      );
    });

    test('a scene read through keeps its echoes apart, and reads whole', () {
      // 5004 (the Court's flight) is read on the way to the altar; its
      // memory of the floorboard is an echo of the sixteenth year.
      final flight = story.nodeFor('5004')!;
      expect(passThroughChoiceOf(flight, const []), isNotNull);
      final parts = composeNarrationParts(
        flight,
        session(['origin_board_good']),
        story,
        french: false,
      );
      expect(parts.echoes.single.flag, 'origin_board_good');
      final prelude = ScenePrelude(
        nodeId: flight.id,
        body: parts.text,
        echoes: parts.echoes,
      );
      expect(prelude.body, isNot(contains(parts.echoes.single.line)));
      expect(prelude.text, contains(parts.echoes.single.line));
      expect(prelude.text, startsWith(parts.text));
    });

    test('the journal finds a saved echo again', () {
      final key = echoKey('5004_altar', 'court_fled');
      expect(splitEchoKey(key), ('5004_altar', 'court_fled'));
      final echo = echoForKey(story, key, french: false);
      expect(echo, isNotNull);
      expect(echo!.cause, 'Confront them');
      expect(echo.line, isNotEmpty);
      expect(
        echoForKey(story, echoKey('5004_altar', 'nothing'), french: false),
        isNull,
      );
    });
  });
}
