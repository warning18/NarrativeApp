import 'package:flutter/material.dart';

import '../combat/drawer_rime.dart';
import '../theme/palette.dart';

/// A Rime passive's icon file: [size] 16 (the chip) or 32 (the sheet).
/// Art redraws some later: a file replace, nothing here changes.
String rimePassiveIconOf(DrawerRimeSkill s, {int size = 16}) {
  final name = switch (s) {
    DrawerRimeSkill.brittle => 'brittle',
    DrawerRimeSkill.rimeBite => 'rime_bite',
    DrawerRimeSkill.glassShards => 'glass_shards',
    DrawerRimeSkill.absoluteZero => 'absolute_zero',
  };
  return 'assets/visuals/rime/passive_${name}_$size.png';
}

/// A Rime passive's icon, pixels kept sharp.
class RimePassiveIcon extends StatelessWidget {
  const RimePassiveIcon(this.skill, {super.key, this.size = 16});

  final DrawerRimeSkill skill;
  final int size;

  @override
  Widget build(BuildContext context) => Image.asset(
        rimePassiveIconOf(skill, size: size),
        key: Key('rime_passive_icon_${skill.name}_$size'),
        width: size.toDouble(),
        height: size.toDouble(),
        filterQuality: FilterQuality.none,
        errorBuilder: (_, __, ___) => SizedBox(width: size.toDouble()),
      );
}

/// The Drawer's three starters (drawer_core.dart), each once a round.
enum DrawerStarter { brimmingHand, openVein, twoHands }

/// A starter's icon file (Art's, from the effects' first frames): [size] 16
/// (the chip) or 32 (the sheet).
String drawerStarterIconOf(DrawerStarter s, {int size = 16}) {
  final name = switch (s) {
    DrawerStarter.brimmingHand => 'brimming_hand',
    DrawerStarter.openVein => 'open_vein',
    DrawerStarter.twoHands => 'two_hands',
  };
  return 'assets/visuals/rime/starter_${name}_$size.png';
}

/// A starter's icon, pixels kept sharp.
class DrawerStarterIcon extends StatelessWidget {
  const DrawerStarterIcon(this.starter, {super.key, this.size = 16});

  final DrawerStarter starter;
  final int size;

  @override
  Widget build(BuildContext context) => Image.asset(
        drawerStarterIconOf(starter, size: size),
        key: Key('drawer_starter_icon_${starter.name}_$size'),
        width: size.toDouble(),
        height: size.toDouble(),
        filterQuality: FilterQuality.none,
        errorBuilder: (_, __, ___) => SizedBox(width: size.toDouble()),
      );
}

/// The Rime passives a Drawer holds, as small ice chips above the mana row
/// (they unlock by Tower floor): a tap on one reads its sentence.
class RimePassivesStrip extends StatelessWidget {
  const RimePassivesStrip({
    super.key,
    required this.skills,
    required this.title,
    required this.nameOf,
    required this.onTap,
    this.starters = const [],
    this.startersTitle = '',
    this.starterNameOf,
    this.onStarterTap,
  });

  final Set<DrawerRimeSkill> skills;
  final String title;
  final String Function(DrawerRimeSkill) nameOf;
  final void Function(DrawerRimeSkill) onTap;

  /// The Drawer's starters (first in the strip), when it has them.
  final List<DrawerStarter> starters;
  final String startersTitle;
  final String Function(DrawerStarter)? starterNameOf;
  final void Function(DrawerStarter)? onStarterTap;

  static const Color starterGold = Color(0xFFA56E14);

  static const Color ice = Color(0xFF3C96BE);

  @override
  Widget build(BuildContext context) {
    final held = [
      for (final s in DrawerRimeSkill.values)
        if (skills.contains(s)) s,
    ];
    if (held.isEmpty && starters.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      key: const Key('rime_passives'),
      height: 22,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            if (starters.isNotEmpty) ...[
              Text(startersTitle,
                  style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.5,
                      color: Palette.goldLight.withValues(alpha: 0.9))),
              const SizedBox(width: 6),
              for (final st in starters)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    key: Key('drawer_starter_${st.name}'),
                    onTap: () => onStarterTap?.call(st),
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: starterGold.withValues(alpha: 0.14),
                        border: Border.all(color: starterGold),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        DrawerStarterIcon(st),
                        const SizedBox(width: 3),
                        Text(starterNameOf?.call(st) ?? st.name,
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: starterGold)),
                      ]),
                    ),
                  ),
                ),
              const SizedBox(width: 6),
            ],
            if (held.isNotEmpty) ...[
              Text(title,
                  style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.5,
                      color: Palette.goldLight.withValues(alpha: 0.9))),
              const SizedBox(width: 6),
            ],
            for (final s in held)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: InkWell(
                  key: Key('rime_passive_${s.name}'),
                  onTap: () => onTap(s),
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: ice.withValues(alpha: 0.16),
                      border: Border.all(color: ice),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      RimePassiveIcon(s),
                      const SizedBox(width: 3),
                      Text(nameOf(s),
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: ice)),
                    ]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
