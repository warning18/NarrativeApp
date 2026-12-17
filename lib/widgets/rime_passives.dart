import 'package:flutter/material.dart';

import '../combat/drawer_rime.dart';
import '../theme/palette.dart';

/// The Rime passives a Drawer holds, as small ice chips above the mana row
/// (they unlock by Tower floor): a tap on one reads its sentence.
class RimePassivesStrip extends StatelessWidget {
  const RimePassivesStrip({
    super.key,
    required this.skills,
    required this.title,
    required this.nameOf,
    required this.onTap,
  });

  final Set<DrawerRimeSkill> skills;
  final String title;
  final String Function(DrawerRimeSkill) nameOf;
  final void Function(DrawerRimeSkill) onTap;

  static const Color ice = Color(0xFF3C96BE);

  @override
  Widget build(BuildContext context) {
    final held = [
      for (final s in DrawerRimeSkill.values)
        if (skills.contains(s)) s,
    ];
    if (held.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      key: const Key('rime_passives'),
      height: 22,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Text(title,
                style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.5,
                    color: Palette.goldLight.withValues(alpha: 0.9))),
            const SizedBox(width: 6),
            for (final s in held)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: InkWell(
                  key: Key('rime_passive_${s.name}'),
                  onTap: () => onTap(s),
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: ice.withValues(alpha: 0.16),
                      border: Border.all(color: ice),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(nameOf(s),
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: ice)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
