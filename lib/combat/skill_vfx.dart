/// Combat visual effects: which effect each skill, spell, die face, enemy
/// move and status plays on screen, and in which colors. Pure data and
/// mapping (colors as ARGB ints) so it is testable without Flutter;
/// lib/widgets/combat_vfx.dart draws the styles.
///
/// Every skill and spell names its effect in its own record (`vfx` in
/// skills.json / spells.json, one of [vfxStyleIds]); a record without one
/// falls back to its element and what it does ([_fallbackStyleFor]). The
/// style decides the shape and motion, the element the colors, so a Fire
/// heal glows warm and a Void heal dark from the same `heal` style.
library;

import 'dart:math';

import '../theme/fight_pace.dart';

import '../theme/palette.dart';
import 'status_effect.dart';

enum VfxStyle {
  slash,
  heavySlash,
  pierce,
  whirl,
  claw,
  impact,
  arrow,
  volley,
  bolt,
  lightning,
  flame,
  fireball,
  meteor,
  holyFire,
  frost,
  splash,
  poison,
  smoke,
  wind,
  quake,
  voidRift,
  drain,
  shadow,
  radiance,
  heal,
  shield,
  stoneShield,
  mana,
  shout,
  stun,
  weaken,
  crit,
  miss,
  phase,
}

/// Each style's id as written in the data files' `vfx` field.
const Map<VfxStyle, String> vfxStyleIds = {
  VfxStyle.slash: 'slash',
  VfxStyle.heavySlash: 'heavy_slash',
  VfxStyle.pierce: 'pierce',
  VfxStyle.whirl: 'whirl',
  VfxStyle.claw: 'claw',
  VfxStyle.impact: 'impact',
  VfxStyle.arrow: 'arrow',
  VfxStyle.volley: 'volley',
  VfxStyle.bolt: 'bolt',
  VfxStyle.lightning: 'lightning',
  VfxStyle.flame: 'flame',
  VfxStyle.fireball: 'fireball',
  VfxStyle.meteor: 'meteor',
  VfxStyle.holyFire: 'holy_fire',
  VfxStyle.frost: 'frost',
  VfxStyle.splash: 'splash',
  VfxStyle.poison: 'poison',
  VfxStyle.smoke: 'smoke',
  VfxStyle.wind: 'wind',
  VfxStyle.quake: 'quake',
  VfxStyle.voidRift: 'void_rift',
  VfxStyle.drain: 'drain',
  VfxStyle.shadow: 'shadow',
  VfxStyle.radiance: 'radiance',
  VfxStyle.heal: 'heal',
  VfxStyle.shield: 'shield',
  VfxStyle.stoneShield: 'stone_shield',
  VfxStyle.mana: 'mana',
  VfxStyle.shout: 'shout',
  VfxStyle.stun: 'stun',
  VfxStyle.weaken: 'weaken',
  VfxStyle.crit: 'crit',
  VfxStyle.miss: 'miss',
  VfxStyle.phase: 'phase',
};

/// The style a data id names, or null for an empty or unknown id.
VfxStyle? vfxStyleFromId(String? id) {
  if (id == null || id.isEmpty) return null;
  for (final entry in vfxStyleIds.entries) {
    if (entry.value == id) return entry.key;
  }
  return null;
}

/// The styles a skill or spell may name in its `vfx` field: every style
/// but the ones the fight itself plays (a critical hit, a miss, a boss
/// changing phase, a status landing).
Set<String> get authorableVfxIds => {
      for (final entry in vfxStyleIds.entries)
        if (!_systemStyles.contains(entry.key)) entry.value,
    };

/// [authorableVfxIds] in a stable order, for the data editor's picker.
List<String> get vfxEnumOptions => [
      for (final entry in vfxStyleIds.entries)
        if (!_systemStyles.contains(entry.key)) entry.value,
    ];

const Set<VfxStyle> _systemStyles = {
  VfxStyle.crit,
  VfxStyle.miss,
  VfxStyle.phase,
  VfxStyle.stun,
  VfxStyle.weaken,
};

