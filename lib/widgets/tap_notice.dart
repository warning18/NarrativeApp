// Notices that wait for a tap (the user on 2.10.548, an "Armoured" pop-in
// gone too quickly: "All popins should disappear by tapping again, no timed
// one please"). In the Tower, the Descent and the fight, a notice, a toast,
// a pop-in or a tip stays until the player taps, and a tap anywhere closes
// it. A pop-in over the page keeps that tap (it never picks a door by
// accident); a toast at the top of a page or a SnackBar lets it go on, so it
// never stands between the player and a main button. Notices that come
// together show one after the other (the cards in turn, the standing toasts
// in line). The fight's hit words and numbers are effects, not notices: they
// keep their pace.
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Whether the notices wait for a tap. The tests turn it off
/// (test/flutter_test_config.dart): the older ones wait for a notice to close
/// by itself; the tests about the notices turn it back on.
bool noticesWaitForTap = true;

/// [duration] while the notices are timed (the tests), else null: no timer.
Duration? noticeStay(Duration duration) => noticesWaitForTap ? null : duration;

/// Calls [onTap] once, at the next tap anywhere on the screen; that tap goes
/// on to what is under it (a toast at the top of a page never takes the
/// player's tap). Returns what cancels it.
VoidCallback onNextTap(VoidCallback onTap) {
  final router = GestureBinding.instance.pointerRouter;
  var live = true;
  void route(PointerEvent event) {
    if (!live || event is! PointerDownEvent) return;
    live = false;
    // Not while the router walks its routes.
    scheduleMicrotask(() => router.removeGlobalRoute(route));
    onTap();
  }

  router.addGlobalRoute(route);
  return () {
    if (!live) return;
    live = false;
    router.removeGlobalRoute(route);
  };
}

/// Calls [then] once, just after the next tap anywhere has been handled
/// (after the widgets under the finger had their tap): a confirm that waits
/// for its second tap is let go by any other one. Returns what cancels it.
VoidCallback afterNextTap(VoidCallback then) {
  final router = GestureBinding.instance.pointerRouter;
  var live = true;
  void route(PointerEvent event) {
    if (!live || event is! PointerUpEvent) return;
    live = false;
    scheduleMicrotask(() {
      router.removeGlobalRoute(route);
      then();
    });
  }

  router.addGlobalRoute(route);
  return () {
    if (!live) return;
    live = false;
    router.removeGlobalRoute(route);
  };
}

/// A SnackBar's line ([content]) that stays until the player's next tap
/// anywhere (that tap goes on), the four seconds of a SnackBar in the tests.
/// A newer one takes its place, as the player tapped for it.
void showTapSnackBar(BuildContext context, Widget content, {Key? key}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  final wait = noticesWaitForTap;
  final bar = messenger.showSnackBar(
    SnackBar(
      key: key,
      content: content,
      duration: wait ? const Duration(days: 1) : const Duration(seconds: 4),
    ),
  );
  if (wait) {
    // Only while its messenger is there (a page gone takes its bar along).
    final cancel = onNextTap(() {
      if (messenger.mounted) bar.close();
    });
    bar.closed.then((_) => cancel());
  }
}

/// How long a tip shown by a tap or a long press stays: until the next tap
/// anywhere (Flutter closes a tip at any tap), [timed] in the tests.
Duration tipStay([Duration timed = const Duration(milliseconds: 1500)]) =>
    noticeStay(timed) ?? const Duration(days: 1);
