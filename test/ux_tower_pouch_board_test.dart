// MOCK-UP (UX_SHOTS=<folder>), not shipped: the pouch screen, look A, wider
// cards, each clan's own emblem on its pouch (Art's wide originals, read from
// /tmp/pm/wide while this is a picture), then the three cards of an opened pouch.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_palette.dart';
import 'package:narrative_data_app/screens/tower/tower_ladder.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart'
    show TowerNight;
import 'package:narrative_data_app/screens/tower/tower_styled_card.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart'
    show InkFonts, buildAppTheme, stitchedInkScheme;

import 'support/fonts.dart';

const _cw = 108.0;
const _ch = _cw * towerStyledCardHeight / towerStyledCardWidth;

String _v(String n) => 'assets/visuals/tower_cards/$n.png';

class _Pouch {
  const _Pouch(this.label, this.hint, this.art, this.tint);
  final String label, hint, art;
  final Color tint;
}

const _gear = _Pouch(
    'Gear', 'Iron chest · 3 pieces', 'loot_equipment', Color(0xFF454E53));
const _supplies =
    _Pouch('Supplies', 'Potions, antidotes', 'loot_item', Color(0xFF8B6B3E));
const _purse =
    _Pouch('Purse', 'Coins, one with a catch', 'loot_money', Color(0xFF6B5420));

Widget _card(
        TowerCardStyle style, String kind, String name, String text, String art,
        {String? nudge,
        String? note,
        Color? hue,
        bool dark = false,
        bool round = false}) =>
    SizedBox(
      width: _cw,
      height: _ch,
      child: FittedBox(
        child: TowerStyledCard(
          style: style,
          kind: kind,
          name: name,
          text: text,
          vignette: _v(art),
          badge:
              Icon(Icons.circle, size: 10, color: dark ? inkPaper : inkOnPaper),
          nudge: nudge,
          note: note,
          hue: hue,
          darkBadge: dark,
          round: round,
        ),
      ),
    );

const _crows =
    _Pouch('Crows', 'Skill · stat · gear', 'crows', Color(0xFF8E141A));
const _vigil =
    _Pouch('Vigil', 'Skill · stat · gear', 'vigil', Color(0xFF3A6F8A));
const _mire = _Pouch('Mire', 'Skill · stat · gear', 'mire', Color(0xFF3F6B3A));

Widget _art(_Pouch p) {
  final f = File('/tmp/pm/wide/original_${p.art}.png');
  return f.existsSync()
      ? Image.file(f,
          width: 96,
          height: 64,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.none)
      : Image.asset(_v(p.art),
          width: 96,
          height: 64,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.none);
}

const _tallRatio = 2.15;

/// The taller card back: the card stretched, the emblem cropped to the banner
/// and drawn bigger (the real build gives TowerCardBack a height).
Widget _backTall(_Pouch p, {double w = _cw}) {
  final f = File('/tmp/pm/wide/original_${p.art}.png');
  final ew = w * 0.8;
  return SizedBox(
    width: w,
    height: w * _tallRatio,
    child: Stack(children: [
      Positioned.fill(
          child: FittedBox(
              fit: BoxFit.fill,
              child: TowerCardBack(band: p.tint, name: p.label))),
      Positioned(
        left: (w - ew) / 2,
        top: w * 0.34,
        child: Container(
          width: ew,
          height: ew * 1.2,
          decoration: BoxDecoration(
              color: inkPaper, border: Border.all(color: inkBlack, width: 2)),
          child: ClipRect(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                  width: 56,
                  height: 64,
                  child: OverflowBox(
                      maxWidth: 96,
                      child: f.existsSync()
                          ? Image.file(f,
                              width: 96,
                              height: 64,
                              fit: BoxFit.fill,
                              filterQuality: FilterQuality.none)
                          : const SizedBox())),
            ),
          ),
        ),
      ),
    ]),
  );
}

