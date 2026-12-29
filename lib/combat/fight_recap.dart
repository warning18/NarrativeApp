// What a fight tells about the blows the hero took (the Tower's death
// recap, R4 of docs/proposals/tower-round-core.md): the app's fight (through
// its events, fight_events.dart) and the headless one (sim_combat.dart's
// SimFightOutcome.recap) fill the same recorder, so both hand back the same
// shape. Plumbing only: recording reads nothing back into the fight and
// draws no random number.

/// What took [FightHeroHit.skill] off the hero when no foe did: a status
/// tick, the ground, a reinforcement, a spell paid in health.
const String fightRecapPlainHit = 'hit';

/// One blow the hero took (its health, after block, armor and dodge).
class FightHeroHit {
  const FightHeroHit({
    required this.foe,
    required this.skill,
    required this.damage,
    required this.round,
  });

  /// The foe that struck: its place among the fight's foes (0 the first, in
  /// the order the fight was given them); -1 when none did ([skill] then
  /// names what did: 'poison', 'burn', 'ground', 'reinforcement', 'cost').
  final int foe;

  /// The foe's move skill id, or [fightRecapPlainHit] for its plain blow;
  /// for no foe, what took the health.
  final String skill;

  /// The health it took (more than 0).
  final int damage;

  /// The round it landed in (1 the first).
  final int round;

  /// A status tick (poison, burn), not a blow.
  bool get isStatus => foe < 0 && (skill == 'poison' || skill == 'burn');

  Map<String, dynamic> toJson() => {
        'foe': foe,
        'skill': skill,
        'damage': damage,
        'round': round,
      };

  static FightHeroHit? fromJson(Object? json) {
    if (json is! Map) return null;
    final damage = json['damage'];
    if (damage is! num) return null;
    return FightHeroHit(
      foe: (json['foe'] as num?)?.toInt() ?? -1,
      skill: json['skill']?.toString() ?? fightRecapPlainHit,
      damage: damage.toInt(),
      round: (json['round'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FightHeroHit &&
      other.foe == foe &&
      other.skill == skill &&
      other.damage == damage &&
      other.round == round;

  @override
  int get hashCode => Object.hash(foe, skill, damage, round);

  @override
  String toString() => 'FightHeroHit(foe $foe $skill -$damage r$round)';
}

/// What a fight recorded of the blows the hero took ([FightRecapRecorder]).
class FightRecap {
  const FightRecap({
    this.lastHits = const [],
    this.rounds = 0,
    this.lastRoundDamage = 0,
    this.statusDamage = 0,
    this.elite = false,
    this.affixes = const [],
    this.foeHealthLeft = const [],
    this.foeMaxHealth = const [],
    this.biggestBlow = 0,
  });

  /// The last [FightRecapRecorder.kept] hits, oldest first: the last one is
  /// the killing blow of a fight lost.
  final List<FightHeroHit> lastHits;

  /// The rounds the fight started.
  final int rounds;

  /// The health the hero lost in the last round a hit landed in.
  final int lastRoundDamage;

  /// The health status ticks took, the whole fight.
  final int statusDamage;

  /// Whether the fight's lone foe was an Elite (rolled as the fight began).
  final bool elite;

  /// Each foe's affixes as rolled (EnemyAffix names), in the foes' order;
  /// empty when none was told.
  final List<List<String>> affixes;

  /// Each foe's health left and max health as the fight ended, in the foes'
  /// order (the "so close" line after a fall, v2.10.437); empty when the
  /// fight's end was not seen.
  final List<int> foeHealthLeft;
  final List<int> foeMaxHealth;

  /// The hero's biggest single blow on a foe in this fight (a strike, its
  /// splash or a spell; the health it took off).
  final int biggestBlow;

  /// The foes still standing as the fight ended.
  int get foesStanding => foeHealthLeft.where((h) => h > 0).length;

  /// The killing blow of a fight lost; null when no hit was recorded.
  FightHeroHit? get lastHit => lastHits.isEmpty ? null : lastHits.last;
}

/// Records the blows the hero takes in one fight; [build] says what it saw.
class FightRecapRecorder {
  FightRecapRecorder();

  /// How many of the last hits are kept.
  static const int kept = 3;

  final List<FightHeroHit> _hits = [];
  int _rounds = 0;
  int _hitRound = 0;
  int _roundDamage = 0;
  int _statusDamage = 0;
  bool _elite = false;
  List<List<String>> _affixes = const [];
  List<int> _foeHealth = const [];
  List<int> _foeMax = const [];
  int _biggestBlow = 0;

  /// The hero dealt [damage] in one blow to a foe.
  void heroBlow(int damage) {
    if (damage > _biggestBlow) _biggestBlow = damage;
  }

  /// The foes as the fight ended: each one's health left and max health.
  void foesAtEnd(List<int> health, List<int> maxHealth) {
    _foeHealth = List.unmodifiable(health);
    _foeMax = List.unmodifiable(maxHealth);
  }

  /// The foes as rolled: [elite] and each foe's [affixes] (names).
  void foesRolled({required bool elite, required List<List<String>> affixes}) {
    _elite = elite;
    _affixes = [for (final a in affixes) List.unmodifiable(a)];
  }

  /// Round [round] started.
  void round(int round) {
    if (round > _rounds) _rounds = round;
  }

  /// The hero took [damage] from foe [foe] (-1 none) with [skill] in
  /// [round]; nothing when [damage] is 0.
  void hit({
    required int foe,
    required String skill,
    required int damage,
    required int round,
  }) {
    if (damage <= 0) return;
    this.round(round);
    if (round != _hitRound) {
      _hitRound = round;
      _roundDamage = 0;
    }
    _roundDamage += damage;
    final h = FightHeroHit(
      foe: foe,
      skill: skill.isEmpty ? fightRecapPlainHit : skill,
      damage: damage,
      round: round,
    );
    if (h.isStatus) _statusDamage += damage;
    _hits.add(h);
    if (_hits.length > kept) _hits.removeAt(0);
  }

  FightRecap build() => FightRecap(
        lastHits: List.unmodifiable(_hits),
        rounds: _rounds,
        lastRoundDamage: _roundDamage,
        statusDamage: _statusDamage,
        elite: _elite,
        affixes: List.unmodifiable(_affixes),
        foeHealthLeft: _foeHealth,
        foeMaxHealth: _foeMax,
        biggestBlow: _biggestBlow,
      );
}
