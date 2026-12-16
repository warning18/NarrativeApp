import 'dart:async';

import 'package:flutter/material.dart';

import '../combat/drawer_core.dart';
import '../theme/palette.dart';
import '../utils/game_icons.dart';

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
class PoolMeter extends StatelessWidget {
  const PoolMeter({
    super.key,
    required this.mana,
    required this.maxMana,
    this.overflow = 0,
    this.spend = 0,
    this.fullLabel = 'FULL',
    this.overLabel = 'OVER',
    this.spendLine,
  });

  final int mana;
  final int maxMana;
  final int overflow;

  /// Mana a held spell chip would pay (0 = no preview).
  final int spend;
  final String fullLabel;
  final String overLabel;

  /// The preview's sentence, shown instead of the state while held.
  final String? spendLine;

  static const Color overColor = Color(0xFFE8631A);

  @override
  Widget build(BuildContext context) {
    final state = drawerPoolStateOf(mana, maxMana, overflow: overflow);
    final spendFrom = (mana - spend).clamp(0, maxMana);
    final bracket = state == DrawerPoolState.full;
    final pips = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < maxMana; i++)
          _pip(i < mana, spending: spend > 0 && i >= spendFrom && i < mana),
        for (var i = 0; i < overflow && spend == 0; i++)
          Container(
            key: Key('pool_over_pip_$i'),
            width: 5,
            height: 5,
            margin: const EdgeInsets.only(right: 2),
            decoration:
                const BoxDecoration(shape: BoxShape.circle, color: overColor),
          ),
      ],
    );
    final label = spendLine ??
        switch (state) {
          DrawerPoolState.full => fullLabel,
          DrawerPoolState.over => '$overLabel +$overflow',
          _ => null,
        };
    final labelColor = spendLine != null
        ? Palette.flame
        : state == DrawerPoolState.over
            ? overColor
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
                  borderRadius: BorderRadius.circular(6))
              : null,
          child: pips,
        ),
        if (label != null) ...[
          const SizedBox(width: 4),
          Text(label,
              key: const Key('pool_label'),
              maxLines: 1,
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: labelColor)),
        ],
      ],
    );
  }

  Widget _pip(bool filled, {required bool spending}) {
    return AnimatedScale(
      scale: filled ? 1 : 0.7,
      duration: const Duration(milliseconds: 180),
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
  }
}

/// A foe's Frost under its bar in a Rime fight: diamond pips and
/// "FROST n/cap". When the Chill falls from something to nothing (a pour
/// went over), the pips grey and the label reads [meltedLabel] for a moment.
class FrostPips extends StatefulWidget {
  const FrostPips({
    super.key,
    required this.stacks,
    required this.cap,
    this.label = 'FROST',
    this.meltedLabel = 'FROST MELTED',
  });

  final int stacks;
  final int cap;
  final String label;
  final String meltedLabel;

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
    if (old.stacks > 0 && widget.stacks == 0) {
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
                duration: const Duration(milliseconds: 300),
                width: 5,
                height: 5,
                transform:
                    Matrix4.translationValues(0, _melted && i < 2 ? 2 : 0, 0),
                decoration: BoxDecoration(
                  color: i < widget.stacks
                      ? ice
                      : _melted
                          ? Palette.hot.withValues(alpha: 0.0)
                          : ice.withValues(alpha: 0.2),
                  border: Border.all(
                      color: _melted ? Colors.grey : ice, width: 0.8),
                ),
              ),
            ),
          ),
        const SizedBox(width: 3),
        if (_melted)
          Text(widget.meltedLabel,
              key: const Key('frost_label'),
              maxLines: 1,
              style: const TextStyle(
                  fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey))
        else ...[
          Text(widget.label,
              key: const Key('frost_label'),
              maxLines: 1,
              style: const TextStyle(
                  fontSize: 9, fontWeight: FontWeight.bold, color: ice)),
          const SizedBox(width: 3),
          Text('${widget.stacks}/${widget.cap}',
              maxLines: 1,
              style: const TextStyle(
                  fontSize: 9, fontWeight: FontWeight.bold, color: ice)),
        ],
      ],
    );
  }
}
