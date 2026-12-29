import 'dart:async';

import 'package:flutter/material.dart';

import '../combat/drawer_core.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../utils/game_icons.dart';
import 'core_bars.dart' show coreReadable;

/// How long a press on a spell chip must last to be a hold (a preview of
/// its cost) and not a tap (a cast).
const Duration poolHoldAfter = Duration(milliseconds: 350);

/// Whether a press of [pressed] is a hold.
bool isPoolHold(Duration pressed) => pressed >= poolHoldAfter;

/// The Drawer's mana pool as pips on today's mana row (drawer_core.dart):
/// the pips rise as a pour lands (a new one pops), a pool exactly at its top
/// is held in a gold bracket and reads FULL, a pour past the top keeps the
/// pips full and adds hot pips and "OVER +N". With a [spend] (a spell chip
/// held down) the pips it would take turn dashed red and [spendLine] says
/// what is left.
class PoolMeter extends StatefulWidget {
  const PoolMeter({
    super.key,
    required this.mana,
    required this.maxMana,
    this.overflow = 0,
    this.spend = 0,
    this.fullLabel = 'FULL',
    this.showFull = true,
    this.overLabel = 'OVER',
    this.spiltLabel = 'blotted +{n} this round',
    this.spendLine,
    this.onDark = false,
  });

  final int mana;
  final int maxMana;
  final int overflow;

  /// Mana a held spell chip would pay (0 = no preview).
  final int spend;
  final String fullLabel;

  /// False on the new fight pages: no word for a full pool (the number is
  /// gold instead).
  final bool showFull;
  final String overLabel;

  /// What the round's spill reads once the pool is back under the top
  /// ({n} = the spill): a quiet record, not the BLOT state.
  final String spiltLabel;

  /// The preview's sentence, shown instead of the state while held.
  final String? spendLine;

  /// On the Tower's dark ground: the label lightened to read at 4.5:1.
  final bool onDark;

  static const Color overColor = Color(0xFFE8631A);

  @override
  State<PoolMeter> createState() => _PoolMeterState();
}

class _PoolMeterState extends State<PoolMeter> {
  /// Which pip the last pour landed on, and a count to restart its orb.
  int _landed = -1;
  int _landings = 0;

  @override
  void didUpdateWidget(PoolMeter old) {
    super.didUpdateWidget(old);
    if (widget.mana > old.mana) {
      _landed = widget.mana - 1;
      _landings++;
    }
  }

