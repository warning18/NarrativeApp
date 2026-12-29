// Guards Group 3 of the December review: what a choice costs or gives is said
// before the player accepts it. The large purse's health, a gear card's unique
// effect and what replacing a piece loses, a skill weaker on a Guard face, the
// stat a clan's stat card raises, and a spell line paid in health.
import 'package:flutter/material.dart';
import 'package:narrative_data_app/l10n/app_strings.dart' show trFor;
import 'package:narrative_data_app/widgets/ability_radar.dart'
    show abilityAbbrevKey;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';
import 'package:narrative_data_app/widgets/spells_panel.dart';

import 'package:narrative_data_app/screens/tower/tower_offer_view.dart'
    show towerStatCardChoicesOf;
import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

const _phone = Size(360, 800);

TowerRun _start(int seed) => towerStart(
    seed: seed, raceId: 'human', professionId: 'warrior', data: data152);

/// A loot table holding [offer] on floor 4, 5 health lost, [worn] on.
TowerRun _table(List<TowerReward> offer, {String? pouch, String? worn}) {
  final r = _start(1).copyWith(floor: 4, taken: {
    if (worn != null) 1: TowerReward(TowerRewardKind.gear, id: worn),
  }, gearKept: {
    if (worn != null) 1: true,
  });
  return r.copyWith(
      health: towerHeroOf(r, data152).maxHealth - 5,
      status: TowerStatus.choosing,
      table: TowerTableKind.loot,
      offer: offer,
      pouch: pouch);
}

/// The first climb where taking a skill from a pouch leaves it to be placed.
TowerRun _placing() {
  for (var seed = 1; seed < 60; seed++) {
    final r = _start(seed);
    final levelUp = r.copyWith(
        floor: 3,
        health: towerHeroOf(r, data152).maxHealth,
        status: TowerStatus.choosing,
        table: TowerTableKind.levelUp,
        offer: const []);
    for (var p = 0; p < 3; p++) {
      final open = towerOpenPouch(levelUp, data152, p);
      for (var i = 0; i < open.offer.length; i++) {
        if (open.offer[i].kind != TowerRewardKind.skill) continue;
        final next = towerPick(open, data152, i);
        if (towerLandingStepOf(next, data152) == TowerLandingStep.placeSkill) {
          return next;
        }
      }
    }
  }
  throw StateError('no climb with a skill to place');
}

const _shots = String.fromEnvironment('ROOT');

Future<Rig152> _open(WidgetTester tester, TowerRun run,
    {AppLanguage lang = AppLanguage.en, Size size = _phone}) async {
  rootBundle.clear();
  InkSprites.reset();
  await tester.pumpWidget(const SizedBox());
  final rig = Rig152(tester, _shots, lang);
  await rig.boot(runPrefs152(run), size: size);
  await rig.openTower();
  await rig.settle(16);
  return rig;
}

Future<void> _lift(WidgetTester tester, Rig152 rig) async {
  await tester.tap(find.byKey(const Key('tower_card_0')), warnIfMissed: false);
  await rig.settle(10);
}

