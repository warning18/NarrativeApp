part of '../fight_screen.dart';

Color _logColor(BuildContext context, _LogKind kind) {
  switch (kind) {
    case _LogKind.info:
      return Theme.of(context).colorScheme.onSurfaceVariant;
    case _LogKind.playerDamage:
      return _attackColor;
    case _LogKind.playerHeal:
      return _healColor;
    case _LogKind.playerBlock:
      return _defendColor;
    case _LogKind.enemyDamage:
      return InkColors.of(context).blood;
    case _LogKind.victory:
      return InkColors.of(context).gold;
    case _LogKind.defeat:
      return Theme.of(context).colorScheme.error;
    case _LogKind.banter:
      return InkColors.of(context).ash;
    case _LogKind.mana:
      return manaColor;
    case _LogKind.phase:
      return _skillColor;
  }
}

IconData _logIcon(_LogKind kind) {
  switch (kind) {
    case _LogKind.info:
      return Icons.info_outline;
    case _LogKind.playerDamage:
      return Icons.bolt;
    case _LogKind.playerHeal:
      return Icons.favorite;
    case _LogKind.playerBlock:
      return Icons.shield;
    case _LogKind.enemyDamage:
      return Icons.warning_amber_rounded;
    case _LogKind.victory:
      return Icons.emoji_events;
    case _LogKind.defeat:
      return Icons.heart_broken;
    case _LogKind.banter:
      return Icons.chat_bubble_outline;
    case _LogKind.mana:
      return manaIcon;
    case _LogKind.phase:
      return Icons.change_circle_outlined;
  }
}

/// Icon for a die face's own type -- distinct from [_logIcon], which is
/// about a resolved log line's category. Colours come from [FaceKind].
IconData _faceTypeIcon(String type) => faceKind(type).icon;

// The fight log's colours (Stitched Ink): ember for the party's hits,
// steel for guarding, green for healing and the Void's purple for a
// boss's new phase. Mid-tones, legible on the dark page and the parchment
// one. Die faces take their colour from [FaceKind].
const Color _attackColor = Color(0xFFD9692A);

/// A face's type icon and value on a die plate: cream with a dark edge.
const Color _platedGlyphColor = diePlateGlyphColor;
const List<Shadow> _platedGlyphShadows = diePlateGlyphShadows;
const Color _defendColor = Palette.stone57a;
const Color _healColor = Color(0xFF5FA64C);
const Color _skillColor = Color(0xFF9270DA);

/// A small pill showing one active status effect's icon and how many
/// rounds it has left — the visual half of the status-effect system,
/// paired with the log lines [_FightScreenState] writes when one is
/// inflicted or ticks.
class _StatusEffectChip extends StatelessWidget {
  const _StatusEffectChip({required this.effect, required this.sky});

  final StatusEffect effect;
  final WeatherEffects sky;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (effect.type) {
      StatusEffectType.poison => (Icons.coronavirus, Palette.good),
      StatusEffectType.stun => (Icons.flash_on, Colors.amber),
      StatusEffectType.weaken => (Icons.trending_down, Palette.violet),
      StatusEffectType.burn => (Icons.local_fire_department, Palette.emberDark),
      StatusEffectType.chill => (Icons.ac_unit, Palette.violet),
      StatusEffectType.frozen => (Icons.ac_unit, Colors.lightBlue),
      StatusEffectType.shock => (Icons.bolt, Colors.amber),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: IconSize.inline, color: color),
          const SizedBox(width: 3),
          Text(
            // Chill and Shock are counted in stacks, as on the board: they
            // have no turns of their own (#1874).
            switch (effect.type) {
              StatusEffectType.chill ||
              StatusEffectType.shock =>
                '${effect.magnitude}/${stacksToTrigger(effect.type, sky: sky)}',
              _ => '${effect.remainingTurns}',
            },
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// The setup screen's one-line note for a special encounter.
String _encounterNoteKey(EncounterModifiers modifiers) {
  if (modifiers.isHunt) return 'hunt_fight_note';
  if (modifiers.isZoneBoss) return 'zone_boss_fight_note';
  return 'hunter_fight_note';
}
