// The numbers inside the Tower's health bars are set in the display face
// (IMFell English SC, cut to the letters the game uses): every character they
// can show must be in that face, or the engine draws a box in its place (the
// "89 ▯ 84 / 89" the arrow made). Run for the text of a bar with no blow, with
// a ghosted blow, and the blow's tag.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/ink/ink_fight_marks.dart';

/// The code points of a TrueType font's best cmap (formats 4 and 12).
Set<int> _cmap(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  final tables = data.getUint16(4);
  var cmapAt = -1;
  for (var i = 0; i < tables; i++) {
    final at = 12 + i * 16;
    if (String.fromCharCodes(bytes.sublist(at, at + 4)) == 'cmap') {
      cmapAt = data.getUint32(at + 8);
    }
  }
  expect(cmapAt, isNonNegative, reason: 'no cmap table');
  final out = <int>{};
  final count = data.getUint16(cmapAt + 2);
  for (var i = 0; i < count; i++) {
    final platform = data.getUint16(cmapAt + 4 + i * 8);
    final encoding = data.getUint16(cmapAt + 4 + i * 8 + 2);
    final sub = cmapAt + data.getUint32(cmapAt + 4 + i * 8 + 4);
    final unicode =
        platform == 0 || (platform == 3 && (encoding == 1 || encoding == 10));
    if (!unicode) continue;
    final format = data.getUint16(sub);
    if (format == 4) {
      final segs = data.getUint16(sub + 6) ~/ 2;
      final ends = sub + 14;
      final starts = ends + segs * 2 + 2;
      final deltas = starts + segs * 2;
      final offsets = deltas + segs * 2;
      for (var s = 0; s < segs; s++) {
        final end = data.getUint16(ends + s * 2);
        final start = data.getUint16(starts + s * 2);
        if (start == 0xFFFF) continue;
        for (var c = start; c <= end; c++) {
          final ro = data.getUint16(offsets + s * 2);
          if (ro == 0) {
            if (((c + data.getInt16(deltas + s * 2)) & 0xFFFF) != 0) out.add(c);
          } else {
            final g = offsets + s * 2 + ro + (c - start) * 2;
            if (g + 2 <= bytes.length && data.getUint16(g) != 0) out.add(c);
          }
        }
      }
    } else if (format == 12) {
      final groups = data.getUint32(sub + 12);
      for (var g = 0; g < groups; g++) {
        final at = sub + 16 + g * 12;
        for (var c = data.getUint32(at); c <= data.getUint32(at + 4); c++) {
          out.add(c);
        }
      }
    }
  }
  return out;
}

void main() {
  test('a health bar\'s text only uses glyphs the display font has', () {
    final font = _cmap(
      File('assets/fonts/IMFellEnglishSC-Regular.ttf').readAsBytesSync(),
    );
    final texts = <String>[
      for (final (c, a, m) in [
        (89, 84, 89),
        (18, 11, 18),
        (0, 0, 7),
        (5, 0, 250),
      ]) ...[
        inkBarText(c, a, m),
        inkBarText(c, a, m, ghost: true),
        '-${c - a}',
      ],
    ];
    for (final text in texts) {
      for (final rune in text.runes) {
        expect(
          font.contains(rune),
          isTrue,
          reason: 'U+${rune.toRadixString(16)} in "$text" is not in the face',
        );
      }
    }
  });
}
