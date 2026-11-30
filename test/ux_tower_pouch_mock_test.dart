// MOCK-UPS (UX_SHOTS=<folder>), not shipped: the two-step reward choice of
// Core's tower-card-types proposal. Two versions of the flow, on a loot
// floor and a Level Up floor: step 1 (pick a pouch), step 2 (the pouch's three
// cards), the way back, the confirm, and the gamble pouch both ways. Built
// from the Tower's own card styles and Art's existing vignettes.
import 'dart:io';
import 'dart:math' as math;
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

const _cw = 104.0;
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
const _clan =
    _Pouch('Clan', '3 gifts, 3 clans', 'skill_light', Color(0xFF394A50));
const _skill =
    _Pouch('Skill', 'Skills and rank-ups', 'skill_fire', Color(0xFF7A2A2A));
const _arsenal = _Pouch('Arsenal', 'Dice and spells', 'die', Color(0xFF1B1533));
const _gamble =
    _Pouch('Gamble', '3 cards, face down', 'seal_blank', Color(0xFF8E141A));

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

List<Widget> _cardsOf(_Pouch p) => switch (p.label) {
      'Gear' => [
          _card(TowerCardStyle.gear, 'Gear · Weapon', 'Quiet Blade',
              '+3 damage', 'loot_equipment'),
          _card(TowerCardStyle.gear, 'Gear · Head', 'Iron Cap', '+2 armour',
              'loot_equipment'),
          _card(TowerCardStyle.gear, 'Gear · Feet', 'Salt Boots', '+1 speed',
              'loot_equipment'),
        ],
      'Supplies' => [
          _card(TowerCardStyle.bundle, 'Supplies', '2 potions', 'Heal 8 each',
              'loot_item'),
          _card(TowerCardStyle.bundle, 'Supplies', '2 antidotes', 'Cure poison',
              'loot_item'),
          _card(
              TowerCardStyle.bundle, 'Supplies', 'A mix', '1 + 1', 'loot_item'),
        ],
      'Purse' => [
          _card(
              TowerCardStyle.purse, 'Purse', 'Small', '+4 coins', 'loot_money',
              round: true),
          _card(
              TowerCardStyle.purse, 'Purse', 'Middle', '+6 coins', 'loot_money',
              round: true),
          _card(TowerCardStyle.purse, 'Purse', 'Large', '+8, −10% health',
              'loot_money',
              round: true),
        ],
      'Clan' => [
          _card(TowerCardStyle.gift, 'Gift · Crows', 'Salt Step', 'A skill',
              'skill_wind',
              hue: const Color(0xFF2E6F68), note: 'Friendly', dark: true),
          _card(TowerCardStyle.gift, 'Gift · Vigil', 'Candle Die', 'd8', 'die',
              hue: const Color(0xFFC9A24B), note: 'Neutral', dark: true),
          _card(TowerCardStyle.gift, 'Gift · Compact', 'Anvil Ward', 'A spell',
              'spell_ward',
              hue: const Color(0xFF8E141A), note: 'Wary', dark: true),
        ],
      'Skill' => [
          _card(TowerCardStyle.skill, 'Skill', 'Ember Strike', 'Fire',
              'skill_fire',
              nudge: '+1 STR'),
          _card(TowerCardStyle.rankUp, 'Rank-up', 'Stone Guard', 'Earth',
              'skill_earth',
              nudge: '+1 CON'),
          _card(
              TowerCardStyle.skill, 'Skill', 'Gale Step', 'Wind', 'skill_wind',
              nudge: '+1 DEX'),
        ],
      'Arsenal' => [
          _card(TowerCardStyle.die, 'Die', 'd10', 'A sharper die', 'die',
              dark: true),
          _card(TowerCardStyle.spell, 'Spell', 'Ward', 'Shield an ally',
              'spell_ward',
              dark: true),
          _card(TowerCardStyle.die, 'Die', 'd6', 'A steady die', 'die',
              dark: true),
        ],
      _ => const [],
    };

Widget _back(_Pouch p, {double w = _cw, Color? band, bool plate = true}) =>
    SizedBox(
      width: w,
      height: w * _ch / _cw,
      child: FittedBox(
        child: SizedBox(
          width: towerStyledCardWidth,
          height: towerStyledCardHeight,
          child: Stack(alignment: Alignment.center, children: [
            TowerCardBack(band: band ?? p.tint, name: plate ? p.label : null),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                  color: inkPaper,
                  border: Border.all(color: inkBlack, width: 2)),
              child: Image.asset(_v(p.art),
                  width: 72,
                  height: 48,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none),
            ),
          ]),
        ),
      ),
    );

