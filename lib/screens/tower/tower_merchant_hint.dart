// The plate over the merchant of a merchant's landing (v2.10.406): "Tap the
// merchant", in the look of the next foe's plate by the flag
// (tower_foe_banner.dart), until the panel has been opened once.
import 'package:flutter/material.dart';

import 'ink/ink_palette.dart';

class TowerMerchantHint extends StatelessWidget {
  const TowerMerchantHint({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        key: const Key('tower_merchant_hint'),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: inkBlack.withValues(alpha: 0.88),
          border: Border.all(color: inkGold, width: 1.5),
        ),
        child: Text(text,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: inkGold)),
      );
}
