// The Goblins' devices (a proposal, switched off): one per calling, built by
// a learned skill's face. A device stands beside the hero, works by itself
// each turn and may break after it worked, each turn riskier than the one
// before. Simulator only until the user has answered
// (docs/proposals/goblin-devices.md).

/// The studies' switch: the devices' skills are dealt and built.
bool goblinDevicesOn = false;

/// The devices' numbers (a study may set others).
class GoblinDeviceNumbers {
  const GoblinDeviceNumbers({
    this.risk = const [10, 20, 35, 50, 70, 90],
    this.ram = 2,
    this.bolt = 2,
    this.bite = 1,
    this.venom = 1,
    this.venomTurns = 2,
    this.burst = 3,
    this.mend = 2,
    this.zap = 2,
    this.facePart = 0,
    this.cost = 0,
    this.back = 1,
    this.worth = 3,
    this.chance = 0,
    this.fromFloor = 1,
  });

  /// The risk, out of 100, that it breaks after its first turn of work, its
  /// second...; the last one stays.
  final List<int> risk;

  final int ram, bolt, bite, venom, venomTurns, burst, mend, zap;

  /// The parts the face still adds, the parts it takes, what a broken one
  /// gives back.
  final int facePart, cost, back;

  /// What the bot thinks the face is worth over a plain hit.
  final double worth;

  /// The chance, out of 100, that a Level Up's skill card is the device (0:
  /// dealt as any other skill only).
  final int chance;

  /// The first floor whose Level Up may deal it.
  final int fromFloor;
}

GoblinDeviceNumbers goblinDeviceNumbers = const GoblinDeviceNumbers();

/// The device a skill's record builds (its calling); null for any other.
String? goblinDeviceOf(Object? skill) =>
    skill is Map && goblinDevicesOn ? skill['goblinDevice'] as String? : null;

/// The device standing in a fight.
class GoblinDevice {
  GoblinDevice(this.calling, {this.tier = 0});

  final String calling;

  /// Its skill's rank: one more on its number each.
  final int tier;

  /// The turns it worked.
  int turns = 0;

  int get riskNow => riskAt(turns + 1);

  /// The risk after its [turn]th turn of work.
  static int riskAt(int turn) {
    final risk = goblinDeviceNumbers.risk;
    return turn <= 0
        ? 0
        : risk[turn > risk.length ? risk.length - 1 : turn - 1];
  }

  /// The turn worked: whether it breaks.
  bool breaks(double Function() nextDouble) {
    final risk = riskNow;
    turns++;
    return nextDouble() * 100 < risk;
  }
}
