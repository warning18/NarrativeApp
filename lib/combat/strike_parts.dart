// Where the number of a strike comes from ("1 on the face + 13 from ..."):
// the fight's own sum, told in parts. The parts are kept as the sum is
// built (StrikeLedger), each step's change under the part it belongs to, so
// they add up to the number shown by construction, a share and its rounding
// included. Nothing here changes a number.

/// What a strike's number is made of.
enum StrikePart {
  /// The face as the die shows it; for a skill face, what the skill makes
  /// of the hero's own damage (its bonus, its multiplier, its blows).
  face,

  /// The damage the hero carries: the calling's start and the points its
  /// levels and cards put in its damage stat.
  rank,

  /// The worn gear: damage, stat scaling, alignment, sets and uniques, the
  /// element's bonus.
  gear,

  /// Everything that comes and goes: signs, perks, keywords, the ground and
  /// the sky, a momentum critical, the party's combos, the late rounds.
  bonuses,

  /// The calling's core: a full Fury, the Flurry's two hits, a full Edge or
  /// Aim, the Rime.
  calling,

  /// What the foe makes of it: a weakness (above 0), a known resistance,
  /// armour, a raised guard or a cover (below 0).
  foe,
}

/// The parts of a strike's number. A part can be below 0: a multiplier
/// under 1, a guard, a resistance.
class StrikeParts {
  const StrikeParts({
    this.face = 0,
    this.rank = 0,
    this.gear = 0,
    this.bonuses = 0,
    this.calling = 0,
    this.foe = 0,
    this.skillFace = false,
  });

  final int face, rank, gear, bonuses, calling, foe;

  /// Whether [face] is a skill's doing, not a number printed on the die.
  final bool skillFace;

  /// The number shown.
  int get total => face + rank + gear + bonuses + calling + foe;

  int operator [](StrikePart part) => switch (part) {
        StrikePart.face => face,
        StrikePart.rank => rank,
        StrikePart.gear => gear,
        StrikePart.bonuses => bonuses,
        StrikePart.calling => calling,
        StrikePart.foe => foe,
      };

  @override
  String toString() => '$total = face $face + rank $rank + gear $gear + '
      'bonuses $bonuses + calling $calling + foe $foe';
}

/// Keeps the parts of a sum while it is built.
class StrikeLedger {
  StrikeLedger({this.skillFace = false});

  final bool skillFace;
  final Map<StrikePart, int> _parts = {};
  int _total = 0;

  /// The sum so far.
  int get total => _total;

  /// [amount] more (or less) from [part].
  void add(StrikePart part, int amount) {
    _parts[part] = (_parts[part] ?? 0) + amount;
    _total += amount;
  }

  /// The sum is [total] after a step of [part]: the change is that part's.
  void reach(StrikePart part, int total) => add(part, total - _total);

  StrikeParts get parts => StrikeParts(
        face: _parts[StrikePart.face] ?? 0,
        rank: _parts[StrikePart.rank] ?? 0,
        gear: _parts[StrikePart.gear] ?? 0,
        bonuses: _parts[StrikePart.bonuses] ?? 0,
        calling: _parts[StrikePart.calling] ?? 0,
        foe: _parts[StrikePart.foe] ?? 0,
        skillFace: skillFace,
      );
}