/// Styles that tend a friend rather than strike a foe.
const Set<VfxStyle> supportVfxStyles = {
  VfxStyle.heal,
  VfxStyle.shield,
  VfxStyle.stoneShield,
  VfxStyle.mana,
  VfxStyle.shout,
};

/// Styles the fight plays for itself, which the tiers leave as they are.
const Set<VfxStyle> systemVfxStyles = _systemStyles;

/// How much slower the skills' animations play than they were drawn (the
/// user, 8 Dec: "slow down the skills slightly"): every effect's length, the
/// painted effects' and the hero's lunge. The one number to tune. FAST and the
/// Dice speed (VfxBurst.timeScale) apply on top; Reduce Motion plays none.
double get vfxPace => 1.22 * PaceNow.anim;

/// How long a style plays, in milliseconds, at [vfxPace].
int vfxDurationMs(VfxStyle style) => (_baseDurationMs(style) * vfxPace).round();

int _baseDurationMs(VfxStyle style) {
  switch (style) {
    case VfxStyle.meteor:
    case VfxStyle.phase:
      return 1000;
    case VfxStyle.arrow:
    case VfxStyle.drain:
    case VfxStyle.volley:
    case VfxStyle.holyFire:
    case VfxStyle.radiance:
    case VfxStyle.voidRift:
      return 850;
    case VfxStyle.bolt:
      // A spark gathers (140 ms), the bolt crosses (200 ms), then the blow.
      return 1000;
    case VfxStyle.fireball:
      // A flame grows (200 ms), the ball lobs over (450 ms), then the blow.
      return 1300;
    case VfxStyle.pierce:
    case VfxStyle.miss:
    case VfxStyle.crit:
      return 550;
    default:
      return 700;
  }
}

/// Two colors, ARGB, and the four tones of the Apollo palette the pixel
/// strips are drawn in (highlight, middle, shadow, deep; see
/// [ApolloTones]). The middle tone is [primary], the highlight [secondary].
class VfxPalette {
  const VfxPalette(this.primary, this.secondary, [this.tones]);

  final int primary;
  final int secondary;
  final List<int>? tones;
}

VfxPalette _apollo(List<int> t) => VfxPalette(t[1], t[0], t);

final Map<String, VfxPalette> _elementPalettes = {
  'None': const VfxPalette(0xFFFFFFFF, 0xFFB0BEC5),
  'Fire': _apollo(ApolloTones.fire),
  'Ice': _apollo(ApolloTones.ice),
  'Water': _apollo(ApolloTones.water),
  'Earth': _apollo(ApolloTones.earth),
  'Wind': _apollo(ApolloTones.wind),
  'Void': _apollo(ApolloTones.voidTones),
  'Light': _apollo(ApolloTones.light),
  'Electricity': _apollo(ApolloTones.electricity),
  // An enemy's plain attack, with no element of its own.
  'Enemy': _apollo(ApolloTones.enemy),
};

/// Every element with its own colors.
List<String> get vfxElementNames => _elementPalettes.keys.toList();

/// The colors of [element] ('None' for an unknown one).
VfxPalette paletteForElement(String element) =>
    _elementPalettes[element] ?? _elementPalettes['None']!;

/// The colors [style] plays in for [element]: the element's own, except
/// for the styles that always mean the same thing (poison is green, mana
/// blue, a stun gold, a critical hit gold) and the protective and healing
/// styles, which take a soft default when the element has no color.
VfxPalette paletteFor(VfxStyle style, String element) {
  switch (style) {
    case VfxStyle.poison:
      return _apollo(ApolloTones.poison);
    case VfxStyle.mana:
      return _apollo(ApolloTones.mana);
    case VfxStyle.stun:
    case VfxStyle.crit:
      return _apollo(ApolloTones.gold);
    case VfxStyle.weaken:
      return _apollo(ApolloTones.weaken);
    case VfxStyle.miss:
      return _apollo(ApolloTones.miss);
    case VfxStyle.phase:
      return _apollo(ApolloTones.phase);
    case VfxStyle.smoke:
      return _apollo(ApolloTones.smoke);
    case VfxStyle.heal:
      return element == 'None' || element == 'Water'
          ? _apollo(ApolloTones.heal)
          : paletteForElement(element);
    case VfxStyle.shield:
      return element == 'None'
          ? _apollo(ApolloTones.shield)
          : paletteForElement(element);
    case VfxStyle.stoneShield:
      return element == 'None'
          ? paletteForElement('Earth')
          : paletteForElement(element);
    default:
      return paletteForElement(element);
  }
}

