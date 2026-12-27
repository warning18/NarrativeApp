// The fight page's parts from version B (fight_page_parts.dart): at 320 and
// 360 dp wide, text at 1x and 1.3x, English and French names, three plates
// never touch, no health number is cut, every button takes a 44 dp tap, the
// hero's plate is a foe's width.
// PICTURES (UX_SHOTS=<folder>): the plates, the die row and the marks.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/fight_block.dart' show FightMark;
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';

import 'support/fonts.dart';
import 'support/pump.dart';

const _names = {
  'en': ['Inquisition Warden', 'Slum Thug #1', 'Drowned Pilgrim'],
  'fr': [
    'Gardien de l’Inquisition',
    'Voyou des bas-quartiers #1',
    'Molosse du Néant',
  ],
};

void main() {
  setUpAll(loadAppFonts);
  final shots = Platform.environment['UX_SHOTS'];

  for (final lang in ['en', 'fr']) {
    for (final width in [320.0, 360.0]) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('$lang $width ${scale}x: plates apart, numbers whole', (
          tester,
        ) async {
          usePhone(tester, Size(width, 760));
          final boundary = GlobalKey();
          Widget row(int n) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < n; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    SizedBox(
                      width: FightFoePlate.widthFor(n, width),
                      child: FightFoePlate(
                        key: Key('plate_${n}_$i'),
                        name: _names[lang]![i],
                        hp: 369,
                        maxHp: 374,
                        preview: i == 0 ? 12 : 0,
                        aimed: i == 0,
                        tag: i == 0 ? (lang == 'fr' ? 'Élite' : 'Elite') : null,
                        affixes: i == 0
                            ? (lang == 'fr'
                                ? 'Venimeux, Blindé, Enragé'
                                : 'Venomous, Armoured, Frenzied')
                            : null,
                        heavy: i == 1,
                        heavyLabel: lang == 'fr' ? 'Lourd' : 'Heavy',
                        narrow: FightFoePlate.narrowFor(n, width),
                        next: i == 1
                            ? (
                                icon: Icons.hourglass_top,
                                text: '18',
                                windUp: true
                              )
                            : (icon: Icons.flash_on, text: '7', windUp: false),
                        guard: i == 2 ? 4 : 0,
                        statuses: const [
                          FightPlateStatus(
                            icon: Icons.water_drop,
                            count: 3,
                            color: Color(0xFF75A743),
                            tip: 'Poison 3',
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                size: Size(width, 760),
                textScaler: TextScaler.linear(scale),
              ),
              child: MaterialApp(
                home: Scaffold(
                  backgroundColor: const Color(0xFFB8C4C8),
                  body: RepaintBoundary(
                    key: boundary,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          row(1),
                          const SizedBox(height: 8),
                          row(2),
                          const SizedBox(height: 8),
                          row(3),
                          const SizedBox(height: 8),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: FightHeroPlate(
                              key: Key('hero_plate'),
                              hp: 29,
                              maxHp: 29,
                              incoming: 6,
                              armour: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          FightDieRow(
                            die: const ColoredBox(color: Color(0xFF203040)),
                            dieSize: 96,
                            deciding: true,
                            rerollLabel:
                                lang == 'fr' ? 'Relancer (2)' : 'Reroll (2)',
                            confirmLabel:
                                lang == 'fr' ? 'Confirmer' : 'Confirm',
                            rollLabel: lang == 'fr' ? 'Lancer' : 'Roll Dice',
                            onReroll: () {},
                            onConfirm: () {},
                          ),
                          FightDieRow(
                            die: const ColoredBox(color: Color(0xFF203040)),
                            dieSize: 96,
                            deciding: false,
                            rerollLabel: '',
                            confirmLabel: '',
                            rollLabel: lang == 'fr' ? 'Lancer' : 'Roll Dice',
                            onRoll: () {},
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);

          // Three plates never touch, and stay on the page.
          for (final n in [2, 3]) {
            final rects = [
              for (var i = 0; i < n; i++)
                tester.getRect(find.byKey(Key('plate_${n}_$i'))),
            ];
            for (var i = 1; i < n; i++) {
              expect(
                rects[i].left - rects[i - 1].right,
                greaterThanOrEqualTo(3.9),
                reason: '$n plates: $i touches ${i - 1}',
              );
            }
            expect(rects.first.left, greaterThanOrEqualTo(0));
            expect(rects.last.right, lessThanOrEqualTo(width));
          }
          // No health number is cut or ellipsised.
          for (final e in find.byKey(const Key('fight_plate_hp')).evaluate()) {
            final p = e.renderObject! as RenderParagraph;
            expect(p.didExceedMaxLines, isFalse);
            final painter = TextPainter(
              text: p.text,
              textDirection: TextDirection.ltr,
              textScaler: p.textScaler,
              maxLines: 1,
            )..layout();
            expect(
              painter.width,
              lessThanOrEqualTo(p.size.width + 0.5),
              reason: 'a health number is cut',
            );
            painter.dispose();
          }
          // The hero's plate is a foe's width.
          expect(
            tester.getSize(find.byKey(const Key('hero_plate'))).width,
            FightFoePlate.normalWidth,
          );
          // Every button takes a 44 dp tap.
          for (final k in [
            'colossus_reroll',
            'colossus_keep',
            'colossus_roll',
          ]) {
            expect(
              tester.getSize(find.byKey(Key(k))).height,
              greaterThanOrEqualTo(44),
              reason: k,
            );
          }
          if (shots != null) {
            await tester.runAsync(() async {
              final b = boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
              final im = await b.toImage(pixelRatio: 2);
              final bytes = await im.toByteData(format: ui.ImageByteFormat.png);
              Directory(shots).createSync(recursive: true);
              File('$shots/parts-$lang-${width.round()}-${scale}x.png')
                  .writeAsBytesSync(bytes!.buffer.asUint8List());
            });
          }
        });
      }
    }
  }

  testWidgets('the cut rises to the right through its middle', (tester) async {
    final (l, r) = FightSlantCut.edgesOf(400, 360);
    expect(l, greaterThan(400));
    expect(r, lessThan(400));
    expect((l + r) / 2, closeTo(400, 0.001));
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: FightSlantCut(midY: 300),
      ),
    );
    expect(find.byKey(const Key('fight_cut')), findsOneWidget);
  });

  testWidgets('the corner marks: each on its own chip, a tap goes through', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FightCornerMarks(
            marks: [
              GestureDetector(
                key: const Key('mark_a'),
                onTap: () => taps++,
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(child: Text('3')),
                ),
              ),
              const SizedBox(width: 40, height: 40),
            ],
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('mark_a'))).width, 40);
    await tester.tap(find.byKey(const Key('mark_a')));
    expect(taps, 1);
  });

  // Three foes on a short screen (360x640): a known weakness still shows, as
  // a mark beside the health number, on a narrow plate, nothing cut.
  testWidgets('a narrow plate keeps its x3 mark beside the health number', (
    tester,
  ) async {
    usePhone(tester, const Size(360, 640));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              for (var i = 0; i < 3; i++)
                SizedBox(
                  width: FightFoePlate.widthFor(3, 360),
                  child: FightFoePlate(
                    key: Key('p$i'),
                    name: 'Void Hound #$i',
                    hp: 34,
                    maxHp: 34,
                    narrow: true,
                    inlineElements: true,
                    elements: i == 0
                        ? const [
                            FightMark(
                              icon: Icons.local_fire_department,
                              text: '\u00d73',
                              weak: true,
                            ),
                          ]
                        : const [],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final mark = find.byKey(const Key('fight_plate_element_0'));
    expect(mark, findsOneWidget);
    final hp = find.byKey(const Key('fight_plate_hp')).first;
    expect(
      (tester.getTopLeft(mark).dy - tester.getTopLeft(hp).dy).abs(),
      lessThan(8),
      reason: 'the mark sits on the health number\'s line',
    );
  });

  testWidgets('a blow that surely fells says KO after the arrow', (
    tester,
  ) async {
    usePhone(tester, const Size(360, 640));
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              FightFoePlate(name: 'A', hp: 5, maxHp: 30, preview: 5, ko: true),
              FightFoePlate(name: 'B', hp: 30, maxHp: 30, preview: 4),
            ],
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('fight_plate_ko')), findsOneWidget);
    expect(find.text('KO'), findsOneWidget);
    expect(
      find.text('26'),
      findsOneWidget,
      reason: 'a foe that stands: its number',
    );
  });

  test('the page never drops the marks on a crowded short screen', () {
    final src = File('lib/screens/fight/fight_simple.dart').readAsStringSync();
    expect(src, contains('inlineElements: squeezed'));
    expect(src, isNot(contains('!squeezed ? _elementMarks')));
    expect(
      src,
      isNot(contains('!squeezed\n                      ? _elementMarks')),
    );
  });

  // The hero's shield is the armour meter: now over its full mark, and what
  // the blows leave of it ("12 → 8"); a flat armour is a bare number.
  testWidgets('the hero plate tells the armour meter', (tester) async {
    usePhone(tester, const Size(360, 640));
    Future<String?> armour({int now = 12, int max = 16, int after = -1}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FightHeroPlate(
              hp: 20,
              maxHp: 30,
              armour: now,
              armourMax: max,
              armourAfter: after,
            ),
          ),
        ),
      );
      final t = find.byKey(const Key('fight_plate_armour'));
      if (t.evaluate().isEmpty) return null;
      final now0 = (t.evaluate().first.widget as Text).data;
      // The pixel font has no arrow: an icon stands between the numbers.
      final a = find.byKey(const Key('fight_plate_armour_after'));
      if (a.evaluate().isEmpty) return now0;
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
      return '$now0 \u2192 ${(a.evaluate().first.widget as Text).data}';
    }

    expect(await armour(), '12/16');
    expect(await armour(after: 8), '12 \u2192 8');
    expect(await armour(now: 6, max: 16), '6/16', reason: 'after a blow');
    expect(await armour(now: 6, max: 16), '6/16', reason: 'after Ram: half');
    expect(await armour(now: 3, max: 0), '3', reason: 'a flat armour');
  });
}
