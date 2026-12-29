import 'package:flutter/material.dart';

import '../combat/profession_cores.dart' show furyMax;
import '../theme/icon_sizes.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import 'core_bars.dart' show coreReadable;
import 'pool_meter.dart' show PoolMeter, isPoolHold;

/// The Carver's Fury as notches on the fight's bottom bar (the Drawer meter's
/// look): a notch pops as its face lands, a full bar is held in a gold
/// bracket and reads HEAVY (the next damaging face is the heavy blow), a
/// notch carved past the top adds hot notches and "OVER +N". With a [spend]
/// (an art chip held down) the notches it would take turn hollow red, and
/// [line] says what is left (red when it delays the heavy blow).
class FuryMeter extends StatelessWidget {
  const FuryMeter({
    super.key,
    required this.fury,
    this.overflow = 0,
    this.spend = 0,
    this.gain = 0,
    this.title = 'FURY',
    this.heavyLabel = 'HEAVY',
    this.overLabel = 'OVER',
    this.line,
    this.lineHot = false,
    this.onDark = false,
  });

  final int fury;
  final int overflow;
  final int spend;

  /// Fury a held Blood Price would carve (shown as a ghost notch).
  final int gain;
  final String title;
  final String heavyLabel;
  final String overLabel;
  final String? line;
  final bool lineHot;

  /// On the Tower's dark ground: its words lightened to read at 4.5:1.
  final bool onDark;

  static const Color notch = Palette.flame;
  static const Color ink = Color(0xFF783C1E);

  @override
  Widget build(BuildContext context) {
    final words = coreReadable(context, ink, onDark: onDark);
    final full = fury >= furyMax;
    final spendFrom = (fury - spend).clamp(0, furyMax);
    final label = line ??
        (overflow > 0
            ? '$overLabel +$overflow'
            : full
                ? heavyLabel
                : null);
    final labelColor = line != null
        ? coreReadable(
            context,
            lineHot ? Palette.flame.shade900 : ink,
            onDark: onDark,
          )
        : overflow > 0
            ? PoolMeter.overColor
            : Palette.goldLight;
    return Row(
      key: const Key('fury_meter'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 11, letterSpacing: 0.5, color: words),
        ),
        const SizedBox(width: 6),
        Container(
          key: full && spend == 0 ? const Key('fury_full_bracket') : null,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: full && spend == 0
              ? BoxDecoration(
                  border: Border.all(color: Palette.goldDark),
                  borderRadius: BorderRadius.circular(6),
                )
              : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < furyMax; i++)
                _notch(
                  i < fury,
                  spending: spend > 0 && i >= spendFrom && i < fury,
                  ghost: gain > 0 && i >= fury && i < fury + gain,
                ),
            ],
          ),
        ),
        for (var i = 0; i < overflow && spend == 0; i++)
          Padding(
            padding: const EdgeInsets.only(left: 3),
            child: Container(
              key: Key('fury_over_notch_$i'),
              width: 5,
              height: 5,
              transform: Matrix4.rotationZ(0.785398),
              transformAlignment: Alignment.center,
              color: PoolMeter.overColor,
            ),
          ),
        if (label != null) ...[
          const SizedBox(width: 6),
          Text(
            label,
            key: const Key('fury_label_text'),
            maxLines: 1,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: labelColor,
            ),
          ),
        ],
      ],
    );
  }

  Widget _notch(bool filled, {required bool spending, required bool ghost}) {
    return AnimatedScale(
      scale: filled ? 1 : 0.75,
      duration: Motion.fast,
      curve: Curves.easeOutBack,
      child: Container(
        width: 8,
        height: 8,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        transform: Matrix4.rotationZ(0.785398),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          color: spending
              ? Colors.white.withValues(alpha: 0.6)
              : ghost
                  ? notch.withValues(alpha: 0.35)
                  : filled
                      ? notch
                      : ink.withValues(alpha: 0.12),
          border: spending
              ? Border.all(color: Palette.flame.shade900, width: 1)
              : filled
                  ? Border.all(color: ink, width: 0.8)
                  : null,
        ),
      ),
    );
  }
}

/// One chip of the Fury bar (an art, or Blood Price): name, its Fury as
/// notch dots, and an (i) that opens its sheet. A hold of 350 ms or more
/// previews ([onHold] true, then false), letting go after one casts
/// nothing; a tap uses it; sliding off cancels.
class FuryChip extends StatefulWidget {
  const FuryChip({
    super.key,
    required this.name,
    required this.cost,
    required this.color,
    required this.enabled,
    required this.onUse,
    required this.onHold,
    required this.onInfo,
    this.short = false,
    this.infoKey,
    this.onDark = false,
    this.tapPad = 0,
    this.compact = false,
    this.onDisabledTap,
  });

  /// Extra room round the chip that still takes the tap (the colossus page's
  /// 44 dp minimum, the chip itself drawn as before).
  final double tapPad;

  /// A tap on a dimmed chip (it would do nothing now): says why.
  final VoidCallback? onDisabledTap;

  /// Tighter padding and a smaller (i), so three chips fit a narrow phone.
  final bool compact;

  final String name;
  final int cost;
  final Color color;

  /// On the Tower's dark ground: the name lightened to read at 4.5:1.
  final bool onDark;
  final bool enabled;

  /// Not enough Fury: the outline turns red (a used art is just greyed).
  final bool short;
  final VoidCallback onUse;
  final void Function(bool held) onHold;
  final VoidCallback onInfo;
  final Key? infoKey;

  @override
  State<FuryChip> createState() => _FuryChipState();
}

class _FuryChipState extends State<FuryChip> {
  DateTime? _down;

  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    return Padding(
      padding: EdgeInsets.only(right: widget.compact ? 4 : 6),
      child: InkWell(
        // The chip is drawn inside its tap area: the area grows by [tapPad].
        onTapDown: (_) {
          _down = DateTime.now();
          widget.onHold(true);
        },
        onTapCancel: () => widget.onHold(false),
        onTap: () {
          final held =
              _down != null && isPoolHold(DateTime.now().difference(_down!));
          widget.onHold(false);
          if (widget.enabled && !held) {
            widget.onUse();
          } else if (!widget.enabled && !held) {
            widget.onDisabledTap?.call();
          }
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: widget.tapPad),
          child: Opacity(
            opacity: widget.enabled ? 1 : 0.5,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: widget.compact ? 5 : 8,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: c.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: widget.short
                      ? Colors.red.shade700
                      : c.withValues(alpha: 0.7),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.name,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: coreReadable(context, c, onDark: widget.onDark),
                    ),
                  ),
                  SizedBox(width: widget.compact ? 3 : 5),
                  for (var i = 0; i < widget.cost; i++)
                    Container(
                      width: 4,
                      height: 4,
                      margin: const EdgeInsets.only(left: 2),
                      transform: Matrix4.rotationZ(0.785398),
                      transformAlignment: Alignment.center,
                      color: FuryMeter.notch,
                    ),
                  GestureDetector(
                    key: widget.infoKey,
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onInfo,
                    child: Padding(
                      padding: EdgeInsets.only(left: widget.compact ? 3 : 5),
                      child: Icon(
                        Icons.info_outline,
                        size: widget.compact ? 14 : IconSize.s16,
                        color: c.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
