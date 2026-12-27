// A foe breathes (widgets/foe_breath.dart): its one standing frame, with the
// upper body one art pixel higher for half of each breath, the foes out of
// phase; nothing moves under Reduce Motion, with the setting off or with the
// strips switched off.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/widgets/foe_breath.dart';
import 'package:narrative_data_app/widgets/hero_anim.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A 8 x 16 picture: ink on rows 4 to 15 (a head on rows 4 to 7, a body under).
Future<ui.Image> _picture() {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  c.drawRect(const Rect.fromLTWH(2, 4, 4, 4), Paint()..color = Colors.white);
  c.drawRect(const Rect.fromLTWH(1, 8, 6, 8), Paint()..color = Colors.red);
  return rec.endRecording().toImage(8, 16);
}

Widget _host(
  ui.Image image,
  int phase, {
  bool reduce = false,
  List<Override> overrides = const [],
}) =>
    ProviderScope(
      key: UniqueKey(),
      overrides: overrides,
      child: MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(
            key: const Key('foe'),
            child: SizedBox(
              width: 16,
              height: 32,
              child: FoeBreath(
                image: image,
                phase: phase,
                src: const Rect.fromLTWH(0, 0, 8, 16),
                dst: (s) => Offset.zero & s,
              ),
            ),
          ),
        ),
      ),
    );

Future<List<int>> _pixels(WidgetTester t) async {
  late List<int> out;
  await t.runAsync(() async {
    final b = t.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('foe')),
    );
    final image = await b.toImage();
    out = (await image.toByteData())!.buffer.asUint8List().toList();
  });
  return out;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    heroAnimOn = true;
  });
  tearDown(() => heroAnimOn = false);

  testWidgets('the split is the middle of the inked rows', (t) async {
    late ui.Image image;
    late int split;
    await t.runAsync(() async {
      image = await _picture();
      split = await foeBreathSplitOf(image);
    });
    // Rows 4 to 15: 4 + 0.45 * 11, rounded.
    expect(split, 9);
  });

  testWidgets('the upper body rises for half a breath, then rests', (t) async {
    late ui.Image image;
    await t.runAsync(() async => image = await _picture());
    await t.pumpWidget(_host(image, 0));
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 10));
    final up = await _pixels(t);
    await t.pump(foeBreathPeriod * 0.7);
    final down = await _pixels(t);
    expect(up, isNot(down));
    await t.pump(foeBreathPeriod * 0.3);
    expect(await _pixels(t), up);
  });

  testWidgets('two foes breathe out of phase', (t) async {
    late ui.Image image;
    await t.runAsync(() async => image = await _picture());
    await t.pumpWidget(_host(image, 0));
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 10));
    final first = await _pixels(t);
    await t.pumpWidget(_host(image, 2));
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 10));
    expect(await _pixels(t), isNot(first));
  });

  testWidgets('Reduce Motion, the setting off and the switch keep it still', (
    t,
  ) async {
    late ui.Image image;
    await t.runAsync(() async => image = await _picture());
    for (final (reduce, setting, switchOn) in [
      (true, true, true),
      (false, false, true),
      (false, true, false),
    ]) {
      heroAnimOn = switchOn;
      await t.pumpWidget(
        _host(
          image,
          0,
          reduce: reduce,
          overrides: [
            heroIdleAnimProvider.overrideWith(
              (ref) => PersistedFlagNotifier('x', defaultValue: setting),
            ),
          ],
        ),
      );
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 10));
      final a = await _pixels(t);
      await t.pump(foeBreathPeriod * 0.7);
      expect(await _pixels(t), a, reason: '$reduce $setting $switchOn');
    }
  });
}
