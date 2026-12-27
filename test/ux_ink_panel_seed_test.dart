// A paper panel with no key, title or seedText is seeded from its padding's
// numbers, the same at every app start (QA's #1519: it was seeded from
// padding.hashCode, which Dart does not keep between runs, so the Marks shop's
// header panel wore different stains at each start).
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_seed.dart';

void main() {
  test('the seed text is the padding\'s own numbers, fixed forever', () {
    // The default of InkPaperPanel: a literal, not a hash.
    expect(
      inkPanelSeedText(const EdgeInsets.fromLTRB(46, 20, 22, 16)),
      '46.0,20.0,22.0,16.0',
    );
    expect(
      InkSeed.of(inkPanelSeedText(const EdgeInsets.all(12))).n,
      InkSeed.of('12.0,12.0,12.0,12.0').n,
    );
  });

  test('equal paddings give one seed, different ones another', () {
    final a = InkSeed.of(inkPanelSeedText(const EdgeInsets.all(12)));
    final b = InkSeed.of(inkPanelSeedText(const EdgeInsets.all(12)));
    final c = InkSeed.of(inkPanelSeedText(const EdgeInsets.all(14)));
    expect(a.n, b.n);
    expect(a.n, isNot(c.n));
  });
}
