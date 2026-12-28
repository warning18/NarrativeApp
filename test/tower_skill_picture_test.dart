// A Tower skill card shows the skill's own picture on dark ink (2.10.524, the
// user's pick), a rank-up's too; since 2.10.540 every skill has its own. Tower and
// Descent only: the story's screens never build the picture.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_palette.dart';
import 'package:narrative_data_app/screens/tower/tower_card_art.dart';
import 'package:narrative_data_app/screens/tower/tower_skill_picture.dart';
import 'package:narrative_data_app/screens/tower/tower_styled_card.dart';
import 'package:narrative_data_app/utils/pixel_icons/skill_icons.dart';

import 'support/fonts.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  Widget? pictureOf(String id,
          [TowerRewardKind kind = TowerRewardKind.skill]) =>
      towerSkillPictureOf(
          TowerReward(kind, id: id), '${data.skills[id]?['element'] ?? ''}');

  test('every skill shows its own drawing; none borrows another\'s', () {
    // Since 2.10.540 (Art's last seven, the user's yes) no Tower or Descent
    // skill keeps the book or wears another skill's picture.
    final book = [
      for (final id in data.skills.keys)
        if (pictureOf(id) == null) id
    ]..sort();
    expect(book, isEmpty, reason: 'still the book: $book');
    for (final id in data.skills.keys) {
      final path = SkillIcons.pathFor(id);
      expect(File(path).existsSync(), isTrue, reason: id);
      // Its own file; a Tower copy wears its original's (the same skill).
      final own = id.startsWith('tower_') ? id.substring(6) : id;
      expect(path, anyOf(endsWith('/$id.png'), endsWith('/$own.png')),
          reason: '$id borrows $path');
    }
    // A Tower copy shows its original's drawing.
    expect(pictureOf('tower_wrath_of_dawn'), isNotNull);
    // A rank-up is the same skill: its drawing too.
    expect(pictureOf('fireball', TowerRewardKind.rankUp), isNotNull);
    expect(pictureOf('rotting_mark', TowerRewardKind.rankUp), isNotNull);
    expect(pictureOf('fireball', TowerRewardKind.spell), isNull);
  });

  test('its colour is the element\'s, green for a poison, slate for none', () {
    expect(towerSkillColor('fireball', 'Fire'), const Color(0xFFF08A2A));
    expect(towerSkillColor('x', 'Ice'), const Color(0xFF5A8AB0));
    expect(towerSkillColor('x', 'Water'), const Color(0xFF5AA6E0));
    expect(towerSkillColor('rogue_poison_blade', 'None'), inkPoison);
    expect(towerSkillColor('x', 'None'), const Color(0xFF819796));
    expect(towerSkillColor('x', ''), const Color(0xFF819796));
  });

  test('the icon keeps whole pixels at every size of the window', () {
    expect([
      for (final h in [120.0, 64.0, 63.0, 32.0, 20.0])
        TowerSkillPicture.sideFor(h)
    ], [
      64,
      64,
      32,
      32,
      16
    ]);
  });

  testWidgets('on the card the picture takes the book\'s place',
      (tester) async {
    Widget card(String id) => MaterialApp(
        home: Center(
            child: SizedBox(
                width: 122,
                height: 201,
                child: TowerStyledCard(
                    style: TowerCardStyle.skill,
                    kind: '',
                    name: id,
                    text: '',
                    vignette: towerCardEmblem('skill')!,
                    art: pictureOf(id),
                    badge: const SizedBox()))));
    Finder asset(String path) => find.byWidgetPredicate((w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName == path);
    await tester.pumpWidget(card('fireball'));
    expect(asset(SkillIcons.pathFor('fireball')), findsOneWidget);
    expect(asset(towerCardEmblem('skill')!), findsNothing);
    expect(
        find.byKey(const Key('tower_skill_picture_fireball')), findsOneWidget);
    expect(tester.getSize(asset(SkillIcons.pathFor('fireball'))),
        const Size(64, 64));
    // One of Art's last seven (2.10.540): its own picture, not the book.
    await tester.pumpWidget(card('rotting_mark'));
    expect(asset(SkillIcons.pathFor('rotting_mark')), findsOneWidget);
    expect(SkillIcons.pathFor('rotting_mark'), endsWith('/rotting_mark.png'));
    expect(asset(towerCardEmblem('skill')!), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a rank-up\'s stamp stands clear of the drawing', (tester) async {
    await tester.runAsync(loadAppFonts);
    await tester.pumpWidget(MaterialApp(
        home: Center(
            child: SizedBox(
                width: 122,
                height: 201,
                child: TowerStyledCard(
                    style: TowerCardStyle.rankUp,
                    kind: '',
                    name: 'Fireball',
                    text: '',
                    vignette: towerCardEmblem('upgrade')!,
                    art: pictureOf('fireball', TowerRewardKind.rankUp),
                    stamp: '+1',
                    badge: const SizedBox())))));
    final icon = tester.getRect(find.byType(Image).first);
    final stamp = tester.getRect(find
        .ancestor(of: find.text('+1'), matching: find.byType(Container))
        .first);
    // At most the empty corner of the icon's square.
    final over = icon.intersect(stamp);
    expect(over.width <= 8 || over.height <= 0, isTrue, reason: '$over');
    expect(find.byType(TowerSkillPicture), findsOneWidget);
  });

  test('only the Tower\'s own screens draw it', () {
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.contains('screens/tower/')) continue;
      expect(f.readAsStringSync(), isNot(contains('tower_skill_picture')),
          reason: f.path);
    }
  });
}
