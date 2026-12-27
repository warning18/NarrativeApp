// PICTURES (UX_SHOTS=<folder>, v2.10.54): Art's Tower set wired in: the
// event cards with their tag glyph and picture, the merchant's stall, the
// Heat chip and picker, the revisit line, and the six foe icons.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/screens/tower/tower_event_card.dart';
import 'package:narrative_data_app/screens/tower/tower_heat_view.dart';
import 'package:narrative_data_app/theme/icon_sizes.dart';
import 'package:narrative_data_app/widgets/pixel_glyph.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart'
    show TowerNight;
import 'package:narrative_data_app/theme/stitched_ink.dart'
    show buildAppTheme, stitchedInkScheme;
import 'package:narrative_data_app/utils/pixel_icons/game_pixel_icons.dart';

import 'support/fonts.dart';

TowerEventView _view(
  TowerEventKind kind, {
  String? ability,
  int? dc,
  int? modifier,
  double? chance,
  int? fallTo,
  int? gain,
  int? landsOn,
  int? skip,
  int? rounds,
  bool? elite,
  bool? lossEndsRun,
  int? wallet,
  List<TowerStockView>? stock,
  TowerStockView? boon,
  bool storeOpen = false,
  List<String>? forgoes,
  bool revisit = false,
}) =>
    TowerEventView(
      kind: kind,
      floor: 4,
      revisit: revisit,
      setbacksLeft: 2,
      ability: ability,
      dc: dc,
      modifier: modifier,
      chance: chance,
      fallTo: fallTo,
      gain: gain,
      landsOn: landsOn,
      skip: skip,
      rounds: rounds,
      elite: elite,
      lossEndsRun: lossEndsRun,
      wallet: wallet,
      stock: stock,
      boon: boon,
      storeOpen: storeOpen,
      forgoes: forgoes,
    );

Future<void> _shot(WidgetTester tester, GlobalKey key, String path) async {
  await tester.runAsync(() async {
    final render =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<void> _show(
  WidgetTester tester,
  GlobalKey key,
  double w,
  double h,
  Widget card,
) async {
  tester.view.physicalSize = Size(w, h);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(stitchedInkScheme(Brightness.dark)),
        home: RepaintBoundary(
          key: key,
          child: TowerNight(
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Material(
                  type: MaterialType.transparency,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: card,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  // Let the pictures decode (real time), then draw them.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 400)),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  final shots = Platform.environment['UX_SHOTS'];

  testWidgets('set', skip: shots == null, (tester) async {
    await tester.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({});
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    final cards = <String, (Widget, double)>{
      'setback': (
        TowerEventCard(
          _view(
            TowerEventKind.test,
            ability: 'strength',
            dc: 12,
            modifier: 3,
            chance: 0.6,
            fallTo: 3,
            gain: 1,
          ),
          onFace: () {},
        ),
        500,
      ),
      'shortcut': (
        TowerEventCard(
          _view(
            TowerEventKind.shortcut,
            skip: 2,
            landsOn: 7,
            elite: true,
            lossEndsRun: true,
          ),
          onShortcut: (_) {},
        ),
        640,
      ),
      'rival': (
        TowerEventCard(_view(TowerEventKind.rival, rounds: 3, landsOn: 6)),
        620,
      ),
      'parley': (
        TowerEventCard(
          _view(
            TowerEventKind.parley,
            ability: 'charisma',
            dc: 12,
            modifier: 3,
            chance: 0.6,
            landsOn: 6,
            forgoes: ['spoils', 'card', 'heal'],
          ),
          onParley: (_) {},
        ),
        520,
      ),
      'bargain': (
        TowerEventCard(_view(TowerEventKind.bargain), onBargain: (_) {}),
        420,
      ),
      'merchant': (
        TowerEventCard(
          _view(
            TowerEventKind.merchant,
            wallet: 30,
            storeOpen: true,
            stock: const [
              TowerStockView(
                id: 'salve',
                kind: TowerStockKind.salve,
                price: 5,
                amount: 40,
                bought: false,
                affordable: true,
              ),
            ],
            boon: const TowerStockView(
              id: 'boon',
              kind: TowerStockKind.boon,
              price: 12,
              amount: 3,
              bought: false,
              affordable: true,
            ),
          ),
          onBuy: (_) {},
        ),
        520,
      ),
      'revisit': (
        TowerEventCard(_view(TowerEventKind.test, revisit: true)),
        150,
      ),
    };
    for (final e in cards.entries) {
      await _show(tester, key, 412, e.value.$2, e.value.$1);
      await _shot(tester, key, '$shots/${e.key}.png');
    }
    await _show(
      tester,
      key,
      412,
      420,
      Column(
        children: [
          const TowerHeatChip(heat: 2),
          const SizedBox(height: 12),
          TowerHeatPicker(open: 3, selected: 2, onChanged: (_) {}),
        ],
      ),
    );
    await _shot(tester, key, '$shots/heat.png');
    await _show(
      tester,
      key,
      412,
      200,
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final id in const [
            'claimant_morrow',
            'wreck_scavenger',
            'knell_keeper',
            'purifier_vell',
            'glass_shepherd',
            'brine_jack',
          ])
            EnemyPixelIcon(id, size: 64),
        ],
      ),
    );
    await _shot(tester, key, '$shots/foes.png');
    // The gamble cards' badge: the boon star on paper (good), the warning
    // on black (bad), in the 22-pixel badge.
    await _show(
      tester,
      key,
      412,
      90,
      Row(
        children: [
          for (final (g, bg) in const [
            (PixelGlyphs.towerBoon, Color(0xFFE8E1CF)),
            (PixelGlyphs.towerWarning, Color(0xD90B0B0B)),
          ])
            Container(
              margin: const EdgeInsets.only(right: 12),
              width: 22,
              height: 22,
              alignment: Alignment.center,
              color: bg,
              child: OverflowBox(
                maxWidth: IconSize.s24,
                maxHeight: IconSize.s24,
                child: PixelGlyph(g, size: IconSize.s24),
              ),
            ),
        ],
      ),
    );
    await _shot(tester, key, '$shots/badges.png');
  });
}
