import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/screens/tower/tower_print_card.dart';
import 'package:narrative_data_app/utils/pixel_icons/game_pixel_icons.dart';
import 'support/fonts.dart';
import 'support/pump.dart';

Widget img(String p, double w, double h) => Image.asset(p, width: w, height: h, fit: BoxFit.fill, filterQuality: FilterQuality.none);

void main() {
  final out = Platform.environment['PR_OUT'] ?? '/tmp/pr/types';
  Future<void> shoot(WidgetTester tester, GlobalKey key, String file) async {
    Directory(out).createSync(recursive: true);
    await tester.runAsync(() async {
      final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$out/$file.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }
  testWidgets('weapon five rarities', (tester) async {
    await tester.runAsync(loadAppFonts);
    usePhone(tester, const Size(384, 300));
    final key = GlobalKey();
    await tester.pumpWidget(MaterialApp(home: Scaffold(backgroundColor: const Color(0xFF2A3038), body: RepaintBoundary(key: key, child: Center(child: Row(mainAxisSize: MainAxisSize.min, children: [
      for (var r = 0; r < 5; r++)
        Padding(padding: const EdgeInsets.symmetric(horizontal: 1), child: TowerPrintCard(width: 74, height: 137, shape: towerPrintShapes['weapon'], slot: 'ARME', name: 'Claymore', rarity: r,
          item: ItemPixelIcon('sword_t6', null, size: 160), numbers: const [(value: '5', word: 'ATQ')])),
    ])))))); 
    await settleRounds(tester, rounds: 12, realMs: 60);
    await shoot(tester, key, 'weapon5');
  });
  testWidgets('nine types', (tester) async {
    await tester.runAsync(loadAppFonts);
    usePhone(tester, const Size(384, 760));
    final key = GlobalKey();
    final cards = <Widget>[
      TowerPrintCard(shape: towerPrintShapes['weapon'], slot: 'ARME', name: 'Claymore', item: ItemPixelIcon('sword_t6', null, size: 160), numbers: const [(value: '5', word: 'ATQ')]),
      TowerPrintCard(shape: towerPrintShapes['armour'], slot: 'CORPS', name: 'Pourpoint', item: ItemPixelIcon('armor_leather', null, size: 160), numbers: const [(value: '1', word: 'ARM')]),
      TowerPrintCard(shape: towerPrintShapes['shield'], slot: 'BOUCLIER', name: 'Pavois', item: ItemPixelIcon('shield_t4', null, size: 160), numbers: const [(value: '3', word: 'ARM')]),
      TowerPrintCard(shape: towerPrintShapes['charm'], slot: 'BANNIÈRE', name: 'Bannière du vide', item: ItemPixelIcon('void_banner', null, size: 160), numbers: const [(value: '2', word: 'ARM')]),
      TowerPrintCard(shape: towerPrintShapes['skill'], slot: 'COMPÉTENCE', name: 'Boule de feu', itemSize: 128, item: img('assets/icons/skills/fireball.png', 128, 128), numbers: const [(value: '8', word: 'DÉGÂTS')]),
      TowerPrintCard(shape: towerPrintShapes['spell'], slot: 'SORT', name: 'Trait vif', itemWidth: 192, itemSize: 128, item: img('assets/visuals/tower_cards/emblem_spell_damage.png', 192, 128), numbers: const [(value: '2', word: 'MANA')]),
      TowerPrintCard(shape: towerPrintShapes['supplies'], slot: 'PROVISIONS', name: 'Fioles', itemWidth: 192, item: img('assets/visuals/tower_print/item_loot_item.png', 192, 128), lines: null, below: const Text('2  1', style: TextStyle(fontSize: 40, fontFamily: 'Spectral', color: Color(0xFF2B2320)))),
      TowerPrintCard(shape: towerPrintShapes['die'], slot: 'DÉ', name: 'Dé de fer', itemWidth: 192, item: img('assets/visuals/tower_print/item_die.png', 192, 128), below: const Text('d6', style: TextStyle(fontSize: 56, fontFamily: 'Spectral', fontWeight: FontWeight.w700, color: Color(0xFF2B2320)))),
      TowerPrintCard(shape: towerPrintShapes['purse'], slot: 'BOURSE', name: '', bigNumber: true, itemWidth: 192, item: img('assets/visuals/tower_print/item_loot_money.png', 192, 128), numbers: const [(value: '12', word: 'pièces')]),
    ];
    await tester.pumpWidget(MaterialApp(home: Scaffold(backgroundColor: const Color(0xFF2A3038), body: RepaintBoundary(key: key, child: Center(child: Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children: [for (final c in cards) SizedBox(width: 112, height: 207, child: c)]))))));
    await settleRounds(tester, rounds: 12, realMs: 60);
    await shoot(tester, key, 'nine');
  });
}