TextStyle _disp(double s, [Color c = inkPaper]) =>
    TextStyle(fontFamily: InkFonts.display, fontSize: s, color: c, height: 1.1);
TextStyle _prose(double s, [Color c = inkGrey]) =>
    TextStyle(fontFamily: InkFonts.prose, fontSize: s, color: c, height: 1.2);

class _SackPainter extends CustomPainter {
  _SackPainter(this.color, {this.open = false});
  final Color color;
  final bool open;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final body = Path()
      ..moveTo(w * 0.36, h * 0.18)
      ..cubicTo(w * 0.10, h * 0.40, w * 0.0, h * 0.62, w * 0.12, h * 0.88)
      ..quadraticBezierTo(w * 0.5, h * 1.02, w * 0.88, h * 0.88)
      ..cubicTo(w * 1.0, h * 0.62, w * 0.90, h * 0.40, w * 0.64, h * 0.18)
      ..close();
    canvas.drawShadow(body, Colors.black, 3, true);
    canvas.drawPath(body, Paint()..color = color);
    canvas.drawPath(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = inkBlack);
    // The mouth: tied, or open (a dark mouth with a paper rim).
    if (open) {
      final mouth = Rect.fromLTWH(w * 0.30, h * 0.10, w * 0.40, h * 0.16);
      canvas.drawOval(mouth, Paint()..color = inkBlack);
      canvas.drawOval(
          mouth,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = inkPaper);
    } else {
      final tie = Paint()
        ..color = inkPaper
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
          Offset(w * 0.36, h * 0.20), Offset(w * 0.64, h * 0.20), tie);
      final flaps = Path()
        ..moveTo(w * 0.36, h * 0.18)
        ..lineTo(w * 0.28, h * 0.04)
        ..lineTo(w * 0.46, h * 0.14)
        ..lineTo(w * 0.54, h * 0.02)
        ..lineTo(w * 0.64, h * 0.18);
      canvas.drawPath(flaps, Paint()..color = color);
      canvas.drawPath(
          flaps,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = inkBlack);
    }
  }

  @override
  bool shouldRepaint(_SackPainter o) => o.color != color || o.open != open;
}

Widget _sack(_Pouch p, {double w = 96, bool open = false, bool dim = false}) =>
    Opacity(
      opacity: dim ? 0.55 : 1,
      child: SizedBox(
        width: w,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: w,
            height: w * 1.0,
            child: Stack(alignment: Alignment.center, children: [
              CustomPaint(
                  size: Size(w, w), painter: _SackPainter(p.tint, open: open)),
              Padding(
                padding: EdgeInsets.only(top: w * 0.22),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                      color: inkPaper,
                      border: Border.all(color: inkBlack, width: 1.5)),
                  child: Image.asset(_v(p.art),
                      width: w * 0.48,
                      height: w * 0.32,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.none),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 4),
          Text(p.label, style: _disp(w > 80 ? 15 : 12)),
        ]),
      ),
    );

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

// ---------------------------------------------------------------- Version A

Widget _aPouchStep(List<_Pouch> ps, {int? lit}) => Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        for (var i = 0; i < ps.length; i++)
          Column(children: [
            Transform.translate(
                offset: Offset(0, lit == i ? -10 : 0), child: _back(ps[i])),
            const SizedBox(height: 6),
            SizedBox(
                width: _cw,
                child: Text(ps[i].hint,
                    textAlign: TextAlign.center, style: _prose(12))),
          ]),
      ]),
      const Spacer(),
      Row(children: [
        Expanded(
            child: InkButton(label: 'Reroll pouches · 2', onPressed: () {})),
      ]),
    ]);

Widget _aCardStep(_Pouch p, {int held = -1, bool gambleThree = false}) {
  final cards = gambleThree
      ? [
          for (var i = 0; i < 3; i++)
            _back(_gamble, plate: false, band: i == 1 ? inkGold : null)
        ]
      : _cardsOf(p);
  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      _back(p, w: 36, plate: false),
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

// ---------------------------------------------------------------- Version B

Widget _ghostFan() => SizedBox(
      height: _ch + 30,
      child: Stack(alignment: Alignment.bottomCenter, children: [
        for (final a in const [-0.16, 0.0, 0.16])
          Transform.translate(
            offset: Offset(a * 560, a == 0 ? 0 : 10),
            child: Transform.rotate(
              angle: a,
              alignment: Alignment.bottomCenter,
              child: Container(
                width: _cw,
                height: _ch,
                decoration: BoxDecoration(
                    border: Border.all(color: inkSlate, width: 1.5),
                    borderRadius: BorderRadius.circular(8)),
                alignment: Alignment.center,
                child: Text('?', style: _disp(30, inkSlate)),
              ),
            ),
          ),
      ]),
    );

Widget _bPouchStep(List<_Pouch> ps) => Column(children: [
      _ghostFan(),
      const SizedBox(height: 10),
      Text('Open a pouch to see its cards', style: _prose(14)),
      const Spacer(),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        for (final p in ps)
          Column(children: [
            _sack(p, w: 100),
            const SizedBox(height: 2),
            SizedBox(
                width: 104,
                child: Text(p.hint,
                    textAlign: TextAlign.center, style: _prose(11.5))),
          ]),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
            child: InkButton(label: 'Reroll pouches · 2', onPressed: () {})),
      ]),
    ]);