/// The text of [key], or '' when it is not on screen (the placing step's
/// line shows only when something is lost).
String _text(WidgetTester tester, String key) {
  final f = find.byKey(Key(key));
  return f.evaluate().isEmpty ? '' : tester.widget<Text>(f).data!;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the large purse says the health it takes', (tester) async {
    final run = _table(const [
      TowerReward(TowerRewardKind.purse, id: towerPurseCatchId, amount: 6),
      TowerReward(TowerRewardKind.purse, amount: 2),
    ], pouch: TowerPouchKind.purse.name);
    final rig = await _open(tester, run);
    await _lift(tester, rig);
    final hero = towerHeroOf(run, data152);
    final n = (hero.maxHealth * towerPurseCatchShare)
        .round()
        .clamp(0, hero.currentHealth - 1);
    expect(n, greaterThan(0));
    expect(_text(tester, 'tower_card_cost'), '\u2212$n health');
  });

  testWidgets('a unique piece says its effect, and what a swap loses',
      (tester) async {
    final run = _table(const [
      TowerReward(TowerRewardKind.gear, id: 'siphon_wand'),
      TowerReward(TowerRewardKind.purse, amount: 2),
    ], worn: 'bloodthorn_blade');
    final rig = await _open(tester, run);
    await _lift(tester, rig);
    expect(_text(tester, 'tower_card_gear_effect'), startsWith('Unique'));
    await tester.fling(
        find.byKey(const Key('tower_card_0')), const Offset(0, -260), 1500,
        warnIfMissed: false);
    await rig.settle(16);
    expect(find.byKey(const Key('tower_gear_lost_effect')), findsOneWidget);
    expect(
        find.byKey(const Key('tower_gear_effect_siphon_wand')), findsOneWidget);
    // The worn piece's effect is said once, by the line that loses it.
    expect(find.byKey(const Key('tower_gear_effect_bloodthorn_blade')),
        findsNothing);
  });

  testWidgets('a skill on a Guard face says its 70%', (tester) async {
    final rig = await _open(tester, _placing());
    const says = 'The skill works at 70% here.';
    for (var i = 0; i < 20; i++) {
      final face = find.byKey(Key('tower_place_face_$i'));
      if (face.evaluate().isEmpty) continue;
      await tester.ensureVisible(face);
      await tester.tap(face, warnIfMissed: false);
      await rig.settle(6);
      if (_text(tester, 'tower_place_line').endsWith(says)) break;
    }
    expect(_text(tester, 'tower_place_line'), endsWith(says));
  });

  testWidgets('a clan stat card names its stat, a plain one does not',
      (tester) async {
    final run = _table([
      TowerReward(TowerRewardKind.statPick,
          id: 'dexterity', clan: _start(1).clanPool.first),
      const TowerReward(TowerRewardKind.statPick),
    ]);
    final rig = await _open(tester, run);
    await _lift(tester, rig);
    // The clan's card says the stat it gives, or the clan's stats it lets
    // the player choose between (v2.10.450), on its face (the words under
    // the fan are only what the card cannot say, v2.10.519).
    final choices = towerStatCardChoicesOf(run, data152, run.offer.first);
    expect(choices, isNotEmpty);
    final want =
        choices.length == 1 ? 'rises by 1.' : 'Put +1 in one of these:';
    // The print card says "+1" and the stat's word; its sentence is said
    // under the lifted card.
    expect(find.textContaining(want), findsWidgets);
    expect(find.text('+1'), findsWidgets);
    // One stat: its word; two: both ("STR / CON"); a free pick: "your choice".
    final word = choices.isNotEmpty && choices.length <= 2
        ? [
            for (final c in choices)
              trFor(AppLanguage.en, abilityAbbrevKey(c)).toUpperCase()
          ].join(' / ')
        : 'YOUR CHOICE';
    expect(find.text(word), findsWidgets, reason: 'the clan card says $word');
  });

  testWidgets('a spell line paid in health says so', (tester) async {
    await tester.pumpWidget(MaterialApp(
        theme: buildAppTheme(stitchedInkScheme(Brightness.dark)),
        home: Scaffold(
            body: SpellRow(
                name: 'Open Nib',
                cost: 2,
                color: Colors.lightBlueAccent,
                enabled: true,
                affordable: false,
                needsLabel: 'needs 2',
                blood: '\u22126 health',
                onCast: () {},
                onHold: (_) {},
                onInfo: () {}))));
    expect(_text(tester, 'spell_blood_cost'), '\u22126 health');
    expect(find.text('needs 2'), findsNothing);
  });

  testWidgets(
      'the replace sheet keeps its buttons on screen at 360 x 640 in French',
      (tester) async {
    const small = Size(360, 640);
    final run = _table(const [
      TowerReward(TowerRewardKind.gear, id: 'siphon_wand'),
      TowerReward(TowerRewardKind.purse, amount: 2),
    ], worn: 'bloodthorn_blade');
    final rig = await _open(tester, run, lang: AppLanguage.fr, size: small);
    await _lift(tester, rig);
    await tester.fling(
        find.byKey(const Key('tower_card_0')), const Offset(0, -260), 1500,
        warnIfMissed: false);
    await rig.settle(16);
    // The buttons, the red line and both pieces' numbers (down to the new
    // piece's unique line, the tile's last) are all in sight, unscrolled.
    for (final key in [
      'tower_gear_replace_yes',
      'tower_gear_replace_keep',
      'tower_gear_lost_effect',
      'tower_gear_effect_siphon_wand',
    ]) {
      final r = tester.getRect(find.byKey(Key(key)));
      expect(r.bottom, lessThanOrEqualTo(small.height), reason: key);
    }
    // ... and not hidden under the pinned buttons.
    final buttonsTop =
        tester.getRect(find.byKey(const Key('tower_gear_replace_keep'))).top;
    for (final key in [
      'tower_gear_lost_effect',
      'tower_gear_effect_siphon_wand'
    ]) {
      expect(tester.getRect(find.byKey(Key(key))).bottom,
          lessThanOrEqualTo(buttonsTop),
          reason: '$key under the buttons');
    }
    if (_shots.isNotEmpty) await rig.shot('replace_fr_640', audit: false);
  });

  testWidgets('a purse card\'s confirm page shows one coin number',
      (tester) async {
    final run = _table(const [
      TowerReward(TowerRewardKind.purse, id: towerPurseCatchId, amount: 6),
      TowerReward(TowerRewardKind.purse, amount: 2),
    ], pouch: TowerPouchKind.purse.name);
    final rig = await _open(tester, run);
    await _lift(tester, rig);
    await tester.fling(
        find.byKey(const Key('tower_card_0')), const Offset(0, -260), 1500,
        warnIfMissed: false);
    await rig.settle(16);
    expect(find.byKey(const Key('tower_pick_confirm')), findsOneWidget);
    // The card says its 6 coins; the floor's own coins are not set beside it.
    expect(find.textContaining('+1 coin'), findsNothing);
    if (_shots.isNotEmpty) await rig.shot('purse_confirm', audit: false);
  });
}