/// The style for a record with no `vfx`: by its element and what it does.
VfxStyle _fallbackStyleFor({
  required String element,
  bool damages = true,
  bool heals = false,
  StatusEffectType? status,
}) {
  if (!damages && heals) {
    switch (element) {
      case 'Earth':
        return VfxStyle.stoneShield;
      case 'Light':
        return VfxStyle.radiance;
      case 'Water':
        return VfxStyle.splash;
      case 'Fire':
        return VfxStyle.flame;
      default:
        return VfxStyle.heal;
    }
  }
  if (status == StatusEffectType.poison && element == 'None') {
    return VfxStyle.poison;
  }
  switch (element) {
    case 'Fire':
      return VfxStyle.flame;
    case 'Ice':
      return VfxStyle.frost;
    case 'Water':
      return VfxStyle.splash;
    case 'Earth':
      return VfxStyle.quake;
    case 'Wind':
      return VfxStyle.wind;
    case 'Void':
      return VfxStyle.voidRift;
    case 'Light':
      return VfxStyle.radiance;
    case 'Electricity':
      return VfxStyle.lightning;
    default:
      return VfxStyle.slash;
  }
}

/// The extra particles a clan card plays over its own effect (v1.235): two
/// colors circling and merging for a fusion, a rising pillar and chevrons
/// for an ascension, a clan sigil with orbiting motes for a sub-clan's
/// skill, drifting rune fragments and a violet veil for a secret. They ride
/// on the skill's own style, so a heal still plays on a friend and a blow on
/// a foe.
enum VfxAccent { none, fusion, ascension, subclan, secret }

/// The accent of a skills.json record, read off what makes it a clan card.
VfxAccent vfxAccentOf(Map<String, dynamic>? skill) {
  if (skill == null) return VfxAccent.none;
  if (skill['fusionOf'] is List) return VfxAccent.fusion;
  if ((skill['ascendsSkillID']?.toString() ?? '').isNotEmpty) {
    return VfxAccent.ascension;
  }
  if ((skill['subclanId']?.toString() ?? '').isNotEmpty) {
    return VfxAccent.subclan;
  }
  if (skill['hiddenFlags'] is List) return VfxAccent.secret;
  return VfxAccent.none;
}

/// The style of a skills.json record: its `vfx`, else its fallback.
VfxStyle styleForSkill(Map<String, dynamic>? skill) {
  if (skill == null) return VfxStyle.slash;
  final named = vfxStyleFromId(skill['vfx']?.toString());
  if (named != null) return named;
  final damage = (skill['damageMod'] as num?)?.toInt() ?? 0;
  final multiplier = (skill['damageMultiplier'] as num?)?.toDouble() ?? 1.0;
  final heal = (skill['healAmount'] as num?)?.toInt() ?? 0;
  return _fallbackStyleFor(
    element: skill['element']?.toString() ?? 'None',
    damages: damage > 0 || multiplier > 1.0 || heal <= 0,
    heals: heal > 0,
    status: statusEffectTypeFromString(skill['inflictsStatus']?.toString()),
  );
}

/// What a wielded weapon is, from its record (`id` and `itemName`): the
/// word in either names its family. An item that is no weapon, or none at
/// all, is [WeaponFamily.bare].
enum WeaponFamily { bare, dagger, sword, greatsword, spear, staff }

