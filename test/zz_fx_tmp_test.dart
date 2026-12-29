import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/screens/tower/tower_print_card.dart';
import 'support/fonts.dart';
import 'support/pump.dart';

const skills = [
  ('fireball', 'Pâté de cinabre', 2, 96),
  ('basic_strike', 'Frappe', 0, 64),
  ('second_wind', 'Second souffle', 1, 64),
  ('brace', 'Garde haute', 0, 64),
  ('rogue_poison_blade', 'Lame empoisonnée', 2, 64),
  ('mage_rime_lance', 'Règle de givre', 2, 96),
  ('battle_trance', 'Transe de combat', 2, 64),
  ('adrenaline_surge', 'Montée d’adrénaline', 2, 96),
];

void main() {
  Future<void> board(WidgetTester tester, List<int> idx, String file) async {
    await tester.runAsync(loadAppFonts);
    usePhone(tester, const Size(384, 1000));
    final key = GlobalKey();
    Widget card(int i, int kind) {
      final (id, name, r, px) = skills[i];
      final Widget item = kind == 0
          ? Image.asset('assets/icons/skills/$id.png', width: 128, height: 128, fit: BoxFit.fill, filterQuality: FilterQuality.none)
          : Image.file(File('/tmp/fxframes/${id}_${kind == 1 ? 'first' : 'full'}.png'), width: 192, height: 192, fit: BoxFit.fill, filterQuality: FilterQuality.none);
      return TowerPrintCard(shape: TowerPrintShape.waveArc, slot: 'COMPÉTENCE', name: name, rarity: r, itemSize: kind == 0 ? 128 : 192, itemWidth: kind == 0 ? null : 192, item: item);
    }
    const labels = ['emblème', '1re image', 'image pleine'];
    await tester.pumpWidget(MaterialApp(home: Scaffold(backgroundColor: const Color(0xFF2A3038), body: RepaintBoundary(key: key, child: Container(color: const Color(0xFF2A3038), child: Column(mainAxisSize: MainAxisSize.min, children: [
      for (final i in idx) Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Column(children: [
        Text('${skills[i].$1}  (${['commune','peu commune','rare','épique','légendaire'][skills[i].$3]})', style: const TextStyle(color: Colors.white, fontSize: 13, fontFamily: 'Spectral')),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var k = 0; k < 3; k++) SizedBox(width: 120, child: Column(children: [SizedBox(width: 112, height: 207, child: card(i, k)), Text(labels[k], maxLines: 1, style: const TextStyle(color: Colors.white70, fontSize: 10, fontFamily: 'Spectral'))])),
        ]),
      ])),
    ]))))));
    for (var n = 0; n < 6; n++) { await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80))); await tester.pump(const Duration(milliseconds: 100)); }
    Directory('/tmp/pr/fx').createSync(recursive: true);
    await tester.runAsync(() async {
      final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 2);
      File('/tmp/pr/fx/$file.png').writeAsBytesSync((await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
  }
  testWidgets('a', (t) => board(t, [0, 1, 2, 3], 'fx-1'));
  testWidgets('b', (t) => board(t, [4, 5, 6, 7], 'fx-2'));
}
