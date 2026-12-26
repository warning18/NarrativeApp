// The cases of qa_tower_foes_turn_actions_test.dart, with the foes' own dice (v2.10.393: each foe throws
// its die and the face picks its move; the Tower's default for a new climb).
// The same cases and the same finders as qa_tower_foes_turn_actions_test.dart; only the fixture differs
// (support/tower_foes_turn.dart: `foeRealDice` on the saved run, the seed of
// the fights' random). Run in a process of its own: the two modes share the
// app's statics (a second mode in one process failed two cases that pass
// alone).
import 'qa_tower_foes_turn_actions_test.dart' as base;

void main() => base.runCases(real: true);