  @override
  Widget build(BuildContext context) {
    final mana = widget.mana;
    final maxMana = widget.maxMana;
    final overflow = widget.overflow;
    final spend = widget.spend;
    final fullLabel = widget.fullLabel;
    final overLabel = widget.overLabel;
    final spendLine = widget.spendLine;
    const overColor = PoolMeter.overColor;
    // BLOT shows only while the well is actually over the top; once a cast
    // has brought it back under, the round's spill stays as a dimmed note.
    final spilt = overflow > 0 && mana < maxMana;
    final state = drawerPoolStateOf(
      mana,
      maxMana,
      overflow: spilt ? 0 : overflow,
    );
    final spendFrom = (mana - spend).clamp(0, maxMana);
    final bracket = state == DrawerPoolState.full;
    final pips = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < maxMana; i++)
          _pip(
            i < mana,
            spending: spend > 0 && i >= spendFrom && i < mana,
            orb: i == _landed && _landings > 0 && i < mana,
          ),
        for (var i = 0; i < overflow && spend == 0; i++)
          Container(
            key: Key('pool_over_pip_$i'),
            width: 5,
            height: 5,
            margin: const EdgeInsets.only(right: 2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: spilt ? overColor.withValues(alpha: 0.35) : overColor,
            ),
          ),
      ],
    );
    final label = spendLine ??
        switch (state) {
          DrawerPoolState.full => widget.showFull ? fullLabel : null,
          DrawerPoolState.over => '$overLabel +$overflow',
          _ => spilt ? widget.spiltLabel.replaceAll('{n}', '$overflow') : null,
        };
    final labelColor = spendLine != null
        ? Palette.flame
        : state == DrawerPoolState.over
            ? overColor
            : spilt
                ? overColor.withValues(alpha: 0.55)
                : Palette.goldDark;
    return Row(
      key: const Key('pool_meter'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          key: bracket ? const Key('pool_full_bracket') : null,
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
          decoration: bracket
              ? BoxDecoration(
                  border: Border.all(color: Palette.goldDark),
                  borderRadius: BorderRadius.circular(6),
                )
              : null,
          child: pips,
        ),
        if (label != null) ...[
          const SizedBox(width: 4),
          Text(
            label,
            key: const Key('pool_label'),
            maxLines: 1,
            style: TextStyle(
              fontSize: 10,
              fontWeight: spilt ? FontWeight.normal : FontWeight.bold,
              color: widget.onDark
                  ? coreReadable(
                      context,
                      labelColor.withValues(alpha: 1),
                      onDark: true,
                    )
                  : labelColor,
            ),
          ),
        ],
      ],
    );
  }

  Widget _pip(bool filled, {required bool spending, bool orb = false}) {
    final pip = AnimatedScale(
      scale: filled ? 1 : 0.7,
      duration: Motion.fast,
      curve: Curves.easeOutBack,
      child: Container(
        width: 6,
        height: 6,
        margin: const EdgeInsets.only(right: 2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: spending
              ? Palette.flame.withValues(alpha: 0.25)
              : filled
                  ? manaColor
                  : manaColor.withValues(alpha: 0.2),
          border: spending ? Border.all(color: Palette.flame, width: 1) : null,
        ),
      ),
    );
    if (!orb) return pip;
    // Art's spark orb drops into the pip a pour just filled, then is gone.
    return SizedBox(
      width: 8,
      height: 6,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: 0, top: 0, child: pip),
          Positioned(
            left: -1,
            top: -8,
            child: TweenAnimationBuilder<double>(
              key: ValueKey('pool_orb_$_landings'),
              tween: Tween(begin: 0, end: 1),
              duration: Motion.slow,
              builder: (_, t, __) => Opacity(
                opacity: (1 - t).clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, 8 * t),
                  child: Image.asset(
                    'assets/visuals/rime/spark_orb_10.png',
                    key: const Key('pool_spark_orb'),
                    width: 10,
                    height: 10,
                    filterQuality: FilterQuality.none,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A foe's Frost under its bar in a Rime fight: diamond pips and
/// "FROST n/cap". When the Chill falls from something to nothing (a pour
/// went over), the pips grey and the label reads [meltedLabel] for a moment.
/// When it falls because the foe froze ([frozen]), the pips stay full and the
/// label reads [frozenLabel] for as long as the ice holds.
class FrostPips extends StatefulWidget {
  const FrostPips({
    super.key,
    required this.stacks,
    required this.cap,
    this.label = 'FROST',
    this.meltedLabel = 'FROST MELTED',
    this.frozen = false,
    this.frozenLabel = 'FROZEN',
  });

  final int stacks;
  final int cap;
  final String label;
  final String meltedLabel;

  /// The foe is Frozen: its Chill was spent on the freeze, not melted.
  final bool frozen;
  final String frozenLabel;

  @override
  State<FrostPips> createState() => _FrostPipsState();
}

class _FrostPipsState extends State<FrostPips> {
  bool _melted = false;
  Timer? _meltTimer;

  @override
  void dispose() {
    _meltTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(FrostPips old) {
    super.didUpdateWidget(old);
    if (widget.frozen) {
      _meltTimer?.cancel();
      _melted = false;
    } else if (old.stacks > 0 && widget.stacks == 0) {
      _melted = true;
      _meltTimer?.cancel();
      _meltTimer = Timer(const Duration(milliseconds: 1400), () {
        if (mounted) setState(() => _melted = false);
      });
    } else if (widget.stacks > 0) {
      _melted = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    const ice = Color(0xFF7FD3F0);
    // Frozen with its Chill spent: every pip stays lit under "FROZEN".
    final iced = widget.frozen && widget.stacks == 0;
    return Row(
      key: const Key('frost_pips'),
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < widget.cap; i++)
          Padding(
            padding: const EdgeInsets.only(right: 2),
            child: Transform.rotate(
              angle: 0.785398,
              child: AnimatedContainer(
                duration: Motion.base,
                width: 5,
                height: 5,
                transform: Matrix4.translationValues(
                  0,
                  _melted && i < 2 ? 2 : 0,
                  0,
                ),
                decoration: BoxDecoration(
                  color: iced || i < widget.stacks
                      ? ice
                      : _melted
                          ? Palette.hot.withValues(alpha: 0.0)
                          : ice.withValues(alpha: 0.2),
                  border: Border.all(
                    color: _melted ? Colors.grey : ice,
                    width: 0.8,
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(width: 3),
        if (iced)
          Text(
            widget.frozenLabel,
            key: const Key('frost_label'),
            maxLines: 1,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: ice,
            ),
          )
        else if (_melted)
          Text(
            widget.meltedLabel,
            key: const Key('frost_label'),
            maxLines: 1,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          )
        else ...[
          Text(
            widget.label,
            key: const Key('frost_label'),
            maxLines: 1,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: ice,
            ),
          ),
          const SizedBox(width: 3),
          Text(
            '${widget.stacks}/${widget.cap}',
            maxLines: 1,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: ice,
            ),
          ),
        ],
      ],
    );
  }
}
