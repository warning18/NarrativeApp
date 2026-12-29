import 'dart:math';

import '../l10n/app_locale.dart';
import '../l10n/app_strings.dart';
import 'skill_extras.dart';
import 'status_effect.dart';
import 'enemy_intent.dart';
import 'face_keywords.dart';
import 'stat_rules.dart';

export 'enemy_intent.dart';
export 'stat_rules.dart';
export 'face_keywords.dart';
export 'skill_extras.dart';

/// Reads a skill or enemy-move record's `inflictsStatus`/`statusDuration`/
/// `statusMagnitude` fields into a [StatusEffect], or null if the record
/// doesn't inflict anything (the common case — most skills are plain
/// damage/heal). Shared by [resolvePlayerFace]'s Skill case and
/// [resolveEnemyMove] so both sides read the same three field names the
/// same way.
StatusEffect? _inflictedStatusFrom(Map<String, dynamic> record) {
  final type = statusEffectTypeFromString(record['inflictsStatus']?.toString());
  if (type == null) return null;
  final duration = (record['statusDuration'] as num?)?.toInt() ?? 0;
  if (duration <= 0) return null;
  return StatusEffect(
    type: type,
    remainingTurns: duration,
    magnitude: (record['statusMagnitude'] as num?)?.toInt() ?? 0,
  );
}

/// Maps an `element` value (as used on dice faces, skills, and enemy
/// moves — see [elementOptions] in `lib/gamedata/db_schema.dart`, kept in
/// sync with this map by hand since the schema layer deliberately doesn't
/// depend on gameplay code) to the item-field prefix items.json already
/// stores elemental gear bonuses under (e.g. `fireDmgBonus`/`fireResist`).
/// 'None' has no entry — it never earns a bonus or suffers a resist.
const Map<String, String> elementFieldPrefixes = {
  'Fire': 'fire',
  'Wind': 'wind',
  'Earth': 'earth',
  'Water': 'water',
  'Electricity': 'elec',
  'Void': 'void',
  'Ice': 'ice',
  'Light': 'light',
};

/// How strongly a skill works when it is set on a basic face (Attack,
/// Guard, Heal) instead of a skill face: its damage and healing are scaled
/// by this, never below what the face itself would have done. A skill face
/// casts at full power. Keeps every face open to skills without letting a
/// die of six top skills outclass the dice built around them.
const double channeledPower = 0.7;

class DiceFaceResult {
  const DiceFaceResult({
    required this.faceIndex,
    required this.faceName,
    required this.type,
    required this.value,
    required this.linkedSkillID,
    required this.element,
    this.channeledFrom = '',
    this.keywords = const {},
  });

  final int faceIndex;
  final String faceName;
  final String type;
  final int value;
  final String linkedSkillID;
  final String element;

  /// The basic action ('Attack', 'Defend', 'Heal') this face was before the
  /// player set a skill on it, or '' for a face that is a skill face of its
  /// own. A channeled skill works at reduced power (see dice_faces.dart),
  /// and [value] keeps the basic face's number as its floor.
  final String channeledFrom;

  /// The face's rule words (see face_keywords.dart): the die's own, one
  /// inscribed at the Hammersmith, or a Curse laid on it in a fight.
  final Set<FaceKeyword> keywords;

  bool get isChanneled => channeledFrom.isNotEmpty;

  bool hasKeyword(FaceKeyword keyword) => keywords.contains(keyword);

  DiceFaceResult _copy({
    String? faceName,
    String? type,
    int? value,
    String? linkedSkillID,
    String? element,
    String? channeledFrom,
    Set<FaceKeyword>? keywords,
  }) =>
      DiceFaceResult(
        faceIndex: faceIndex,
        faceName: faceName ?? this.faceName,
        type: type ?? this.type,
        value: value ?? this.value,
        linkedSkillID: linkedSkillID ?? this.linkedSkillID,
        element: element ?? this.element,
        channeledFrom: channeledFrom ?? this.channeledFrom,
        keywords: keywords ?? this.keywords,
      );

  DiceFaceResult withLinkedSkillID(String linkedSkillID) =>
      _copy(linkedSkillID: linkedSkillID);

  DiceFaceResult withFaceName(String faceName) => _copy(faceName: faceName);

  DiceFaceResult withValue(int value) => _copy(value: value);

  DiceFaceResult withKeywords(Set<FaceKeyword> keywords) =>
      _copy(keywords: keywords);

  /// This face striking with [element] (a strike sign's, see signs.dart).
  DiceFaceResult withElement(String element) => _copy(element: element);

  /// This face turned into a plain [type] face ('Attack', 'Defend',
  /// 'Heal' or 'Empty') of [value]: what a Silence leaves of a skill, or a
  /// Curse of a guard.
  DiceFaceResult asBasic(String type, {int? value}) => _copy(
        type: type,
        value: value ?? this.value,
        linkedSkillID: '',
        channeledFrom: '',
      );

  /// This basic face turned into [skillId], cast at channeled power.
  DiceFaceResult channeling(String skillId) =>
      _copy(type: 'Skill', linkedSkillID: skillId, channeledFrom: type);
}

DiceFaceResult rollDie(List<Map<String, dynamic>> faces, Random random) {
  final weights =
      faces.map((f) => (f['weight'] as num?)?.toDouble() ?? 1.0).toList();
  final totalWeight = weights.fold<double>(0, (sum, w) => sum + w);

  var roll = totalWeight <= 0 ? 0.0 : random.nextDouble() * totalWeight;
  for (var i = 0; i < faces.length; i++) {
    roll -= weights[i];
    if (roll <= 0) {
      return _faceFromJson(faces[i], i);
    }
  }
  return _faceFromJson(faces.last, faces.length - 1);
}

DiceFaceResult _faceFromJson(Map<String, dynamic> face, int index) =>
    faceFromJson(face, index);

/// Face [index] of a die, as it lands: its dice.json record read into a
/// [DiceFaceResult], keywords included.
DiceFaceResult faceFromJson(Map<String, dynamic> face, int index) {
  return DiceFaceResult(
    faceIndex: index,
    faceName: face['faceName']?.toString() ?? '',
    type: face['type']?.toString() ?? 'Empty',
    value: (face['value'] as num?)?.toInt() ?? 0,
    linkedSkillID: face['linkedSkillID']?.toString() ?? '',
    element: face['element']?.toString() ?? 'None',
    keywords: faceKeywordsOf(face),
  );
}

class PlayerActionResult {
  const PlayerActionResult({
    required this.damageDealt,
    required this.healingDone,
    required this.blockAmount,
    required this.message,
    this.inflictedStatus,
    this.isCritical = false,
    this.manaGained = 0,
    this.extras = SkillExtras.none,
  });

  final int damageDealt;
  final int healingDone;
  final int blockAmount;
  final String message;

  /// Mana a `Mana` face or a mana skill (see a skill's `manaGain`)
  /// restores to the party's pool (see `maxManaFor` in spells.dart),
  /// Wisdom bonus included -- 0 for every other face.
  final int manaGained;

  /// A status effect this face's skill inflicts on the enemy, if any —
  /// only Skill faces can carry one (see the skill's own
  /// `inflictsStatus`/`statusDuration`/`statusMagnitude` fields).
  final StatusEffect? inflictedStatus;

