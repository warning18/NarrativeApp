// How much the Tower moves between its steps and screens: the player's
// setting (Full, Short, Off) and the phone's Reduce Motion, read through one
// helper so no animation of the Tower decides for itself.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The setting: Full (doors that open, pouches that unfold, cards that fly),
/// Short (a quick fade in place of each), Off (today's plain cuts).
enum TowerMotionMode { full, short, off }

class _TowerMotionNotifier extends StateNotifier<TowerMotionMode> {
  _TowerMotionNotifier() : super(TowerMotionMode.full) {
    _load();
  }

  static const String prefsKey = 'tower_motion';
  bool _changed = false;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (_changed || !mounted) return;
    final saved = prefs.getString(prefsKey);
    state = TowerMotionMode.values.firstWhere(
      (v) => v.name == saved,
      orElse: () => TowerMotionMode.full,
    );
  }

  Future<void> set(TowerMotionMode value) async {
    _changed = true;
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, value.name);
  }
}

/// The Tower's motion setting (see [TowerMotionMode]).
final towerMotionProvider =
    StateNotifierProvider<_TowerMotionNotifier, TowerMotionMode>(
  (ref) => _TowerMotionNotifier(),
);

/// What a step may do, from the setting and Reduce Motion.
@immutable
class TowerMotion {
  const TowerMotion(this.mode, {this.reduceMotion = false});

  final TowerMotionMode mode;

  /// The phone's Reduce Motion (`MediaQuery.disableAnimations`).
  final bool reduceMotion;

  /// Doors that open, pouches that unfold, cards that fly: only on Full, and
  /// never under Reduce Motion.
  bool get full => mode == TowerMotionMode.full && !reduceMotion;

  /// Nothing moves at all: today's cuts.
  bool get off => mode == TowerMotionMode.off;

  /// The quick fade that stands in for a flight (Short, or Reduce Motion).
  static const Duration fade = Duration(milliseconds: 100);

  /// A step's fade in on Full (the budget is 400 ms for anything).
  static const Duration step = Duration(milliseconds: 240);

  /// A pouch opening.
  static const Duration open = Duration(milliseconds: 320);

  /// A pack unlaced and opened (cord pulled, knot undone, mouth open, cards
  /// out); the table's cards take over at [unlaceHandOff] of it.
  static const Duration unlace = Duration(milliseconds: 2400);
  static const double unlaceHandOff = 0.78;

  /// A card flying to its tab.
  static const Duration fly = Duration(milliseconds: 380);

  /// [duration] for this setting: as asked on Full, [fade] on Short or under
  /// Reduce Motion, zero when Off.
  Duration of(Duration duration) => off
      ? Duration.zero
      : full
          ? duration
          : fade;

  /// The setting and Reduce Motion as the widget [context] sees them.
  static TowerMotion read(BuildContext context, WidgetRef ref) => TowerMotion(
        ref.watch(towerMotionProvider),
        reduceMotion: MediaQuery.of(context).disableAnimations,
      );
}

/// Swaps a floor's step for the next one: [stepKey] names the step, a change
/// of it plays the move. On Full the step left pushes in and fades (the door
/// opens onto what it led to) while the new one settles from a little
/// smaller; on Short, or under Reduce Motion, a quick fade; Off cuts, as the
/// Tower always did.
class TowerStepSwitcher extends ConsumerWidget {
  const TowerStepSwitcher({
    super.key,
    required this.stepKey,
    required this.child,
  });

  final String stepKey;
  final Widget child;

  /// Whether this step is one that comes after a view with its own exit (the
  /// step after the doors, the cards after the pouches).
  bool get _leadsFromOwnExit =>
      stepKey == 'step' || stepKey.startsWith('cards_');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final motion = TowerMotion.read(context, ref);
    final inner = KeyedSubtree(key: ValueKey(stepKey), child: child);
    if (motion.off) return inner;
    return AnimatedSwitcher(
      duration: motion.of(TowerMotion.step),
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [...previous, if (current != null) current],
      ),
      transitionBuilder: (c, animation) {
        final incoming = c.key == ValueKey(stepKey);
        final left = incoming ? '' : '${(c.key as ValueKey).value}';
        // The doors and the pouches manage their own exit on Full (the door
        // or pouch taken rises or opens, the others fade); what they led to
        // fades in under them from the first frame, overlapping: no frame
        // without a card.
        final selfExit =
            left.startsWith('doors_') || left.startsWith('pouches_');
        // The same wrapper the step had while it was the current one (its
        // fade, its scale), only still: a different shape rebuilds the step
        // under it and its state is lost, the pouches then came back whole for
        // an instant after the tear (UX-3's review of 2.10.540, point 4).
        if (motion.full && selfExit) {
          // The room stays, the opened pack leaves with its step as the cards
          // come out of it: it holds for the first of the move, then fades.
          return FadeTransition(
            opacity: animation.drive(CurveTween(curve: const Interval(0, 0.6))),
            child: AnimatedBuilder(
              animation: animation,
              child: c,
              builder: (_, child) => Transform.scale(scale: 1, child: child),
            ),
          );
        }
        if (motion.full && incoming && _leadsFromOwnExit) {
          final cards = stepKey.startsWith('cards_');
          return FadeTransition(
            // The cards bring their own rise (TowerCardsRise); the words
            // around them come in over the second part.
            opacity: cards
                ? animation.drive(CurveTween(curve: const Interval(0.3, 1)))
                : animation,
            child: cards ? TowerRiseScope(animation: animation, child: c) : c,
          );
        }
        // One after the other, never both at once: the step left is gone by
        // the half, the new one shows in the second half (no doubled text).
        final fade = animation.drive(CurveTween(curve: const Interval(0.5, 1)));
        if (!motion.full) return FadeTransition(opacity: fade, child: c);
        return FadeTransition(
          opacity: fade,
          child: AnimatedBuilder(
            animation: animation,
            child: c,
            builder: (_, child) => Transform.scale(
              scale: incoming
                  ? 0.96 + 0.04 * animation.value
                  : 1 + 0.08 * (1 - animation.value),
              child: child,
            ),
          ),
        );
      },
      child: inner,
    );
  }
}

/// The move of the step the cards of a table come in with, for its hand to
/// rise out of the pack (TowerCardsRise).
class TowerRiseScope extends InheritedWidget {
  const TowerRiseScope({
    super.key,
    required this.animation,
    required super.child,
  });

  final Animation<double> animation;

  static TowerRiseScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TowerRiseScope>();

  @override
  bool updateShouldNotify(TowerRiseScope old) => old.animation != animation;
}

/// A table's hand that rises out of the pack opened above it while the step
/// moves in (Full only: with no scope it is just [child]): from a little
/// smaller, up from under, to its place.
class TowerCardsRise extends StatelessWidget {
  const TowerCardsRise({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = TowerRiseScope.maybeOf(context);
    if (scope == null) return child;
    return AnimatedBuilder(
      animation: scope.animation,
      child: child,
      builder: (_, child) {
        final t = Curves.easeOutCubic.transform(scope.animation.value);
        if (t >= 1) return child!;
        // Pointers pass through the first beat, so a tap that skipped the
        // opening can never take a card by accident.
        return IgnorePointer(
          ignoring: scope.animation.value < 0.6,
          child: Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, -90 * (1 - t)),
              child: Transform.scale(
                scale: 0.55 + 0.45 * t,
                alignment: Alignment.topCenter,
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
