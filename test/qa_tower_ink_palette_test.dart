// QA guard (Art's #6): the Tower's ink and card pictures (assets/visuals/
// tower_ink and tower_cards, 52 files) are drawn with one small palette: the
// Apollo greys and reds (docs/art/palette-apollo.md), a paper pair, an ink and
// a pewter grey, 17 colours in all, flat, with no half-transparent pixel. A
// picture that brings a colour of its own (a PixelLab export that was not
// remapped, a soft shadow) breaks the set and fails here with its colour and
// file. A colour added ON PURPOSE goes in the list below with Art's reason.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

/// 0xRRGGBB.
const _palette = <int>{
  // Apollo greys / ink
  0x090A14, 0x10141F, 0x151D28, 0x202E37, 0x394A50, 0x577277, 0x819796,
  0xA8B5B2, 0xC7CFCC, 0xEBEDE9,
  // Apollo reds
  0x411D31, 0x752438, 0xA53030,
  // The paper pair, the ink of the frames, the pewter
  0xC9C2A6, 0xE7E1CD, 0x28283A, 0x8B9BA0,
};

void main() {
  testWidgets('the Tower ink and card pictures keep to the one palette',
      (t) async {
    final files = [
      for (final d in const ['tower_ink', 'tower_cards'])
        ...Directory('assets/visuals/$d')
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.png'))
    ]..sort((a, b) => a.path.compareTo(b.path));
    expect(files.length, greaterThan(40));
    final foreign = <String>[];
    final semi = <String>[];
    await t.runAsync(() async {
      for (final f in files) {
        final codec = await ui.instantiateImageCodec(f.readAsBytesSync());
        final img = (await codec.getNextFrame()).image;
        final data = (await img.toByteData())!;
        final bad = <int>{};
        var half = 0;
        for (var i = 0; i < data.lengthInBytes; i += 4) {
          final a = data.getUint8(i + 3);
          if (a == 0) continue;
          if (a < 255) half++;
          final rgb = (data.getUint8(i) << 16) |
              (data.getUint8(i + 1) << 8) |
              data.getUint8(i + 2);
          if (!_palette.contains(rgb)) bad.add(rgb);
        }
        // The cards' painted grounds are Art's colourful set, the user's pick
        // of 21 December (v2.10.410): they keep their own colours; every
        // other picture still keeps to the ink palette.
        if (bad.isNotEmpty && !f.path.contains('card_bg_')) {
          foreign.add('${f.path}: ${[
            for (final c in bad.take(4))
              '#${c.toRadixString(16).padLeft(6, '0').toUpperCase()}'
          ].join(' ')}${bad.length > 4 ? ' (+${bad.length - 4})' : ''}');
        }
        if (half > 0) semi.add('${f.path}: $half half-transparent pixels');
        img.dispose();
        codec.dispose();
      }
    });
    expect(foreign, isEmpty,
        reason:
            'colours outside the Tower ink palette:\n${foreign.join('\n')}');
    expect(semi, isEmpty, reason: semi.join('\n'));
  });
}
