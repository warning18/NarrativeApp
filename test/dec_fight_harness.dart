// A Tower fight set up by hand for the December review's fight tests: the
// hero's die, its session, the foes and the modifiers are the test's (one
// fight per testWidgets).
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/fight_snapshot_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart'
    show TowerNight;

import 'skill_fight_harness.dart'
    show gamedata, pumpUntil, settle, shows, tapWhenEnabled;
import 'support/mocks.dart';
import 'support/pump.dart';

const slashFace = {'faceName': 'Slash', 'type': 'Attack', 'value': 1};
const guardFace = {'faceName': 'Guard', 'type': 'Defend', 'value': 5};
const healFace = {'faceName': 'Mend', 'type': 'Heal', 'value': 1};
const manaFace = {'faceName': 'Focus', 'type': 'Mana', 'value': 1};

/// A foe that only strikes, too sturdy to fall ([changes] over it).
Map<String, dynamic> sturdyFoe([Map<String, dynamic> changes = const {}]) => {
      ...gamedata('enemies.json')['slum_thug'] as Map<String, dynamic>,
      'maxHealth': 900,
      'reaction': '',
      'skillMoves': <dynamic>[],
      ...changes,
    };

/// One move a foe always makes.
Map<String, dynamic> always(String skillId) => {
      'skillID': skillId,
      'condition': 'Chance',
      'requiredElement': 'None',
      'chance': 100,
      'healthThreshold': 0,
      'priority': 9,
    };

class DecFight {
  DecFight(this.tester, this.container);
  final WidgetTester tester;
  final ProviderContainer container;
  final rounds = <int>[];
  bool? won;

  Map<String, String> get _now => container.read(fightSnapshotProvider).read()!;
  int get health => int.parse(_now['hero']!.split('/').first);
  int get mana => int.parse(_now['mana']!.split('/').first);
  int get round => int.parse(_now['round']!);
  String get dice => _now['dice']!;

  /// Where the hero's number comes from (strike_parts.dart), or null.
  String? get strike => _now['strike'];

  /// Rolls, up to the decision (Confirm up).
  Future<void> roll() async {
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
  }

  /// Confirms and waits for the next round (or the fight's end).
  Future<void> confirm() async {
    final from = round;
    await tapWhenEnabled(tester, 'Confirm');
    await tester.pump();
    await nextRound(from);
  }

  /// Waits for the round after [from], or for the fight's end.
  Future<void> nextRound(int from) async {
    for (var i = 0; i < 4 && won == null && round <= from; i++) {
      await pumpUntil(tester, () => won != null || round > from);
    }
    await settle(tester);
  }

  Future<void> end() => tester.pump(const Duration(seconds: 3));
}

/// Enters a Tower fight of [professionId] with a die of [faces] against
/// [foes].
Future<DecFight> enterDecFight(
  WidgetTester tester, {
  required String professionId,
  required List<Map<String, dynamic>> faces,
  required List<Map<String, dynamic>> foes,
  EncounterModifiers modifiers = const EncounterModifiers(
    tower: true,
    calmOpening: true,
    towerFloor: 20,
  ),
  Map<String, dynamic> session = const {},
  int seed = 7,
}) async {
  mockTts();
  // The game data an earlier test of the file loaded came in its own zone:
  // read again here.
  rootBundle.clear();
  SharedPreferences.setMockInitialValues({
    'combat_dice_speed': 'quad',
    'gamedb_dice': jsonEncode({
      ...gamedata('dice.json'),
      'dec_die': {
        'diceName': 'dec_die',
        'numberOfFaces': faces.length,
        'faces': faces,
      },
    }),
  });
  usePhone(tester, const Size(600, 1600));
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [fightRandomProvider.overrideWithValue(() => Random(seed))],
      child: const MyApp(),
    ),
  );
  await settle(tester);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  await tester.runAsync(
    () => container.read(playerSessionProvider.notifier).loadSession(
          PlayerSession.fromJson({
            'raceId': 'human',
            'professionId': professionId,
            'ownedDiceIds': ['dec_die'],
            'equippedDiceId': 'dec_die',
            'maxHealth': 400,
            'currentHealth': 400,
            ...session,
          }),
        ),
  );
  final fight = DecFight(tester, container);
  tester.state<NavigatorState>(find.byType(Navigator).first).push(
        MaterialPageRoute<bool>(
          builder: (_) => TowerNight(
            floor: 5,
            frames: false,
            sky: true,
            drift: false,
            child: FightScreen(
              enemyId: 'foe_0',
              enemy: foes.first,
              additionalEnemyIds: [
                for (var i = 1; i < foes.length; i++) 'foe_$i',
              ],
              additionalEnemies: {
                for (var i = 1; i < foes.length; i++) 'foe_$i': foes[i],
              },
              modifiers: modifiers,
              onRound: fight.rounds.add,
              onFinished: (won) => fight.won = won,
            ),
          ),
        ),
      );
  // The page before the fight, while there is one (gone in v2.10.522).
  await pumpUntil(tester, () => shows('Enter Battle') || shows('Roll Dice'));
  // A boss's entrance takes the first press (it ends it).
  for (var i = 0; i < 4 && shows('Enter Battle'); i++) {
    await tester.tap(find.text('Enter Battle'));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await settle(tester);
  await pumpUntil(tester, () => shows('Roll Dice'));
  return fight;
}
