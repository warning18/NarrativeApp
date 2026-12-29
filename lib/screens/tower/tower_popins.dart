// The pop-ins of the Tower's ambush and its sudden events (the user's pick of
// 6 December 2026: "A for the ambush, B for the events").
//
// - [TowerAmbushBanner] (A): a band that slams across the top of the floor,
//   "Ambush! The foes strike first.", until a tap (2.10.551: no timed
//   pop-in); the tap closes it, and the fight starts with the foes first.
// - [TowerEventIntro] (B): a card that flips in the middle with the event's
//   own picture and its name; it waits for a tap, and the tap opens the
//   choice (the event's modal).
// Tower only. Under Reduce Motion (or the Tower's motion Off) nothing slams or
// flips: the pop-in is simply there.
import '../../widgets/weather_holes.dart' show NoWeather;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_events.dart' show TowerEventKind;
import '../../l10n/app_strings.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import 'ink/ink_palette.dart';
import 'tower_rival_reason.dart';
import 'tower_motion.dart';
import '../../widgets/ink_popup.dart' show inkPopupInside, inkPopupPanel;
import '../../widgets/tap_notice.dart' show noticeStay;

/// How long the ambush banner stays before it closes by itself: the tests
/// only (noticesWaitForTap off); in the game it waits for a tap.
const Duration towerAmbushBannerStay = Duration(milliseconds: 1600);

/// The ambush's banner (A).
class TowerAmbushBanner extends ConsumerStatefulWidget {
  const TowerAmbushBanner({super.key, required this.onClose});

  /// Called once, when the banner is gone (a tap, or the end of its stay).
  final VoidCallback onClose;

  @override
  ConsumerState<TowerAmbushBanner> createState() => _TowerAmbushBannerState();
}