  /// The rules the skill carries beyond the numbers above (see
  /// skill_extras.dart) -- none for every face but a skill that names some.
  final SkillExtras extras;

  /// True when [criticalChanceFor] rolled a hit on this face's damage --
  /// always false for a face that dealt no damage (a pure heal/block, or a
  /// fizzled skill), so it never surfaces on something with nothing to
  /// amplify.
  final bool isCritical;
}

/// Critical-hit chance (0-100) for an attacker with the given Luck score --
/// a flat 5% baseline (everyone gets the occasional lucky hit) plus
/// [critPerLuck] points per Luck, capped at [critCap] so even a heavily
/// luck-built character still lands a normal hit more often than not.
double criticalChanceFor(int luck) => min(critCap, 5 + luck * critPerLuck);

/// Dodge chance (0-100) for a defender with the given Dexterity score:
/// [dodgePerDexterity] a point (stat_rules.dart), and for a ranger or a
/// rogue ([professionId]) a smaller share of their [perception], capped at
/// [dodgeCap] since a dodge blocks 100% of the incoming hit rather than
/// just adding a bonus.
double dodgeChanceFor(
  int dexterity, {
  int perception = 0,
  String? professionId,
}) =>
    min(
      dodgeCap,
      5 +
          dexterity * dodgePerDexterity +
          perceptionDodgeBonus(professionId, perception),
    );

/// A critical hit multiplies the face's already-computed damage by this
/// much -- shared by every damaging face type so a crit means the same
/// thing everywhere it can happen.
const double _criticalDamageMultiplier = 1.5;

/// [_criticalDamageMultiplier], for the rules that change what a
/// critical hit is worth (specialisations.dart).
const double criticalDamageMultiplier = _criticalDamageMultiplier;

int _withCritical(
  int damage,
  int luck,
  Random? random, [
  double critChanceBonus = 0,
]) {
  if (damage <= 0 || random == null) return damage;
  // A flat gear bonus (a set's or a unique's, see gear_effects.dart) sits
  // on top of the Luck curve and shares its cap plus a little headroom.
  final chance = min(50.0, criticalChanceFor(luck) + critChanceBonus);
  if (random.nextDouble() * 100 >= chance) return damage;
  return criticalDamage(damage);
}

/// [damage] as a critical hit -- what [_withCritical] deals when the Luck
/// roll lands, exposed so a guaranteed crit (see FightScreen's momentum)
/// hits for exactly the same amount a lucky one would.
int criticalDamage(int damage) =>
    damage <= 0 ? damage : (damage * _criticalDamageMultiplier).round();

/// Damage/heal multiplier a skill gets from the wielder's alignment: a
/// skill tagged `alignment: 'Good'` or `'Evil'` in skills.json is
/// [alignedSkillMultiplier] times stronger in the hands of a character of
/// that alignment and [opposedSkillMultiplier] times weaker in the hands
/// of the opposite one; a Neutral character, or an untagged skill, gets
/// 1.0. The player's own alignment stands for the whole party (allies
/// don't track one), exactly as the skills screen's alignment gate does.
const double alignedSkillMultiplier = 1.25;
const double opposedSkillMultiplier = 0.75;

double alignmentSkillMultiplier(
  Map<String, dynamic>? skill,
  String alignmentLabel,
) {
  final skillAlignment = skill?['alignment']?.toString() ?? '';
  if (skillAlignment.isEmpty || alignmentLabel == 'Neutral') return 1.0;
  if (skillAlignment == alignmentLabel) return alignedSkillMultiplier;
  if ((skillAlignment == 'Good' && alignmentLabel == 'Evil') ||
      (skillAlignment == 'Evil' && alignmentLabel == 'Good')) {
    return opposedSkillMultiplier;
  }
  return 1.0;
}