/// A weapon's family from its [id] and [name] (items.json), with its
/// [attackDamage] telling a great blade from a short one.
WeaponFamily weaponFamilyOf(String id, String name, int attackDamage) {
  final text = '$id $name'.toLowerCase();
  bool any(List<String> words) => words.any(text.contains);
  if (any(['spear', 'lance', 'pike', 'glaive', 'halberd', 'trident'])) {
    return WeaponFamily.spear;
  }
  if (any([
    'dagger',
    'shiv',
    'stiletto',
    'kris',
    'dirk',
    'needle',
    'fang',
    'tooth',
    'knuckle',
  ])) {
    return WeaponFamily.dagger;
  }
  if (any(['staff', 'wand', 'rod', 'scepter', 'conduit'])) {
    return WeaponFamily.staff;
  }
  if (any(['sword', 'blade', 'cutlass', 'sabre', 'claymore', 'zweihander'])) {
    return attackDamage >= 20 ? WeaponFamily.greatsword : WeaponFamily.sword;
  }
  return WeaponFamily.bare;
}

/// The style of a plain Attack face by the weapon in hand: a fist or a
/// rap of the staff is a small thud, a dagger a quick scratch, a sword a
/// slash (a great one a heavy cut), a spear a thrust.
VfxStyle _styleForWeapon(WeaponFamily family) => switch (family) {
      WeaponFamily.bare || WeaponFamily.staff => VfxStyle.impact,
      WeaponFamily.dagger => VfxStyle.claw,
      WeaponFamily.sword => VfxStyle.slash,
      WeaponFamily.greatsword => VfxStyle.heavySlash,
      WeaponFamily.spear => VfxStyle.pierce,
    };

/// The style of a rolled die face: a plain strike (by the [weapon] in
/// hand, a slash without one), a raised shield, a heal, mana, a miss, or
/// the linked skill's own for a Skill face.
VfxStyle styleForFace(
  String faceType,
  Map<String, dynamic>? linkedSkill, {
  WeaponFamily? weapon,
}) {
  switch (faceType) {
    case 'Attack':
      return weapon == null ? VfxStyle.slash : _styleForWeapon(weapon);
    case 'Defend':
      return VfxStyle.shield;
    case 'Heal':
      return VfxStyle.heal;
    case 'Mana':
      return VfxStyle.mana;
    case 'Skill':
      return styleForSkill(linkedSkill);
    default:
      return VfxStyle.miss;
  }
}

/// The style of a spell: its `vfx`, else by its element and effect
/// ('Damage', 'Heal', 'Block', 'Cleanse', 'Status').
VfxStyle styleForSpell({
  String? vfx,
  required String element,
  required String effect,
}) {
  final named = vfxStyleFromId(vfx);
  if (named != null) return named;
  switch (effect.toLowerCase()) {
    case 'heal':
      return _fallbackStyleFor(element: element, damages: false, heals: true);
    case 'block':
      return VfxStyle.shield;
    case 'cleanse':
      return VfxStyle.splash;
    default:
      return _fallbackStyleFor(element: element);
  }
}

/// Whether a skill is above all a heal: it restores health and adds
/// nothing to the strike it rides on. Its effect then plays on the one who
/// uses it, and the base damage every Skill face still deals lands on the
/// enemy as a plain blow.
bool isSupportSkill(Map<String, dynamic>? skill) {
  if (skill == null) return false;
  final heal = (skill['healAmount'] as num?)?.toInt() ?? 0;
  final damageMod = (skill['damageMod'] as num?)?.toInt() ?? 0;
  final multiplier = (skill['damageMultiplier'] as num?)?.toDouble() ?? 1.0;
  return heal > 0 && damageMod <= 0 && multiplier <= 1.0;
}

/// The style an enemy move plays: its skill's, or a plain claw-and-blade
/// strike for a base attack.
VfxStyle styleForEnemyMove(String skillId, Map<String, dynamic> skills) =>
    skillId.isEmpty
        ? VfxStyle.claw
        : styleForSkill(skills[skillId] as Map<String, dynamic>?);

/// The style a status plays as it lands, or as poison ticks.
VfxStyle styleForStatus(StatusEffectType type) {
  switch (type) {
    case StatusEffectType.poison:
      return VfxStyle.poison;
    case StatusEffectType.stun:
      return VfxStyle.stun;
    case StatusEffectType.weaken:
      return VfxStyle.weaken;
    case StatusEffectType.burn:
      return VfxStyle.flame;
    case StatusEffectType.chill:
    case StatusEffectType.frozen:
      return VfxStyle.weaken;
    case StatusEffectType.shock:
      return VfxStyle.stun;
  }
}

