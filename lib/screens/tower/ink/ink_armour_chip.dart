// The armour chip under a fighter's health bar in the Tower's ink (v2.10.230,
// the user: "just a shield icon and aside a number"): a shield and one number.
// The hero's is its armour meter (armour_meter.dart) with the coming drain
// as a short preview, "24 » 12", or its flat armour with the meter off; a
// foe's is the guard it has up, and is not drawn at 0.
import 'package:flutter/material.dart';

import '../../../theme/icon_sizes.dart';
import '../../../theme/stitched_ink.dart' show InkFonts;
import 'ink_palette.dart';

/// A shield icon and a number. [after], when it differs from [value], is
/// what the number will be once the blows read this round have landed.
class InkArmourChip extends StatelessWidget {
  const InkArmourChip({
    super.key,
    required this.value,
    this.after,
    this.tip = '',
  });

  final int value;
  final int? after;

  /// The sentence on a long press (the tooltip).
  final String tip;

  @override
  Widget build(BuildContext context) {
    final drain = after != null && after != value;
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: inkBlack,
        border: Border.all(color: inkPaper, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.shield_outlined,
            size: IconSize.inline,
            color: inkGuardLight,
          ),
          const SizedBox(width: 4),
          Text(
            drain ? '$value » $after' : '$value',
            style: const TextStyle(
              fontFamily: InkFonts.display,
              fontSize: 12,
              height: 1,
              color: inkPaper,
            ),
          ),
        ],
      ),
    );
    return tip.isEmpty ? chip : Tooltip(message: tip, child: chip);
  }
}