Widget _back(_Pouch p, {double w = _cw, bool plate = true}) => SizedBox(
      width: w,
      height: w * _ch / _cw,
      child: FittedBox(
        child: SizedBox(
          width: towerStyledCardWidth,
          height: towerStyledCardHeight,
          child: Stack(alignment: Alignment.center, children: [
            TowerCardBack(band: p.tint, name: plate ? p.label : null),
            Container(
              decoration: BoxDecoration(
                  color: inkPaper,
                  border: Border.all(color: inkBlack, width: 2)),
              child: _art(p),
            ),
          ]),
        ),
      ),
    );

List<Widget> _cardsOf(_Pouch p) => p.label == 'Gear'
    ? [
        _card(TowerCardStyle.gear, 'Gear · Weapon', 'Quiet Blade', '+3 damage',
            'loot_equipment'),
        _card(TowerCardStyle.gear, 'Gear · Head', 'Iron Cap', '+2 armour',
            'loot_equipment'),
        _card(TowerCardStyle.gear, 'Gear · Feet', 'Salt Boots', '+1 speed',
            'loot_equipment'),
      ]
    : [
        _card(TowerCardStyle.gift, 'Gift · ${p.label}', 'Salt Step', 'A skill',
            'skill_wind',
            hue: p.tint, note: 'Friendly', dark: true),
        _card(TowerCardStyle.statPick, 'Stat', '+1 Dexterity', 'Quicker hands',
            'stat_point',
            nudge: '+1 DEX'),
        _card(TowerCardStyle.gear, 'Gear · Feet', 'Salt Boots', '+1 speed',
            'loot_equipment'),
      ];

TextStyle _disp(double s, [Color c = inkPaper]) =>
    TextStyle(fontFamily: InkFonts.display, fontSize: s, color: c, height: 1.1);
TextStyle _prose(double s, [Color c = inkGrey]) =>
    TextStyle(fontFamily: InkFonts.prose, fontSize: s, color: c, height: 1.2);

Widget _ctrl(
        {bool take = false, String takeLabel = 'Take', bool back = true}) =>
    Column(mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        if (back)
          Expanded(
              child: InkButton(label: 'Back', onPressed: () {}, height: 36)),
        if (back) const SizedBox(width: 8),
        Expanded(
            child:
                InkButton(label: 'Reroll · 2', onPressed: () {}, height: 36)),
        const SizedBox(width: 8),
        Expanded(
            child:
                InkButton(label: 'Not now · +1', onPressed: () {}, height: 36)),
      ]),
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        child: InkButton(
            label: takeLabel,
            primary: true,
            onPressed: take ? () {} : null,
            height: 44),
      ),
    ]);

Widget _screen(
    {required String caption,
    required int floor,
    required String kicker,
    required String title,
    String? sub,
    required Widget body}) {
  return Column(children: [
    Container(
      width: double.infinity,
      color: const Color(0xFF1A1A22),
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
      child: Text(caption,
          style: const TextStyle(
              fontFamily: InkFonts.system, fontSize: 12, color: inkSand)),
    ),
    Expanded(
      child: TowerNight(
        child: Material(
          type: MaterialType.transparency,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: towerLadderWidth, child: TowerLadder(floor: floor)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kicker.toUpperCase(),
                          style: const TextStyle(
                              fontFamily: InkFonts.system,
                              fontSize: 11,
                              color: inkGrey,
                              letterSpacing: 1.2)),
                      const SizedBox(height: 2),
                      Text(title, style: _disp(26)),
                      if (sub != null) ...[
                        const SizedBox(height: 4),
                        Text(sub, style: _prose(14)),
                      ],
                      const SizedBox(height: 14),
                      Expanded(child: body),
                    ]),
              ),
            ),
          ]),
        ),
      ),
    ),
  ]);
}

