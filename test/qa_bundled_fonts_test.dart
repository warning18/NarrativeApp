// QA guard: the tests draw with every font the app bundles
// (support/fonts.dart reads them from pubspec.yaml), each file is there, and
// no widget asks for a family the app does not ship.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/fonts.dart';

void main() {
  test('every bundled font is found and every family asked for is bundled', () {
    final fonts = bundledFonts();
    expect(fonts.keys, containsAll(['PixelifySans', 'Spectral', 'Knewave']));
    for (final MapEntry(key: family, value: files) in fonts.entries) {
      expect(files, isNotEmpty, reason: family);
      for (final file in files) {
        expect(File(file).existsSync(), isTrue, reason: file);
      }
    }
    // The phone's own families.
    const system = {'monospace', 'serif', 'sans-serif'};
    final unknown = <String>[];
    for (final file
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      for (final m in RegExp(
        "fontFamily:\\s*'([^']+)'",
      ).allMatches(file.readAsStringSync())) {
        final name = m[1]!;
        if (!fonts.containsKey(name) && !system.contains(name)) {
          unknown.add('${file.path}: $name');
        }
      }
    }
    expect(unknown, isEmpty);
  });
}
