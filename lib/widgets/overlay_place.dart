// Where things go on the app's overlay.
//
// The app is drawn between the phone's status and navigation bars (a SafeArea
// round the whole app, lib/main.dart, and 12 dp under it), so the Navigator's
// Overlay, where a dialog, a pop-in, a flying card or a burst of sparks is
// placed, starts below the status bar and is shorter than the screen.
// `localToGlobal` gives a place on the screen and `MediaQuery.sizeOf` the
// screen's size: neither is the overlay's. Every place that is put on the
// overlay goes through this one helper (issue #1909).
import 'package:flutter/widgets.dart';

/// The overlay's render box that [context] draws in (the root Overlay's),
/// or null when there is none yet.
RenderBox? overlayBoxOf(BuildContext context) {
  final box = Overlay.maybeOf(
    context,
    rootOverlay: true,
  )?.context.findRenderObject();
  return box is RenderBox && box.attached && box.hasSize ? box : null;
}

/// The size the overlay really has (the screen's less the bars), the screen's
/// size when there is no overlay to ask.
Size overlaySizeOf(BuildContext context) =>
    overlayBoxOf(context)?.size ?? MediaQuery.sizeOf(context);

/// A point [global] on the screen, as a point of the overlay.
Offset toOverlay(BuildContext context, Offset global) {
  final box = overlayBoxOf(context);
  return box == null ? global : box.globalToLocal(global);
}

/// A rectangle [global] on the screen, as a rectangle of the overlay.
Rect rectToOverlay(BuildContext context, Rect global) {
  final at = toOverlay(context, global.topLeft);
  return at & global.size;
}

/// [box]'s rectangle on the overlay.
Rect rectOnOverlay(BuildContext context, RenderBox box) =>
    rectToOverlay(context, box.localToGlobal(Offset.zero) & box.size);

/// The place of a point of the overlay on the screen (what [toOverlay] undoes).
Offset overlayToGlobal(BuildContext context, Offset local) {
  final box = overlayBoxOf(context);
  return box == null ? local : box.localToGlobal(local);
}