Widget _fan(List<Widget> cards, {int held = -1}) => SizedBox(
      height: _ch + 40,
      child: Stack(alignment: Alignment.bottomCenter, children: [
        for (var i = 0; i < cards.length; i++)
          Positioned(
            bottom: held == i ? 22 : 0,
            left: 0,
            right: 0,
            child: Center(
              child: Transform.translate(
                offset: Offset((i - 1) * (held >= 0 ? 104.0 : 92.0),
                    held == i ? 0 : (i == 1 ? 0 : 10)),
                child: Transform.rotate(
                  angle: held >= 0 ? 0 : (i - 1) * 0.10,
                  alignment: Alignment.bottomCenter,
                  child: Opacity(
                    opacity: held >= 0 && held != i ? 0.45 : 1,
                    child: Transform.scale(
                        scale: held == i ? 1.06 : 1, child: cards[i]),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );

Widget _bCardStep(List<_Pouch> ps, int open,
    {int held = -1, List<Widget>? custom}) {
  final p = ps[open];
  final cards = custom ?? _cardsOf(p);
  return Column(children: [
    _fan(cards, held: held),
    const SizedBox(height: 14),
    Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < ps.length; i++)
            if (i == open)
              _sack(ps[i], w: 112, open: true)
            else
              _sack(ps[i], w: 68, dim: true),
        ]),
    const SizedBox(height: 4),
    Text('Tap another pouch to swap, or close this one', style: _prose(12)),
    const Spacer(),
    _ctrl(take: held >= 0, takeLabel: held >= 0 ? 'Take' : 'Choose one card'),
  ]);
}

// ---------------------------------------------------------------- Harness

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
  await tester
      .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  final shots = Platform.environment['UX_SHOTS'];

  testWidgets('pouches', skip: shots == null, (tester) async {
    await tester.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({});
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    const loot = [_gear, _supplies, _purse];
    const lu = [_clan, _skill, _arsenal];
    const lootKick = 'The Lower Stairs';
    const luKick = 'The Middle Halls';

    Future<void> go(String name, Widget w) async {
      await _show(tester, key, w);
      await _shot(tester, key, '$shots/$name.png');
    }

    // ---- Version A: face-down tarot backs, the cards slide in below.
    await go(
        'A1-loot-step1',
        _screen(
            caption: 'A · loot floor · step 1 of 2: pick a pouch',
            floor: 7,
            kicker: lootKick,
            title: 'Floor 7 of 30',
            sub: 'Choose a pouch',
            body: _aPouchStep(loot)));
    await go(
        'A2-loot-step2',
        _screen(
            caption: 'A · loot floor · step 2 of 2: the Gear pouch, 3 cards',
            floor: 7,
            kicker: lootKick,
            title: 'Floor 7 of 30',
            sub: 'Choose a card',
            body: _aCardStep(_gear)));
    await go(
        'A3-loot-confirm',
        _screen(
            caption:
                'A · loot floor · confirm: card lifted, Take; Back returns to the pouches',
            floor: 7,
            kicker: lootKick,
            title: 'Floor 7 of 30',
            sub: 'Choose a card',
            body: _aCardStep(_gear, held: 0)));
    await go(
        'A4-levelup-step1',
        _screen(
            caption: 'A · Level Up floor · step 1 of 2: pick a pouch',
            floor: 12,
            kicker: luKick,
            title: 'Level up',
            sub: 'Choose a pouch',
            body: _aPouchStep(lu)));
    await go(
        'A5-levelup-step2',
        _screen(
            caption: 'A · Level Up floor · step 2 of 2: the Skill pouch',
            floor: 12,
            kicker: luKick,
            title: 'Level up',
            sub: 'Choose a card',
            body: _aCardStep(_skill)));
    await go(
        'A6-levelup-confirm',
        _screen(
            caption: 'A · Level Up floor · confirm (Clan pouch)',
            floor: 12,
            kicker: luKick,
            title: 'Level up',
            sub: 'Choose a card',
            body: _aCardStep(_clan, held: 1)));
    await go(
        'A7-gamble-3-facedown',
        _screen(
            caption:
                'A · Gamble pouch, way 1: 3 face-down cards (a gold band: Perception reads one)',
            floor: 12,
            kicker: luKick,
            title: 'Level up',
            sub: 'Choose a card',
            body: _aCardStep(_gamble, gambleThree: true)));
    final gambleSecond = _aCardStep(_gamble, gambleThree: true);
    await go(
        'A8-gamble-1-facedown-2-faceup',
        _screen(
            caption: 'A · Gamble pouch, way 2: 1 face-down among 2 face-up',
            floor: 12,
            kicker: luKick,
            title: 'Level up',
            sub: 'Choose a card',
            body:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                _back(_gamble, w: 36, plate: false),
                const SizedBox(width: 10),
                Text('Gamble pouch opened', style: _disp(18)),
              ]),
              const SizedBox(height: 14),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                _card(TowerCardStyle.skill, 'Gamble', 'Gilded',
                    'A chest, one tier up', 'gamble_gilded'),
                _back(_gamble, plate: false),
                _card(TowerCardStyle.die, 'Gamble', 'Wound', 'Lose health',
                    'gamble_wound',
                    dark: true),
              ]),
              const Spacer(),
              _ctrl(take: false, takeLabel: 'Choose one card'),
            ])));
    expect(gambleSecond, isNotNull);

    // ---- Version B: pouches as sacks, the cards fanned above.
    await go(
        'B1-loot-step1',
        _screen(
            caption: 'B · loot floor · step 1 of 2: pick a pouch (open it)',
            floor: 7,
            kicker: lootKick,
            title: 'Floor 7 of 30',
            sub: 'Choose a pouch',
            body: _bPouchStep(loot)));
    await go(
        'B2-loot-step2',
        _screen(
            caption:
                'B · loot floor · step 2 of 2: Gear opened, cards fanned above; the others are tabs',
            floor: 7,
            kicker: lootKick,
            title: 'Floor 7 of 30',
            sub: 'Choose a card',
            body: _bCardStep(loot, 0)));
    await go(
        'B3-loot-confirm',
        _screen(
            caption:
                'B · loot floor · confirm: card squared up, Take; tapping a sack swaps, Back returns to the pouches',
            floor: 7,
            kicker: lootKick,
            title: 'Floor 7 of 30',
            sub: 'Choose a card',
            body: _bCardStep(loot, 0, held: 0)));
    await go(
        'B4-levelup-step1',
        _screen(
            caption: 'B · Level Up floor · step 1 of 2: pick a pouch',
            floor: 12,
            kicker: luKick,
            title: 'Level up',
            sub: 'Choose a pouch',
            body: _bPouchStep(lu)));
    await go(
        'B5-levelup-step2',
        _screen(
            caption: 'B · Level Up floor · step 2 of 2: the Skill pouch',
            floor: 12,
            kicker: luKick,
            title: 'Level up',
            sub: 'Choose a card',
            body: _bCardStep(lu, 1)));
    await go(
        'B6-levelup-confirm',
        _screen(
            caption: 'B · Level Up floor · confirm (Clan pouch)',
            floor: 12,
            kicker: luKick,
            title: 'Level up',
            sub: 'Choose a card',
            body: _bCardStep(lu, 0, held: 1)));
    const gm = [_clan, _skill, _gamble];
    await go(
        'B7-gamble-3-facedown',
        _screen(
            caption: 'B · Gamble pouch, way 1: 3 face-down cards',
            floor: 12,
            kicker: luKick,
            title: 'Level up',
            sub: 'Choose a card',
            body: _bCardStep(gm, 2, custom: [
              for (var i = 0; i < 3; i++)
                _back(_gamble, plate: false, band: i == 1 ? inkGold : null)
            ])));
    await go(
        'B8-gamble-1-facedown-2-faceup',
        _screen(
            caption: 'B · Gamble pouch, way 2: 1 face-down among 2 face-up',
            floor: 12,
            kicker: luKick,
            title: 'Level up',
            sub: 'Choose a card',
            body: _bCardStep(gm, 2, custom: [
              _card(TowerCardStyle.skill, 'Gamble', 'Gilded',
                  'A chest, one tier up', 'gamble_gilded'),
              _back(_gamble, plate: false),
              _card(TowerCardStyle.die, 'Gamble', 'Wound', 'Lose health',
                  'gamble_wound',
                  dark: true),
            ])));
    // keep the math import used
    expect(math.pi, greaterThan(3));
  });
}
