import 'package:flutter/material.dart';

import '../theme/icon_sizes.dart';
import 'ink_popup.dart';

/// Shows a themed, centered notification card in place of the default
/// Material SnackBar — matches the story reader's parchment/serif
/// presentation instead of a flat Android bottom toast, so player-facing
/// feedback (purchases, quest updates, skill unlocks, level-ups) feels part
/// of the game rather than a system notification. Auto-dismisses after
/// [duration], or immediately on tapping outside the card. A null [duration]
/// (the Tower, the Descent and the fight since 2.10.551: "no timed one
/// please") keeps it until a tap, on the card or anywhere else.
Future<void> showImmersiveNotice(
  BuildContext context, {
  required String message,
  IconData icon = Icons.auto_awesome,
  Duration? duration = const Duration(milliseconds: 2200),
  String? actionLabel,
  VoidCallback? onAction,
}) {
  // The Tower's look is read here, on the page: the notice's own route does
  // not carry the page's theme.
  final iron = InkPopupLook.of(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: message,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, animation, secondaryAnimation) {
      return _ImmersiveNoticeContent(
        iron: iron,
        message: message,
        icon: icon,
        // Give the player time to notice and tap the action button when
        // there is one, instead of it vanishing under the default toast
        // duration.
        duration: actionLabel != null && duration != null
            ? const Duration(seconds: 5)
            : duration,
        actionLabel: actionLabel,
        onAction: onAction,
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.85, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _ImmersiveNoticeContent extends StatefulWidget {
  const _ImmersiveNoticeContent({
    this.iron,
    required this.message,
    required this.icon,
    required this.duration,
    this.actionLabel,
    this.onAction,
  });

  /// The page's iron look, when it is a Tower page (consistency PR 4).
  final InkPopupLook? iron;
  final String message;
  final IconData icon;
  final Duration? duration;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  State<_ImmersiveNoticeContent> createState() =>
      _ImmersiveNoticeContentState();
}

class _ImmersiveNoticeContentState extends State<_ImmersiveNoticeContent> {
  @override
  void initState() {
    super.initState();
    final duration = widget.duration;
    if (duration == null) return;
    Future.delayed(duration, () {
      if (!mounted) return;
      // Only its own card goes: a dialog opened over it since stays.
      final route = ModalRoute.of(context);
      if (route == null || route.isCurrent) {
        Navigator.of(context).maybePop();
      } else if (route.isActive) {
        Navigator.of(context).removeRoute(route);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final card = _card(context);
    // Until a tap: a tap on the card closes it too (an action button keeps
    // its own tap).
    if (widget.duration != null || widget.actionLabel != null) return card;
    return GestureDetector(
      key: const Key('immersive_notice_tap'),
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).maybePop(),
      child: card,
    );
  }

  Widget _card(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // On the Tower's pages: the card in the iron frame (consistency PR 4).
    final iron = widget.iron;
    if (iron != null) return _ironCard(context, iron.pixel);
    return Center(
      child: Material(
        color: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.6),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.icon,
                  color: colorScheme.primary,
                  size: IconSize.s32,
                ),
                const SizedBox(height: 12),
                Text(
                  widget.message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 16,
                    height: 1.4,
                    color: colorScheme.onSurface,
                  ),
                ),
                if (widget.actionLabel != null && widget.onAction != null) ...[
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      widget.onAction!();
                      Navigator.of(context).maybePop();
                    },
                    child: Text(widget.actionLabel!),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The card in the iron frame: the icon and words in the kit's light ink on
  /// its dark centre, the action a flat red button.
  Widget _ironCard(BuildContext context, double pixel) {
    final frame = InkPopupBorder(pixel: pixel);
    return Center(
      child: Material(
        color: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Container(
            key: const Key('immersive_notice_iron'),
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: EdgeInsets.symmetric(
              horizontal: frame.inset + 12,
              vertical: frame.inset + 8,
            ),
            decoration: ShapeDecoration(color: inkPopupFill, shape: frame),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, color: inkPopupText, size: IconSize.s32),
                const SizedBox(height: 12),
                Text(
                  widget.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'serif',
                    fontSize: 16,
                    height: 1.4,
                    color: inkPopupText,
                  ),
                ),
                if (widget.actionLabel != null && widget.onAction != null) ...[
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      widget.onAction!();
                      Navigator.of(context).maybePop();
                    },
                    child: Text(widget.actionLabel!),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