PlayerActionResult resolvePlayerFace(
  DiceFaceResult face,
  Map<String, dynamic> skills,
  int baseDamage, {
  AppLanguage language = AppLanguage.en,
  List<StatusEffect> activeEffects = const [],
  int wisdomHealBonus = 0,
  int wisdomManaBonus = 0,
  int luck = 0,
  Random? random,
  bool forceCritical = false,
  String alignmentLabel = 'Neutral',
  double critChanceBonus = 0,
  int armor = 0,
}) {
  String t(String key) => trFor(language, key);
  // French sets a space before a colon (non-breaking, so the line never starts with it).
  final colon = language == AppLanguage.fr ? '\u00A0:' : ':';
  int withCrit(int rawDamage) => forceCritical
      ? criticalDamage(rawDamage)
      : _withCritical(rawDamage, luck, random, critChanceBonus);
  switch (face.type) {
    case 'Attack':
      final rawDamage = applyWeaken(baseDamage + face.value, activeEffects);
      final damage = withCrit(rawDamage);
      final crit = damage != rawDamage;
      return PlayerActionResult(
        damageDealt: damage,
        healingDone: 0,
        blockAmount: 0,
        isCritical: crit,
        message: '${face.faceName}$colon ${t('you_deal_prefix')} $damage '
            '${t('damage_word')}${crit ? ' ${t('critical_hit_suffix')}' : ''}.',
      );
    case 'Defend':
      return PlayerActionResult(
        damageDealt: 0,
        healingDone: 0,
        blockAmount: face.value,
        message:
            '${face.faceName}$colon ${t('you_brace_prefix')} ${face.value} ${t('block_word')}.',
      );
    case 'Skill':
      final effectiveSkillId =
          face.linkedSkillID.isEmpty ? 'heavy_attack' : face.linkedSkillID;
      final skill = skills[effectiveSkillId] as Map<String, dynamic>?;
      if (skill == null && face.isChanneled) {
        // A skill the actor can no longer use leaves the basic face as it
        // was rather than fizzling.
        return resolvePlayerFace(
          DiceFaceResult(
            faceIndex: face.faceIndex,
            faceName: face.faceName,
            type: face.channeledFrom,
            value: face.value,
            linkedSkillID: '',
            element: face.element,
          ),
          skills,
          baseDamage,
          language: language,
          activeEffects: activeEffects,
          wisdomHealBonus: wisdomHealBonus,
          wisdomManaBonus: wisdomManaBonus,
          luck: luck,
          random: random,
          forceCritical: forceCritical,
          alignmentLabel: alignmentLabel,
          critChanceBonus: critChanceBonus,
          armor: armor,
        );
      }
      if (skill == null) {
        return PlayerActionResult(
          damageDealt: 0,
          healingDone: 0,
          blockAmount: 0,
          message: t('skill_fizzles'),
        );
      }
      final damageMod = (skill['damageMod'] as num?)?.toInt() ?? 0;
      final multiplier = (skill['damageMultiplier'] as num?)?.toDouble() ?? 1.0;
      final alignmentMultiplier = alignmentSkillMultiplier(
        skill,
        alignmentLabel,
      );
      final baseHealAmount = (skill['healAmount'] as num?)?.toInt() ?? 0;
      var healAmount = baseHealAmount > 0
          ? ((baseHealAmount + wisdomHealBonus) * alignmentMultiplier).round()
          : 0;
      final extras = SkillExtras.fromRecord(skill);
      // Damage that leans on the caster's armor (Bastion Slam), struck once
      // for each of the skill's blows.
      final armorBonus = (armor * extras.damageFromArmor).round();
      var skillDamage = ((baseDamage + damageMod + armorBonus) *
              multiplier *
              alignmentMultiplier *
              extras.strikes)
          .round();
      // A skill set on a basic face works at channeled power, but never
      // below what the face did on its own: an Attack face still hits for
      // its attack, a Heal face still heals its amount.
      if (face.isChanneled) {
        if (skillDamage > 0) {
          skillDamage = (skillDamage * channeledPower).round();
          if (face.channeledFrom == 'Attack') {
            skillDamage = max(skillDamage, baseDamage + face.value);
          }
        }
        if (healAmount > 0) {
          healAmount = (healAmount * channeledPower).round();
          if (face.channeledFrom == 'Heal') {
            healAmount = max(healAmount, face.value + wisdomHealBonus);
          }
        }
      }
      // A mana skill (Channel, Prayer) fills the pool like a Mana face,
      // Wisdom bonus included; set on a basic face it keeps at least 1.
      final baseManaGain = (skill['manaGain'] as num?)?.toInt() ?? 0;
      var manaGain = baseManaGain > 0 ? baseManaGain + wisdomManaBonus : 0;
      if (face.isChanneled && manaGain > 0) {
        manaGain = max(1, (manaGain * channeledPower).round());
      }
      // The shield a skill raises, at channeled power on a basic face.
      var skillBlock = extras.block;
      if (face.isChanneled && skillBlock > 0) {
        skillBlock = max(1, (skillBlock * channeledPower).round());
      }
      final rawDamage = applyWeaken(skillDamage, activeEffects);
      final damage = withCrit(rawDamage);
      final crit = damage != rawDamage;
      final flavor = skill['battleMessage']?.toString() ?? '${face.faceName}!';
      // Standard dice faces (Attack/Defend/Heal) always spell out the exact
      // numbers in their preview message; skill faces should be no
      // different, on top of whatever flavor text the skill defines.
      final statParts = <String>[
        if (damage > 0)
          '${t('you_deal_prefix')} $damage ${t('damage_word')}'
              '${extras.strikes > 1 ? ' (${extras.strikes} ${t('blows_word')})' : ''}'
              '${crit ? ' ${t('critical_hit_suffix')}' : ''}',
        if (skillBlock > 0)
          '${t('you_brace_prefix')} $skillBlock ${t('block_word')}',
        if (healAmount > 0)
          '${t('you_recover_prefix')} $healAmount ${t('hp_label')}',
        if (manaGain > 0)
          '${t('you_recover_prefix')} $manaGain ${t('mana_label')}',
      ];
      // The numbers open a sentence after the flavour: a capital first.
      final stats = statParts.join(', ');
      final message = statParts.isEmpty
          ? flavor
          : '$flavor ${stats[0].toUpperCase()}${stats.substring(1)}.';
      return PlayerActionResult(
        damageDealt: damage,
        healingDone: healAmount,
        blockAmount: skillBlock,
        isCritical: crit,
        manaGained: manaGain,
        message: message,
        inflictedStatus: _inflictedStatusFrom(skill),
        extras: extras,
      );
    case 'Heal':
      final healAmount = face.value + wisdomHealBonus;
      return PlayerActionResult(
        damageDealt: 0,
        healingDone: healAmount,
        blockAmount: 0,
        message:
            '${face.faceName}$colon ${t('you_recover_prefix')} $healAmount ${t('hp_label')}.',
      );
    case 'Mana':
      final manaGain = face.value + wisdomManaBonus;
      return PlayerActionResult(
        damageDealt: 0,
        healingDone: 0,
        blockAmount: 0,
        manaGained: manaGain,
        message:
            '${face.faceName}$colon ${t('you_recover_prefix')} $manaGain ${t('mana_label')}.',
      );
    case 'Empty':
    default:
      return PlayerActionResult(
        damageDealt: 0,
        healingDone: 0,
        blockAmount: 0,
        message:
            '${face.faceName.isEmpty ? t('miss_label') : face.faceName}$colon ${t('nothing_happens')}',
      );
  }
}

class EnemyMoveResult {
  const EnemyMoveResult({
    required this.damage,
    required this.message,
    this.inflictedStatus,
    this.element = 'None',
    this.healAmount = 0,
    this.skillId = '',
    this.intent = EnemyIntent.attack,
    this.guardAmount = 0,
    this.rallyPercent = 0,
    this.releaseMessage = '',
    this.tamper,
  });

  /// What the move does to the party's dice (v1.182), if anything: a Hex,
  /// Silence or Curse (the enemy's whole turn, see [EnemyIntent.tamper]),
  /// or a Mirror (an attack that hits back with the party's best blow).
  final DiceTamper? tamper;

  /// What the move does to its target. For a [EnemyIntent.charge] it's the
  /// blow the wind-up will release next turn; for a heal, guard or rally
  /// it's 0 (the enemy doesn't swing that turn).
  final int damage;
  final String message;

  /// What the enemy does with its turn (see enemy_intent.dart).
  final EnemyIntent intent;

  /// Block a [EnemyIntent.guard] raises.
  final int guardAmount;

  /// Damage bonus, in percent, a [EnemyIntent.rally] gives the enemy and
  /// every living packmate.
  final int rallyPercent;

  /// The line a [EnemyIntent.charge]'s blow lands with, the turn after the
  /// wind-up ('' for the default).
  final String releaseMessage;

  /// The skills.json id of the move used, or '' for a plain attack -- what
  /// the fight screen plays on screen for it (see skill_vfx.dart).
  final String skillId;

  /// A status effect this move inflicts on its target, if any — read from
  /// the referenced skill's own `inflictsStatus` fields; a move with no
  /// `skillID` (a plain attack) never inflicts one.
  final StatusEffect? inflictedStatus;

  /// The element this move hits with — the referenced skill's own
  /// `element` field, or 'None' for a plain base attack. Lets the caller
  /// apply the target's matching `<prefix>Resist` gear bonus the same way
  /// it already applies armor/block.
  final String element;

  /// The referenced skill's own `healAmount` field: what the enemy mends
  /// itself by when it uses the move (a heal, or a strike that also heals
  /// like Shadow Step). Scaled with the enemy's health by the fight screen
  /// (see scaledEnemyHeal).
  final int healAmount;
}

