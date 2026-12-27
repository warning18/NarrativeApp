import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../combat/fight_snapshot.dart';

export '../combat/fight_snapshot.dart';

/// The open fight's snapshot (fight_snapshot.dart): UX's feedback note reads
/// `ref.read(fightSnapshotProvider).read()`, null when no fight is open.
final fightSnapshotProvider = Provider<FightSnapshotHub>(
  (ref) => FightSnapshotHub(),
);