class _TowerAmbushBannerState extends ConsumerState<TowerAmbushBanner> {
  Timer? _timer;
  bool _in = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _in = true);
    });
    if (noticeStay(towerAmbushBannerStay) case final stay?) {
      _timer = Timer(stay, _close);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _close() {
    if (_done || !mounted) return;
    _done = true;
    _timer?.cancel();
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = TowerMotion.read(context, ref);
    final slam = motion.full
        ? const Duration(milliseconds: 260)
        : const Duration(milliseconds: 1);
    final width = MediaQuery.sizeOf(context).width;
    final theme = Theme.of(context);
    return GestureDetector(
      key: const Key('tower_ambush_banner'),
      behavior: HitTestBehavior.opaque,
      onTap: _close,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: inkBlack.withValues(alpha: 0.55)),
          Align(
            alignment: const Alignment(0, -0.5),
            child: AnimatedSlide(
              offset: _in || !motion.full ? Offset.zero : const Offset(-1.2, 0),
              duration: slam,
              curve: Curves.easeOutBack,
              child: Container(
                width: width,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: const BoxDecoration(
                  color: inkBlack,
                  border: Border.symmetric(
                    horizontal: BorderSide(color: inkRed, width: 6),
                  ),
                ),
                child: Row(
                  children: [
                    // The icon on a plate of its own, so Art's thin red blade reads.
                    Container(
                      width: 56,
                      height: 56,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: inkDark,
                        border: Border.all(color: inkIron),
                      ),
                      child: Image.asset(
                        'assets/visuals/tower_arrival/arrival_ambush.png',
                        filterQuality: FilterQuality.none,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              tr(ref, 'tower_check_ambush').toUpperCase(),
                              maxLines: 1,
                              style: const TextStyle(
                                fontFamily: InkFonts.display,
                                fontSize: 38,
                                color: inkRed,
                              ),
                            ),
                          ),
                          Text(
                            tr(ref, 'tower_popin_ambush_line'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: inkPaper,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The picture of an event's card: its own vignette, or (a parley, a
/// bargain) the picture of its card cropped to the vignette's shape.
/// The event card's picture's corners (the card itself wears the iron
/// frame, consistency PR 5).
const double _pictureRadius = 6;

Widget _eventPicture(TowerEventKind kind) {
  final name = switch (kind) {
    TowerEventKind.shortcut => 'shortcut',
    TowerEventKind.rival => 'rival',
    TowerEventKind.parley => 'parley',
    TowerEventKind.merchant => 'merchant',
    TowerEventKind.bargain => 'bargain',
    _ => 'setback',
  };
  return DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(_pictureRadius),
      border: Border.all(color: inkSlate),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(_pictureRadius - 1),
      child: Image.asset(
        'assets/visuals/tower_ink/event_$name.png',
        width: 192,
        height: 128,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.none,
        errorBuilder: (_, __, ___) => const SizedBox(width: 192, height: 128),
      ),
    ),
  );
}

/// The events whose choice opens at once in one sheet, headed by their
/// picture and title (less is more, round 2): no card before it. The rival
/// asks nothing (a forced fight, told by the arrival window): not one of them.
const Set<TowerEventKind> towerEventOneSheet = {
  TowerEventKind.shortcut,
  TowerEventKind.parley,
  TowerEventKind.bargain,
  TowerEventKind.test,
};

/// Of those, the ones whose sheet the event's own picture and title head; a
/// Bargain's character heads its own card (its figure and its name).
const Set<TowerEventKind> towerEventHeaded = {
  TowerEventKind.shortcut,
  TowerEventKind.parley,
  TowerEventKind.test,
};

/// The event's picture and title at the top of its one sheet.
class TowerEventHead extends ConsumerWidget {
  const TowerEventHead(this.kind, {super.key, this.title});

  final TowerEventKind kind;

  /// The event's own title when it has one (a setback's "A test of
  /// wisdom"); the kind's otherwise.
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 96, child: FittedBox(child: _eventPicture(kind))),
          const SizedBox(height: 8),
          Text(
            title ?? tr(ref, towerEventTitleKey(kind)),
            key: const Key('tower_event_head'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: InkFonts.display,
              fontSize: 22,
              color: inkPaper,
            ),
          ),
          const SizedBox(height: 6),
        ],
      );
}

/// The words of an event's card, by its kind (Narrative's teasers
/// `tower_popin_tease_<kind>`; the name is the event's own title).
String towerEventKindWord(TowerEventKind kind) => switch (kind) {
      TowerEventKind.shortcut => 'shortcut',
      TowerEventKind.parley => 'parley',
      TowerEventKind.merchant => 'merchant',
      TowerEventKind.bargain => 'bargain',
      TowerEventKind.rival => 'rival',
      _ => 'test',
    };

/// The key of the event's name on its card.
String towerEventTitleKey(TowerEventKind kind) => switch (kind) {
      TowerEventKind.shortcut => 'tower_event_shortcut_title',
      TowerEventKind.parley => 'tower_parley_title',
      TowerEventKind.merchant => 'tower_merchant_title',
      TowerEventKind.bargain => 'tower_door_bargain',
      TowerEventKind.rival => 'tower_event_rival_title',
      _ => 'tower_event_trial',
    };

/// The sudden event's card (B): flips in the middle, waits for a tap.
class TowerEventIntro extends ConsumerStatefulWidget {
  const TowerEventIntro({super.key, required this.kind, required this.onTap});

  final TowerEventKind kind;

  /// The tap on the card: it opens the choice.
  final VoidCallback onTap;

  @override
  ConsumerState<TowerEventIntro> createState() => _TowerEventIntroState();
}

class _TowerEventIntroState extends ConsumerState<TowerEventIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final motion = TowerMotion.read(context, ref);
    if (motion.full) {
      _flip.forward();
    } else {
      _flip.value = 1;
    }
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final word = towerEventKindWord(widget.kind);
    return GestureDetector(
      key: const Key('tower_event_intro'),
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: inkBlack.withValues(alpha: 0.55)),
          Center(
            child: AnimatedBuilder(
              animation: _flip,
              builder: (context, child) {
                final t = Curves.easeOutCubic.transform(_flip.value);
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY((1 - t) * math.pi / 2),
                  child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
                );
              },
              child: NoWeather(
                child: Container(
                  width: math.min(MediaQuery.sizeOf(context).width * 0.72, 320),
                  padding: inkPopupInside(context, gap: 4),
                  decoration: inkPopupPanel(context),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        tr(ref, 'tower_popin_sudden_head').toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: inkGold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _eventPicture(widget.kind),
                      const SizedBox(height: 12),
                      Text(
                        tr(ref, towerEventTitleKey(widget.kind)),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: InkFonts.display,
                          fontSize: 24,
                          color: inkPaper,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tr(ref, 'tower_popin_tease_$word'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: inkPaper,
                        ),
                      ),
                      // Why the rival came (v2.10.336).
                      if (widget.kind == TowerEventKind.rival)
                        const TowerRivalWhy(centered: true),
                      const SizedBox(height: 14),
                      Text(
                        tr(ref, 'tower_popin_tap'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: inkGrey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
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