EnemyMoveResult resolveEnemyMove({
  required Map<String, dynamic> enemy,
  required Map<String, dynamic> skills,
  required int enemyCurrentHealth,
  required int enemyMaxHealth,
  required Random random,
  AppLanguage language = AppLanguage.en,
  List<StatusEffect> activeEffects = const [],
  Set<String> elementsHitThisRound = const {},
}) {
  String t(String key) => trFor(language, key);
  final moves =
      (enemy['skillMoves'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
  final healthPercent =
      enemyMaxHealth <= 0 ? 100.0 : (enemyCurrentHealth / enemyMaxHealth) * 100;
  final enemyName = enemy['enemyName']?.toString() ?? t('the_enemy_label');
  final baseDamage = (enemy['damage'] as num?)?.toInt() ?? 0;

  final sortedMoves = [...moves]..sort((a, b) {
      final priorityA = (a['priority'] as num?)?.toInt() ?? 0;
      final priorityB = (b['priority'] as num?)?.toInt() ?? 0;
      return priorityB.compareTo(priorityA);
    });

  for (final move in sortedMoves) {
    final condition = move['condition']?.toString() ?? 'Always';
    final chance = (move['chance'] as num?)?.toDouble() ?? 100;
    final healthThreshold = (move['healthThreshold'] as num?)?.toDouble() ?? 0;

    bool matches;
    switch (condition) {
      case 'Always':
        matches = true;
      case 'Chance':
        matches = random.nextDouble() * 100 <= chance;
      case 'OnLowHealth':
        // The health gate opens the move; `chance` (authored 40-60 on
        // every current entry) then decides whether it fires this turn,
        // same as a plain Chance move -- otherwise a wounded enemy nukes
        // every single turn regardless of what its data says.
        matches = healthPercent <= healthThreshold &&
            random.nextDouble() * 100 <= chance;
      case 'OnHitByElement':
        matches = elementsHitThisRound.contains(
          move['requiredElement']?.toString() ?? '',
        );
      default:
        matches = false;
    }

    if (!matches) continue;

    final skillId = move['skillID']?.toString() ?? '';
    if (skillId.isNotEmpty && skills.containsKey(skillId)) {
      final skill = skills[skillId] as Map<String, dynamic>;
      final damageMod = (skill['damageMod'] as num?)?.toInt() ?? 0;
      final multiplier = (skill['damageMultiplier'] as num?)?.toDouble() ?? 1.0;
      final intent = enemyIntentOf(skill);
      final strike = (baseDamage + (damageMod * multiplier)).round();
      final damage = switch (intent) {
        EnemyIntent.attack => applyWeaken(strike, activeEffects),
        EnemyIntent.charge => applyWeaken(
            (strike *
                    ((skill['chargeMultiplier'] as num?)?.toDouble() ??
                        defaultChargeMultiplier))
                .round(),
            activeEffects,
          ),
        _ => 0,
      };
      // A player skill an enemy borrows says "you" to the player; its
      // enemy-voiced line reads right from the other side of the fight.
      final enemyLine = language == AppLanguage.fr
          ? skill['enemyBattleMessage_fr']?.toString() ??
              skill['enemyBattleMessage']?.toString()
          : skill['enemyBattleMessage']?.toString();
      return EnemyMoveResult(
        damage: damage,
        message: enemyLine ??
            skill['battleMessage']?.toString() ??
            '$enemyName ${t('attacks_suffix')}',
        inflictedStatus:
            intent == EnemyIntent.attack || intent == EnemyIntent.charge
                ? _inflictedStatusFrom(skill)
                : null,
        element: skill['element']?.toString() ?? 'None',
        healAmount: (skill['healAmount'] as num?)?.toInt() ?? 0,
        skillId: skillId,
        intent: intent,
        guardAmount: intent == EnemyIntent.guard
            ? (baseDamage *
                    ((skill['guardMultiplier'] as num?)?.toDouble() ??
                        defaultGuardMultiplier))
                .round()
            : 0,
        rallyPercent: intent == EnemyIntent.rally
            ? (skill['rallyPercent'] as num?)?.toInt() ?? defaultRallyPercent
            : 0,
        tamper: diceTamperNamed(skill['tamper']?.toString()),
        releaseMessage: intent == EnemyIntent.charge
            ? (language == AppLanguage.fr
                    ? skill['releaseMessage_fr']?.toString()
                    : null) ??
                skill['releaseMessage']?.toString() ??
                ''
            : '',
      );
    }
    break;
  }

  return EnemyMoveResult(
    damage: applyWeaken(baseDamage, activeEffects),
    message: '$enemyName ${t('attacks_suffix')}',
  );
}

/// Enemies excluded from both the Elite-promotion roll (see
/// `fight_screen.dart`'s `_eliteChance`) and any multi-enemy pack draw (see
/// `SubNodeEngine`'s pack rolling) — the game's tuned "wall" bosses
/// (`inquisition_high_warden`, `hollow_court_zealot`, `void_manifestation`,
/// all three regression-tested by `test/boss_balance_test.dart`) plus the
/// two other individually-tuned uniques (`kroll_the_branded`,
/// `void_stalker`). These fights stay exactly as tuned -- solo, never
/// reskinned, never diluted into a pack -- so their win-rate bands hold.
const Set<String> soloOnlyEnemyIds = {
  'inquisition_high_warden',
  'hollow_court_zealot',
  'void_manifestation',
  'kroll_the_branded',
  'void_stalker',
  'hollow_court_inquisitor',
  'void_archon',
  'white_admiral',
  'void_sovereign',
  // The story's own duels: a turned companion, the legate's champion, the
  // masked penitent -- never a random draw, never a pack, never Elite.
  'kelda_turned',
  'sable_turned',
  'maren_turned',
  'liora_turned',
  'vess_turned',
  'grosh_turned',
  'tobin_turned',
  'malrik_turned',
  'inquisition_legate',
  'masked_penitent',
  // The war for the Lantern Throne and the last battle (v1.196): the three
  // claimants' last stands at Candlehold, and the Tear-Herald on the
  // Hollow Shore.
  'claimant_vane',
  'claimant_morrow',
  'claimant_tallis',
  'tear_herald',
  // Chapter 1's Inquisitor-General, who drags Lysa out of the house.
  'aurel_vane',
};

/// Enemies met only where the story puts them -- never a random draw and
/// never in a random pack -- without being bosses: the White Soldiers of
/// chapter 1's casino, the Tide-Mother's arms, which come over the rail
/// only in her battle (see sea_beasts.dart), the casino's first fight
/// (v1.196: the bouncer, the looter and the sore loser, each a lesson) and
/// the wreck's scavengers in the Waste.
const Set<String> storyOnlyEnemyIds = {
  'white_soldier',
  'kraken_arm',
  'den_bouncer',
  'den_looter',
  'sore_loser',
  'wreck_scavenger',
};

/// Each zone's own boss (zones.json `bossEnemyId`), met at the end of its
/// expedition: never a random draw, never in a random pack and never
/// promoted to Elite. Unlike [soloOnlyEnemyIds] they keep the regular
/// enemies' difficulty curve, which their numbers are tuned for.
const Set<String> zoneBossEnemyIds = {
  'dock_overseer',
  'plague_hound',
  'smuggler_captain',
  'iron_golem',
  'bone_warden',
  'tear_spawn',
  'strand_colossus',
  'horn_taker',
  'teind_rider',
  'frost_kept_giant',
  // v1.179's escorts and deliveries.
  'brine_jack',
  'purifier_vell',
  'knell_keeper',
  'rime_bailiff',
  'glass_shepherd',
};

/// The Green Descent's guardians (tower_descent.dart's descentGuardians):
/// fought as tuned, as the Tower's own bosses are, never promoted to Elite
/// and never given an affix (Descent PR 6: the rolls made its depth-12 keeper
/// a wall, 82% of the bot's climbs ending there), without a story trophy.
const Set<String> guardianEnemyIds = {
  'descent_moss_warden',
  'descent_stone_sentinel',
  'descent_bone_keeper',
  'descent_waking_finger',
  'descent_gardener',
};

/// Whether [enemyId] may be drawn at random (a detour, an expedition's
/// events, a pack) or promoted to Elite: not a boss, a story duel, a
/// story-only enemy, a zone's boss or a Descent guardian.
bool isRandomDrawEnemy(String enemyId) =>
    !soloOnlyEnemyIds.contains(enemyId) &&
    !guardianEnemyIds.contains(enemyId) &&
    !storyOnlyEnemyIds.contains(enemyId) &&
    !zoneBossEnemyIds.contains(enemyId);

/// Whether beating [enemyId] leaves a Champion's Trophy (see
/// face_smithing.dart): a boss met where the story or a zone puts it, a
/// story duel, a solo-only unique or a zone's own boss. An enemy with
/// phases that can be drawn at random (a tier-2 hunter, the Rat Matriarch,
/// the Penitent) fights like a boss but is none for this.
bool dropsBossTrophy(String enemyId) =>
    soloOnlyEnemyIds.contains(enemyId) || zoneBossEnemyIds.contains(enemyId);

/// How much detail the party can currently see into an enemy's telegraphed
/// next move -- a hard threshold on `effectivePerception`, not a percentage
/// chance like [criticalChanceFor]/[dodgeChanceFor]: whether a telegraph is
/// visible is always yes/no, never a coinflip.
enum TelegraphTier {
  /// effectivePerception < 1 -- no telegraph UI at all for this enemy.
  none,

  /// 1-4 -- WHO the enemy will target, nothing else.
  target,

  /// 5-9 -- WHO, plus a broad category of the incoming move (see
  /// [MoveCategory]) -- an icon-level hint, not the exact skill or element.
  category,

  /// >=10 -- WHO, the move's real flavor/name, its element, and roughly
  /// what it does.
  full,
}

/// The detail tier the party can currently read one enemy's telegraphed
/// next move at, from [perception] (the highest Perception among currently
/// conscious party members -- see `FightScreen`'s `_bestPartyPerception`)
/// and that enemy's own [guile]. `effectivePerception = max(0, perception -
/// guile)`, bucketed into [TelegraphTier]. Pure and RNG-free -- every enemy
/// in a pack can sit at a different tier at once, since each has its own
/// Guile.
TelegraphTier telegraphTierFor(int perception, int guile) {
  final effectivePerception = max(0, perception - guile);
  if (effectivePerception < 1) return TelegraphTier.none;
  if (effectivePerception < 5) return TelegraphTier.target;
  if (effectivePerception < 10) return TelegraphTier.category;
  return TelegraphTier.full;
}

/// Broad category an enemy's move falls into, for a [TelegraphTier.category]
/// preview -- coarser than the move's real effect, matching what a
/// mid-Perception read can actually tell. A status-inflicting move always
/// reads as [statusDebuff], even if it also deals damage (the debuff is the
/// scarier, more decision-relevant half of "roughly what it does"); a
/// heal, guard, wind-up or rally reads as what it is (see [EnemyIntent]);
/// everything else is a plain [attack].
enum MoveCategory {
  attack,
  healSelf,
  statusDebuff,
  guard,
  charge,
  rally,

  /// A Hex, Silence or Curse on the party's dice (v1.182).
  tamper,

  /// A Mirror: the party's best blow of the round, sent back.
  mirror,
}

MoveCategory categoryFor(EnemyMoveResult move) {
  if (move.tamper == DiceTamper.mirror) return MoveCategory.mirror;
  if (move.intent == EnemyIntent.tamper) return MoveCategory.tamper;
  if (move.inflictedStatus != null) return MoveCategory.statusDebuff;
  switch (move.intent) {
    case EnemyIntent.heal:
      return MoveCategory.healSelf;
    case EnemyIntent.guard:
      return MoveCategory.guard;
    case EnemyIntent.charge:
      return MoveCategory.charge;
    case EnemyIntent.rally:
      return MoveCategory.rally;
    case EnemyIntent.tamper:
      return MoveCategory.tamper;
    case EnemyIntent.attack:
      break;
  }
  if (move.healAmount > 0 && move.damage <= 0) return MoveCategory.healSelf;
  return MoveCategory.attack;
}

/// Skill tiers run 0 (just unlocked, base numbers) through [maxSkillTier]
/// (fully upgraded). Each tier above 0 costs [skillTierUpgradeCost] essence.
const int maxSkillTier = 3;

/// Cost, in skill essence, to go from [currentTier] to `currentTier + 1`.
/// Essence comes in with XP (a level takes the level × 100), so the rising
/// cost (1,000 / 2,000 / 3,000) puts a first tier around level 5, a first
/// skill at tier 3 around level 11, and about three by the end of a run:
/// the die's best faces, not every skill.
int skillTierUpgradeCost(int currentTier) => (currentTier + 1) * 1000;

/// Returns a copy of [skill] with its combat numbers boosted for [tier] —
/// +25% damageMod/healAmount and +0.1 damageMultiplier per tier. Never
/// mutates the shared skills-db record itself (enemies read from the same
/// table via their own skillID references), so callers apply this to a
/// per-actor copy right before resolving a face, not to the db in place.
///
/// [wardRanks] (a climb begun with it, TowerRun.wardRanks): a ward that
/// deals no damage gains one block a tier and stays a ward, instead of a
/// multiplier that made it a strike for 1 (#1842).
/// [rankFloor] (rules 33, TowerRun.rankFloor): each tier gains at least one
/// on the skill's main number ([skillPowerAt]) for a hero of [baseDamage]
/// (a step that already moves keeps its own); Channel and Prayer one mana a
/// tier and no strike.
Map<String, dynamic> applySkillTier(
  Map<String, dynamic> skill,
  int tier, {
  bool wardRanks = false,
  int baseDamage = 0,
  bool rankFloor = false,
}) {
  final floored = rankFloor && tier > 0
      ? _rankFloored(skill, tier, wardRanks: wardRanks, baseDamage: baseDamage)
      : null;
  if (floored != null) return floored;
  return _applySkillTier(skill, tier, wardRanks: wardRanks);
}

/// [skill] at [tier] with r1's floor: every tier one more on its main
/// number than the tier below at least (the tier below floored too).
Map<String, dynamic>? _rankFloored(
  Map<String, dynamic> skill,
  int tier, {
  required bool wardRanks,
  required int baseDamage,
}) {
  final natural = _applySkillTier(skill, tier, wardRanks: wardRanks);
  final strikes = ((skill['damageMod'] as num?)?.toInt() ?? 0) > 0 ||
      ((skill['damageMultiplier'] as num?)?.toDouble() ?? 1.0) > 1.0;
  int damageOf(Map<String, dynamic> s) =>
      ((baseDamage + ((s['damageMod'] as num?)?.toInt() ?? 0)) *
              ((s['damageMultiplier'] as num?)?.toDouble() ?? 1.0) *
              SkillExtras.fromRecord(s).strikes)
          .round();
  if (strikes) {
    final below = tier == 1
        ? damageOf(_applySkillTier(skill, 0, wardRanks: wardRanks))
        : damageOf(
            _rankFloored(
                  skill,
                  tier - 1,
                  wardRanks: wardRanks,
                  baseDamage: baseDamage,
                ) ??
                _applySkillTier(skill, tier - 1, wardRanks: wardRanks),
          );
    var out = natural;
    var extra = 0;
    while (damageOf(out) <= below && extra < 50) {
      extra++;
      out = {
        ...natural,
        'damageMod': ((natural['damageMod'] as num?)?.toInt() ?? 0) + extra,
      };
    }
    return out;
  }
  final heal = (skill['healAmount'] as num?)?.toInt() ?? 0;
  if (heal > 0) {
    final now = (natural['healAmount'] as num?)?.toInt() ?? 0;
    return {...natural, 'healAmount': max(now, heal + tier)};
  }
  final mana = (skill['manaGain'] as num?)?.toInt() ?? 0;
  // Channel and Prayer: one mana a rank, and their multiplier kept (no
  // strike for 1 that the +0.1 a tier gave them, Core-2's #1842 note).
  if (mana > 0) {
    return {
      ...natural,
      'manaGain': mana + tier,
      'damageMultiplier': (natural['baseMultiplier'] as num?)?.toDouble() ??
          ((skill['damageMultiplier'] as num?)?.toDouble() ?? 1.0),
    };
  }
  return natural;
}

Map<String, dynamic> _applySkillTier(
  Map<String, dynamic> skill,
  int tier, {
  bool wardRanks = false,
}) {
  // A skill that trades its hit for a Burn (status_effect.dart's `dot`)
  // starts from its traded multiplier; one that gave it all keeps none.
  final traded = withDotTrade(skill);
  if (tier <= 0) return traded;
  final damageMod = (traded['damageMod'] as num?)?.toInt() ?? 0;
  final healAmount = (traded['healAmount'] as num?)?.toInt() ?? 0;
  final multiplier = (traded['damageMultiplier'] as num?)?.toDouble() ?? 1.0;
  final block = (traded['blockAmount'] as num?)?.toInt() ?? 0;
  final ward = wardRanks && multiplier == 0 && block > 0;
  return {
    ...traded,
    if (ward) 'blockAmount': block + tier,
    'damageMod': (damageMod * (1 + 0.25 * tier)).round(),
    'healAmount': (healAmount * (1 + 0.25 * tier)).round(),
    // A skill that traded its whole hit away gains none with its tier.
    'damageMultiplier': !ward && (identical(traded, skill) || multiplier != 0)
        ? multiplier + 0.1 * tier
        : 0.0,
    'skillTier': tier,
    'baseMultiplier': multiplier,
  };
}

/// What a skill's main number measures ([skillPowerAt]).
enum SkillPowerKind { damage, heal, mana, block }

/// A skill's main number at a tier, as its face resolves it: what the
/// rank-up card shows before and after ("Damage 6 → 8", the user's card of
/// 5 December 2026), read through the same rules as the fight.
class SkillPower {
  const SkillPower(this.kind, this.value);
  final SkillPowerKind kind;
  final int value;
}

/// [skill]'s main number at [tier] ([applySkillTier]): its damage when it
/// strikes (the hero's [baseDamage] plus its damageMod, times its
/// multiplier, once per blow, as resolveFace), else its heal, else the mana
/// it gives, else the block it raises. Null for a skill with none of those.
/// The Wisdom and alignment bonuses, crits and a channeled face are left
/// out: the card compares the tiers, not one roll. [wardRanks]: a ward's rank
/// is a block more ([applySkillTier]).
SkillPower? skillPowerAt(
  Map<String, dynamic> skill,
  int tier, {
  int baseDamage = 0,
  bool wardRanks = false,
  bool rankFloor = false,
}) {
  final s = applySkillTier(
    skill,
    tier,
    baseDamage: baseDamage,
    wardRanks: wardRanks,
    rankFloor: rankFloor,
  );
  final damageMod = (s['damageMod'] as num?)?.toInt() ?? 0;
  final multiplier = (s['damageMultiplier'] as num?)?.toDouble() ?? 1.0;
  final extras = SkillExtras.fromRecord(s);
  // The kind is the skill's own (its base record): a tier raises a heal's
  // multiplier too, and that does not make it a strike.
  final strikes = ((skill['damageMod'] as num?)?.toInt() ?? 0) > 0 ||
      ((skill['damageMultiplier'] as num?)?.toDouble() ?? 1.0) > 1.0;
  if (strikes) {
    return SkillPower(
      SkillPowerKind.damage,
      ((baseDamage + damageMod) * multiplier * extras.strikes).round(),
    );
  }
  final heal = (s['healAmount'] as num?)?.toInt() ?? 0;
  if (heal > 0) return SkillPower(SkillPowerKind.heal, heal);
  final mana = (s['manaGain'] as num?)?.toInt() ?? 0;
  if (mana > 0) return SkillPower(SkillPowerKind.mana, mana);
  if (extras.block > 0) return SkillPower(SkillPowerKind.block, extras.block);
  return null;
}

int scaledMaxHealth(int base, int playerLevel) {
  return (base * (1 + 0.12 * (playerLevel - 1))).round();
}

/// The share of its health an enemy gains for each level of the hero it
/// meets (docs/proposals/stat-scale.md: the hero's abilities now count,
/// so the enemies grow faster than [scaledMaxHealth]'s 12%).
const double _enemyHealthPerLevel = 0.16;

/// An enemy's max health against a hero of [playerLevel]: [base] and
/// [_enemyHealthPerLevel] of it a level past the first. [scaledMaxHealth]
/// keeps growing the rest (allies, heals and blocks, road foes).
int enemyScaledMaxHealth(int base, int playerLevel) =>
    (base * (1 + _enemyHealthPerLevel * (playerLevel - 1))).round();

int scaledDamage(int base, int playerLevel) {
  return (base * (1 + 0.08 * (playerLevel - 1))).round();
}

int scaledReward(int base, int playerLevel) {
  return (base * (1 + 0.10 * (playerLevel - 1))).round();
}

/// Per-chapter step of the chapter difficulty curve (see
/// [chapterDifficultyMultiplier]).
const double _chapterDifficultyStep = 0.15;

/// The multipliers on a regular enemy's max health and damage, before the
/// chapter curve -- the floor for everything that isn't a boss, one entry
/// per chapter (the last holds for any later one). The difficulty review
/// (v1.429, the user's call) roughly doubled it from the camp on (node
/// 3001, the start of chapter 3), where every profession wins at most 75%
/// of its encounters within three tries, and kept chapters 1-2 lighter:
/// about 90% won within three tries there, about 70% at the first.
/// Chapters 3-5 are the heaviest, 6-8 lighter again because the chapter
/// curve already climbs there and a heavier floor stopped most runs short
/// of the late zones' bosses. Measured with the playthrough
/// simulator (400 runs, docs/simulation/difficulty-review.md). With the
/// stat scale (docs/proposals/stat-scale.md) chapters 1-2 are 7% lighter
/// and chapters 3-8 9% heavier in health. Wave 16 (QA's L3 on v1.489)
/// lightened chapter 2 (1.98 -> 1.80); chapter 7 kept its floor, whose
/// cut moved nothing once the claimants (their own floor) were counted.
/// The difficulty pass (v1.597, docs/proposals/difficulty-pass.md) cut
/// chapters 2-8 by 10% with the hero's own health (3 a level, 3 a point
/// of Constitution), the naive player's encounters won as before. From chapter
/// 2 on, the damage floor carries the 15% lift of v1.743: clan dice, the
/// specialisations, Vica and the x3 weakness had made the ordinary fights
/// easier than meant (chapter 1 and the bosses kept their numbers; QA's 800
/// naive runs, seeds 11 and 23). It was a separate factor until v1.761:
/// 2.00, 2.74, 2.74, 2.88, 2.16, 2.09, 2.02 times 1.15.
const List<double> enemyHealthFloorByChapter = [
  1.36, 1.62, 2.72, 2.72, 2.85, 2.12, 2.05, 2.00, //
];
const List<double> enemyDamageFloorByChapter = [
  1.25, 2.30, 3.151, 3.151, 3.312, 2.484, 2.4035, 2.323, //
];

/// A regular enemy's health floor in [chapter] (the last entry holds for
/// every later chapter; a chapter below 1 reads as chapter 1).
double enemyHealthBaseMultiplier(int chapter) =>
    enemyHealthFloorByChapter[(max(1, chapter) - 1).clamp(
      0,
      enemyHealthFloorByChapter.length - 1,
    )];

/// A regular enemy's damage floor in [chapter], as
/// [enemyHealthBaseMultiplier].
double enemyDamageBaseMultiplier(int chapter) =>
    enemyDamageFloorByChapter[(max(1, chapter) - 1).clamp(
      0,
      enemyDamageFloorByChapter.length - 1,
    )];

/// A boss's own, lighter floor (any enemy with `phases`, see [BossPhase],
/// or a solo-only unique): most of its difficulty comes from its phases,
/// and a steeper global curve once turned the chapter 5-6 bosses into
/// walls. The same simulation had nine parties in ten beat the Void
/// Sovereign at the first try on this floor; the stat scale raised it a
/// little (1.10/1.05 to 1.15/1.08) for the abilities that now count, and
/// the stronger mages and rogues after v1.490 its health to 1.21 (the boss
/// mean back to about 51%, docs/simulation/difficulty-review.md). The
/// difficulty pass (v1.597) brought it to 1.13 for the hero's smaller
/// health, the curve's targets kept. Measured on the full world (the clans'
/// specialisations in play, as in the game), v1.613 raised it to 1.45
/// (docs/proposals/bosses-full-world.md).
const double bossHealthBaseMultiplier = 1.45;
const double bossDamageBaseMultiplier = 1.24;

/// A boss's damage floor by the chapter it is fought in (v1.896): the
/// [bossDamageBaseMultiplier] in chapters 1, 2 and 4, lighter (1.12) in 3
/// and 5 to 8. Since v1.743 (ordinary foes 15% harder) and v1.766 (the
/// simulator shopping as a player does), the void stalker and the bosses
/// of chapters 5 to 8 had fallen 5 to 12 points under the curve's targets
/// while chapter 1's and 4's stayed on it (QA's L3 on v1.888, #895). The
/// last entry holds for any later chapter.
const List<double> _bossDamageByChapter = [
  bossDamageBaseMultiplier, // 1
  bossDamageBaseMultiplier, // 2
  1.12, // 3
  bossDamageBaseMultiplier, // 4
  1.12, // 5
  1.12, // 6
  1.12, // 7
  1.12, // 8
];

double bossDamageBaseMultiplierFor(int chapter) =>
    _bossDamageByChapter[(max(1, chapter) - 1).clamp(
      0,
      _bossDamageByChapter.length - 1,
    )];

/// How much harder each New Game+ cycle makes every enemy (health AND
/// damage, on top of the whole curve): cycle 1 is +10%, cycle 2 +20%. A
/// 40-run simulation at +30% per cycle left a fifth of the runs stuck on
/// the chapter 5-6 bosses; at +15% the Sovereign was beaten first try by
/// a quarter of simulated parties and some never crossed at all, +10%
/// keeps the second cycle hard with every run finishing.
const double newGamePlusStep = 0.10;

double newGamePlusMultiplier(int cycle) => 1 + newGamePlusStep * max(0, cycle);

/// The health and damage multipliers a fight applies to every enemy,
/// resolved once from its chapter, its zone's tier (or any other
/// per-encounter difficulty multiplier) and the New Game+ cycle:
/// the floor (a regular enemy's or a boss's), the chapter curve (damage climbing half as fast, see
/// [damageShareOf]) and the cycle's own multiplier. The one place the
/// fight screen, the in-app simulator and the autoplay engine all read
/// the curve from.
class DifficultyCurve {
  const DifficultyCurve({required this.health, required this.damage});

  final double health;
  final double damage;
}

DifficultyCurve difficultyCurveFor({
  required int chapter,
  double zoneMultiplier = 1.0,
  int newGamePlusCycle = 0,
  bool isBoss = false,
}) {
  final chapterHealth = chapterDifficultyMultiplier(chapter) * zoneMultiplier;
  final cycle = newGamePlusMultiplier(newGamePlusCycle);
  final baseHealth =
      isBoss ? bossHealthBaseMultiplier : enemyHealthBaseMultiplier(chapter);
  final baseDamage = isBoss
      ? bossDamageBaseMultiplierFor(chapter)
      : enemyDamageBaseMultiplier(chapter);
  return DifficultyCurve(
    health: baseHealth * chapterHealth * cycle,
    damage: baseDamage * damageShareOf(chapterHealth) * cycle,
  );
}

/// Whether [enemy] is a boss for the difficulty floor's purposes: it has
/// phases, or it is one of the individually tuned solo-only uniques.
/// Whether [enemy] is one of the Green Descent's own foes (enemies.json's
/// `descentOnly`, tower_descent.dart): met only on a descent, never as a
/// story draw, a champion or a Tower floor's.
bool isDescentOnlyEnemy(Object? enemy) =>
    enemy is Map && enemy['descentOnly'] == true;

/// Whether [enemy] is met only in the Tower (its giants, `towerOnly`):
/// never a story draw.
bool isTowerOnlyEnemy(Object? enemy) =>
    enemy is Map && enemy['towerOnly'] == true;

bool isBossEnemy(String enemyId, Map<String, dynamic> enemy) {
  if (soloOnlyEnemyIds.contains(enemyId)) return true;
  // The Green Descent's guardians: bosses on the boss curve, as the
  // Tower's own (Descent PR 6).
  if (guardianEnemyIds.contains(enemyId)) return true;
  final phases = enemy['phases'];
  return phases is List && phases.isNotEmpty;
}

/// Whether the fight opens on [enemy]'s entrance card (wave 16: its
/// portrait, name and one line of the story slide in): every boss
/// ([isBossEnemy]), and any foe enemies.json marks `entranceCard: true`
/// (a named foe who is not a boss).
bool hasEntranceCard(String enemyId, Map<String, dynamic> enemy) =>
    enemy['entranceCard'] == true || isBossEnemy(enemyId, enemy);

/// Whether the sea fight against [ship] (an enemy_ships.json record, id
/// [shipId]) opens on its entrance card (wave 17: the hull or the beast
/// slides in with its name and the first line of its description). An
/// explicit `entranceCard` in the record decides; otherwise every sea beast
/// (a `beast` block) gets one, and so does a raider of the late waters
/// (`minChapter` 4 or more: the void barge), while the common raiders do
/// not. The named raiders (the corsair brig, the Crusade's cutter) carry
/// `entranceCard: true` in the data; the skiff has none.
bool shipHasEntranceCard(String shipId, Map<String, dynamic>? ship) {
  if (ship == null) return false;
  final explicit = ship['entranceCard'];
  if (explicit is bool) return explicit;
  if (ship['beast'] is Map) return true;
  return ((ship['minChapter'] as num?)?.toInt() ?? 0) >= 4;
}

/// Enemy max-health multiplier by story chapter, applied on top of the
/// player-level scaling above and before the Elite/pack multipliers.
/// Level scaling alone let a chapter-5 boss meet a level-10 party as a
/// slightly larger chapter-1 thug; the curve keeps each chapter's enemies
/// a step ahead of the gear and levels the previous one handed out
/// (chapter 1 ×1.0, chapter 3 ×1.3, chapter 6 ×1.75, before the floor,
/// see [enemyHealthBaseMultiplier]). Damage climbs
/// half as fast (see [damageShareOf]): more health makes a fight longer,
/// more damage makes it lethal, and a 40-run simulation showed a full-rate
/// damage curve turning tuned chapter-2 fights from sure wins into coin
/// flips -- and a steeper step alone turning the chapter 5-6 zone bosses
/// into walls while chapters 1-4 stayed at 100%.
double chapterDifficultyMultiplier(int chapter) =>
    (1 + _chapterDifficultyStep * (max(1, chapter) - 1)) *
    (chapter == 2 ? chapterTwoTeeth : 1.0);

/// Chapter 2's own bite (the user's call, docs/simulation/difficulty-review.md
/// proposal 3): its enemies a tenth stronger than the curve, so Saltmouth
/// is not a free walk after Alster.
const double chapterTwoTeeth = 1.10;

/// The share of a fight's XP a lost fight still gives (proposal 5): a
/// struggling character doesn't fall further behind.
const double lostFightXpShare = 0.30;

/// The damage multiplier that goes with a health multiplier from the
/// chapter curve or a zone's tier: half the excess (×1.3 health → ×1.15
/// damage).
double damageShareOf(double healthMultiplier) => 1 + (healthMultiplier - 1) / 2;

/// Gold/XP multiplier by chapter -- a lighter curve than the difficulty
/// one, so later chapters pay more but never enough to outrun their own
/// enemies (chapter 1 ×1.0, chapter 6 ×1.5).
double chapterRewardMultiplier(int chapter) => 1 + 0.10 * (max(1, chapter) - 1);

/// Max-health multiplier for a zone's `tier` (zones.json): each tier past
/// the first is a tenth harder than the chapter's story fights (damage
/// again half that, see [damageShareOf]), so a chapter's zones climb toward
/// its main zone (tier 1 ×1.0, tier 3 ×1.2).
double zoneTierMultiplier(int tier) => 1 + 0.10 * (max(1, tier) - 1);

/// One stage of a boss fight (see `phases` on an enemies.json record): once
/// the enemy's health falls to [healthThresholdPercent] or below it enters
/// the phase -- a one-time transition that can heal it, shed its
/// afflictions, raise its damage for the rest of the fight and open up
/// new moves (added to, or replacing, its usual list). Ordinary enemies
/// have no phases; a boss lists its phases from the highest threshold down
/// and crosses each at most once, in order.
class BossPhase {
  const BossPhase({
    required this.healthThresholdPercent,
    required this.name,
    this.nameFr,
    this.message = '',
    this.messageFr,
    this.damageMultiplier = 1.0,
    this.healPercent = 0,
    this.cleanse = false,
    this.addMoves = const [],
    this.replaceMoves = false,
  });

  /// Enters the phase once `currentHealth / maxHealth * 100` is at or
  /// below this.
  final int healthThresholdPercent;

  /// A short title for the phase chip ("Unmaking").
  final String name;
  final String? nameFr;

  /// The battle-log line announcing the transition.
  final String message;
  final String? messageFr;

  /// Multiplies the enemy's damage from this phase on (stacks with an
  /// earlier phase's).
  final double damageMultiplier;

  /// Restores this percentage of max health on entry.
  final int healPercent;

  /// Clears the enemy's own Poison/Stun/Weaken on entry.
  final bool cleanse;

  /// Skill moves (same shape as `skillMoves`) available from this phase
  /// on -- appended to the enemy's list, or the whole list when
  /// [replaceMoves] is set.
  final List<Map<String, dynamic>> addMoves;
  final bool replaceMoves;

  String nameFor(AppLanguage language) =>
      language == AppLanguage.fr && (nameFr?.isNotEmpty ?? false)
          ? nameFr!
          : name;

  String messageFor(AppLanguage language) =>
      language == AppLanguage.fr && (messageFr?.isNotEmpty ?? false)
          ? messageFr!
          : message;

  factory BossPhase.fromJson(Map<String, dynamic> json) => BossPhase(
        healthThresholdPercent:
            (json['healthThreshold'] as num?)?.toInt() ?? 50,
        name: json['name']?.toString() ?? '',
        nameFr: json['nameFr']?.toString(),
        message: json['message']?.toString() ?? '',
        messageFr: json['messageFr']?.toString(),
        damageMultiplier: (json['damageMultiplier'] as num?)?.toDouble() ?? 1.0,
        healPercent: (json['healPercent'] as num?)?.toInt() ?? 0,
        cleanse: json['cleanse'] == true,
        addMoves: (json['addMoves'] as List?)
                ?.whereType<Map>()
                .map((m) => m.cast<String, dynamic>())
                .toList() ??
            const [],
        replaceMoves: json['replaceMoves'] == true,
      );
}

/// [enemy]'s phases, highest threshold first (the order they are crossed
/// in as its health falls). Empty for an enemy without any.
List<BossPhase> parseBossPhases(Map<String, dynamic> enemy) {
  final list = enemy['phases'];
  if (list is! List) return const [];
  final raw = list
      .whereType<Map>()
      .map((m) => BossPhase.fromJson(m.cast<String, dynamic>()))
      .toList();
  return [...raw]..sort(
      (a, b) => b.healthThresholdPercent.compareTo(a.healthThresholdPercent),
    );
}

/// How many of [phases] an enemy at [currentHealth] of [maxHealth] has
/// crossed -- the phase index it should be in. A fight compares this
/// against the index it last applied and plays every phase in between
/// (a single big hit can cross two thresholds at once).
int bossPhaseIndexFor(
  List<BossPhase> phases,
  int currentHealth,
  int maxHealth,
) {
  if (phases.isEmpty || maxHealth <= 0) return 0;
  if (currentHealth <= 0) return 0;
  final percent = currentHealth / maxHealth * 100;
  var crossed = 0;
  for (final phase in phases) {
    if (percent <= phase.healthThresholdPercent) crossed++;
  }
  return crossed;
}

/// The enemy record as it stands once [phase] is entered: its `skillMoves`
/// list extended (or replaced) by the phase's own. Pure -- returns a copy,
/// never mutates the shared gamedata record.
Map<String, dynamic> enemyDataInPhase(
  Map<String, dynamic> enemy,
  BossPhase phase,
) {
  if (phase.addMoves.isEmpty) return enemy;
  final current =
      (enemy['skillMoves'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
  return {
    ...enemy,
    'skillMoves': [if (!phase.replaceMoves) ...current, ...phase.addMoves],
  };
}

/// The health an enemy has after a phase's heal -- [healPercent] of max,
/// never above max.
int healthAfterPhaseHeal(BossPhase phase, int currentHealth, int maxHealth) {
  if (phase.healPercent <= 0) return currentHealth;
  return min(
    maxHealth,
    currentHealth + (maxHealth * phase.healPercent / 100).round(),
  );
}
