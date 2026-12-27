// The new fight page is drawn in the pixel font. A character that font lacks
// shows as an empty box (the "→" of the armour chip did), so no text of the
// page's files, nor any "simple_*" string, may use one. The list comes from
// assets/fonts/GLYPHS.json (what the font does not have).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Set<int> _absent() {
  final j = jsonDecode(
    File('assets/fonts/GLYPHS.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final list = j['PixelifySans-Regular.ttf']['absent_in_source'] as List;
  return {for (final h in list) int.parse(h as String, radix: 16)};
}

String _codeOnly(String line) {
  final t = line.trimLeft();
  if (t.startsWith('//')) return '';
  final i = line.indexOf(' // ');
  return i < 0 ? line : line.substring(0, i);
}

void main() {
  final absent = _absent();

  test('the fight page files write no character the pixel font lacks', () {
    final files = [
      'lib/screens/fight/fight_simple.dart',
      'lib/screens/fight/fight_page_parts.dart',
      'lib/screens/fight/fight_colossus.dart',
    ];
    final esc = RegExp(r'\\u\{?([0-9A-Fa-f]{4,6})\}?');
    final bad = <String>[];
    for (final f in files) {
      final lines = File(f).readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final code = _codeOnly(lines[i]);
        for (final r in code.runes) {
          if (absent.contains(r)) {
            bad.add('$f:${i + 1} U+${r.toRadixString(16)}');
          }
        }
        for (final m in esc.allMatches(code)) {
          if (absent.contains(int.parse(m.group(1)!, radix: 16))) {
            bad.add('$f:${i + 1} \\u${m.group(1)}');
          }
        }
      }
    }
    expect(bad, isEmpty);
  });

  test('the simple-page strings write no character the pixel font lacks', () {
    // The string table is private: read its source, block by block.
    final lines = File('lib/l10n/app_strings.dart').readAsLinesSync();
    final bad = <String>[];
    String? key;
    for (var i = 0; i < lines.length; i++) {
      final l = lines[i];
      final m = RegExp(r"^  '([a-z0-9_]+)': \{").firstMatch(l);
      if (m != null) {
        key = m.group(1);
      } else if (l.startsWith('  },')) {
        key = null;
      }
      if (key == null ||
          !(key.startsWith('simple_') || key.startsWith('fury_tip'))) {
        continue;
      }
      for (final r in l.runes) {
        if (absent.contains(r)) {
          bad.add('$key line ${i + 1} U+${r.toRadixString(16)}');
        }
      }
    }
    expect(bad, isEmpty);
  });
}
