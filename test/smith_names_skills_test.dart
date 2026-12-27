// The paid smith's lists name the skill a face plays (#1842, the smiths'
// line): "Attack 1" for a face that casts a skill sold a hone the player
// would not have paid for. The hone itself, its price and its count are as
// they were.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/dice_faces.dart';
import 'package:narrative_data_app/data/tower/tower_coin_sink.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_blood_picker.dart';
import 'package:narrative_data_app/screens/tower/tower_store_menu.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final run = towerStart(
    seed: 1,
    raceId: 'human',
    professionId: 'warrior',
    clanId: 'vigil',
    unlocksOwned: 0,
    events: towerEventsLive,
    rules: towerRulesLive,
    data: data,
  );

  test('the skills told are the ones the die in play holds', () {
    final hero = towerHeroOf(run, data);
    final held = towerSmithSkillsOf(run, data, 0);
    expect(held, hero.diceSkillAssignments);
    expect(held.values.where((s) => s.isNotEmpty), isNotEmpty);
    expect(towerSmithSkillsOf(run, data, 99), isEmpty);
  });

  const skill = 'warrior_thornwall';
  final name = skillDisplayName(skill, language: AppLanguage.en);
  List<TowerSmithFace> faces(int die) => [
    for (var f = 0; f < 2; f++)
      (face: f, type: 'Attack', value: 1, honesLeft: 1),
  ];
  Map<String, String> skills(int die) => {'0': skill};

  Future<void> open(
    WidgetTester tester,
    void Function(BuildContext context) onOpen,
    Widget? body,
  ) async {
    SharedPreferences.setMockInitialValues({'app_language': 'en'});
    usePhone(tester, const Size(320, 640));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body:
                body ??
                Builder(
                  builder: (context) => TextButton(
                    key: const Key('open'),
                    onPressed: () => onOpen(context),
                    child: const Text('open'),
                  ),
                ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the smith\'s list names the skill, then the face under it', (
    tester,
  ) async {
    const smith = TowerStoreGood(
      kind: TowerStoreGoodKind.smith,
      id: 'smith',
      price: 4,
      amount: 1,
      soldOut: false,
      affordable: true,
    );
    await open(
      tester,
      (_) {},
      TowerStoreMenu(
        goods: const [smith],
        wallet: 99,
        smithDice: const [(index: 0, name: 'Die')],
        smithFaces: faces,
        smithSkills: skills,
      ),
    );
    await tester.tap(find.byKey(const Key('tower_good_smith')));
    await tester.pumpAndSettle();
    expect(find.text('1 · $name (Attack 1)'), findsOneWidget);
    expect(find.text('2 · Attack 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the blood price\'s list names it too', (tester) async {
    await open(
      tester,
      (context) => showTowerBloodPicker(
        context,
        title: 'The blood price',
        price: '1 max health',
        dice: const [(index: 0, name: 'Die')],
        faces: faces,
        skills: skills,
      ),
      null,
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
    expect(find.text(name), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