Future<void> _shot(WidgetTester tester, GlobalKey key, String path) async {
  await tester.runAsync(() async {
    final render =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<void> _show(WidgetTester tester, GlobalKey key, Widget w) async {
  tester.view.physicalSize = const Size(412, 860);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(ProviderScope(
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(stitchedInkScheme(Brightness.dark)),
      home: RepaintBoundary(key: key, child: w),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 100));
  final ctx = tester.element(find.byType(RepaintBoundary).first);
  await tester.runAsync(() async {
    for (final n in ['crows', 'vigil', 'mire']) {
      final f = File('/tmp/pm/wide/original_$n.png');
      if (f.existsSync()) await precacheImage(FileImage(f), ctx);
    }
  });
  await tester.pump(const Duration(milliseconds: 100));
  await tester
      .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
  await tester.pump(const Duration(milliseconds: 100));
}

Widget _pouchStep(List<_Pouch> ps, {bool tall = false}) => Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        for (final p in ps)
          Column(children: [
            tall ? _backTall(p) : _back(p),
            const SizedBox(height: 6),
            SizedBox(
                width: _cw,
                child: Text(p.hint,
                    textAlign: TextAlign.center, style: _prose(12))),
          ]),
      ]),
      const Spacer(),
      Row(children: [
        Expanded(
            child: InkButton(label: 'Reroll pouches · 2', onPressed: () {}))
      ]),
    ]);

Widget _openStep(_Pouch p, {int held = -1, bool tall = false}) {
  final cards = _cardsOf(p);
  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      tall ? _backTall(p, w: 40) : _back(p, w: 40, plate: false),
      const SizedBox(width: 10),
      Expanded(child: Text('${p.label} pouch opened', style: _disp(18))),
    ]),
    const SizedBox(height: 14),
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      for (var i = 0; i < cards.length; i++)
        Opacity(
          opacity: held >= 0 && held != i ? 0.45 : 1,
          child: Transform.translate(
              offset: Offset(0, held == i ? -14 : 0),
              child: Transform.scale(
                  scale: held == i ? 1.05 : 1, child: cards[i])),
        ),
    ]),
    const Spacer(),
    _ctrl(take: held >= 0, takeLabel: held >= 0 ? 'Take' : 'Choose one card'),
  ]);
}

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  testWidgets('pouch board', skip: shots == null, (tester) async {
    await tester.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({});
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    Future<void> go(String name, Widget w) async {
      await _show(tester, key, w);
      await _shot(tester, key, '$shots/$name.png');
    }

    await go(
        '1-loot-pouches',
        _screen(
            caption: 'Loot floor: pick a pouch',
            floor: 7,
            kicker: 'The Lower Stairs',
            title: 'Floor 7 of 30',
            sub: 'Choose a pouch',
            body: _pouchStep(const [_gear, _supplies, _purse])));
    await go(
        '2-loot-open',
        _screen(
            caption: 'Loot floor: the Gear pouch opened',
            floor: 7,
            kicker: 'The Lower Stairs',
            title: 'Floor 7 of 30',
            sub: 'Choose a card',
            body: _openStep(_gear, held: 0)));
    await go(
        '3-clan-pouches',
        _screen(
            caption:
                'Level Up floor: one pouch per clan, each with its own emblem',
            floor: 12,
            kicker: 'The Middle Halls',
            title: 'Level up',
            sub: 'Choose a pouch',
            body: _pouchStep(const [_crows, _vigil, _mire])));
    await go(
        '3t-clan-pouches-tall',
        _screen(
            caption: 'Level Up floor: taller pouches, bigger emblems',
            floor: 12,
            kicker: 'The Middle Halls',
            title: 'Level up',
            sub: 'Choose a pouch',
            body: _pouchStep(const [_crows, _vigil, _mire], tall: true)));
    await go(
        '4t-clan-open-tall',
        _screen(
            caption: 'Level Up floor: the Crows pouch opened, taller header',
            floor: 12,
            kicker: 'The Middle Halls',
            title: 'Level up',
            sub: 'Choose a card',
            body: _openStep(_crows, held: 1, tall: true)));
    await go(
        '4-clan-open',
        _screen(
            caption:
                'Level Up floor: the Crows pouch opened (skill, stat, gear)',
            floor: 12,
            kicker: 'The Middle Halls',
            title: 'Level up',
            sub: 'Choose a card',
            body: _openStep(_crows, held: 1)));
  });
}
