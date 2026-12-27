// QA: the app's own fonts for a test that draws real text (the test font is
// far wider, so only the bundled fonts tell the truth about a layout). One
// loader for every test; it was copied into 73 files.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show FontLoader;

/// The fonts the app bundles, family by family, read from pubspec.yaml: a font
/// added there is drawn in the tests too (Knewave, the fight's effect words,
/// was missing here and showed as blank boxes in every picture).
Map<String, List<String>> bundledFonts() {
  final families = <String, List<String>>{};
  for (final line in File('pubspec.yaml').readAsLinesSync()) {
    final family = RegExp(r'^\s*- family:\s*(\S+)').firstMatch(line);
    if (family != null) {
      families[family[1]!] = [];
      continue;
    }
    final font = RegExp(r'^\s*- asset:\s*(\S+)').firstMatch(line);
    if (font != null) families.values.last.add(font[1]!);
  }
  return families;
}

/// The bundled fonts, and the SDK's Material icons when they can be found (a
/// test font draws them as boxes), loaded once.
Future<void> loadAppFonts() async {
  final families = bundledFonts();
  for (final family in families.entries) {
    final loader = FontLoader(family.key);
    for (final path in family.value) {
      loader.addFont(
        Future.value(ByteData.view(File(path).readAsBytesSync().buffer)),
      );
    }
    await loader.load();
  }
  final root = Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/flutter';
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
    await loader.load();
  }
}

/// The phone's own serif ('serif', the pop-up notices), which no test has: the
/// app's prose font in its place, for the tools whose pictures are read.
Future<void> loadPhoneSerif() async {
  final prose = bundledFonts().entries.firstWhere(
        (f) => f.key.contains('Crimson') || f.key.contains('Prose'),
        orElse: () => bundledFonts().entries.first,
      );
  final loader = FontLoader('serif');
  for (final path in prose.value) {
    loader.addFont(
      Future.value(ByteData.view(File(path).readAsBytesSync().buffer)),
    );
  }
  await loader.load();
}
