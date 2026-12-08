// The next foe's banner by the bonfire (v2.10.265, the user's idea: "instead of
// the enemy announcements, a clickable banner on the right of the bonfire: only
// the shadow of the enemy's sprite, smaller"). A thin tall pennant on a pole
// standing on the floor, the foe a dark shadow on the cloth (a pack: its count
// under it). One tap selects it (its name, "tap again to fight"), a second
// tap enters the fight; a long-press reads it when the hero's Perception can
// (the foe's words and what it can do), else says it cannot.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_strings.dart';
import 'ink/ink_palette.dart';
import 'tower_bonfire.dart' show towerBonfireNext;

/// The banner's size, in logical pixels: thin and tall.
const double towerFoeBannerWidth = 46;
const double towerFoeBannerHeight = 132;

/// What the long-press shows of one foe: its name, its words, and what it can
/// do (null when it has nothing to say).
class TowerFoeInfo {
  const TowerFoeInfo(this.id, this.name, {this.words = '', this.windUp});
  final String id;
  final String name;
  final String words;
  final String? windUp;
}

class TowerFoeBanner extends ConsumerStatefulWidget {
  const TowerFoeBanner({
    super.key,
    required this.foes,
    required this.readable,
    required this.onEnter,
    this.enabled = true,
  });

  final List<TowerFoeInfo> foes;

  /// Whether the hero's Perception reads the foes (see towerDiceUnreadable).
  final bool readable;
  final VoidCallback onEnter;
  final bool enabled;

  @override
  ConsumerState<TowerFoeBanner> createState() => _TowerFoeBannerState();
}

class _TowerFoeBannerState extends ConsumerState<TowerFoeBanner> {
  bool _selected = false;
  bool _info = false;

  void _tap() {
    if (!widget.enabled) return;
    if (_selected && !_info) {
      widget.onEnter();
      return;
    }
    setState(() {
      _selected = true;
      _info = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foes = widget.foes;
    if (foes.isEmpty) return const SizedBox.shrink();
    final names = [for (final f in foes) f.name];
    final plate = Container(
      key: const Key('tower_foe_banner_caption'),
      constraints: const BoxConstraints(maxWidth: 190),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: inkBlack.withValues(alpha: 0.88),
        border: Border.all(color: inkGold, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(towerBonfireNext(ref, names),
              key: const Key('tower_foe_banner_name'),
              style: theme.textTheme.labelMedium?.copyWith(color: inkPaper)),
          if (_info && widget.readable)
            for (final f in foes) ...[
              const SizedBox(height: 3),
              Text(
                  [
                    if (foes.length > 1) f.name,
                    if (f.words.isNotEmpty) f.words,
                    if (f.windUp != null) f.windUp!,
                  ].join(' · '),
                  key: const Key('tower_foe_banner_info'),
                  style: theme.textTheme.bodySmall?.copyWith(color: inkPaper)),
            ]
          else if (_info)
            Text(tr(ref, 'tower_banner_unread'),
                key: const Key('tower_foe_banner_unread'),
                style: theme.textTheme.bodySmall?.copyWith(color: inkSand))
          else
            Text(tr(ref, 'tower_banner_again'),
                style: theme.textTheme.bodySmall?.copyWith(color: inkGold)),
        ],
      ),
    );
    return Stack(clipBehavior: Clip.none, children: [
      GestureDetector(
        key: const Key('tower_foe_banner'),
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        onLongPress: () => setState(() {
          _selected = true;
          _info = !_info;
        }),
        child: SizedBox(
          width: towerFoeBannerWidth,
          height: towerFoeBannerHeight,
          child: CustomPaint(
            painter: _BannerPainter(selected: _selected),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 18, 6, 0),
              child: Column(children: [
                SizedBox(
                  width: 34,
                  height: 34,
                  child: ColorFiltered(
                    colorFilter:
                        const ColorFilter.mode(inkBlack, BlendMode.srcATop),
                    child: Image.asset(
                        'assets/icons/enemies/${foes.first.id}.png',
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.none,
                        errorBuilder: (_, __, ___) => const Center(
                            child: Text('?',
                                style:
                                    TextStyle(color: inkBlack, fontSize: 22)))),
                  ),
                ),
                if (foes.length > 1)
                  Text('×${foes.length}',
                      key: const Key('tower_foe_banner_count'),
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: inkPaper)),
              ]),
            ),
          ),
        ),
      ),
      if (_selected)
        Positioned(
          right: 0,
          bottom: towerFoeBannerHeight + 6,
          child: GestureDetector(
              behavior: HitTestBehavior.opaque, onTap: _tap, child: plate),
        ),
    ]);
  }
}

/// A pole with a crossbar and a thin cloth that ends in a point; the cloth's
/// edge turns gold when selected.
class _BannerPainter extends CustomPainter {
  _BannerPainter({required this.selected});
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final pole = Paint()..color = inkSlate;
    canvas.drawRect(Rect.fromLTWH(w / 2 - 2, 0, 4, size.height), pole);
    canvas.drawRect(Rect.fromLTWH(2, 6, w - 4, 4), pole);
    final cloth = Path()
      ..moveTo(5, 10)
      ..lineTo(w - 5, 10)
      ..lineTo(w - 5, size.height * 0.68)
      ..lineTo(w / 2, size.height * 0.8)
      ..lineTo(5, size.height * 0.68)
      ..close();
    canvas.drawPath(cloth, Paint()..color = inkRedDeep);
    canvas.drawPath(
        cloth,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = selected ? 2 : 1
          ..color = selected ? inkGold : inkBlack);
  }

  @override
  bool shouldRepaint(_BannerPainter old) => old.selected != selected;
}