// --- Power -----------------------------------------------------------------

/// How strongly an effect plays: a light touch, an ordinary blow, a strong
/// one, a mighty one (see [vfxPowerFor] and [vfxTierFor]). The same style
/// grows with it: bigger, with more particles, a little longer, and with
/// details only the stronger tiers get (a shockwave, embers, a flash of
/// the whole screen).
enum VfxTier { light, normal, strong, mighty }

/// A skill's rarity as a starting power.
const Map<String, double> _rarityPower = {
  'common': 0.85,
  'uncommon': 1.0,
  'rare': 1.15,
  'epic': 1.3,
  'legendary': 1.45,
};

/// The weakest and strongest an effect ever plays.
const double minVfxPower = 0.65;
const double maxVfxPower = 1.9;

/// The most an effect grows in size; past it, power shows in its details
/// (more particles, a shockwave, a flash) and its length.
const double maxVfxScale = 1.4;

/// How strongly one effect plays, from [minVfxPower] to [maxVfxPower]
/// (1 is an ordinary blow):
/// - what it is: a skill by its [rarity] (common 0.85 to legendary 1.45),
///   a spell by its [manaCost] (2 mana 1.05, 4 mana 1.25), a plain die
///   face 0.9;
/// - how far the skill is upgraded ([tier], +0.08 each);
/// - how hard it lands: [amount] against the [targetMaxHealth] (a third of
///   the target's health +0.25, a scratch under 4% -0.15), or the amount
///   alone when the target's health is unknown;
/// - a [critical] hit +0.2, a [boss] striking +0.15.
double vfxPowerFor({
  String? rarity,
  int manaCost = 0,
  int tier = 0,
  int amount = 0,
  int targetMaxHealth = 0,
  bool critical = false,
  bool boss = false,
}) {
  var power = rarity != null && _rarityPower.containsKey(rarity)
      ? _rarityPower[rarity]!
      : manaCost > 0
          ? 0.85 + 0.1 * manaCost
          : 0.9;
  power += 0.08 * tier.clamp(0, 5);
  if (amount > 0) {
    if (targetMaxHealth > 0) {
      final share = amount / targetMaxHealth;
      if (share >= 0.3) {
        power += 0.25;
      } else if (share >= 0.18) {
        power += 0.15;
      } else if (share < 0.04) {
        power -= 0.15;
      } else if (share < 0.08) {
        power -= 0.05;
      }
    } else if (amount >= 40) {
      power += 0.25;
    } else if (amount >= 25) {
      power += 0.15;
    } else if (amount <= 5) {
      power -= 0.15;
    }
  }
  if (critical) power += 0.2;
  if (boss) power += 0.15;
  return power.clamp(minVfxPower, maxVfxPower);
}

/// The tier a [power] plays at.
VfxTier vfxTierFor(double power) {
  if (power < 0.9) return VfxTier.light;
  if (power < 1.2) return VfxTier.normal;
  if (power < 1.45) return VfxTier.strong;
  return VfxTier.mighty;
}

/// A tier's representative power, for playing a tier on purpose (the
/// Edit Mode effects gallery).
double vfxPowerOfTier(VfxTier tier) => switch (tier) {
      VfxTier.light => 0.75,
      VfxTier.normal => 1.0,
      VfxTier.strong => 1.3,
      VfxTier.mighty => 1.65,
    };

