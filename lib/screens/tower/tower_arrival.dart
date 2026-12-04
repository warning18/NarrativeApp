// The floor-arrival pop-in (v2.10.149, the user's go of 4 December 2026): on
// reaching a floor, one row per effect it has on the fight (an ambush, an
// Elite, a hex, an affix, the weather, a Heat curse, a Warden or a boss),
// from Core's towerFloorEffectsOf. A plain floor gets only a short banner.
// It asks nothing: a tap closes it, or it fades by itself after about 1.5 s.
// Taps pass through to the floor underneath; the floor is only dimmed.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_floor_effects.dart';
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import 'ink/ink_palette.dart';
import 'tower_motion.dart';

/// How long the pop-in stays, and the plain floor's banner.
const Duration towerArrivalStay = Duration(milliseconds: 1500);
const Duration towerArrivalBannerStay = Duration(milliseconds: 800);

/// The glyph of an effect's row.
IconData towerArrivalIcon(TowerFloorEffectKind kind) => switch (kind) {
      TowerFloorEffectKind.boss => Icons.star,
      TowerFloorEffectKind.warden => Icons.shield,
      TowerFloorEffectKind.ambush => Icons.warning_amber,
      TowerFloorEffectKind.elite => Icons.military_tech,
      TowerFloorEffectKind.hex => Icons.auto_awesome,
      TowerFloorEffectKind.affix => Icons.bolt,
      TowerFloorEffectKind.weather => Icons.cloud,
      TowerFloorEffectKind.storm => Icons.thunderstorm,
      TowerFloorEffectKind.heat => Icons.local_fire_department,
    };

class TowerArrival extends ConsumerStatefulWidget {
  const TowerArrival({
    super.key,
    required this.floor,
    required this.effects,
    required this.onClose,
    this.dicePerceptionHint = false,
  });

  /// The floor reached, and what it does to the fight (empty on a plain one).
  final int floor;
  final List<TowerFloorEffect> effects;

  /// The party cannot read the foes' dice yet: say what lets it (v2.10.159).
  final bool dicePerceptionHint;

  /// Called once it is gone (a tap, or the end of its stay).
  final VoidCallback onClose;

  @override
  ConsumerState<TowerArrival> createState() => _TowerArrivalState();
}

class _TowerArrivalState extends ConsumerState<TowerArrival> {
  Timer? _timer;
  bool _shown = false;
  bool _closing = false;

  bool get _plain => widget.effects.isEmpty;

  @override
  void initState() {
    super.initState();
    // In on the first frame; out after its stay.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
    _timer = Timer(_plain ? towerArrivalBannerStay : towerArrivalStay, _close);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _close() {
    if (_closing || !mounted) return;
    _closing = true;
    _timer?.cancel();
    setState(() => _shown = false);
    final motion = TowerMotion.read(context, ref);
    _timer = Timer(motion.of(TowerMotion.fade), () {
      if (mounted) widget.onClose();
    });
  }

  String _words(String stringKey, Map<String, String> args) {
    var text = tr(ref, stringKey);
    for (final MapEntry(:key, :value) in args.entries) {
      // A name argument is a string key (a storm's name): translate it.
      text = text.replaceAll('{$key}', key == 'name' ? tr(ref, value) : value);
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    final motion = TowerMotion.read(context, ref);
    final fadeIn = motion.of(const Duration(milliseconds: 120));
    final panel = !_plain
        ? _panel()
        : widget.dicePerceptionHint
            ? Column(mainAxisSize: MainAxisSize.min, children: [
                _banner(),
                _hint(),
              ])
            : _banner();
    return Listener(
      // A tap anywhere closes it and goes on to what is under it.
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _close(),
      child: IgnorePointer(
        child: AnimatedOpacity(
          key: const Key('tower_arrival'),
          opacity: _shown ? 1 : 0,
          duration: _shown ? fadeIn : motion.of(TowerMotion.fade),
          child: Stack(fit: StackFit.expand, children: [
            if (!_plain) ColoredBox(color: inkBlack.withValues(alpha: 0.55)),
            Align(
                alignment: _plain
                    ? const Alignment(0, -0.6)
                    : const Alignment(0, -0.1),
                child: panel),
          ]),
        ),
      ),
    );
  }

  Widget _banner() => Container(
        key: const Key('tower_arrival_banner'),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
            color: inkBlack.withValues(alpha: 0.9),
            border: Border.all(color: inkPaper, width: 1.5)),
        child: Text(
            tr(ref, 'tower_arrival_floor').replaceAll('{n}', '${widget.floor}'),
            style: const TextStyle(
                fontFamily: InkFonts.display, fontSize: 20, color: inkPaper)),
      );

  Widget _hint() => Padding(
        padding: const EdgeInsets.only(top: 12, left: 22, right: 22),
        child: Text(tr(ref, 'tower_perception_dice_hint_long'),
            key: const Key('tower_arrival_perception_hint'),
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontFamily: InkFonts.prose,
                fontSize: 12.5,
                height: 1.25,
                fontStyle: FontStyle.italic,
                color: inkGrey)),
      );

  Widget _panel() => Container(
        key: const Key('tower_arrival_panel'),
        margin: const EdgeInsets.symmetric(horizontal: 22),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: inkBlack.withValues(alpha: 0.96),
            border: Border.all(color: inkPaper, width: 2),
            borderRadius: BorderRadius.circular(10)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final (i, e) in widget.effects.indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(towerArrivalIcon(e.kind),
                    size: IconSize.s24, color: e.red ? inkRed : inkGrey),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_words(e.nameKey, e.args),
                            key: Key('tower_arrival_row_$i'),
                            style: TextStyle(
                                fontFamily: InkFonts.display,
                                fontSize: 17,
                                color: e.red ? inkRed : inkPaper)),
                        Text(_words(e.lineKey, e.args),
                            style: const TextStyle(
                                fontFamily: InkFonts.prose,
                                fontSize: 13,
                                height: 1.25,
                                color: inkPaper)),
                      ]),
                ),
              ]),
            ),
          if (widget.dicePerceptionHint) _hint(),
        ]),
      );
}
