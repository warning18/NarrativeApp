import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;

/// The dice a fight rolls: every roll of the fight screen (the faces, the
/// crits and dodges, the enemy's moves and targets, the affixes, the ground
/// and its anomaly, the loot) is drawn from the one Random it makes from
/// this. A fresh unseeded Random for each fight in play; a test hands in a
/// seeded one (`() => Random(7)`) so the fight it asserts on cannot turn out
/// differently from one run to the next. A fight screen built with its own
/// `random:` uses that instead.
final fightRandomProvider = Provider<Random Function()>((ref) {
  final seed = ref.watch(fightSeedProvider);
  return () => seed == null ? Random() : Random(seed);
});

/// The seed the next fight's dice are drawn with, or null for unseeded ones.
/// The Tower sets it as a floor's fight opens (towerFightSeedOf, v2.10.436):
/// a fight the app closed in starts again with the same dice. A test that
/// overrides [fightRandomProvider] keeps its own dice.
final fightSeedProvider = StateProvider<int?>((ref) => null);