/// How big a style plays beside the others at the same power: a thud or a
/// scratch is small, a meteor or a quake takes the whole card and more.
/// Power then grows or shrinks it (see [vfxExtentFor]).
double vfxGrandeur(VfxStyle style) => switch (style) {
      VfxStyle.impact => 0.55,
      VfxStyle.claw || VfxStyle.miss || VfxStyle.arrow => 0.6,
      VfxStyle.slash => 0.7,
      VfxStyle.mana => 0.65,
      VfxStyle.pierce ||
      VfxStyle.poison ||
      VfxStyle.stun ||
      VfxStyle.weaken =>
        0.7,
      VfxStyle.heal || VfxStyle.shield => 0.75,
      VfxStyle.volley ||
      VfxStyle.bolt ||
      VfxStyle.splash ||
      VfxStyle.smoke =>
        0.8,
      VfxStyle.whirl || VfxStyle.wind || VfxStyle.drain => 0.85,
      VfxStyle.stoneShield || VfxStyle.shout => 0.85,
      VfxStyle.flame ||
      VfxStyle.frost ||
      VfxStyle.shadow ||
      VfxStyle.crit =>
        0.9,
      VfxStyle.heavySlash => 0.8,
      VfxStyle.lightning ||
      VfxStyle.fireball ||
      VfxStyle.voidRift ||
      VfxStyle.radiance =>
        1.0,
      VfxStyle.holyFire || VfxStyle.quake => 1.1,
      VfxStyle.meteor => 0.85,
      VfxStyle.phase => 1.0,
    };

/// How much of its target's size an effect covers, from its [style] and
/// [power]: a plain strike covers about half, a legendary spell more than
/// the whole card.
double vfxExtentFor(VfxStyle style, double power) => min(
      1.5,
      vfxGrandeur(style) * pow(power.clamp(minVfxPower, maxVfxScale), 1.5),
    );

/// How many more (or fewer) particles a tier throws.
double vfxCountFactor(VfxTier tier) => switch (tier) {
      VfxTier.light => 0.6,
      VfxTier.normal => 1.0,
      VfxTier.strong => 1.4,
      VfxTier.mighty => 1.8,
    };

/// How much longer (or shorter) a tier plays.
double vfxDurationFactor(VfxTier tier) => switch (tier) {
      VfxTier.light => 0.85,
      VfxTier.normal => 1.0,
      VfxTier.strong => 1.12,
      VfxTier.mighty => 1.3,
    };

/// A floating number's font size at each tier.
double vfxTextSize(VfxTier tier) => switch (tier) {
      VfxTier.light => 14,
      VfxTier.normal => 17,
      VfxTier.strong => 20,
      VfxTier.mighty => 24,
    };

/// How long every effect holds still when a mighty blow lands.
const Duration vfxHitStop = Duration(milliseconds: 90);

/// After a hit-stop, none again for this long: blows landing together
/// share one pause.
const Duration vfxHitStopCooldown = Duration(milliseconds: 500);

/// More effects than this in flight at once thin their extra details.
const int vfxCrowdedBursts = 4;

/// The styles whose blow has the same moves (v2.10.263, the user's pick of
/// the animation review): the target is knocked back and shaken, its number
/// pops, and square sparks fly; the bolt gathers and crosses, the fireball
/// grows and lobs over.
bool vfxHasMoves(VfxStyle style) =>
    style == VfxStyle.slash ||
    style == VfxStyle.bolt ||
    style == VfxStyle.fireball;

/// When, in a style's own time (0 to 1), its blow lands: a projectile on
/// arrival, a meteor as it falls, a beam as it reaches the ground,
/// anything else almost at once. The strong tiers' flash and shockwave
/// start here.
double vfxImpactAt(VfxStyle style) {
  switch (style) {
    case VfxStyle.bolt:
      return 0.34;
    case VfxStyle.fireball:
      return 0.5;
    case VfxStyle.arrow:
    case VfxStyle.volley:
      return 0.45;
    case VfxStyle.meteor:
      return 0.4;
    case VfxStyle.holyFire:
    case VfxStyle.radiance:
      return 0.3;
    case VfxStyle.lightning:
      return 0.05;
    default:
      return 0.12;
  }
}

/// A blow's share on a neighbour plays the skill's own effect at this size
/// and power beside the first foe's (display only).
const double vfxSplashScale = 0.7;
const double vfxSplashPower = 0.8;

/// The serpent of Venomous Ambush beside its drawn size: no taller than the
/// foe it strikes.
const double vfxSerpentFit = 0.5;
